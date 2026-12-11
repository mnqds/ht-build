// ============================================================
// 授权 API 层：dart:io HttpClient + 请求 HMAC 签名 + 响应验签 + SSL Pinning
// 请求头：X-TS / X-Nonce / X-Sign（30 秒有效，nonce 防重放）
// 服务端响应带 HMAC 签名（共享密钥），验签失败视为被劫持/篡改 → 拒采信
// ============================================================
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'device_info.dart';
import 'sec_crypto.dart';
import 'sec_environment.dart';

/// 上线服务器域名（结尾不带 /）
const String _baseUrl = String.fromEnvironment(
  'LICENSE_BASE_URL',
  defaultValue: 'https://wx.ggboog.xin',
);

/// SSL Pinning：服务端证书 DER SHA256 指纹（部署后用命令采集，打包时注入）
/// 采集：openssl s_client -connect 域名:443 -servername 域名 < /dev/null 2>/dev/null \
///       | openssl x509 -outform der | openssl dgst -sha256
/// 注入：--dart-define=SSL_PINS=fp1,fp2（主证书 + 备用证书各一个）
const String _sslPinsRaw = String.fromEnvironment('SSL_PINS', defaultValue: '');
List<String> get sslPins => _sslPinsRaw
    .split(',')
    .map((s) => s.trim().toLowerCase())
    .where((s) => s.length == 64)
    .toList();

/// DNS 兜底：部分运营商 DNS 对新域名（.xin）解析失败（errno 7）。
/// 解析失败时经 DoH 解析真实 IP 后直连（校验证书域名+有效期，换证不受影响）。
const String _serverHost = 'wx.ggboog.xin';
// 内置兜底 IP：DoH 也失败时的最后手段（服务器迁移换 IP 后随版本更新即可）
String _serverIp = '38.76.180.251';

// ---- 请求签名密钥：分段混淆存储在 sec_crypto.dart，运行时组装 ----

/// 请求签名：HMAC-SHA256("{ts}\n{nonce}\n{k1=v1&k2=v2...}", secret)
/// body 按 key ASCII 升序拼接（与服务端 api_sign 完全一致）——实现见 sec_crypto.signRequest

/// 响应验签：服务端对响应 JSON（去掉 sign 字段、顶层 key 排序）做 HMAC
/// 时效：响应必须带服务端 ts（参与签名），与本地时钟偏差 >5 分钟视为重放/篡改 → 拒采信
bool verifyResponseSign(Map<String, dynamic> m) {
  final sign = m['sign'];
  if (sign is! String || sign.length != 64) return false;
  final ts = m['ts'];
  if (ts is! int) return false;
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  if ((now - ts).abs() > 300) {
    debugPrint('[license] response ts stale: server=$ts local=$now');
    return false;
  }
  final clone = Map<String, dynamic>.from(m);
  clone.remove('sign');
  final keys = clone.keys.toList()..sort();
  final ordered = <String, dynamic>{};
  for (final k in keys) {
    ordered[k] = clone[k];
  }
  final canonical = jsonEncode(ordered);
  return hmacVerify(utf8.encode(assembleApiSecret()), utf8.encode(canonical), sign);
}

class LicenseApi {
  LicenseApi._();

  /// SSL Pinning 状态：'ok' / 'fail'
  static String lastPinResult = 'ok';

  /// DNS 兜底开关：域名解析失败一次后置 true，后续请求全部 IP 直连
  static bool _directIp = false;

  static HttpClient? _client;
  static HttpClient _http() => _client ??= HttpClient()
    ..connectionTimeout = const Duration(seconds: 10)
    ..badCertificateCallback = _onBadCert;

  /// 证书校验：
  /// 1) IP 直连兜底模式 → 按 IP 校验必然失败，改为校验「证书域名匹配 + 有效期」
  ///    （不写死证书指纹：服务器换证后老版本仍可直连，消除换证全灭隐患）
  /// 2) 配置了 pin 列表 → 指纹在列表内放行
  /// 其余情况一律拒绝（抓包/伪造证书不放行）
  static bool _onBadCert(X509Certificate cert, String host, int port) {
    if (_directIp && host == _serverIp) {
      final now = DateTime.now();
      final ok = cert.subject.contains(_serverHost) &&
          cert.startValidity.isBefore(now) &&
          cert.endValidity.isAfter(now);
      lastPinResult = ok ? 'ok' : 'fail';
      if (!ok) {
        debugPrint('[license] IP-direct cert reject: subject=${cert.subject} end=${cert.endValidity}');
      }
      return ok;
    }
    final fp = sha256Hex(cert.der);
    final pins = sslPins;
    if (pins.isEmpty) return false; // 未配置 pin → 走系统校验结果（拒绝）
    final ok = pins.contains(fp);
    lastPinResult = ok ? 'ok' : 'fail';
    if (!ok) debugPrint('[license] SSL pinning reject: $fp');
    return ok;
  }

  /// DoH 兜底解析：系统 DNS 失败时经 Cloudflare DNS-over-HTTPS 拿 A 记录
  /// （解析到真实 IP 后刷新 _serverIp；DoH 也失败则保留内置 IP 兜底）
  static Future<void> _resolveViaDoh() async {
    try {
      final c = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      final req = await c.getUrl(Uri.parse(
          'https://cloudflare-dns.com/dns-query?name=$_serverHost&type=A'));
      req.headers.set('Accept', 'application/dns-json');
      final resp = await req.close().timeout(const Duration(seconds: 8));
      final buf = await resp.transform(utf8.decoder).join();
      c.close();
      final m = jsonDecode(buf) as Map<String, dynamic>;
      for (final a in (m['Answer'] as List? ?? const [])) {
        if (a is Map && a['type'] == 1 && a['data'] is String) {
          _serverIp = a['data'] as String;
          debugPrint('[license] DoH resolved $_serverHost -> $_serverIp');
          return;
        }
      }
    } catch (_) {
      // 忽略，保留内置 IP
    }
  }

  /// 通用签名 POST。返回 Map；验签失败时返回 {'ok':false,'untrusted':true}
  static Future<Map<String, dynamic>> _post(String path, Map body, {String? deviceFp, bool ipFallback = false}) async {
    var uri = Uri.parse('$_baseUrl$path');
    // DNS 兜底：域名解析失败过 → 直接用 IP 连接，Host 头仍带域名（Nginx 按域名路由站点）
    if (ipFallback || _directIp) {
      uri = uri.replace(host: _serverIp);
      _directIp = true;
    }
    final ts = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final nonce = bytesToHex(randomBytes(16));
    final headers = {
      'X-TS': '$ts',
      'X-Nonce': nonce,
      'X-Sign': signRequest(ts, nonce, body),
      if (deviceFp != null && deviceFp.length >= 16) 'X-FP': deviceFp,
    };
    try {
      final req = await _http().postUrl(uri);
      req.headers.contentType = ContentType('application', 'json', charset: 'utf-8');
      req.headers.set('Accept', 'application/json');
      req.headers.set('User-Agent', 'social-simulator-client');
      if (uri.host == _serverIp) req.headers.set('Host', _serverHost);
      headers.forEach(req.headers.set);
      req.write(jsonEncode(body));
      final resp = await req.close().timeout(const Duration(seconds: 12));
      final buf = await resp.transform(utf8.decoder).join();
      if (resp.statusCode >= 500) {
        return {'ok': false, 'code': resp.statusCode, 'msg': '服务端异常'};
      }
      if (buf.isEmpty) return {'ok': false, 'code': resp.statusCode, 'msg': '空响应'};
      final m = jsonDecode(buf) as Map<String, dynamic>;
      // 响应验签：签名不对 → 疑似中间人篡改，整包不采信
      if (!verifyResponseSign(m)) {
        debugPrint('[license] response sign verify FAILED: $path');
        return {'ok': false, 'code': -2, 'msg': '响应校验失败', 'untrusted': true, 'watermark': true};
      }
      return m;
    } on HandshakeException {
      // 系统证书链校验失败且 pin 未放行 → 抓包/劫持
      lastPinResult = 'fail';
      return {'ok': false, 'code': -3, 'msg': '网络证书校验失败', 'ssl_fail': true, 'watermark': true};
    } on SocketException catch (e) {
      final code = e.osError?.errorCode ?? 0;
      final isDnsFail = code == 7 || code == -2;
      // 本地拦截（errno 1=EPERM：VPN/加速器/联网管理 REJECT）→ 也尝试 IP 直连兜底一次
      final localBlocked = code == 1 || code == 13;
      if (!ipFallback && !_directIp && (isDnsFail || localBlocked)) {
        debugPrint('[license] socket errno $code, fallback to DoH + IP direct');
        await _resolveViaDoh(); // DNS 失败 → 先经 DoH 拿真实 IP，再 IP 直连
        return _post(path, body, deviceFp: deviceFp, ipFallback: true);
      }
      // 人性化错误文案（区分 DNS 失败 / 本地拦截 / 超时，方便用户自查）
      final osMsg = e.osError?.message ?? '';
      String detail;
      switch (code) {
        case 1:
        case 13:
          detail = '手机网络拦截了连接：请关闭 VPN/加速器/联网管理软件后重试';
          break;
        case 7:
        case -2:
          detail = '域名解析失败：请切换网络（WiFi和流量互换）后重试';
          break;
        case 111:
          detail = '连接被拒：请切换网络后重试';
          break;
        case 110:
        case 101:
          detail = '连接超时：请检查网络后重试';
          break;
        default:
          detail = osMsg.isNotEmpty ? '$code $osMsg' : (e.message.isNotEmpty ? e.message : '请检查网络');
      }
      return {'ok': false, 'code': -1, 'msg': '网络不可用($detail)'};
    } on TimeoutException {
      return {'ok': false, 'code': -1, 'msg': '网络超时'};
    } on FormatException catch (e) {
      return {'ok': false, 'code': -1, 'msg': '响应解析失败 ${e.message}'};
    } catch (e) {
      return {'ok': false, 'code': -1, 'msg': '请求失败 $e'};
    }
  }

  /// 账号注册（成功即登录，直接返回会话 token）
  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String deviceId,
    required String deviceFp,
    String platform = 'android',
    String appVersion = '1.0.0',
  }) async {
    return _post('/auth.php', {
      'action': 'register',
      'username': username,
      'password': password,
      'device_id': deviceId,
      'device_fp': deviceFp,
      'platform': platform,
      'app_version': appVersion,
    }, deviceFp: deviceFp);
  }

  /// 账号登录（新设备登录成功 → 旧设备心跳检出 token 冲突 → 弹多登水印）
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    required String deviceId,
    required String deviceFp,
    String platform = 'android',
    String appVersion = '1.0.0',
  }) async {
    return _post('/auth.php', {
      'action': 'login',
      'username': username,
      'password': password,
      'device_id': deviceId,
      'device_fp': deviceFp,
      'platform': platform,
      'app_version': appVersion,
    }, deviceFp: deviceFp);
  }

  /// 退出登录（服务端清空在线会话）
  /// 走独立 /logout.php 端点（而非 auth.php action=logout）
  static Future<Map<String, dynamic>> logout({
    required String token,
    required String deviceId,
    required String deviceFp,
  }) async {
    return _post('/logout.php', {
      'token': token,
      'device_id': deviceId,
      'device_fp': deviceFp,
    }, deviceFp: deviceFp);
  }

  /// 修改密码：走 /change_password.php
  static Future<Map<String, dynamic>> changePassword({
    required String token,
    required String oldPassword,
    required String newPassword,
    required String deviceId,
    required String deviceFp,
  }) async {
    return _post('/change_password.php', {
      'token': token,
      'old_password': oldPassword,
      'new_password': newPassword,
      'device_id': deviceId,
      'device_fp': deviceFp,
    }, deviceFp: deviceFp);
  }

  /// 卡密充值到账号（卡密与账号绑定，不绑设备；账号继承卡密预绑代理）
  static Future<Map<String, dynamic>> redeem({
    required String username,
    required String token,
    required String cardKey,
    required String deviceId,
    required String deviceFp,
    String platform = 'android',
    String appVersion = '1.0.0',
  }) async {
    return _post('/redeem.php', {
      'username': username,
      'token': token,
      'card_key': cardKey,
      'device_id': deviceId,
      'device_fp': deviceFp,
      'platform': platform,
      'app_version': appVersion,
    }, deviceFp: deviceFp);
  }

  /// 心跳：多登/强下/封禁/时效全部后端判定，前端只展示结果
  static Future<Map<String, dynamic>> heartbeat({
    required String deviceId,
    required String deviceFp,
    String username = '',
    String token = '',
    String platform = 'android',
    String appVersion = '1.0.0',
  }) async {
    return _post('/heartbeat.php', {
      'device_id': deviceId,
      'device_fp': deviceFp,
      'username': username,
      'token': token,
      'platform': platform,
      'app_version': appVersion,
    }, deviceFp: deviceFp);
  }

  static Future<Map<String, dynamic>> announcement({required String deviceId, required String deviceFp}) async {
    return _post('/announcement.php', {
      'device_id': deviceId,
      'device_fp': deviceFp,
    }, deviceFp: deviceFp);
  }

  static Future<Map<String, dynamic>> riskReport({
    required String deviceId,
    required String deviceFp,
    required String risks,
    String details = '',
  }) async {
    return _post('/risk_report.php', {
      'device_id': deviceId,
      'device_fp': deviceFp,
      'risks': risks,
      'details': details,
    }, deviceFp: deviceFp);
  }

  /// 邀请码门禁校验（后台可改码；失败计入防爆破违规）
  static Future<Map<String, dynamic>> checkInvite({
    required String code,
    required String deviceId,
    required String deviceFp,
  }) async {
    return _post('/invite.php', {
      'code': code,
      'device_id': deviceId,
      'device_fp': deviceFp,
    }, deviceFp: deviceFp);
  }

  /// 查询门禁开关状态（后台可远程关闭邀请码门禁）
  static Future<Map<String, dynamic>> inviteStatus({
    required String deviceId,
    required String deviceFp,
  }) async {
    return _post('/invite.php', {
      'action': 'status',
      'device_id': deviceId,
      'device_fp': deviceFp,
    }, deviceFp: deviceFp);
  }

  /// 提交 BUG / 反馈（写入后台「用户反馈」）
  static Future<Map<String, dynamic>> submitFeedback({
    required String content,
    String contact = '',
  }) async {
    return _post('/feedback.php', {
      'content': content,
      'contact': contact,
      'device_id': await DeviceInfo.getDeviceId(),
      'device_fp': SecEnvironment.deviceFp ?? '',
    }, deviceFp: SecEnvironment.deviceFp ?? '');
  }
}

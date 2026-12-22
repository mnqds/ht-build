// ============================================================
// 授权状态仓库：账号授权模式（卡密充值到账号，单设备在线）
// 心跳时机：App 启动 / 回前台 / 前台每 HEARTBEAT_INTERVAL 秒
// 安全策略：
//   - 登录状态 / 多设备判定 / 封禁 / 时效 全部由服务端裁决，前端仅展示
//   - 本地只做「强制出水印」的加严，永不「强制去水印」
//   - 会话 token 本地 AES-128-CTR 加密存储（密钥由共享密钥+设备ID+指纹派生）
//   - 风险检测触发 → 立即强制水印 + 上报服务端（服务端决定封禁）
// ============================================================
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import '../res/platform_branch.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import 'device_info.dart';
import 'license_api.dart';
import 'sec_crypto.dart';
import 'sec_environment.dart';

// ignore: constant_identifier_names
const HEARTBEAT_INTERVAL = 120; // 秒

/// 本地缓存可信时长：超时后即使缓存显示已授权也回退水印，等下次心跳
const _kCacheTrustSeconds = 72 * 3600;

/// 全局单例，在 main() 里先 init 再 runApp
final LicenseRepository licenseRepo = LicenseRepository();

/// 全局 NavigatorKey：会话失效（被强制下线/多登重登）时清空二级路由栈回登录页
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class LicenseRepository extends ChangeNotifier with WidgetsBindingObserver {
  String? _deviceId;
  String? _platform;

  // ------- 账号会话（token 仅内存 + 加密落盘，永不明文） -------
  String? _username;
  String? _token;

  /// 多登冲突：服务端告知本机已不是唯一在线设备 → 全局不可关闭水印
  bool _kicked = false;

  /// 会话失效（未登录 / 被强制下线 / 主动登出）→ 回登录页
  bool _needLogin = true;

  /// 服务端最近一次判定的水印状态
  bool _serverWatermark = true;
  // 离线宽限：最后心跳成功时间；超期未成功 → 强制水印（防断网白嫖）
  int _lastOkAt = 0;
  static const int _kOfflineGraceSeconds = 72 * 3600;

  /// 本地加严因子：环境风险 / 包完整性 / 封禁响应 / 紧急开关响应
  bool _localForced = false;
  bool _banned = false;
  String? banReason;
  String? banUntil; // 'permanent' 或时间字符串
  bool _untrusted = false; // 响应验签失败

  /// 最终水印状态（唯一消费口）
  /// 离线超期：距上次心跳成功超过宽限期（断网/屏蔽服务器白嫖防线）
  bool get offlineLocked {
    final last = _lastOkAt;
    if (last <= 0) return false; // 从未成功过心跳：交由水印默认态与门禁处理
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return now - last > _kOfflineGraceSeconds;
  }

  bool get watermarkOn {
    final w = _serverWatermark || _localForced || _banned || _untrusted || offlineLocked || _kicked;
    if (w) {
      debugPrint('[license] watermark ON reason: server=$_serverWatermark local=$_localForced banned=$_banned untrusted=$_untrusted offline=$offlineLocked kicked=$_kicked');
    }
    return w;
  }

  /// 多登水印（账号已在其他设备登录）：独立于授权水印，不可关闭
  bool get kickedOn => _kicked;

  /// 需要登录（未登录 / 会话失效）→ main.dart 切到登录页
  bool get needLogin => _needLogin;

  /// 激活页展示用：服务端裸状态
  bool get serverSaysActive => !_serverWatermark;

  int? serverTime;
  int remainSeconds = 0;
  String? expiresAt;
  Map<String, dynamic>? announcement;
  int lastAnnouncementVersion = 0;
  // 客服信息（后台配置，随公告接口下发）
  String csWechat = '';
  String csQq = '';
  // 代理信息（账号充值卡密时继承卡密预绑代理；App 内所有代理展示位统一读这里）
  String agentName = '';
  String agentWechat = '';
  String agentQq = '';

  bool get hasNewAnnouncement =>
      announcement != null &&
      ((announcement!['version'] as num?)?.toInt() ?? 0) > lastAnnouncementVersion;

  String? get deviceId => _deviceId;
  String? get username => _username;

  String get deviceIdShort {
    final id = _deviceId ?? '';
    if (id.length <= 6) return id.isEmpty ? '------' : id;
    return id.substring(id.length - 6);
  }

  bool _inited = false;
  bool _paused = false;
  bool _riskReported = false;
  bool _sslFailReported = false;
  // ignore: unused_field
  Timer? _periodic;

  // ------- 邀请码门禁 -------
  // 邀请码是使用软件的第一道门（在账号登录之前）。本地验证状态 AES 加密落盘，
  // 服务器 invite_epoch 与本地不一致 = 后台执行了一键踢出 → 强制重新输入。
  bool _inviteOk = false;
  bool _gateOff = false; // 服务器端关闭了邀请码门禁 → 直接放行
  int _inviteEpoch = 0;

  /// true = 弹出邀请码门禁弹窗（拦截一切功能）
  bool get inviteGateOn => !_inviteOk && !_gateOff;

  // ------- 生命周期 -------

  Future<void> init() async {
    if (_inited) return;
    _inited = true;
    _deviceId = await DeviceInfo.getDeviceId();
    _platform = isIOS ? 'ios' : 'android';
    WidgetsBinding.instance.addObserver(this);

    // 环境检测（指纹 + 包完整性 + 风险采集）
    await SecEnvironment.ensureChecked();
    if (SecEnvironment.hasLocalRisk || !SecEnvironment.integrityOk) {
      _localForced = true; // 疑似篡改/风险环境：先出水印再上报
    }

    await _loadInviteCache(); // 门禁状态先就绪（await，避免首页闪烁）
    await _loadCacheAsync(); // 会话状态就绪（await，避免登录页闪烁）
    _periodic = Timer.periodic(const Duration(seconds: HEARTBEAT_INTERVAL), (_) {
      if (!_paused) heartbeat();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await heartbeat();
      // 有本地风险 → 上报一次（服务端计数并决定封禁）
      if ((SecEnvironment.hasLocalRisk || !SecEnvironment.integrityOk) && !_riskReported) {
        _riskReported = true;
        await reportLocalRisks(
          details: SecEnvironment.integrityOk ? '' : 'integrity_mismatch',
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _paused = false;
        // 回前台重新查环境（运行中可能装了调试/代理工具）
        SecEnvironment.invalidate();
        Future(() async {
          await SecEnvironment.ensureChecked();
          if (SecEnvironment.hasLocalRisk || !SecEnvironment.integrityOk) {
            _localForced = true;
            if (!_riskReported) {
              _riskReported = true;
              await reportLocalRisks(details: 'on_resume');
            }
            notifyListeners();
          }
        });
        Future.delayed(const Duration(milliseconds: 400), () => heartbeat());
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _paused = true;
    }
  }

  // ------- 账号注册 / 登录 / 登出 -------

  Future<Map<String, dynamic>> register(String username, String password) async {
    return _authCall(isRegister: true, username: username, password: password);
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    return _authCall(isRegister: false, username: username, password: password);
  }

  Future<Map<String, dynamic>> _authCall({
    required bool isRegister,
    required String username,
    required String password,
  }) async {
    if (_deviceId == null) return {'ok': false, 'msg': '无法获取设备ID，请重试'};
    if (SecEnvironment.deviceFp == null || SecEnvironment.deviceFp!.length < 16) {
      return {'ok': false, 'msg': '设备信息采集失败，请重启应用后重试'};
    }
    final r = isRegister
        ? await LicenseApi.register(
            username: username,
            password: password,
            deviceId: _deviceId!,
            deviceFp: SecEnvironment.deviceFp!,
            platform: _platform ?? 'android',
            appVersion: '1.0.0',
          )
        : await LicenseApi.login(
            username: username,
            password: password,
            deviceId: _deviceId!,
            deviceFp: SecEnvironment.deviceFp!,
            platform: _platform ?? 'android',
            appVersion: '1.0.0',
          );
    if (r['untrusted'] == true) {
      _untrusted = true;
      notifyListeners();
      return {'ok': false, 'msg': '网络环境异常，请求被拒绝'};
    }
    _syncInviteEpoch(r);
    if (r['banned'] == true) {
      _applyBan(r);
      notifyListeners();
      return {'ok': false, 'msg': _banMsg(r)};
    }
    if (r['ok'] == true && r['token'] is String) {
      _username = username;
      _token = r['token'] as String;
      _needLogin = false;
      _kicked = false;
      _applySession(r);
      _banned = false;
      banReason = null;
      banUntil = null;
      await _saveCache();
    } else if (r['ok'] == true) {
      // 服务端异常：ok 但无 token，按失败处理（避免登录页显示"成功"却无会话）
      notifyListeners();
      return {'ok': false, 'msg': '服务端响应异常，请重试'};
    }
    notifyListeners();
    return r;
  }

  Future<void> logout() async {
    final t = _token;
    if (t != null && _deviceId != null && SecEnvironment.deviceFp != null) {
      try {
        await LicenseApi.logout(
          token: t, deviceId: _deviceId!, deviceFp: SecEnvironment.deviceFp!,
        );
      } catch (_) {}
    }
    await _clearSession();
  }

  /// 修改密码（必须已登录）
  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    final t = _token;
    if (t == null || _deviceId == null || SecEnvironment.deviceFp == null) {
      return {'ok': false, 'msg': '未登录，请先登录'};
    }
    if (newPassword.length < 6 || newPassword.length > 64) {
      return {'ok': false, 'msg': '新密码需为 6~64 位'};
    }
    final r = await LicenseApi.changePassword(
      token: t,
      oldPassword: oldPassword,
      newPassword: newPassword,
      deviceId: _deviceId!,
      deviceFp: SecEnvironment.deviceFp!,
    );
    if (r['untrusted'] == true) {
      return {'ok': false, 'msg': '网络环境异常，请求被拒绝'};
    }
    if (r['ok'] == true) return r;
    // 会话失效 → 清会话
    if (r['need_login'] == true) await _clearSession();
    return r;
  }

  /// 多登水印上的「在本设备重新登录」：清会话 → main.dart 自动切到登录页
  Future<void> kickedRelogin() async {
    await _clearSession();
  }

  Future<void> _clearSession() async {
    final hadSession = _token != null || !_needLogin;
    _token = null;
    _username = null;
    _kicked = false;
    _needLogin = true;
    _serverWatermark = true;
    remainSeconds = 0;
    expiresAt = null;
    // 清空代理/客服字段，防跨账号信息残留
    agentName = '';
    agentWechat = '';
    agentQq = '';
    csWechat = '';
    csQq = '';
    if (!hadSession) return; // 本就未登录：无缓存可删、无需清栈/通知（防匿名心跳空转）
    _deleteCache();
    // 清空二级路由栈：被强制下线时用户可能正停在充值页/设置页，一并回到登录页
    appNavigatorKey.currentState?.popUntil((r) => r.isFirst);
    notifyListeners();
  }

  // ------- 卡密充值到账号 -------

  Future<Map<String, dynamic>> redeem(String cardKey) async {
    final u = _username;
    final t = _token;
    if (_deviceId == null || u == null || t == null) {
      return {'ok': false, 'msg': '登录状态失效，请重新登录'};
    }
    if (SecEnvironment.deviceFp == null || SecEnvironment.deviceFp!.length < 16) {
      return {'ok': false, 'msg': '设备信息采集失败，请重启应用后重试'};
    }
    final r = await LicenseApi.redeem(
      username: u,
      token: t,
      cardKey: cardKey,
      deviceId: _deviceId!,
      deviceFp: SecEnvironment.deviceFp!,
      platform: _platform ?? 'android',
      appVersion: '1.0.0',
    );
    if (r['untrusted'] == true) {
      _untrusted = true;
      notifyListeners();
      return {'ok': false, 'msg': '网络环境异常，请求被拒绝'};
    }
    _syncInviteEpoch(r);
    if (r['kicked'] == true) {
      _applyKicked(r);
      notifyListeners();
      return r;
    }
    if (r['need_login'] == true) {
      await _clearSession();
      return r;
    }
    if (r['ok'] == true) {
      _applySession(r);
      await _saveCache();
    }
    notifyListeners();
    return r;
  }

  // ------- 心跳 -------

  Future<Map<String, dynamic>> heartbeat() async {
    if (_deviceId == null) return {'ok': false, 'msg': '无设备ID'};
    if (SecEnvironment.deviceFp == null) {
      await SecEnvironment.ensureChecked();
    }
    final fp = SecEnvironment.deviceFp ?? '';
    // 会话快照：响应在途期间用户完成登录/登出/重新登录时，迟到的旧响应整包丢弃，
    // 防止旧心跳（空 token / 已被踢 token）覆盖刚建立的新会话
    final tokenSnapshot = _token;
    final r = await LicenseApi.heartbeat(
      deviceId: _deviceId!,
      deviceFp: fp,
      username: _username ?? '',
      token: _token ?? '',
      platform: _platform ?? 'android',
      appVersion: '1.0.0',
    );
    if (tokenSnapshot != _token) {
      return {'ok': false, 'msg': 'session_changed'};
    }
    if (r['untrusted'] == true) {
      // 响应验签失败：不采信，保持水印；不自动上报避免误封
      _untrusted = true;
      notifyListeners();
      return r;
    }
    _untrusted = false;
    _syncInviteEpoch(r);
    if (r['banned'] == true) {
      _applyBan(r);
    } else if (r['ok'] == true) {
      // 多登冲突：本机已被挤下线（保留会话，弹多登水印；恢复唯一在线自动消失）
      if (r['kicked'] == true) {
        _applyKicked(r);
        await _saveCache(); // 持久化 kicked 标记：重启直接进多登态，不闪首页
      } else if (r['need_login'] == true) {
        // 被强制下线 / 会话失效 → 清会话回登录页
        await _clearSession();
        return r;
      } else {
        _kicked = false;
        _apply(r);
        await _saveCache();
      }
    } else {
      // 网络失败 → 维持当前状态；SSL 失败 → 上报一次
      debugPrint('[license] heartbeat failed: ${r['msg']}');
      if (r['ssl_fail'] == true) {
        _localForced = true;
        _reportSslFail();
      }
    }
    notifyListeners();
    return r;
  }

  // ------- 风险上报 -------

  Future<void> reportLocalRisks({String details = ''}) async {
    if (_deviceId == null || SecEnvironment.deviceFp == null) return;
    final tags = SecEnvironment.riskTags;
    if (tags.isEmpty && details.isEmpty) return;
    final r = await LicenseApi.riskReport(
      deviceId: _deviceId!,
      deviceFp: SecEnvironment.deviceFp!,
      risks: tags.isEmpty ? 'unknown' : tags,
      details: details,
    );
    if (r['banned'] == true) {
      _applyBan(r);
      notifyListeners();
    }
  }

  Future<void> _reportSslFail() async {
    if (_sslFailReported || _deviceId == null || SecEnvironment.deviceFp == null) return;
    _sslFailReported = true;
    await reportLocalRisks(details: 'ssl_pinning_fail:${LicenseApi.lastPinResult}');
  }

  // ------- 邀请码门禁 -------

  /// 验证邀请码（服务端比对，防爆破；通过后 AES 加密落盘）
  Future<Map<String, dynamic>> checkInvite(String code) async {
    if (_deviceId == null || SecEnvironment.deviceFp == null) {
      return {'ok': false, 'msg': '设备信息未就绪，请重启应用'};
    }
    final r = await LicenseApi.checkInvite(
      code: code.trim().toUpperCase(),
      deviceId: _deviceId!,
      deviceFp: SecEnvironment.deviceFp!,
    );
    if (r['untrusted'] == true) {
      return {'ok': false, 'msg': '网络环境异常，请求被拒绝'};
    }
    // 后台已关闭门禁：任何码都放行（同步 invite_epoch，防心跳误判"一键踢出"闪踢回门禁页）
    if ((r['gate_enabled'] as num?)?.toInt() == 0) {
      _gateOff = true;
      final ep = (r['invite_epoch'] as num?)?.toInt();
      if (ep != null) _inviteEpoch = ep;
      await _saveInviteCache();
      notifyListeners();
      return {'ok': true, 'msg': '门禁已关闭'};
    }
    if (r['ok'] == true) {
      _inviteOk = true;
      final ep = (r['invite_epoch'] as num?)?.toInt();
      if (ep != null) _inviteEpoch = ep;
      await _saveInviteCache();
      notifyListeners();
    }
    return r;
  }

  /// 查询后台门禁开关：关闭则直接放行进入 App（门禁页 initState 调用）
  Future<void> fetchInviteStatus() async {
    if (_deviceId == null || SecEnvironment.deviceFp == null) return;
    try {
      final r = await LicenseApi.inviteStatus(
        deviceId: _deviceId!,
        deviceFp: SecEnvironment.deviceFp!,
      );
      if (r['untrusted'] == true) return; // 保持门禁（安全优先）
      if ((r['gate_enabled'] as num?)?.toInt() == 0) {
        _gateOff = true;
        final ep = (r['invite_epoch'] as num?)?.toInt();
        if (ep != null) _inviteEpoch = ep;
        await _saveInviteCache();
        notifyListeners(); // main.dart 监听后自动切到首页
      }
    } catch (_) {
      // 查询失败：保持门禁显示，用户可重试
    }
  }

  /// 提交 BUG / 反馈 → 后台「用户反馈」
  Future<Map<String, dynamic>> submitBug({
    required String content,
    String contact = '',
  }) async {
    if (SecEnvironment.deviceFp == null) await SecEnvironment.ensureChecked();
    if (content.trim().isEmpty) return {'ok': false, 'msg': '内容不能为空'};
    return LicenseApi.submitFeedback(content: content, contact: contact);
  }

  /// 服务器 invite_epoch 与本地不一致 = 后台执行了一键踢出（或门禁状态切换）
  /// → 强制重新评估门禁
  void _syncInviteEpoch(Map<String, dynamic> r) {
    final ep = (r['invite_epoch'] as num?)?.toInt();
    if (ep == null) return;
    if ((_inviteOk || _gateOff) && ep != _inviteEpoch) {
      _inviteOk = false;
      _gateOff = false; // 复位后回门禁页；若后台已关门禁，门禁页启动查询会重新放行
      _inviteEpoch = ep;
      _deleteInviteCache();
      notifyListeners(); // home 监听后自动切到门禁页
    } else {
      _inviteEpoch = ep;
    }
  }

  String? _inviteCachePathCache;

  Future<String?> _inviteCachePath() async {
    if (_inviteCachePathCache != null) return _inviteCachePathCache;
    try {
      final dir = await getApplicationSupportDirectory();
      _inviteCachePathCache =
          '${dir.path}${Platform.pathSeparator}invite.bin';
      return _inviteCachePathCache;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveInviteCache() async {
    try {
      final key = _cacheKey();
      final path = await _inviteCachePath();
      if (key == null || path == null) return;
      final payload = {'ok': 1, 'epoch': _inviteEpoch, 'gate_off': _gateOff ? 1 : 0};
      final plain = utf8.encode(jsonEncode(payload));
      final nonce = randomBytes(8);
      final cipher = aesCtrCrypt(key, nonce, Uint8List.fromList(plain));
      final blob = BytesBuilder()..add(nonce)..add(cipher);
      await File(path).writeAsBytes(blob.toBytes(), flush: true);
    } catch (e) {
      debugPrint('[license] saveInviteCache error');
    }
  }

  Future<void> _loadInviteCache() async {
    try {
      final key = _cacheKey();
      final path = await _inviteCachePath();
      if (key == null || path == null) return;
      final f = File(path);
      if (!f.existsSync()) return;
      final blob = f.readAsBytesSync();
      if (blob.length < 9) return;
      final nonce = Uint8List.sublistView(blob, 0, 8);
      final cipher = Uint8List.sublistView(blob, 8);
      final plain = aesCtrCrypt(key, nonce, cipher);
      final m = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
      _inviteOk = (m['ok'] as num?)?.toInt() == 1;
      _gateOff = (m['gate_off'] as num?)?.toInt() == 1;
      _inviteEpoch = (m['epoch'] as num?)?.toInt() ?? 0;
      notifyListeners();
    } catch (e) {
      // 解密失败 = 文件被改 → 重新要求输入邀请码
      debugPrint('[license] loadInviteCache invalid');
    }
  }

  void _deleteInviteCache() {
    try {
      final path = _inviteCachePathCache;
      if (path != null) {
        final f = File(path);
        if (f.existsSync()) f.deleteSync();
      }
    } catch (_) {}
  }

  // ------- 公告 -------

  Future<void> refreshAnnouncement() async {
    if (_deviceId == null || SecEnvironment.deviceFp == null) return;
    try {
      final r = await LicenseApi.announcement(
        deviceId: _deviceId!,
        deviceFp: SecEnvironment.deviceFp!,
      );
      if (r['ok'] == true && r['untrusted'] != true) {
        final a = r['announcement'];
        announcement = a is Map ? Map<String, dynamic>.from(a) : null;
        final w = r['cs_wechat'];
        if (w is String) csWechat = w;
        final q = r['cs_qq'];
        if (q is String) csQq = q;
        notifyListeners();
      }
    } catch (_) {}
  }

  void markAnnouncementSeen() {
    if (announcement != null) {
      lastAnnouncementVersion = (announcement!['version'] as num?)?.toInt() ?? 0;
      notifyListeners();
    }
  }

  // ------- 服务端结果应用 -------

  /// 会话类响应（登录/注册/充值）：token 之外的授权信息落状态
  void _applySession(Map<String, dynamic> r) {
    _serverWatermark = _token == null ? true : r['watermark'] == true;
    // 注意：_localForced（环境风险加严）一经置位不由服务端响应清除（本地只加严不去水印）
    _banned = false;
    banReason = null;
    banUntil = null;
    _lastOkAt = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    serverTime = _toEpoch(r['server_time']);
    remainSeconds = (r['remain_seconds'] as num?)?.toInt() ?? 0;
    expiresAt = r['expires_at'] as String?;
    _applyAgent(r['agent']);
  }

  /// 多登冲突：弹全局不可关闭水印（含代理联系方式），不清会话
  void _applyKicked(Map<String, dynamic> r) {
    _kicked = true;
    _lastOkAt = DateTime.now().millisecondsSinceEpoch ~/ 1000; // 在线成功响应，刷新宽限窗口
    _applyAgent(r['agent']);
    serverTime = _toEpoch(r['server_time']);
  }

  /// 代理信息覆盖式写入：服务端未下发的字段清空（防换账号后旧代理残留）
  void _applyAgent(dynamic a) {
    agentName = a is Map && a['name'] is String ? a['name'] as String : '';
    agentWechat = a is Map && a['wechat'] is String ? a['wechat'] as String : '';
    agentQq = a is Map && a['qq'] is String ? a['qq'] as String : '';
  }

  void _apply(Map<String, dynamic> r) {
    // 匿名（无 token）心跳即使服务端漏发 watermark 也强制保持水印（前端兜底）
    _serverWatermark = _token == null ? true : r['watermark'] == true;
    // 注意：_localForced（环境风险加严）一经置位不由服务端响应清除（本地只加严不去水印）
    _banned = false;
    banReason = null;
    banUntil = null;
    _lastOkAt = DateTime.now().millisecondsSinceEpoch ~/ 1000; // 刷新离线宽限窗口
    serverTime = _toEpoch(r['server_time']);
    remainSeconds = (r['remain_seconds'] as num?)?.toInt() ?? 0;
    expiresAt = r['expires_at'] as String?;
    final a = r['announcement'];
    if (a is Map<String, dynamic>) announcement = a;
    _applyAgent(r['agent']);
    final w = r['cs_wechat'];
    if (w is String) csWechat = w;
    final q = r['cs_qq'];
    if (q is String) csQq = q;
  }

  void _applyBan(Map<String, dynamic> r) {
    _banned = true;
    _serverWatermark = true;
    banReason = r['ban_reason'] as String? ?? (r['msg'] as String?);
    final bu = r['ban_until'];
    banUntil = bu == null ? null : '$bu';
  }

  String _banMsg(Map<String, dynamic> r) {
    final until = banUntil;
    final tail = until == 'permanent' ? '（永久）' : (until != null ? '，解封时间：$until' : '');
    return '设备环境异常，授权已失效${banReason != null ? '：$banReason' : ''}$tail';
  }

  // ------- 加密缓存（会话 token 一并加密落盘） -------

  String? _cachePath;
  Future<String> _cacheFile() async {
    if (_cachePath != null) return _cachePath!;
    final dir = await getApplicationSupportDirectory();
    return _cachePath = '${dir.path}/lic.bin';
  }

  Uint8List? _cacheKey() {
    final dev = _deviceId;
    final fp = SecEnvironment.deviceFp;
    if (dev == null || fp == null) return null;
    // BUILD_SALT：每次构建随机盐（--dart-define 注入）→ 每个包的缓存密钥不同，
    // 缓存文件无法跨包/跨版本复用（换包装需重新联网心跳）
    const salt = String.fromEnvironment('BUILD_SALT');
    final seed = '$dev|$fp|$salt';
    return Uint8List.fromList(sha256Bytes(utf8.encode(seed)).sublist(0, 16));
  }

  Future<void> _saveCache() async {
    // 只有登录态才落盘；封禁/验签失败不缓存（防止被改文件跳过水印）
    // kicked 态允许落盘（携带 kicked 标记，重启直接恢复多登水印，不闪首页）
    if (_token == null || _banned || _untrusted) return;
    try {
      final key = _cacheKey();
      if (key == null) return;
      final path = await _cacheFile();
      final payload = {
        'username': _username,
        'token': _token,
        'kicked': _kicked ? 1 : 0,
        'server_time': serverTime,
        'remain_seconds': remainSeconds,
        'expires_at': expiresAt,
        'last_ok': _lastOkAt,
        'announcement': announcement,
        'seen_version': lastAnnouncementVersion,
        'agent_name': agentName,
        'agent_wechat': agentWechat,
        'agent_qq': agentQq,
        'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };
      final plain = utf8.encode(jsonEncode(payload));
      final nonce = randomBytes(8);
      final cipher = aesCtrCrypt(key, nonce, Uint8List.fromList(plain));
      final blob = BytesBuilder()..add(nonce)..add(cipher);
      await File(path).writeAsBytes(blob.toBytes(), flush: true);
    } catch (e) {
      debugPrint('[license] saveCache error');
    }
  }

  void _deleteCache() {
    try {
      final p = _cachePath;
      if (p != null) {
        final f = File(p);
        if (f.existsSync()) f.deleteSync();
      }
    } catch (_) {}
  }

  Future<void> _loadCacheAsync() async {
    try {
      final key = _cacheKey();
      if (key == null) return;
      final path = await _cacheFile();
      final f = File(path);
      if (!f.existsSync()) return;
      final blob = f.readAsBytesSync();
      if (blob.length < 9) return;
      final nonce = Uint8List.sublistView(blob, 0, 8);
      final cipher = Uint8List.sublistView(blob, 8);
      final plain = aesCtrCrypt(key, nonce, cipher);
      final m = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
      final ts = (m['ts'] as num?)?.toInt() ?? 0;
      // 缓存过期（72h）→ 不可信，等心跳
      if (DateTime.now().millisecondsSinceEpoch ~/ 1000 - ts > _kCacheTrustSeconds) return;
      _username = m['username'] as String?;
      _token = m['token'] as String?;
      if (_username != null && _token != null) _needLogin = false;
      _kicked = (m['kicked'] as num?)?.toInt() == 1; // 多登态直接恢复，不闪首页
      serverTime = (m['server_time'] as num?)?.toInt();
      remainSeconds = (m['remain_seconds'] as num?)?.toInt() ?? 0;
      expiresAt = m['expires_at'] as String?;
      _lastOkAt = (m['last_ok'] as num?)?.toInt() ?? 0;
      agentName = m['agent_name'] as String? ?? '';
      agentWechat = m['agent_wechat'] as String? ?? '';
      agentQq = m['agent_qq'] as String? ?? '';
      final a = m['announcement'];
      if (a is Map) announcement = Map<String, dynamic>.from(a);
      lastAnnouncementVersion = (m['seen_version'] as num?)?.toInt() ?? 0;
      // 注意：缓存只恢复展示数据与会话，watermark 状态仍以心跳为准（默认 true）
      notifyListeners();
    } catch (e) {
      // 解密失败 = 文件被改或指纹变化 → 忽略，保持水印
      debugPrint('[license] loadCache invalid');
    }
  }

  static int? _toEpoch(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is! String) return null;
    try {
      return DateTime.parse(v).millisecondsSinceEpoch ~/ 1000;
    } catch (_) {
      return null;
    }
  }
}

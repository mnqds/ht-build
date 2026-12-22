// ============================================================
// 运行时安全环境：设备指纹 / 包完整性校验 / 环境风险采集
// 判定逻辑分散：本文件只采集与比对，封禁决策全部在服务端
// ============================================================
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import '../res/platform_branch.dart';

import 'device_info.dart';
import 'sec_crypto.dart';

class SecEnvironment {
  SecEnvironment._();

  static bool _checked = false;

  /// 复合设备指纹（多维硬件+系统信息 SHA256，服务端首次登记后不可变）
  static String? deviceFp;

  /// 包签名/包身份哈希
  static String? signatureHash;

  /// false = 疑似二次打包/签名篡改/资源替换
  static bool integrityOk = true;

  /// 最近一次环境风险列表（emulator/root/frida/proxy/clone/gps/debugger/...）
  static List<String> risks = const [];

  static DateTime? lastCheckAt;

  // ---- 期望值（发布前用打包命令注入，见交付说明） ----
  // 安卓：签名证书 SHA256（keytool -list -v -keystore ... 的 SHA256 去冒号小写）
  static const _kAndroidSig = String.fromEnvironment(
    'EXPECT_ANDROID_SIG',
    defaultValue: 'a0dfa4e138d686309917d4f2dc9752edc813ae2e1d1e91a7019c79c81362a0f1',
  );
  // iOS：bundleIdentifier 的 SHA256
  static const _kIosSig = String.fromEnvironment(
    'EXPECT_IOS_SIG',
    defaultValue: 'd65364f39f6a3ce48e762814cf9bd3d38313d348d381f8499fd9cf6bbcf86549',
  );

  static bool get _isRealDevice => Platform.isAndroid || isIOS;

  /// App 启动调用一次；变更检测后 invalidate() 可重查
  static Future<void> ensureChecked() async {
    if (_checked) return;
    _checked = true;
    lastCheckAt = DateTime.now();

    // 1) 复合设备指纹：原生采集多维原料，哈希在 Dart 完成（逻辑分散）
    // 调试包也需要指纹才能走注册/登录，因此放在 debug 短路之前采集
    try {
      final parts = await DeviceInfo.getFingerprintParts();
      if (parts.isNotEmpty) {
        final keys = parts.keys.toList()..sort();
        final buf = StringBuffer();
        for (final k in keys) {
          buf..write(k)..write('=')..write(parts[k])..write(';');
        }
        deviceFp = sha256Hex(utf8.encode(buf.toString()));
      }
    } catch (_) {}

    // Windows 预览 / 桌面调试：跳过完整性与环境检测（真机 release 生效）
    if (!_isRealDevice || kDebugMode) {
      integrityOk = true;
      risks = const [];
      return;
    }

    // 2) 包完整性：签名/包身份哈希比对（防二次打包）
    try {
      signatureHash = await DeviceInfo.getSignatureHash();
      final expected = isIOS ? _kIosSig : _kAndroidSig;
      final actual = signatureHash?.toLowerCase();
      if (actual == null || actual.length != expected.length) {
        integrityOk = false;
      } else {
        var diff = 0;
        for (int i = 0; i < actual.length; i++) {
          diff |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
        }
        integrityOk = diff == 0;
      }
    } catch (_) {
      integrityOk = false;
    }

    // 3) 环境风险采集（原生层）
    try {
      final r = await DeviceInfo.getEnvRisks();
      risks = List<String>.unmodifiable(r);
    } catch (_) {
      risks = const [];
    }
    if (!integrityOk && !risks.contains('tamper')) {
      risks = List<String>.unmodifiable(['tamper', ...risks]);
    }
  }

  /// 是否存在本地风险（仅供 UI 提示与上报触发，强制水印的最终判定在服务端）
  static bool get hasLocalRisk => risks.isNotEmpty;

  /// 上报用逗号串
  static String get riskTags => risks.join(',');

  static void invalidate() {
    _checked = false;
  }
}

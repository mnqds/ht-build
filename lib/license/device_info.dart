// ============================================================
// 设备信息采集（原生通道 license）：
//   getDeviceId        安卓 ANDROID_ID / iOS IDFV
//   getFingerprintParts 复合指纹原料（多维硬件+系统信息）
//   getSignatureHash   包签名/包身份哈希（完整性校验）
//   getEnvRisks        运行时环境风险列表（模拟器/Root/调试/代理/分身...）
// ============================================================
import 'package:flutter/services.dart';

class DeviceInfo {
  static const _ch = MethodChannel('license');

  static Future<String?> getDeviceId() async {
    try {
      return await _ch.invokeMethod<String>('getDeviceId');
    } catch (_) {
      return null;
    }
  }

  /// 复合指纹原料：原生端采集多维硬件/系统信息，Dart 端负责哈希（逻辑分散）
  static Future<Map<String, String>> getFingerprintParts() async {
    try {
      final raw = await _ch.invokeMethod<Map<Object?, Object?>>('getFingerprintParts');
      if (raw == null) return const {};
      return raw.map((k, v) => MapEntry('$k', '$v'));
    } catch (_) {
      return const {};
    }
  }

  /// 安卓=签名证书 SHA256；iOS=bundleIdentifier SHA256
  static Future<String?> getSignatureHash() async {
    try {
      return await _ch.invokeMethod<String>('getSignatureHash');
    } catch (_) {
      return null;
    }
  }

  /// 环境风险：emulator / cloud_phone / root / jailbreak / frida / xposed /
  /// cycript / proxy / vpn / clone / gps / debugger / tamper ...
  static Future<List<String>> getEnvRisks() async {
    try {
      final raw = await _ch.invokeMethod<List<Object?>>('getEnvRisks');
      return raw?.map((e) => '$e').toList() ?? const [];
    } catch (_) {
      return const [];
    }
  }
}

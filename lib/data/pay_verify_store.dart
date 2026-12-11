import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 支付验证全局开关（ChangeNotifier 单例）。
/// 开启后：转账/红包确认时先弹「面容验证」层并自动唤起系统 FaceID/指纹；
/// 关闭时维持原有模拟密码弹层流程。
class PayVerifyStore extends ChangeNotifier {
  PayVerifyStore._();
  static final PayVerifyStore instance = PayVerifyStore._();

  static const _kKey = 'pay_verify_face_id';

  bool _loaded = false;
  bool useFaceId = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    final sp = await SharedPreferences.getInstance();
    useFaceId = sp.getBool(_kKey) ?? false;
    notifyListeners();
  }

  Future<void> setUseFaceId(bool v) async {
    useFaceId = v;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kKey, v);
  }
}

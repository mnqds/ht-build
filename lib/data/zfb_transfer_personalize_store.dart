import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 支付宝「转账个性化配置」本地数据（原版 zfb_act_transfer_personalize + 模拟器）
class ZfbTransferPersonalizeStore extends ChangeNotifier {
  ZfbTransferPersonalizeStore._();
  static final ZfbTransferPersonalizeStore instance =
      ZfbTransferPersonalizeStore._();

  static const _key = 'zfb_transfer_personalize_v1';

  String realName = '赵小思';
  String payPassword = '任意密码';
  String payMethod = '密码支付';
  bool verifyNameTip = false;
  String verifyAmount = '5000.00';
  String verifyDialogText = '请补充收款人姓名首字，以防转错';
  bool failTip = false;
  bool afterPwd = false;
  String failContent =
      '当前交易异常，为保障资金安全，该笔交易暂时无法完成，可明日再试。';
  String cancelBtnText = '取消';
  String confirmBtnText = '了解详情';

  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString(_key);
      if (raw != null && raw.isNotEmpty) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        realName = m['realName'] as String? ?? realName;
        payPassword = m['payPassword'] as String? ?? payPassword;
        payMethod = m['payMethod'] as String? ?? payMethod;
        verifyNameTip = m['verifyNameTip'] as bool? ?? verifyNameTip;
        verifyAmount = m['verifyAmount'] as String? ?? verifyAmount;
        verifyDialogText = m['verifyDialogText'] as String? ?? verifyDialogText;
        failTip = m['failTip'] as bool? ?? failTip;
        afterPwd = m['afterPwd'] as bool? ?? afterPwd;
        failContent = m['failContent'] as String? ?? failContent;
        cancelBtnText = m['cancelBtnText'] as String? ?? cancelBtnText;
        confirmBtnText = m['confirmBtnText'] as String? ?? confirmBtnText;
      }
      notifyListeners();
    } catch (_) {}
  }

  void _save() {
    SharedPreferences.getInstance().then((sp) {
      sp.setString(
        _key,
        jsonEncode({
          'realName': realName,
          'payPassword': payPassword,
          'payMethod': payMethod,
          'verifyNameTip': verifyNameTip,
          'verifyAmount': verifyAmount,
          'verifyDialogText': verifyDialogText,
          'failTip': failTip,
          'afterPwd': afterPwd,
          'failContent': failContent,
          'cancelBtnText': cancelBtnText,
          'confirmBtnText': confirmBtnText,
        }),
      );
    });
  }

  void setRealName(String v) {
    if (v == realName) return;
    realName = v;
    _save();
    notifyListeners();
  }

  void setPayPassword(String v) {
    if (v == payPassword) return;
    payPassword = v;
    _save();
    notifyListeners();
  }

  void setPayMethod(String v) {
    if (v == payMethod) return;
    payMethod = v;
    _save();
    notifyListeners();
  }

  void setVerifyNameTip(bool v) {
    verifyNameTip = v;
    _save();
    notifyListeners();
  }

  void setVerifyAmount(String v) {
    if (v == verifyAmount) return;
    verifyAmount = v;
    _save();
    notifyListeners();
  }

  void setVerifyDialogText(String v) {
    if (v == verifyDialogText) return;
    verifyDialogText = v;
    _save();
    notifyListeners();
  }

  void setFailTip(bool v) {
    failTip = v;
    _save();
    notifyListeners();
  }

  void setAfterPwd(bool v) {
    afterPwd = v;
    _save();
    notifyListeners();
  }

  void setFailContent(String v) {
    if (v == failContent) return;
    failContent = v;
    _save();
    notifyListeners();
  }

  void setCancelBtnText(String v) {
    if (v == cancelBtnText) return;
    cancelBtnText = v;
    _save();
    notifyListeners();
  }

  void setConfirmBtnText(String v) {
    if (v == confirmBtnText) return;
    confirmBtnText = v;
    _save();
    notifyListeners();
  }
}

/// 脱敏真实姓名：除最后一个字外全部为 *（赵小思 → **思）
String zfbMaskRealName(String raw) {
  final s = raw.trim();
  if (s.length <= 1) return s;
  return '${'*' * (s.length - 1)}${s.substring(s.length - 1)}';
}

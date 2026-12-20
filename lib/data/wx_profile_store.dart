import 'dart:async';

import 'package:flutter/foundation.dart';
import '../res/r_img.dart';
import 'app_persist.dart';

/// 微信"我"的可编辑资料（原 App 的"修改数据"能力）。
/// 单一实例 + ChangeNotifier，页面用 ListenableBuilder 监听刷新。
class WxProfileStore extends ChangeNotifier {
  WxProfileStore._();
  static final WxProfileStore instance = WxProfileStore._();

  String avatar = RImg.saiAvatarSelf;
  String name = '账号1';
  String wxId = 'hello';
  String sign = '';
  String region = '';
  String gender = '';
  String phone = '';
  String pat = '';

  /// 真实姓名（原 wechat_member_info.REAL_NAME，转账创建页「姓名：」编辑、脱敏显示）
  String realName = '';

  void setAvatar(String v) {
    avatar = v;
    notifyListeners();
  }

  void setName(String v) {
    if (v.trim().isEmpty) return;
    name = v.trim();
    notifyListeners();
  }

  void setWxId(String v) {
    wxId = v.trim();
    notifyListeners();
  }

  void setSign(String v) {
    sign = v.trim();
    notifyListeners();
  }

  void setRegion(String v) {
    region = v.trim();
    notifyListeners();
  }

  void setGender(String v) {
    gender = v;
    notifyListeners();
  }

  void setPhone(String v) {
    phone = v.trim();
    notifyListeners();
  }

  void setPat(String v) {
    pat = v.trim();
    notifyListeners();
  }

  void setRealName(String v) {
    realName = v;
    notifyListeners();
  }

  /// 加载中标志：load 时不触发 save
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveProfile();
    });
  }
}

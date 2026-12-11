import 'dart:async';

import 'package:flutter/material.dart';

import 'app_persist.dart';

/// 全局深色模式开关（对标 22.apk z.getInstance() 的 "darkMode" 布尔 +
/// XiaoWeiActivity.onCheckedChanged → AppCompatDelegate.setDefaultNightMode：
/// 原切全局夜间资源，本实现切全局 dc() 取色）。
/// 单例 ChangeNotifier，main.dart 根节点 AnimatedBuilder 监听，
/// 切换即全树重建（≈ 原版 Activity 重建换 values-night 资源）。
class WxDarkStore extends ChangeNotifier {
  WxDarkStore._();
  static final WxDarkStore instance = WxDarkStore._();

  bool isDark = false;

  /// 加载中标志：load 时不触发 save
  bool persistLoading = false;
  Timer? _saveTimer;

  void toggle() {
    isDark = !isDark;
    notifyListeners();
  }

  void setDark(bool v) {
    if (isDark == v) return;
    isDark = v;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveDark();
    });
  }
}

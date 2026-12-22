import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// APP 设置持久化存储（对应 570_more_settings 各设置项）。
///
/// 全局单例，页面通过监听它刷新 UI；「禁止修改模式」通过 [forbidActive]
/// 在通用编辑弹窗入口拦截修改。
class AppSettingsStore extends ChangeNotifier {
  AppSettingsStore._();

  static final AppSettingsStore instance = AppSettingsStore._();

  static const _kFirstPage = 'app_setting_first_page';
  static const _kAppIcon = 'app_setting_app_icon';
  static const _kForbid = 'app_setting_forbid';
  static const _kPicker = 'app_setting_picker';
  static const _kDeduct = 'app_setting_deduct';
  static const _kLanguage = 'app_setting_language';
  static const _kTheme = 'app_setting_theme';
  static const _kStatusBar = 'app_setting_status_bar';
  static const _kLock = 'app_setting_lock';

  /// APP 第一页面：主页 / 小微工具 / 小支工具
  String firstPage = '主页';

  /// 应用图标：0 幻图默认 / 1 微信 / 2 支付宝(黑金) / 3 支付宝(蓝)
  int appIcon = 0;

  /// 禁止修改模式：关闭 / 临时开启 / 一直开启
  String forbidMode = '关闭';

  String picker = '方便快捷';
  String deduct = '开启';
  String language = '跟随系统';
  String theme = '亮白主题';
  String statusBar = '默认';
  String lock = '未设置';

  bool get forbidActive => forbidMode != '关闭';

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    firstPage = sp.getString(_kFirstPage) ?? '主页';
    appIcon = sp.getInt(_kAppIcon) ?? 0;
    final rawForbid = sp.getString(_kForbid) ?? '关闭';
    // 临时开启只在当次运行有效，重启后自动回关闭
    forbidMode = rawForbid == '一直开启' ? '一直开启' : '关闭';
    if (rawForbid == '临时开启') {
      await sp.setString(_kForbid, '关闭');
    }
    picker = sp.getString(_kPicker) ?? '方便快捷';
    deduct = sp.getString(_kDeduct) ?? '开启';
    language = sp.getString(_kLanguage) ?? '跟随系统';
    theme = sp.getString(_kTheme) ?? '亮白主题';
    statusBar = sp.getString(_kStatusBar) ?? '默认';
    lock = sp.getString(_kLock) ?? '未设置';
  }

  void setFirstPage(String v) {
    firstPage = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kFirstPage, v));
  }

  void setAppIcon(int v) {
    appIcon = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setInt(_kAppIcon, v));
  }

  void setForbidMode(String v) {
    forbidMode = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kForbid, v));
  }

  void setPicker(String v) {
    picker = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kPicker, v));
  }

  void setDeduct(String v) {
    deduct = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kDeduct, v));
  }

  void setLanguage(String v) {
    language = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kLanguage, v));
  }

  void setTheme(String v) {
    theme = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kTheme, v));
  }

  void setStatusBar(String v) {
    statusBar = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kStatusBar, v));
  }

  void setLock(String v) {
    lock = v;
    notifyListeners();
    SharedPreferences.getInstance().then((sp) => sp.setString(_kLock, v));
  }
}

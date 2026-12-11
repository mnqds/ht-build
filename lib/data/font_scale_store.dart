import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 全局字体缩放（微信聊天「+」面板 → 字体大小）。
///
/// 独立于系统缩放：AppScale 已把系统 textScaler 锁死，App 内字体只受本值影响。
/// 范围 0.8~1.4，默认 1.0，持久化到 SharedPreferences。
class FontScaleStore extends ValueNotifier<double> {
  FontScaleStore._() : super(1.0);

  static final FontScaleStore instance = FontScaleStore._();

  static const String _key = 'font_scale';
  static const double min = 0.8;
  static const double max = 1.4;

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    value = (sp.getDouble(_key) ?? 1.0).clamp(min, max);
  }

  void setScale(double v) {
    value = v.clamp(min, max);
    SharedPreferences.getInstance().then((sp) => sp.setDouble(_key, value));
  }
}

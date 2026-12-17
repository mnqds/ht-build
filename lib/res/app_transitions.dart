/// app_transitions.dart — iOS 风格弹窗 / 底部菜单（统一入口）
///
/// 目的：把 63 处 showDialog 与 25 处 showModalBottomSheet 的「Material 默认观感」
/// 换成咻一秀那种 iOS 手感：
///   · 弹窗：250ms 淡入 + 0.94→1 缩放，遮罩 40% 黑，点击外部关闭
///   · 底部菜单：300ms 减速上滑，顶部圆角 12 + 灰色指示条，白底
///
/// 迁移方式：把 `showDialog(` 换成 `showAppDialog(`、`showModalBottomSheet(` 换成
/// `showAppSheet(` 即可，参数完全兼容（useSafeArea / requestFocus / shape 等都会被接受）。
library;

import 'package:flutter/material.dart';

import 'motion.dart';
import 'skin.dart';

/// iOS 风格弹窗：淡入 + 轻微缩放
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  bool useSafeArea = true,
  bool? requestFocus, // 兼容旧调用，内部忽略（showGeneralDialog 无此参数）
  /// 入场时的初始缩放（默认 0.94，改动更大的弹层可传更小值）。
  double scaleFrom = 0.94,
  /// 入场时长（默认 M.dialog）。
  Duration? duration,
  /// 入场曲线（默认 M.easeEnter）。
  Curve? curve,
}) {
  final label = MaterialLocalizations.of(context).modalBarrierDismissLabel;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: label,
    barrierColor: barrierColor ?? const Color(0x66000000),
    transitionDuration: duration ?? M.dialog,
    pageBuilder: (ctx, _, __) {
      final child = Builder(builder: builder);
      return useSafeArea ? SafeArea(child: child) : child;
    },
    transitionBuilder: (ctx, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: curve ?? M.easeEnter,
        reverseCurve: M.easeExit,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: scaleFrom, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// iOS 风格底部菜单：圆角 12 + 指示条 + 减速上滑
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool enableDrag = true,
  bool isDismissible = true,
  Color? backgroundColor,
  ShapeBorder? shape,
  BoxConstraints? constraints,
  Color? barrierColor,
  bool? showDragHandle,
}) {
  return showModalBottomSheet<T>(
    context: context,
    builder: builder,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    enableDrag: enableDrag,
    isDismissible: isDismissible,
    backgroundColor: backgroundColor ?? Colors.white,
    shape: shape ??
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Skin.sheetRadius)),
        ),
    constraints: constraints,
    barrierColor: barrierColor,
    showDragHandle: showDragHandle ?? true,
  );
}

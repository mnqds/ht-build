/// motion.dart — 动效 token（iOS 副本）
///
/// 对标咻一秀（原生 UIView / UIViewControllerAnimatedTransitioning 手感）：
///   页面推入 320ms easeInOut、弹窗 250ms 弹簧、按压 100ms 缩放 0.96、轻震动
///
/// 现状问题（修复前）：main.dart 的 _WxSlideTransitionsBuilder 用的是 Curves.linear，
/// 全工程只有 2 个 AnimationController，弹窗全走 Material 默认。
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class M {
  M._();

  // ── 时长
  static const Duration page = Duration(milliseconds: 320); // 页面转场
  static const Duration sheet = Duration(milliseconds: 300); // 底部菜单
  static const Duration dialog = Duration(milliseconds: 250); // 弹窗
  static const Duration press = Duration(milliseconds: 100); // 按压反馈
  static const Duration toast = Duration(milliseconds: 180);
  static const Duration fade = Duration(milliseconds: 200);

  // ── 曲线
  static const Curve easePage = Curves.easeInOutCubic; // 转场
  static const Curve easeEnter = Curves.easeOutCubic; // 进场
  static const Curve easeExit = Curves.easeInCubic; // 退场
  static const Curve easeSheet = Curves.decelerate; // 底部菜单
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1.0); // 回弹

  // ── 按压
  static const double pressScale = 0.96;

  /// 轻震动：仅 iOS 生效（安卓端调用无副作用，但保持静默）
  static void tap() {
    HapticFeedback.lightImpact();
  }
}

/// 按压缩放包装：包住按钮即获得 iOS 手感（100ms 内缩到 0.96 + 轻震动）
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = M.pressScale,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (!mounted || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) {
        _set(false);
        // 震动放在 onTapUp：只有真正点击才触发，
        // 避免 Listener.onPointerDown 在滑动列表时疯狂震动
        if (widget.haptic) M.tap();
      },
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: M.press,
        curve: M.easeEnter,
        child: widget.child,
      ),
    );
  }
}

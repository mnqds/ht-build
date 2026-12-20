import 'package:flutter/widgets.dart';

/// 支付宝模块统一屏幕适配。
///
/// 模块内 1dp = 设计宽 `designWidth` 的一份；FittedBox 把这个设计画布
/// 完整铺满屏幕（同时保留正确的命中测试）。默认 360dp 设计宽（大部分模块），账单页传 392dp。
class ZfbScale extends StatelessWidget {
  final Widget child;
  final double designWidth;

  const ZfbScale({
    super.key,
    required this.child,
    this.designWidth = 360.0,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // Transform.scale 的比例：屏宽 ÷ 设计宽
    final scale = mq.size.width / designWidth;
    // 设计坐标系下的屏幕高度（状态栏/底部安全区已通过 MediaQuery.padding 表达）
    final designHeight = (mq.size.height - mq.viewInsets.bottom) / scale;
    return FittedBox(
      fit: BoxFit.fill,
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: designWidth,
        height: designHeight,
        child: MediaQuery(
          data: mq.copyWith(
            size: Size(designWidth, designHeight),
            devicePixelRatio: mq.devicePixelRatio * scale,
            padding: mq.padding / scale,
            viewPadding: mq.viewPadding / scale,
            viewInsets: EdgeInsets.zero,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// 支付宝风格页面转场：新页面从右滑入，同时旧页面向左轻微视差位移。
///
/// 与 [MaterialPageRoute] 的默认缩放淡入不同，原版是纯滑入（约 300ms 缓出）。
class ZfbSlideRoute<T> extends PageRoute<T> {
  final WidgetBuilder builder;

  ZfbSlideRoute({required this.builder});

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 250);

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(enter),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(-0.28, 0),
        ).animate(exit),
        child: child,
      ),
    );
  }
}

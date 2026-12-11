import 'package:flutter/widgets.dart';

/// 支付宝模块统一屏幕适配。
///
/// 模块内 1dp = 设计宽 `designWidth` 的一份；Transform.scale 把这个设计画布
/// 完整铺满屏幕。默认 360dp 设计宽（大部分模块），账单页传 392dp。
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
    return Transform.scale(
      scale: scale,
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

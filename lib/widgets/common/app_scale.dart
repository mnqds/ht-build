import 'package:flutter/widgets.dart';

/// 全 App 统一屏幕适配（原版 App 用 autosize，设计宽 360dp，1dp = 屏宽/360 像素）。
///
/// 与支付宝模块的 ZfbScale 逻辑一致，只是提升为全局：把整个 MaterialApp 的
/// Navigator 包进来，让微信、支付宝、主页全部统一到 360dp 设计坐标系。
///
/// iOS 端同样缩放：360dp 设计 ×(屏宽/360) 后正好等于原 IPA 的原生 pt 视觉
/// （原 IPA 首页元素实测 = 360设计 ×1.117）。iOS 专属写死 pt 的块
/// （支付弹窗/黑金我的页/微信iOS导航/快捷短语栏等）已按 ÷1.117 换算回设计值。
class AppScale extends StatelessWidget {
  final Widget child;

  const AppScale({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    const designWidth = 360.0;
    final targetDpr = mq.size.width * mq.devicePixelRatio / designWidth;
    final scale = targetDpr / mq.devicePixelRatio;
    final designHeight = (mq.size.height - mq.viewInsets.bottom) / scale;
    return Transform.scale(
      scale: scale,
      alignment: Alignment.topLeft,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: designWidth,
          height: designHeight,
          child: MediaQuery(
            data: mq.copyWith(
              size: Size(designWidth, designHeight),
              devicePixelRatio: targetDpr,
              // 底部安全区（iPhone 横条 34pt）不参与布局：否则微信底部导航栏、
              // 聊天输入栏等会额外垫高一大截，与安卓原版高度不一致
              padding: EdgeInsets.fromLTRB(
                  mq.padding.left / scale, mq.padding.top / scale, 0, 0),
              viewPadding: EdgeInsets.fromLTRB(mq.viewPadding.left / scale,
                  mq.viewPadding.top / scale, 0, 0),
              viewInsets: EdgeInsets.zero,
              // 锁定系统字体缩放，保持各机型显示一致
              // （App 内「字体大小」设置只作用于微信聊天页消息气泡，见 wx_chat_detail_page）
              textScaler: TextScaler.noScaling,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

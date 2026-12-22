import 'dart:async';
import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../res/secure_assets.dart';

/// 微信支付到账通知条（原版实测：左右 15dp、顶 24dp、高 55dp、圆角 12 #F5F5F5，
/// 绿色圆角图标 38dp + 白色气泡绿勾，标题「微信支付」17sp #111、副标题「已支付¥xx」13sp #888）
class WxWechatPayToast extends StatefulWidget {
  final String amount;
  const WxWechatPayToast({super.key, required this.amount});

  @override
  State<WxWechatPayToast> createState() => _WxWechatPayToastState();
}

class _WxWechatPayToastState extends State<WxWechatPayToast> {
  bool _show = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _show = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 15,
      right: 15,
      top: 24,
      child: IgnorePointer(
        ignoring: !_show,
        child: AnimatedOpacity(
          opacity: _show ? 1 : 0,
          duration: const Duration(milliseconds: 260),
          child: Container(
            height: 55,
            padding: const EdgeInsets.only(left: 10, right: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 20,
                    offset: Offset(0, 8)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF07C160),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  // 原版图标：绿色圆角方块 + 白色气泡绿勾（由原包 payment-service 反色生成）
                  child: SecureImage.asset(RImg.wxPayIcon,
                      width: 23, height: 23, fit: BoxFit.contain),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('微信支付',
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: 17,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 2),
                      Text('已支付¥${widget.amount}',
                          maxLines: 1,
                          style: const TextStyle(
                              fontSize: 13,
                              height: 1.15,
                              color: Color(0xFF888888),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 微信「转账成功」页（数值按原版截图逐像素实测）
class WxTransMoneySuccessPage extends StatelessWidget {
  final String amount;

  /// 对方展示名（nickName 空则 userName）
  final String peerName;

  const WxTransMoneySuccessPage({
    super.key,
    this.amount = '',
    this.peerName = '',
  });

  /// 成功页金额：固定两位小数（100 → 「100.00」）
  String get _amountFmt {
    final d = double.tryParse(amount) ?? 0;
    return fmtTransMoney(d);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Stack(
          children: [
            _body(context),
            WxWechatPayToast(amount: _amountFmt),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dcCard),
        // 原版顶部绿勾 + 支付成功（入场时被微信支付通知覆盖）
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image(
                image: SecureAssetImage('assets/img/icon_wechat_pay_succeed.webp'),
                width: 18,
                height: 18),
            SizedBox(width: 3),
            Text('支付成功',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1DC160),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
        // 原版实测标题字形顶部 139dp、字号 17
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 85),
          alignment: Alignment.center,
          child: Text('待$peerName确认收款',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 17,
                  color: dc(0xFF18191A),
                  fontFamily: 'SourceHanSans')),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('¥',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF18191A),
                    fontFamily: 'WeChatSans',
                    fontFamilyFallback: ['SourceHanSans'])),
            const SizedBox(width: 2),
            Text(_amountFmt,
                style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF18191A),
                    fontFamily: 'WeChatSans',
                    fontFamilyFallback: ['SourceHanSans'])),
          ],
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(bottom: 110),
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 165,
                height: 43,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dc(0xFFF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('完成',
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 原版成功页自下而上滑入过渡
Route<T> wxSuccessSlideRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, animation, __, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return SlideTransition(
        position: Tween<Offset>(
                begin: const Offset(0, 1), end: Offset.zero)
            .animate(curved),
        child: child,
      );
    },
  );
}

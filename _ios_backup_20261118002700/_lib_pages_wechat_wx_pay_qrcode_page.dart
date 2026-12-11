import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/fake_code.dart';
import '../../widgets/common/ui.dart';

/// 微信收付款页（对标 wei_act_wechat_pay.xml 骨架 + 微信付款码视觉）
class WxPayQrcodePage extends StatelessWidget {
  const WxPayQrcodePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFECEDEE),
        body: Column(
          children: [
            _navBar(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 12, bottom: 20),
                children: [
                  _payCodeCard(),
                  const SizedBox(height: 12),
                  _funcCard(),
                ],
              ),
            ),
            _bottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _navBar(BuildContext context) {
    return Container(
      color: dc(0xFFEFEFEF),
      child: Column(
        children: [
          StatusBarSpacer(color: dc(0xFFEFEFEF)),
          SizedBox(
            height: 50,
            child: Stack(
              children: [
                Center(
                  child: Text('微信支付',
                      style: TextStyle(
                          fontSize: 16,
                          color: dc(0xFF333333),
                          fontWeight: FontWeight.w500,
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: ['SourceHanSans'])),
                ),
                Positioned(
                  left: 5,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 40,
                      height: 35,
                      margin: const EdgeInsets.only(left: 0),
                      padding: const EdgeInsets.only(left: 5, right: 10),
                      alignment: Alignment.centerLeft,
                      child: Image.asset(da(RImg.icBack),
                          height: 18, fit: BoxFit.contain),
                    ),
                  ),
                ),
                Positioned(
                  right: 51,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Image.asset(da(RImg.iconSearch),
                        width: 17, height: 17, fit: BoxFit.contain),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 50,
                    padding: const EdgeInsets.all(15),
                    alignment: Alignment.center,
                    child: Image.asset(da(RImg.setting), fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _payCodeCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            height: 50,
            color: C.wxGreen,
            alignment: Alignment.center,
            child: const Text('向商家出示付款码',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 18),
          const FakeBarcode(width: 270, height: 64),
          const SizedBox(height: 6),
          Text('135 7924 6810 3572 46',
              style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 1.5,
                  color: dc(0xFF1A1A1A),
                  fontFamily: 'AlipayNumber')),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            height: 0.5,
            color: dc(0xFFE5E5E5),
          ),
          const SizedBox(height: 14),
          const FakeQrCode(size: 150),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.only(bottom: 18),
            child: Text('扫一扫上面的二维码图案，向我付款',
                style: TextStyle(
                    fontSize: 10,
                    color: dc(0xFF707070),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _funcCard() {
    final items = [
      (RImg.iconWechatQrCode, '二维码收款'),
      (RImg.iconWechatMoreboardPeople, '群收款'),
      (RImg.iconWechatMoreboardRedPackage, '面对面红包'),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => HapticFeedback.selectionClick(),
              child: SizedBox(
                height: 54,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Image.asset(da(items[i].$1),
                              width: 24, height: 24, fit: BoxFit.contain),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(items[i].$2,
                                style: TextStyle(
                                    fontSize: 16,
                                    color: dc(0xFF1A1A1A),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          Image.asset(RImg.iconArrawRight,
                              width: 6, height: 12, fit: BoxFit.contain),
                        ],
                      ),
                    ),
                    if (i < items.length - 1)
                      Positioned(
                        left: 52,
                        right: 0,
                        bottom: 0,
                        child: SizedBox(
                            height: 0.5,
                            child: ColoredBox(color: dc(0xFFE5E5E5))),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    Widget seg(String label) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('$label（模拟）',
                    style: const TextStyle(fontFamily: 'SourceHanSans')),
                duration: const Duration(milliseconds: 700),
              ));
            },
            child: Center(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 16,
                      color: dc(0xFF1A1A1A),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        );
    Widget line() => Container(
          width: 0.6,
          margin: const EdgeInsets.symmetric(vertical: 12),
          color: dc(0xFFDDDEDF),
        );
    return Container(
      color: dc(0xFFF7F7F7),
      height: 52,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            const SizedBox(width: 12),
            Image.asset(da(RImg.icInputPayTwo),
                width: 26, height: 26, fit: BoxFit.contain),
            const SizedBox(width: 12),
            line(),
            seg('我的账单'),
            line(),
            seg('支付服务'),
            line(),
            seg('摇优惠'),
          ],
        ),
      ),
    );
  }
}

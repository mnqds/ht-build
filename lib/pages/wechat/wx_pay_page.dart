import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-支付首页（对标 wei_act_wechat_pay.xml）
class WxPayPage extends StatelessWidget {
  const WxPayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFECEDEE),
        body: Column(
          children: [
            _titleBar(context, 50, 16),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: const [],
              ),
            ),
            _bottomBar(52, 16, 26),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context, double h, double titleSize) {
    return Container(
      color: dc(0xFFEFEFEF),
      child: Column(
        children: [
          StatusBarSpacer(color: dc(0xFFEFEFEF)),
          SizedBox(
            height: h,
            child: Stack(
              children: [
                Center(
                  child: Text('微信支付',
                      style: TextStyle(
                          fontSize: titleSize,
                          color: dc(0xFF171717),
                          fontFamily: 'SourceHanSans')),
                ),
                Positioned(
                  left: 5,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 30,
                      padding: const EdgeInsets.all(10),
                      alignment: Alignment.center,
                      child: SecureImage.asset(da(RImg.icBack),
                          width: 15, height: 20, fit: BoxFit.contain),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 30),
                        child: SecureImage.asset(da(RImg.iconSearch),
                            width: 17, height: 17, fit: BoxFit.contain),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: SecureImage.asset(da(RImg.setting),
                            width: 20, height: 20, fit: BoxFit.contain),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(double h, double textSize, double iconSize) {
    return Container(
      height: h,
      color: dc(0xFFF7F7F7),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 13, 12, 0),
            child: SecureImage.asset(da(RImg.icInputPayTwo),
                width: iconSize, height: iconSize, fit: BoxFit.contain),
          ),
          const _divider(),
          Expanded(
            child: Center(
              child: Text('我的账单',
                  style: TextStyle(
                      fontSize: textSize,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          const _divider(),
          Expanded(
            child: Center(
              child: Text('支付服务',
                  style: TextStyle(
                      fontSize: textSize,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          const _divider(),
          Expanded(
            child: Center(
              child: Text('摇优惠',
                  style: TextStyle(
                      fontSize: textSize,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }
}

class _divider extends StatelessWidget {
  const _divider();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.6,
      height: double.infinity,
      color: dc(0xFFDDDEDF),
      margin: const EdgeInsets.symmetric(vertical: 12),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-支付（关怀版，对标 wei_act_wechat_pay_care.xml）
class WxPayCarePage extends StatelessWidget {
  const WxPayCarePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFECEDEE),
        body: Column(
          children: [
            _titleBar(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: const [],
              ),
            ),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      color: dc(0xFFEFEFEF),
      child: Column(
        children: [
          StatusBarSpacer(color: dc(0xFFEFEFEF)),
          SizedBox(
            height: 55,
            child: Stack(
              children: [
                Center(
                  child: Text('微信支付',
                      style: TextStyle(
                          fontSize: 17,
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
                      width: 32,
                      height: 35,
                      padding: const EdgeInsets.all(9),
                      child: SecureImage.asset(da(RImg.icBack),
                          width: 14, height: 17, fit: BoxFit.contain),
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
                        padding: const EdgeInsets.only(right: 42),
                        child: SecureImage.asset(da(RImg.iconSearch),
                            width: 20, height: 20, fit: BoxFit.contain),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        child: SecureImage.asset(RImg.setting,
                            width: 24, height: 24, fit: BoxFit.contain),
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

  Widget _bottomBar() {
    return Container(
      height: 58,
      color: dc(0xFFF7F7F7),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 13, 12, 0),
            child: SecureImage.asset(RImg.icInputPayTwo,
                width: 29, height: 29, fit: BoxFit.contain),
          ),
          Container(
            width: 0.6,
            height: double.infinity,
            color: dc(0xFFDDDEDF),
            margin: const EdgeInsets.symmetric(vertical: 12),
          ),
          Expanded(
            child: Center(
              child: Text('我的账单',
                  style: TextStyle(
                      fontSize: 20,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Container(
            width: 0.6,
            height: double.infinity,
            color: dc(0xFFDDDEDF),
            margin: const EdgeInsets.symmetric(vertical: 12),
          ),
          Expanded(
            child: Center(
              child: Text('支付服务',
                  style: TextStyle(
                      fontSize: 20,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Container(
            width: 0.6,
            height: double.infinity,
            color: dc(0xFFDDDEDF),
            margin: const EdgeInsets.symmetric(vertical: 12),
          ),
          Expanded(
            child: Center(
              child: Text('摇优惠',
                  style: TextStyle(
                      fontSize: 20,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信-微信支付（关怀/大字版，对标 wei_act_wechat_pay_care.xml）
class WxWechatPayCarePage extends StatelessWidget {
  const WxWechatPayCarePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFECEDEE),
        body: Column(
          children: [
            _titleBar(context),
            const Expanded(child: SizedBox()),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar() {
    return Container(
      height: 58,
      color: dc(0xFFF7F7F7),
      child: Row(
        children: [
          Container(
            margin: const EdgeInsets.only(left: 12, top: 13, right: 12),
            child: Image.asset(RImg.icInputPayTwo,
                width: 29, height: 29, fit: BoxFit.contain),
          ),
          Container(
              width: 0.6,
              height: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: dc(0xFFDDDEDF)),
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
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: dc(0xFFDDDEDF)),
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
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: dc(0xFFDDDEDF)),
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

  Widget _titleBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEFEFEF)),
        Container(
          height: 55,
          color: dc(0xFFEFEFEF),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text('微信支付',
                    style: TextStyle(
                        fontSize: 18,
                        color: dc(0xFF333333),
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
                    alignment: Alignment.center,
                    child: Image.asset(da(RImg.icBack),
                        width: 18, height: 18, fit: BoxFit.contain),
                  ),
                ),
              ),
              Positioned(
                right: 62,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Image.asset(da(RImg.iconSearch),
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
              Positioned(
                right: 3,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _snack(context, '设置'),
                  child: Container(
                    width: 50,
                    padding: const EdgeInsets.all(13),
                    alignment: Alignment.center,
                    child: Image.asset(RImg.setting,
                        width: 22, height: 22, fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _snack(BuildContext context, String t) {
    showAppToast(context, '$t（模拟）',
          style: const TextStyle(fontFamily: 'SourceHanSans'));
  }
}

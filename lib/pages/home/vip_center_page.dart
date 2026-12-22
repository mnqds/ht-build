import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 开通会员页，对应 home_act_vip_center.xml。
class VipCenterPage extends StatelessWidget {
  const VipCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            AppTitleBar(
              title: '开通会员',
              bg: const Color(0xFF283149),
              titleColor: Colors.white,
              backIcon: RImg.iconVipLeft,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      width: 162,
                      height: 17,
                      margin: const EdgeInsets.only(top: 10, bottom: 17),
                      color: Colors.transparent,
                      child: SecureImage.asset(RImg.iconVipCenterTop,
                          fit: BoxFit.fill),
                    ),
                    // 价格卡片列表（空白演示）
                    const SizedBox(height: 5),
                    _payButton(),
                    _useCodeButton(),
                    _benefitsTitle(),
                    const SizedBox(height: 5),
                    const SizedBox(height: 20),
                    _qrSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _payButton() {
    return Container(
      height: 42,
      margin: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      decoration: BoxDecoration(
        image: DecorationImage(
            image: SecureAssetImage(RImg.iocnVipCenterBtn), fit: BoxFit.fill),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _useCodeButton() {
    return Container(
      height: 42,
      margin: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: const Color(0xFF7A4607), width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text('使用授权码',
          style: TextStyle(
              fontSize: 17,
              color: Color(0xFF7A4607),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _benefitsTitle() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 32),
      child: Row(
        children: [
          SecureImage.asset(RImg.iconVipTitle, width: 16, height: 13),
          const SizedBox(width: 3),
          const Text('专享权益',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFFF7B53C),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _qrSection() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          color: Colors.transparent,
        ),
        const Padding(
          padding: EdgeInsets.only(top: 9, bottom: 21),
          child: Text(
            '内购客服\n客服咨询时间:周一到周五9:00-18:00',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 9,
                color: Color(0xFF7A4607),
                fontFamily: 'SourceHanSans'),
          ),
        ),
      ],
    );
  }
}

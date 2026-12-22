import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「设置状态」页（对应 wei_act_mine_state_set.xml）
class WxMineStateSetPage extends StatelessWidget {
  const WxMineStateSetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: Stack(
          children: [
            Positioned(
              left: 22,
              top: top + 36,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: SecureImage.asset(RImg.iconStateLeftWhite,
                    width: 27, height: 27, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              left: 25,
              top: top + 105,
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    color: Colors.transparent,
                  ),
                  const SizedBox(width: 10),
                  const Text('微信',
                      style: TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 8),
                  SecureImage.asset(RImg.iconMineStateArrows,
                      width: 6, height: 11, fit: BoxFit.contain),
                ],
              ),
            ),
            Positioned(
              left: 25,
              right: 16,
              top: top + 290,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('说点什么...',
                      style: TextStyle(
                          fontSize: 22,
                          color: Color(0x7FFFFFFF),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 17),
                  Container(
                    width: 56,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: const Color(0x7FFFFFFF), width: 1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Text('#话题',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 120,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: SecureAssetImage(RImg.iconMineStateBottomBlackTwo),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 22),
                    _item(RImg.iconMineStateShoot, 18, 15, '拍摄'),
                    const SizedBox(width: 56),
                    _item(RImg.iconMineStateLocation, 15, 19, '位置'),
                    const SizedBox(width: 56),
                    _item(RImg.iconMineStateOpen, 17, 16, '公开'),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 22),
                      child: Container(
                        width: 66,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F3031),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Text('就这样',
                            style: TextStyle(
                                fontSize: 17,
                                color: Color(0xFF6E6F70),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String icon, double w, double h, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: w, height: h, fit: BoxFit.contain),
        SizedBox(
          height: label == '位置' ? 3 : 5,
        ),
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontFamily: 'SourceHanSans')),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-支付成功（单笔，对标 wei_act_wechat_pay_success_single.xml）
class WxPaySuccessSinglePage extends StatelessWidget {
  const WxPaySuccessSinglePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            const SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SecureImage.asset(RImg.iconWechatPaySucceed,
                    width: 18, height: 18, fit: BoxFit.contain),
                const SizedBox(width: 9),
                const Text('支付成功',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF07C160),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            const SizedBox(height: 80),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SecureImage.asset(RImg.iconMainLoginDefaultImage,
                  width: 50, height: 50, fit: BoxFit.cover),
            ),
            const SizedBox(height: 15),
            Text('',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF1F2122),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 29),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SecureImage.asset(RImg.iconMoneySymbol,
                    width: 25, height: 47, fit: BoxFit.contain),
                const SizedBox(width: 2),
                Text('0.00',
                    style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF18191A),
                        fontFamily: 'AlipayNumber')),
              ],
            ),
            const Spacer(),
            Container(
              width: 165,
              height: 45,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(bottom: 130),
              decoration: BoxDecoration(
                color: dc(0xFFF1F2F3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('完成',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF18191A),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }
}

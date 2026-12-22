import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-扫码支付成功（对标 wei_act_wechat_pay_success_by_scan.xml）
class WxPaySuccessByScanPage extends StatelessWidget {
  const WxPaySuccessByScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            const SizedBox(height: 35),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SecureImage.asset(RImg.iconWechatPaySucceed,
                    width: 18, height: 18, fit: BoxFit.contain),
                const SizedBox(width: 6),
                const Text('支付成功',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1DC160),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            const SizedBox(height: 80),
            Text('点击编辑',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF18191A),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SecureImage.asset(RImg.iconMoneySymbol,
                    width: 25, height: 47, fit: BoxFit.contain),
                const SizedBox(width: 5),
                Text('0.00',
                    style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF18191A),
                        fontFamily: 'AlipayNumber')),
              ],
            ),
            const Spacer(),
            Container(
              width: 166,
              height: 45,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(bottom: 87),
              decoration: BoxDecoration(
                color: dc(0xFFF1F2F3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('完成',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF18191A),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }
}

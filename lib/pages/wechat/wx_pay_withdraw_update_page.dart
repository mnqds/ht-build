import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-提现编辑（对标 wei_act_wechat_pay_withdraw_update.xml）
class WxPayWithdrawUpdatePage extends StatelessWidget {
  const WxPayWithdrawUpdatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            WxNavBar(
              title: '提现编辑',
              showBack: true,
              color: dcCard,
              height: 44,
            ),
            Container(height: 0.33, color: dc(0xFFBCBCBC)),
            _editRow('提现金额'),
            _divider(),
            _row('提现时间', ''),
            _divider(),
            _row('到账时间', ''),
            _divider(),
            _row('提现银行', ''),
            const SizedBox(height: 20),
            Container(
              width: 120,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF3FB838),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text('确定',
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
        height: 0.33,
        color: dc(0xFFBCBCBC),
        margin: const EdgeInsets.only(left: 12),
      );

  Widget _row(String label, String value) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  color: dc(0xFF000000), fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          SecureImage.asset(RImg.iconAlipayMineBackBlack,
              width: 7.4, height: 12.9, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _editRow(String label) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  color: dc(0xFF000000), fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          Expanded(
            child: Text('未选择',
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFFB2B2B2),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 12),
          SecureImage.asset(RImg.iconAlipayMineBackBlack,
              width: 7.4, height: 12.9, fit: BoxFit.contain),
        ],
      ),
    );
  }
}

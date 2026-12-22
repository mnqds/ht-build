import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-添加支出（对标 wei_act_bill_month_ranking_list_create.xml）
class WxBillMonthRankingCreatePage extends StatelessWidget {
  const WxBillMonthRankingCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEEEEEE),
        body: Column(
          children: [
            AppTitleBar(
              title: '添加支出',
              bg: dc(0xFFEEEEEE),
              backIcon: RImg.iconWechatClose,
              titleColor: dc(0xFF000000),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _row('选择图片', trailing: _ovalImage()),
                    _row('账单标题'),
                    _row('输入金额', hint: '未选择'),
                    Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 20),
                      child: _confirmBtn('确定'),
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

  Widget _ovalImage() {
    return Padding(
      padding: const EdgeInsets.only(right: 32),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: dcCard,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _confirmBtn(String t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF3FB838),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(t,
          style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _row(String label, {String? hint, Widget? trailing}) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(label,
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ),
              const Spacer(),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(right: 32),
                  child: Text(hint,
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF000000),
                          fontFamily: 'SourceHanSans')),
                ),
              if (trailing != null) trailing,
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SecureImage.asset(RImg.iconAlipayMineBackBlack,
                    width: 7.38, height: 12.89, fit: BoxFit.contain),
              ),
            ],
          ),
          Positioned(
            left: 12,
            right: 0,
            bottom: 0,
            child: Container(height: 0.33, color: dc(0xFFBCBCBC)),
          ),
        ],
      ),
    );
  }
}

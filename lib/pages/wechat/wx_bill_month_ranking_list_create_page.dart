import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-添加支出（对标 wei_act_bill_month_ranking_list_create.xml）
class WxBillMonthRankingListCreatePage extends StatelessWidget {
  const WxBillMonthRankingListCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            WxNavBar(
              title: '添加支出',
              color: dc(0xFFEEEEEE),
              height: 44,
              leading: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  child: SecureImage.asset(RImg.iconWechatClose,
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _imageRow(),
                  _editRow('账单标题'),
                  _editRow('输入金额'),
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      width: 120,
                      height: 40,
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
                  ),
                  const SizedBox(height: 20),
                ],
              ),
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

  Widget _imageRow() {
    return Column(
      children: [
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text('选择图片',
                  style: TextStyle(
                      color: dc(0xFF000000), fontFamily: 'SourceHanSans')),
              const Spacer(),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: dc(0xFFF2F2F2),
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              const SizedBox(width: 2),
              SecureImage.asset(RImg.iconAlipayMineBackBlack,
                  width: 7.4, height: 12.9, fit: BoxFit.contain),
              const SizedBox(width: 12),
            ],
          ),
        ),
        _divider(),
      ],
    );
  }

  Widget _editRow(String label) {
    return Column(
      children: [
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text(label,
                  style: TextStyle(
                      color: dc(0xFF000000), fontFamily: 'SourceHanSans')),
              const Spacer(),
              if (label == '输入金额')
                Text('未选择',
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFFB2B2B2),
                        fontFamily: 'SourceHanSans')),
              const SizedBox(width: 32),
              SecureImage.asset(RImg.iconAlipayMineBackBlack,
                  width: 7.4, height: 12.9, fit: BoxFit.contain),
              const SizedBox(width: 12),
            ],
          ),
        ),
        _divider(),
      ],
    );
  }
}

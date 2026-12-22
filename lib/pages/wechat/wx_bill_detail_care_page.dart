import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-账单详情（关怀/大字版，对标 wei_act_bill_detail_care.xml）
class WxBillDetailCarePage extends StatelessWidget {
  const WxBillDetailCarePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            _topBar(context),
            Container(height: 1, color: dc(0xFFEDEDED)),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 25),
                    Center(
                      child: SecureImage.asset(RImg.iconMainLoginDefaultImage,
                          width: 51, height: 51, fit: BoxFit.cover),
                    ),
                    const SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 42),
                      child: Text('title',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 25,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(height: 36),
                    Text('0.00',
                        style: TextStyle(
                            fontSize: 43,
                            fontWeight: FontWeight.bold,
                            color: dc(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(height: 55),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 34),
                      child:
                          Container(height: 1, color: dc(0xFFEDEDED)),
                    ),
                    const SizedBox(height: 20),
                    _row('当前状态', '对方已收钱'),
                    _row('红包详情', '查看', valueColor: dc(0xFF5D6C93)),
                    _row('转账说明', '微信转账'),
                    _row('收款方备注', '二维码收款'),
                    _row('支付方式', '零钱'),
                    _row('转账时间', '2020-10-24 23:10'),
                    _row('收款时间', '2020-08-20 17:00'),
                    _row('转账单号', ' 100004990120200924004990645382'),
                    const SizedBox(height: 60),
                    Container(
                      width: double.infinity,
                      height: 85,
                      color: dc(0xFFEFEFEF),
                      padding: const EdgeInsets.only(top: 10),
                      child: Text('本服务由财付通提供',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 11,
                              color: dc(0xFFA6A6A6),
                              fontFamily: 'SourceHanSans')),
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

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(left: 35, right: 40, top: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: TextStyle(
                    fontSize: 20,
                    color: dc(0xFF8A8A8A),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 20,
                    color: valueColor ?? dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dcCard),
        SizedBox(
          height: 50,
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 45,
                  height: 45,
                  padding: const EdgeInsets.all(7),
                  alignment: Alignment.center,
                  child: SecureImage.asset(RImg.iconWechatClose,
                      width: 24, height: 24, fit: BoxFit.contain),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信-零钱提现（对标 wei_act_change_draw.xml）
class WxChangeDrawPage extends StatelessWidget {
  const WxChangeDrawPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            _titleBar(context),
            // 到账银行卡
            Container(
              height: 97,
              color: dc(0xFFEFEFEF),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.only(left: 41),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('到账银行卡',
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFF000000),
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 13),
                        Image.asset(RImg.iconBankLogoAbc5,
                            width: 17, height: 17, fit: BoxFit.contain),
                        const SizedBox(width: 2),
                        Text('农业银行(9217)',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: dc(0xFF000000),
                                fontFamily: 'SourceHanSans')),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: Image.asset(RImg.iconChangeThroughArrowsGrey,
                              width: 6, height: 12, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: EdgeInsets.only(left: 41),
                    child: Text('2小时内到账',
                        style: TextStyle(
                            fontSize: 13,
                            color: dc(0xFFB4B4B4),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            // 提现金额
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: dcCard,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 26),
                    Padding(
                      padding: EdgeInsets.only(left: 26),
                      child: Text('提现金额',
                          style: TextStyle(
                              fontSize: 12,
                              color: dc(0xFF000000),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(height: 13),
                    Padding(
                      padding: const EdgeInsets.only(left: 60),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(da(RImg.iconMoneySymbol),
                              width: 27, height: 50, fit: BoxFit.contain),
                          const SizedBox(width: 7),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 60),
                      child: Container(
                          height: 1, color: dc(0xFFE6E6E6)),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 60),
                          child: ListenableBuilder(
                            listenable: WxWalletStore.instance,
                            builder: (context, _) => Text(
                              '当前零钱余额${(WxWalletStore.instance.changeBalance / 100).toStringAsFixed(2)}元，',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: dc(0xFF808080),
                                  fontFamily: 'SourceHanSans')),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _snack(context, '全部提现'),
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5),
                            child: Text('全部提现',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: dc(0xFF566B95),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ],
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

  Widget _titleBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEFEFEF)),
        SizedBox(
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text('零钱提现',
                    style: TextStyle(
                        fontSize: 16,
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
                    width: 40,
                    padding: const EdgeInsets.all(10),
                    alignment: Alignment.centerLeft,
                    child: Image.asset(da(RImg.icBack),
                        height: 18, fit: BoxFit.contain),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _snack(context, '更多'),
                  child: Container(
                    width: 50,
                    padding: const EdgeInsets.all(15),
                    alignment: Alignment.center,
                    child: Image.asset(da(RImg.iconMore),
                        width: 20, height: 20, fit: BoxFit.contain),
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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

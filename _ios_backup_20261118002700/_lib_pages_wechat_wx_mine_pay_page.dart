import 'package:flutter/material.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信-服务页（对标 wei_act_mine_pay.xml）
class WxMinePayPage extends StatelessWidget {
  const WxMinePayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            _titleBar(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 7, right: 7, top: 1),
                      child: Container(
                        height: 130,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2BAD67),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            _item(RImg.icWxPayOutget, '收付款', null),
                            ListenableBuilder(
                              listenable: WxWalletStore.instance,
                              builder: (context, _) => _item(
                                RImg.icWxPayWallet,
                                '钱包',
                                '¥${(WxWalletStore.instance.changeBalance / 100).toStringAsFixed(2)}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Image.asset(RImg.bgWechatMinePayBottomComp2,
                        width: double.infinity, fit: BoxFit.fitWidth),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String icon, String title, String? money) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 36),
          Image.asset(icon, width: 30, height: 25, fit: BoxFit.contain),
          const SizedBox(height: 13),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
          if (money != null) ...[
            const SizedBox(height: 1),
            Text(money,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF9DD6B5),
                    fontFamily: 'SourceHanSans')),
          ],
        ],
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEDEDED)),
        SizedBox(
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text('服务',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF171717),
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

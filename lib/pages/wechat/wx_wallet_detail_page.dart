import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_wallet_detail_history_page.dart';
import '../../res/secure_assets.dart';

/// 微信-零钱（对标 wei_act_wallet_detail.xml）
class WxWalletDetailPage extends StatelessWidget {
  const WxWalletDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            _titleBar(context),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 46),
                  SecureImage.asset(RImg.iconWechatChange,
                      width: 48, height: 48, fit: BoxFit.contain),
                  const SizedBox(height: 35),
                  Text('我的零钱',
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF222222),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SecureImage.asset(da(RImg.iconMoneySymbol),
                          width: 25, height: 43, fit: BoxFit.contain),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('免费开通零钱通给自己加加薪',
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFFEDA150),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(width: 5),
                      SecureImage.asset(RImg.iconRightArrow,
                          width: 6, height: 12, fit: BoxFit.contain),
                    ],
                  ),
                  const Spacer(),
                  SecureImage.asset(RImg.icWalletDetailButton1Bg,
                      width: 166, height: 43, fit: BoxFit.fill),
                  const SizedBox(height: 15),
                  SecureImage.asset(da(RImg.icWalletDetailButton2Bg),
                      width: 166, height: 46, fit: BoxFit.fill),
                  const SizedBox(height: 10),
                  Text('常见问题',
                      style: TextStyle(
                          fontSize: 12,
                          color: dc(0xFF616F95),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 10),
                  Text('本服务由财付通提供',
                      style: TextStyle(
                          fontSize: 11,
                          color: dc(0xFFA6A6A6),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 19),
                ],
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
        StatusBarSpacer(color: dcCard),
        SizedBox(
          height: 50,
          child: Stack(
            children: [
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
                    child: SecureImage.asset(da(RImg.icBack),
                        height: 18, fit: BoxFit.contain),
                  ),
                ),
              ),
              Positioned(
                right: 6,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).push(AppPageRoute(
                      builder: (_) => const WxWalletDetailHistoryPage())),
                  child: Center(
                    child: Text('零钱明细 ',
                        style: TextStyle(
                            fontSize: 17,
                            color: dc(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

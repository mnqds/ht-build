import 'package:flutter/material.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_pay_qrcode_page.dart';
import 'wx_wallet_page.dart';
import '../../res/secure_assets.dart';

/// 微信-服务页（严格对标 wei_act_mine_pay.xml）
class WxServicePage extends StatelessWidget {
  const WxServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            Container(
              color: dc(0xFFEFEFEF),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEFEFEF)),
                  SizedBox(
                    height: 50,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('服务',
                              style: TextStyle(
                                  fontSize: 17,
                                  color: dc(0xFF333333),
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: const ['SourceHanSans'])),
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
                              padding: const EdgeInsets.only(left: 5, right: 10),
                              alignment: Alignment.centerLeft,
                              child: SecureImage.asset(da(RImg.icBack),
                                  height: 18, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 50,
                            padding: const EdgeInsets.all(15),
                            alignment: Alignment.center,
                            child: SecureImage.asset(da(RImg.iconMore),
                                fit: BoxFit.contain),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    // 绿色卡片
                    Container(
                      height: 130,
                      margin: const EdgeInsets.fromLTRB(7, 1, 7, 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2BAD67),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.of(context).push(
                                AppPageRoute(
                                    builder: (_) => const WxPayQrcodePage()),
                              ),
                              child: Column(
                                children: const [
                                  SizedBox(height: 36),
                                  _TopIcon(img: RImg.icWxPayOutget),
                                  SizedBox(height: 13),
                                  Text('收付款',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.of(context).push(
                                AppPageRoute(
                                    builder: (_) => const WxWalletPage()),
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(height: 36),
                                  const _TopIcon(img: RImg.icWxPayWallet),
                                  const SizedBox(height: 13),
                                  const Text('钱包',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(height: 1),
                                  ListenableBuilder(
                                    listenable: WxWalletStore.instance,
                                    builder: (context, _) => Text(
                                      '¥${(WxWalletStore.instance.changeBalance / 100).toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          color: Color(0xFF9DD6B5),
                                          fontSize: 13,
                                          fontFamily: 'AlipayNumber'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 底部整图（原 APK 即整张九宫格位图）
                    SecureImage.asset(
                      RImg.bgWechatMinePayBottomComp2,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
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
}

class _TopIcon extends StatelessWidget {
  final String img;
  const _TopIcon({required this.img});

  @override
  Widget build(BuildContext context) {
    return SecureImage.asset(img, width: 30, height: 25, fit: BoxFit.contain);
  }
}

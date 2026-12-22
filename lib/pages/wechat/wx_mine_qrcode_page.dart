import 'package:flutter/material.dart';
import '../../data/wx_profile_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「二维码名片」页（wei_act_mine_qrcode.xml）
class WxMineQrcodePage extends StatelessWidget {
  const WxMineQrcodePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = WxProfileStore.instance;
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEDEDED)),
            _titleBar(context),
            Expanded(
              child: Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: dcCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 头像 + 名字 + 微信号
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: avatarImage(store.avatar.isEmpty
                                      ? RImg.iconWechatDefaultHeadImage
                                      : store.avatar,
                                  width: 61, height: 61, fit: BoxFit.cover),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(store.name.isEmpty ? 'name' : store.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: dc(0xFF000000),
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(height: 5),
                                  Text(store.wxId,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 17,
                                          color: dc(0xFF7F7F7F),
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // 二维码
                      SecureImage.asset(RImg.iconWechatQrAdd,
                          width: 314, height: 314, fit: BoxFit.contain),
                      const SizedBox(height: 16),
                      Text('扫一扫上面的二维码图案，加我微信',
                          style: TextStyle(
                              fontSize: 10,
                              color: dc(0xFF707070),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('二维码名片',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF171717),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: SecureImage.asset(da(RImg.iconMore),
                  width: 20, height: 20, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }
}

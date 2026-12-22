import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「添加的单个表情」页（对应 wei_act_wechat_detail_sticker.xml）
class WxWechatDetailStickerPage extends StatelessWidget {
  const WxWechatDetailStickerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEFEFEF)),
            SizedBox(
              height: 50,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 40,
                        height: 35,
                        margin: const EdgeInsets.only(left: 5),
                        padding: const EdgeInsets.all(10),
                        child: SecureImage.asset(da(RImg.icBack),
                            width: 15, height: 15, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Center(
                    child: Text('添加的单个表情',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: dc(0xFF171717),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            const Expanded(child: SizedBox.expand()),
          ],
        ),
      ),
    );
  }
}

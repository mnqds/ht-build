import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「图片查看」页（对应 wei_act_wechat_picture.xml）
class WxWechatPicturePage extends StatelessWidget {
  const WxWechatPicturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            const SizedBox.expand(),
            Positioned(
              right: 17,
              bottom: 15,
              child: Row(
                children: [
                  _mag(RImg.iconMagnify0),
                  _mag(RImg.iconMagnify1),
                  _mag(RImg.iconMagnify2),
                  _mag(RImg.iconMagnify3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mag(String icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: SecureImage.asset(icon, width: 29, height: 29, fit: BoxFit.contain),
    );
  }
}

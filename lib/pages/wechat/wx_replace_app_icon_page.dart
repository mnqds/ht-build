import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「修改应用图标」页（对应 wei_act_replace_app_icon.xml）
class WxReplaceAppIconPage extends StatelessWidget {
  const WxReplaceAppIconPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: '修改应用图标',
              bg: dc(0xFFF7F7F7),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _iconItem(RImg.iconWechatReplace1, '改前'),
                          const SizedBox(width: 30),
                          _iconItem(RImg.iconWechatReplace2, '改后正点点变成\n微信图标'),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _iconItem(RImg.iconWechatReplace3, '改后正点点变成\n圆形微信图标'),
                    ),
                    _greenBtn('修改为第一种方形图标', top: 20),
                    _greenBtn('修改为第二种圆形图标', top: 20),
                    _restoreBtn(),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(18, 20, 18, 20),
                      child: Text('点击修改图标后，等待近10秒直至图标变成微信或者支付宝图标即完成',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFFFD2A4B),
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

  Widget _iconItem(String icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: 133, height: 109, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
        ),
      ],
    );
  }

  Widget _greenBtn(String text, {double top = 0}) {
    return Container(
      width: double.infinity,
      height: 44,
      margin: EdgeInsets.fromLTRB(18, top, 18, 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF02D368),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 17,
              color: Colors.white,
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _restoreBtn() {
    return Container(
      width: double.infinity,
      height: 44,
      margin: const EdgeInsets.fromLTRB(18, 15, 18, 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dc(0xFFE9EEFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text('还原',
          style: TextStyle(
              fontSize: 17,
              color: dc(0xFF262626),
              fontFamily: 'SourceHanSans')),
    );
  }
}

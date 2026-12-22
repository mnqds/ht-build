import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「锁屏通知预览」页（对应 wei_act_lock_screen_notify_preview.xml）
class WxLockScreenNotifyPreviewPage extends StatelessWidget {
  const WxLockScreenNotifyPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
        body: Column(
          children: [
            const SizedBox(height: 300),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 13),
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 12),
              decoration: BoxDecoration(
                color: const Color(0xE6FFFFFF),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SecureImage.asset(RImg.iconInformPreviewWeChat,
                          width: 25, height: 25, fit: BoxFit.contain),
                      const Padding(
                        padding: EdgeInsets.only(left: 9),
                        child: Text('微信',
                            style: TextStyle(
                                fontSize: 17,
                                color: Color(0xFF000001),
                                fontFamily: 'SourceHanSans')),
                      ),
                      const Spacer(),
                      const Padding(
                        padding: EdgeInsets.only(right: 21, top: 3),
                        child: Text('现在',
                            style: TextStyle(
                                fontSize: 9,
                                color: Color(0xFFA8A4A4),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 50, top: 4),
                    child: Text('1个联系人发来1条消息',
                        style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF616464),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「锁屏通知」页（对应 wei_act_lock_screen_notify.xml）
class WxLockScreenNotifyPage extends StatelessWidget {
  const WxLockScreenNotifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            AppTitleBar(
              title: '锁屏通知',
              rightText: '预览',
              rightColor: dc(0xFF666666),
            ),
            Container(
              height: 300,
              width: double.infinity,
              color: dcCard,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SecureImage.asset(RImg.iconAddProductTwo,
                      fit: BoxFit.contain),
                  Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Text('上传手机截图',
                        style: TextStyle(
                            fontSize: 15,
                            color: dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            _numRow('设置几个联系人', '0'),
            _numRow('设置发送几条消息', '0'),
            _numRow('设置发送时间', '现在'),
          ],
        ),
      ),
    );
  }

  Widget _numRow(String label, String value) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.only(left: 20, right: 30),
      color: dcCard,
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }
}

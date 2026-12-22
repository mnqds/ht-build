import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「设置自动回复」页（对应 wei_act_auto_reply_edit.xml）
class WxAutoReplyEditPage extends StatelessWidget {
  const WxAutoReplyEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: '设置自动回复',
              rightText: '保存',
              rightColor: dc(0xFF333333),
              bg: dc(0xFFF7F7F7),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 14, top: 12),
                      child: Text('关键词',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ),
                    _input('输入关键词', top: 11),
                    Padding(
                      padding: EdgeInsets.only(left: 14, top: 15),
                      child: Text('时间间隔',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ),
                    _input('输入时间间隔', top: 11),
                    Padding(
                      padding: EdgeInsets.only(left: 14, top: 15),
                      child: Text('自动回复',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ),
                    _replyText(),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _typeItem(RImg.iconVoluntarilyReplyVoice, '回复语音',
                            dc(0xFF000000)),
                        const SizedBox(width: 25),
                        _typeItem(RImg.iconVoluntarilyReplyTransMoney, '回复转账',
                            dc(0xFF000000)),
                        const SizedBox(width: 25),
                        _typeItem(RImg.iconVoluntarilyReplyRedpackage, '回复红包',
                            dc(0xFF000000)),
                        const SizedBox(width: 25),
                        _typeItem(RImg.iconVoluntarilyReplyText, '回复文本',
                            dc(0xFF404040)),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(String hint, {double top = 0}) {
    return Container(
      height: 36,
      margin: EdgeInsets.fromLTRB(14, top, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: dc(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(hint,
          style: TextStyle(
              fontSize: 13,
              color: dc(0xFFA7A7A7),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _replyText() {
    return Container(
      height: 100,
      margin: const EdgeInsets.fromLTRB(15, 20, 15, 10),
      padding: const EdgeInsets.all(5),
      color: dc(0xFFF7F7F7),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Text('输入回复内容',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFFA7A7A7),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SecureImage.asset(RImg.iconWechatInputbarFaces,
                  width: 34, height: 34, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeItem(String icon, String label, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: 38, height: 38, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(label,
              style: TextStyle(
                  fontSize: 11, color: color, fontFamily: 'SourceHanSans')),
        ),
      ],
    );
  }
}

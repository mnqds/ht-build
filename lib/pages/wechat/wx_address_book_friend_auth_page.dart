import 'package:flutter/material.dart';
import '../../res/colors.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信"朋友权限"页（对应 wei_act_address_book_friend_auth.xml）
class WxAddressBookFriendAuthPage extends StatelessWidget {
  const WxAddressBookFriendAuthPage({super.key});

  static Color get _line => dc(0xFFE4E5E6);

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            WxNavBar(
              title: '朋友权限',
              showBack: true,
              color: dc(0xFFEDEDED),
              height: 50,
              titleSize: 16,
              showBottomLine: true,
              lineColor: _line,
              lineHeight: 1,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 14, top: 19),
                      child: Text('设置朋友权限',
                          style: TextStyle(
                              fontSize: 12.67,
                              color: dc(0xFF7F7F7F),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      color: dcCard,
                      child: Column(
                        children: [
                          _authRow(context, '聊天、朋友圈、微信运动等',
                              selected: true, showLine: true),
                          _authRow(context, '仅聊天', selected: false, showLine: true),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 14, top: 19),
                      child: Text('朋友圈和状态',
                          style: TextStyle(
                              fontSize: 12.67,
                              color: dc(0xFF7F7F7F),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      color: dcCard,
                      child: Column(
                        children: [
                          _lookRow(context, '不让她看我', showLine: true),
                          _lookRow(context, '不看她', showLine: false),
                        ],
                      ),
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

  Widget _authRow(BuildContext context, String text,
      {required bool selected, required bool showLine}) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(text,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: selected
                  ? SecureImage.asset(RImg.iconWechatPayTypeSelectTipBg,
                      width: 20, height: 20, fit: BoxFit.contain)
                  : const SizedBox(width: 20, height: 20),
            ),
          ),
          if (showLine)
            Positioned(
              left: 14, right: 0, bottom: 0,
              child: Container(height: 1, color: _line),
            ),
        ],
      ),
    );
  }

  Widget _lookRow(BuildContext context, String text, {required bool showLine}) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(text,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: const _WxSwitch(),
            ),
          ),
          if (showLine)
            Positioned(
              left: 14, right: 0, bottom: 0,
              child: Container(height: 1, color: _line),
            ),
        ],
      ),
    );
  }
}

class _WxSwitch extends StatelessWidget {
  const _WxSwitch();
  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.8,
      child: Switch(
        value: false,
        onChanged: (_) {},
        activeTrackColor: C.wxGreen,
        activeColor: Colors.white,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: dc(0xFFE5E5E5),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

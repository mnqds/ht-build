import 'package:flutter/material.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「新建群发」页（对应 wei_act_group_assistant_create.xml）
class WxGroupAssistantCreatePage extends StatelessWidget {
  const WxGroupAssistantCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFF2F2F2),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFF2F2F2)),
            _titleBar(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _receiptCard(),
                    _addRow(),
                    _numberRow('收信人数', '10'),
                    _switchRow('是否显示发送时间'),
                    _timeRow(),
                    _contentBlock(),
                    _typeRow(),
                  ],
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
              child: Container(
                width: 35,
                height: 35,
                margin: const EdgeInsets.only(left: 5),
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(da(RImg.icBack),
                    width: 15, height: 15, fit: BoxFit.contain),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(left: 40),
              child: Text('新建群发',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('发送',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 9, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('10位收件人',
                  style: TextStyle(
                      fontSize: 13,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
              const Spacer(),
              Text('刷新收件人',
                  style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8BABFF),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
          const SizedBox(height: 9),
          SizedBox(height: 1, child: ColoredBox(color: dc(0xFFEEEEEE))),
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Row(
              children: [
                Text('',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF7C7C7C),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                Text('清空',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF7C7C7C),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 24, top: 8),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecureImage.asset(RImg.icPeopleAdd,
                  width: 40, height: 40, fit: BoxFit.contain),
              Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('通讯录添加',
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _numberRow(String label, String value) {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(left: 14),
      color: dcCard,
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Text(value,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _switchRow(String label) {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(left: 14),
      color: dcCard,
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          Transform.scale(
            scale: 0.7,
            child: Switch(
              value: false,
              onChanged: (_) {},
              activeTrackColor: C.wxGreen,
              activeColor: Colors.white,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: dc(0xFFE5E5E5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 15),
        ],
      ),
    );
  }

  Widget _timeRow() {
    return Container(
      height: 46,
      margin: const EdgeInsets.only(top: 1),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      color: dcCard,
      child: Row(
        children: [
          Text('发送时间',
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text('',
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF7C7C7C),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
          SecureImage.asset(RImg.iconArrawRight,
              width: 6, height: 12, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _contentBlock() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(14),
      color: dcCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('群发内容',
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          Container(
            width: double.infinity,
            height: 104,
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.all(10),
            color: dc(0xFF7F7F7F),
          ),
        ],
      ),
    );
  }

  Widget _typeRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 14, top: 14, bottom: 20),
      child: Row(
        children: [
          _typeItem(RImg.icBulkMessageText, '群发内容'),
          const SizedBox(width: 20),
          _typeItem(RImg.icBulkMessageImage, '群发图片'),
          const SizedBox(width: 20),
          _typeItem(RImg.icBulkMessageVoice, '群发语音'),
        ],
      ),
    );
  }

  Widget _typeItem(String icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: 30, height: 30, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
        ),
      ],
    );
  }
}

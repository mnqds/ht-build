import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../res/dark_colors.dart';

/// 微信「群转账」页（wei_act_create_trans_money_group.xml）
class WxTransMoneyGroupPage extends StatelessWidget {
  const WxTransMoneyGroupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            _moneyBlock(),
            _wishInput(),
            _chooseSender(context),
            _chooseReceiver(context),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      color: dcCard,
      child: SizedBox(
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
                  child: Image.asset(RImg.iconBackMomentsBlack,
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
            ),
            Center(
              child: Text('转账',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF171717),
                      fontFamily: 'SourceHanSans')),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _toast(context, '完成'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Text('完成',
                      style: TextStyle(
                          fontSize: 16,
                          color: dc(0xFF000000),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moneyBlock() {
    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(top: 1),
      padding: const EdgeInsets.fromLTRB(28, 10, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('红包金额',
              style: TextStyle(
                  fontSize: 12,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('¥',
                  style: TextStyle(
                      fontSize: 21,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
              SizedBox(width: 4),
              Expanded(
                child: Text('0.00',
                    style: TextStyle(
                        fontSize: 48,
                        color: dc(0xFF333333),
                        fontFamily: 'AlipayNumber')),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wishInput() {
    return Container(
      height: 87,
      margin: const EdgeInsets.fromLTRB(4, 9, 0, 0),
      color: dcCard,
      padding: const EdgeInsets.all(8),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text('恭喜发财，大吉大利',
            style: TextStyle(
                fontSize: 13,
                color: dc(0xFFC1C1C1),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _chooseSender(BuildContext context) {
    return Container(
      color: dcCard,
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(5),
            child: Text('选择发送人',
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toast(context, '选择其他'),
            child: Column(
              children: [
                Image.asset(RImg.iconAlipayAddImage,
                    width: 50, height: 50, fit: BoxFit.contain),
                Text('选择其他',
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chooseReceiver(BuildContext context) {
    return Container(
      color: dcCard,
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(5),
            child: Text('选择接收人',
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toast(context, '接收人'),
            child: Column(
              children: [
                Image.asset(RImg.iconAlipayAddImage,
                    width: 50, height: 50, fit: BoxFit.contain),
                Text('接收人',
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext context, String t) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

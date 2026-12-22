import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 转账-快捷（zfb_act_trans_money_quick.xml）
class ZfbTransMoneyQuickPage extends StatelessWidget {
  const ZfbTransMoneyQuickPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFEDEDED),
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              _moneyCard(),
              _remarkCard(),
              _senderCard(),
            ],
          ),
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
                padding: const EdgeInsets.fromLTRB(15, 10, 10, 10),
                child: SecureImage.asset(RImg.icBack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 45),
              child: Text('转账',
                  style: TextStyle(
                      fontSize: 18, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 17),
              child: SecureImage.asset(RImg.iconSend,
                  width: 53, height: 27, fit: BoxFit.contain),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(height: 1, color: const Color(0xFFECECEC)),
          ),
        ],
      ),
    );
  }

  Widget _moneyCard() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(28, 10, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('转账金额',
              style: TextStyle(
                  fontSize: 12, color: Colors.black, fontFamily: 'SourceHanSans')),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              Text('¥',
                  style: TextStyle(
                      fontSize: 21, color: Color(0xFF333333), fontFamily: 'AlipayNumber')),
              SizedBox(width: 4),
              Text('0.00',
                  style: TextStyle(
                      fontSize: 48, color: Color(0xFF333333), fontFamily: 'AlipayNumber')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _remarkCard() {
    return Container(
      height: 87,
      margin: const EdgeInsets.only(top: 10),
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      alignment: Alignment.topLeft,
      child: const Text('新增转账说明',
          style: TextStyle(
              fontSize: 13, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
    );
  }

  Widget _senderCard() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      color: Colors.white,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(5),
            child: Text('选择发送人',
                style: TextStyle(
                    fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
          ),
          Row(
            children: [
              Expanded(child: _senderOption(RImg.iconAddImage, '对方发', checked: false)),
              Expanded(child: _senderOption(RImg.iconWechatDefaultHeadImage, '自己发', checked: true)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _senderOption(String icon, String label, {required bool checked}) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            SecureImage.asset(icon, width: 50, height: 50, fit: BoxFit.cover),
            Positioned(
              top: -2,
              right: 8,
              child: SecureImage.asset(
                checked ? RImg.icMediaBtnSelected : RImg.icMediaBtnUnselected,
                width: 16,
                height: 16,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: Colors.black, fontFamily: 'SourceHanSans')),
      ],
    );
  }
}

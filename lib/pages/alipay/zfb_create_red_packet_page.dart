import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 发红包（zfb_act_create_red_packet.xml）
class ZfbCreateRedPacketPage extends StatelessWidget {
  const ZfbCreateRedPacketPage({super.key});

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
              _titleField(),
              _countRow('红包个数', '个'),
              _senderCard(),
              _countRow('多久被领完', '秒'),
              const Spacer(),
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
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('发红包',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
          const Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text('完成',
                  style: TextStyle(
                      fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moneyCard() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(28, 10, 28, 12),
      margin: const EdgeInsets.only(top: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('红包金额',
              style: TextStyle(
                  fontSize: 12, color: Colors.black, fontFamily: 'SourceHanSans')),
          Row(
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

  Widget _titleField() {
    return Container(
      height: 87,
      margin: const EdgeInsets.fromLTRB(4, 9, 0, 0),
      color: Colors.white,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.topLeft,
      child: const Text('恭喜发财，大吉大利',
          style: TextStyle(
              fontSize: 13, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
    );
  }

  Widget _countRow(String label, String unit) {
    return Container(
      height: 33,
      margin: const EdgeInsets.only(top: 9),
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text(unit,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
        ],
      ),
    );
  }

  Widget _senderCard() {
    return Container(
      margin: const EdgeInsets.only(top: 9),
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

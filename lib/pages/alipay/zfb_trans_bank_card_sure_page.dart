import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 确认转账信息（zfb_act_trans_bank_card_sure.xml）
class ZfbTransBankCardSurePage extends StatelessWidget {
  const ZfbTransBankCardSurePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F5F6),
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              _infoCard(),
              _remarkCard(),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 17, 15, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('钱将转入对方账户，无法退款',
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF878889), fontFamily: 'SourceHanSans')),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 17),
                child: Center(
                  child: SecureImage.asset(RImg.iconBtnAliConfirm,
                      width: 340, height: 49, fit: BoxFit.fill),
                ),
              ),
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
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(RImg.icBack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 36),
              child: Text('确认转账信息',
                  style: TextStyle(
                      fontSize: 18, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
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

  Widget _infoCard() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Center(
            child: Text('免服务费',
                style: TextStyle(
                    fontSize: 13, color: Color(0xFF878889), fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 25),
          Container(height: 1, color: const Color(0xFFD9DADB)),
          const SizedBox(
            height: 50,
            child: Center(
              child: Text('预计2小时内到账',
                  style: TextStyle(
                      fontSize: 15, color: Color(0xFFFB9926), fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _remarkCard() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      color: Colors.white,
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 27),
          const Text('备注',
              style: TextStyle(
                  fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('选填',
                style: TextStyle(
                    fontSize: 17, color: Color(0xFFCBCCCD), fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 27),
        ],
      ),
    );
  }
}

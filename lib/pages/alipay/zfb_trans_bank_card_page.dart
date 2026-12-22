import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 转到银行卡（zfb_act_trans_bank_card.xml）
class ZfbTransBankCardPage extends StatelessWidget {
  const ZfbTransBankCardPage({super.key});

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
              _moneyCard(),
              _feeTip(),
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Center(
                  child: SecureImage.asset(RImg.iconBtnNextAli,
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
              child: Text('转到银行卡',
                  style: TextStyle(
                      fontSize: 18, color: Color(0xFF333333), fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: SecureImage.asset(RImg.iconAliQuestionMark,
                  width: 20, height: 20, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      color: Colors.white,
      child: Column(
        children: [
          _inputRow('姓名', '收款人姓名', icon: RImg.iconAliNameBankCard),
          _line(),
          _inputRow('卡号', '收款人储蓄卡号'),
          _line(),
          _arrowRow('银行', '请选择银行'),
          _line(),
          _arrowRow('时间', '预计2小时内到账'),
        ],
      ),
    );
  }

  Widget _inputRow(String label, String hint, {String? icon}) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 27),
          Text(label,
              style: const TextStyle(
                  fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          Expanded(
            child: Text(hint,
                style: const TextStyle(
                    fontSize: 17, color: Color(0xFFA3A7A8), fontFamily: 'SourceHanSans')),
          ),
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 27),
              child: SecureImage.asset(icon, width: 21, height: 21, fit: BoxFit.contain),
            ),
        ],
      ),
    );
  }

  Widget _arrowRow(String label, String value) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 27),
          Text(label,
              style: const TextStyle(
                  fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontSize: 15, color: Color(0xFFA3A7A8), fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(right: 27),
            child: SecureImage.asset(RImg.iconAlipayMineBackBlack,
                width: 7.38, height: 12.89, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _line() {
    return Container(height: 1, margin: const EdgeInsets.only(left: 15), color: const Color(0xFFD9DADB));
  }

  Widget _moneyCard() {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      color: Colors.white,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 27),
            const Text('金额',
                style: TextStyle(
                    fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('请输入金额',
                    style: const TextStyle(
                        fontSize: 17, color: Color(0xFFA3A7A8), fontFamily: 'SourceHanSans')),
              ),
            ),
            const SizedBox(width: 27),
          ],
        ),
      ),
    );
  }

  Widget _feeTip() {
    return Container(
      height: 50,
      color: const Color(0xFFF7FBFC),
      padding: const EdgeInsets.only(left: 27),
      alignment: Alignment.centerLeft,
      child: const Text('收取0.1%服务费，最低0.10元',
          style: TextStyle(
              fontSize: 17, color: Color(0xFF979A9A), fontFamily: 'SourceHanSans')),
    );
  }
}

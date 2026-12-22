import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 选择到账时间（zfb_act_trans_bank_card_time.xml）
class ZfbTransBankCardTimePage extends StatelessWidget {
  const ZfbTransBankCardTimePage({super.key});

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
              _item('预计2小时内到账', '该行仅00:00-23:59支持预计2小时内到账'),
              Container(
                height: 1,
                margin: const EdgeInsets.only(left: 15),
                color: const Color(0xFFD9DADB),
              ),
              _item('预计明天24点前到账', '该行仅00:00-23:59支持支持预计次日到账'),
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
              child: Text('选择到账时间',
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

  Widget _item(String title, String sub) {
    return Container(
      height: 72,
      padding: const EdgeInsets.all(14),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 17, color: Color(0xFF000001), fontFamily: 'SourceHanSans')),
          const SizedBox(height: 4),
          Text(sub,
              style: const TextStyle(
                  fontSize: 12, color: Color(0xFF878889), fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }
}

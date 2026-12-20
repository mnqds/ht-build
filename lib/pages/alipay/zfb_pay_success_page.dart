import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';

/// 支付成功（zfb_act_pay_success.xml）
class ZfbPaySuccessPage extends StatelessWidget {
  const ZfbPaySuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final extraTop = iosTopExtra(context);
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(RImg.iconAlipayPaySuccessBackBg,
                    fit: BoxFit.fill),
              ),
              Positioned.fill(
                top: extraTop,
                child: Stack(
                  children: [
              Positioned(
                top: 55,
                right: 20,
                child: GestureDetector(
                  onTap: () => Navigator.maybePop(context),
                  child: const Text('完成',
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 60,
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      const SizedBox(height: 62),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(RImg.iconAlipayPaySuccessTipBg,
                              width: 18, height: 18, fit: BoxFit.contain),
                          const SizedBox(width: 3),
                          const Text('支付成功',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(RImg.iconAliMoneySymbol,
                              width: 21, height: 27, fit: BoxFit.contain),
                          const SizedBox(width: 2),
                          const Text('0.00',
                              style: TextStyle(
                                  fontSize: 52,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'AlipayNumber')),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _kv('杭州', '￥0.00'),
                      const SizedBox(height: 8),
                      _kv('交易方式', '花呗'),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        child: Image.asset(RImg.iconAliSuccessfulPayCenterBg2,
                            width: double.infinity, height: 308, fit: BoxFit.fill),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 15,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 205,
                    height: 45,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: const Color(0xFF1576FF), width: 1),
                    ),
                    child: const Text('完成',
                        style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFF1576FF),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 27),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }
}

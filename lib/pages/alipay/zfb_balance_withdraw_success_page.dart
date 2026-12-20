import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';

/// 提现成功（zfb_act_balance_withdraw_success.xml）
class ZfbBalanceWithdrawSuccessPage extends StatelessWidget {
  /// 提现金额（如 100.00）
  final String amount;

  /// 到账银行卡（如 农业银行(9217)）
  final String bank;

  /// 服务费（0.1%，最低 0.10 元）
  final String fee;

  const ZfbBalanceWithdrawSuccessPage({
    super.key,
    this.amount = '0.00',
    this.bank = '--',
    this.fee = '--',
  });

  static const Color _blue = Color(0xFF1777FF);

  @override
  Widget build(BuildContext context) {
    final extraTop = iosTopExtra(context);
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF0F3F8),
          body: Stack(
            children: [
              // 蓝色背景 351dp（从屏幕顶开始，含状态栏区域）
              Container(height: 351 + extraTop, width: double.infinity, color: _blue),
              // 内容
              Column(
                children: [
                  // 图标 marginTop 85（从屏幕顶）
                  SizedBox(height: 85 + extraTop),
                  Image.asset(RImg.iconAliSuccessfulPay,
                      width: 21, height: 21, fit: BoxFit.contain),
                  const SizedBox(height: 10),
                  const Text('提现成功',
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Image.asset(RImg.iconAliMoneySymbol,
                            width: 18, height: 26, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 4), // 图 marginEnd2 + 字 marginStart2
                      Text(amount,
                          style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'AlipayNumber')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _row('到账银行卡', bank, titleBold: true, valueBold: true),
                  const SizedBox(height: 12),
                  _row('提现金额', '¥$amount'),
                  const SizedBox(height: 12),
                  _row('服务费', '¥$fee'),
                  const SizedBox(height: 14),
                  // 底部整图（含进度卡片+红包广告）：满宽 183dp fitXY
                  Image.asset(RImg.iconAliSuccessWithdrawBg,
                      width: double.infinity,
                      height: 183,
                      fit: BoxFit.fill),
                ],
              ),
              // 完成（右上角 marginTop41 marginRight5）
              Positioned(
                top: 41 + extraTop,
                right: 5,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(5),
                    child: Text('完成',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
              // 底部完成按钮：宽178 高42 marginBottom10 居中
              Positioned(
                left: 0,
                right: 0,
                bottom: 10,
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 178,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _blue,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: const Text('完成',
                          style: TextStyle(
                              fontSize: 17,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String title, String value,
      {bool titleBold = false, bool valueBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 23),
      child: Row(
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                      titleBold ? FontWeight.bold : FontWeight.normal,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                      valueBold ? FontWeight.bold : FontWeight.normal,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }
}

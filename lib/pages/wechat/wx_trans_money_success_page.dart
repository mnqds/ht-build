import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';
import '../../res/dark_colors.dart';

/// 微信「转账成功」页（wei_act_trans_money_success.xml，数值按原版截图逐像素实测）
/// 状态栏下 6dp：icon_wechat_pay_succeed 18x18 +「支付成功」15sp bold #1DC160，间距3；
/// tv_title「待{对方展示名}确认收款」15sp #18191A 居中 margin87；
/// 金额行 margin7：icon_money_symbol（顶部内缩1.3）+ 金额 42sp Medium #18191A 顶对齐，固定两位小数；
/// 完成按钮 165x43 圆角12 #F2F2F2，距底 116。
class WxTransMoneySuccessPage extends StatelessWidget {
  final String amount;

  /// 对方展示名（nickName 空则 userName）
  final String peerName;

  const WxTransMoneySuccessPage({
    super.key,
    this.amount = '',
    this.peerName = '',
  });

  /// 成功页金额：固定两位小数（对标原 APK p.toString()，100 → 「100.00」）
  String get _amountFmt {
    final d = double.tryParse(amount) ?? 0;
    return fmtTransMoney(d);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            // ll_top：水平居中，状态栏下 6dp（原版实测图标 18x18 / 文字 15sp / 间距 3）
            const SizedBox(height: 6),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image(
                    image: AssetImage(
                        'assets/img/icon_wechat_pay_succeed.webp'),
                    width: 18,
                    height: 18),
                SizedBox(width: 3),
                Text('支付成功',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1DC160),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            // tv_title：margin87，15sp #ff18191a 居中
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 87),
              alignment: Alignment.center,
              child: Text('待$peerName确认收款',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF18191A),
                      fontFamily: 'SourceHanSans')),
            ),
            const SizedBox(height: 12),
            // 金额：¥ 文字 + 数字 42sp（基线对齐）
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('¥',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF18191A),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: ['SourceHanSans'])),
                const SizedBox(width: 2),
                Text(_amountFmt,
                    style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF18191A),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: ['SourceHanSans'])),
              ],
            ),
            const Spacer(),
            // 完成按钮（tv_finish，点击返回）：165x43 圆角12，距底116
            Padding(
              padding: const EdgeInsets.only(bottom: 116),
              child: Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 165,
                    height: 43,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dc(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('完成',
                        style: TextStyle(
                            fontSize: 15,
                            color: dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

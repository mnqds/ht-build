import 'package:flutter/material.dart';
import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxBottomMenu;
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_balance_withdraw_page.dart';
import 'zfb_bill_create_page.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import 'zfb_xiao_he_bao_page.dart';
import '../../res/secure_assets.dart';

/// 余额（zfb_act_balance.xml）
class ZfbBalancePage extends StatelessWidget {
  const ZfbBalancePage({super.key});

  static const Color _blue = Color(0xFF1578FF);

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            children: [
              const StatusBarSpacer(color: _blue),
              _titleBar(context),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge(
                      [ZfbThemeStore.instance, ZfbBillStore.instance]),
                  builder: (_, __) => SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    child: Stack(
                      children: [
                        // 原 iv_bg：185dp bg_alipay_balance 顶图 fitXY
                        SecureImage.asset(RImg.bgAlipayBalance,
                            width: double.infinity,
                            height: 185,
                            fit: BoxFit.fill),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _moneyCard(context),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                              child: SizedBox(
                                height: 87,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: SecureImage.asset(
                                          RImg.iconAlipayBalanceTabBg,
                                          width: double.infinity,
                                          height: 87,
                                          fit: BoxFit.fill),
                                    ),
                                    // 小荷包入口（第 4 格，x≈204..272dp）
                                    Positioned(
                                      left: 204,
                                      top: 0,
                                      width: 68,
                                      height: 87,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) =>
                                                    const ZfbXiaoHeBaoPage())),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _changeRemind(context),
                            const Padding(
                              padding: EdgeInsets.only(top: 14, bottom: 20),
                              child: Center(
                                child: Text('常见问题',
                                    style: TextStyle(
                                        fontSize: 17,
                                        color: Color(0xFF596F91),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Container(color: _blue),
          // 原 tv_left：startToEndOf img_left + marginLeft6，左对齐非居中
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SecureImage.asset(RImg.iconAlipayTitlebarBackBtnWhite,
                        width: 20, height: 20, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 6),
                const Text('余额',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showWxBottomMenu(context, items: const ['显示隐藏信息提示'],
                  onSelected: (_) => ZfbThemeStore.instance.setBlackFinance(
                      showBalanceTip: !ZfbThemeStore.instance.blackShowBalanceTip)),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: SecureImage.asset(RImg.iconAlipayTitlebarMore1,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moneyCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 18, 10, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // 资金安全有保障（原 ic_balance_safe_tip_bg 10×12 + 文字 + ic_balance_safe_tip_right_bg 5×8）
          Container(
            height: 30,
            color: const Color(0xFFE4EFFF),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SecureImage.asset(RImg.icBalanceSafeTipBg,
                    width: 10, height: 12, fit: BoxFit.contain),
                const SizedBox(width: 4),
                const Text('资金安全有保障',
                    style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF2D81ED),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 3),
                SecureImage.asset(RImg.icBalanceSafeTipRightBg,
                    width: 5, height: 8, fit: BoxFit.contain),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('可用余额(元)',
                  style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF323232),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 4),
              SecureImage.asset(RImg.icEyes, width: 18, height: 12, fit: BoxFit.fill),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showZfbMoneyEdit(context,
                title: '设置余额',
                hint: '请输入余额金额',
                onSure: (fen) =>
                    ZfbThemeStore.instance.setBlackFinance(balance: fen)),
            child: Text(
                ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackBalance),
                style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF323232),
                    fontFamily: 'AlipayNumber')),
          ),
          const SizedBox(height: 22),
          // 提现 / 充值
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11),
            child: Row(
              children: [
                Expanded(
                  child: _btn('提现',
                      bg: Colors.white,
                      fg: const Color(0xFF000000),
                      border: const Color(0xFFE5E5E5),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ZfbBalanceWithdrawPage()))),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _btn('充值',
                      bg: const Color(0xFF027AFF), fg: Colors.white,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const ZfbBillCreatePage(isBalance: true)))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          // 原 line2：#eeeeee marginHorizontal12
          Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: const Color(0xFFEEEEEE)),
          // 提示消息（⋯菜单可隐藏；点击「消息」弹窗编辑）
          if (ZfbThemeStore.instance.blackShowBalanceTip)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final cur = ZfbThemeStore.instance.blackBalanceTip;
                final r = await showZfbEditDialog(context,
                    title: '消息',
                    initial: cur,
                    hint: '请输入提示消息',
                    appendColon: false);
                if (r == null) return;
                ZfbThemeStore.instance.setBlackFinance(balanceTip: r);
              },
              child: Container(
                height: 63,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                child: Row(
                  children: [
                    SecureImage.asset(RImg.iconAlipayBalanceNoticeTipBg,
                        width: 32, height: 32, fit: BoxFit.contain),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        ZfbThemeStore.instance.blackBalanceTip.isEmpty
                            ? '点击领取2元支付红包'
                            : ZfbThemeStore.instance.blackBalanceTip,
                        style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF000000),
                            fontFamily: 'SourceHanSans'),
                      ),
                    ),
                    Container(
                      width: 58,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF027AFF),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text('去看看',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _btn(String text,
      {required Color bg,
      required Color fg,
      Color? border,
      VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: border != null ? Border.all(color: border, width: 1) : null,
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 18, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _changeRemind(BuildContext context) {
    final bills = ZfbBillStore.instance.billsOf(true);
    // 原 backMoney 重算：前 3 条显示该笔交易前余额，第 4 条起固定 "0.00"
    var temp = ZfbThemeStore.instance.blackBalance;
    final backs = <String>[];
    for (var i = 0; i < bills.length; i++) {
      if (i < 3) {
        backs.add(ZfbThemeStore.fmtMoney(temp));
        final b = bills[i];
        if (b.changeType == 1) {
          temp -= b.money;
        } else {
          temp += b.money;
        }
      } else {
        backs.add('0.00');
      }
    }
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 50,
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Text('余额变动提醒',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                const Text('全部',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 7),
                Padding(
                  padding: const EdgeInsets.only(right: 17),
                  child: SecureImage.asset(RImg.icArrowRight,
                      width: 7, height: 9, fit: BoxFit.fill),
                ),
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFEEEEEE)),
          if (bills.isEmpty)
            const SizedBox(height: 40)
          else
            for (var i = 0; i < bills.length; i++)
              _balanceBillRow(context, bills[i], backs[i]),
        ],
      ),
    );
  }

  /// item_zfb_balance_bill.xml：67dp，head 30×30@14，title 13#333@57 top12，
  /// time 12#999@57 bottom12，money 13bold right12 top12（收#FD5300+ 支#333333-），
  /// balance 12#999 right12 bottom12，divider#F0F0F0 left57
  Widget _balanceBillRow(BuildContext context, ZfbBill b, String backText) {
    final income = b.changeType == 1;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => showZfbConfirmDialog(context,
          content: '确认要删除该条账单？',
          sureText: '确定',
          onSure: () => ZfbBillStore.instance
              .removeAt(ZfbBillStore.instance.bills.indexOf(b))),
      child: Container(
        height: 67,
        color: Colors.white,
        child: Stack(
          children: [
            Positioned(
              left: 14,
              top: 18,
              child: b.head.isEmpty
                  ? const SizedBox(width: 30, height: 30)
                  : avatarImage(b.head, width: 30, height: 30),
            ),
            Positioned(
              left: 57,
              right: 12,
              top: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      ZfbBillStore.balanceTitle(b),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${income ? '+' : '-'}${ZfbThemeStore.fmtMoney(b.money)}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: income
                            ? const Color(0xFFFD5300)
                            : const Color(0xFF333333),
                        fontFamily: 'SourceHanSans'),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 57,
              bottom: 12,
              child: Text(
                ZfbBillStore.fmtFull(b.transferTime),
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Text(
                '余额 $backText',
                style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
            const Positioned(
              left: 57,
              right: 0,
              bottom: 0,
              child:
                  Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
            ),
          ],
        ),
      ),
    );
  }
}

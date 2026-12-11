import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showWxEditTextDialog;
import 'wx_bill_list_page.dart';
import 'wx_wallet_detail_history_page.dart';
import 'wx_wallet_through_page.dart';

/// 微信-钱包页（对标 wei_act_wallet.xml + item_wallet.xml）
class WxWalletPage extends StatelessWidget {
  const WxWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            Container(
              color: dc(0xFFEFEFEF),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEFEFEF)),
                  SizedBox(
                    height: 47,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('钱包',
                              style: TextStyle(
                                  fontSize: 15,
                                  color: dc(0xFF333333),
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: ['SourceHanSans'])),
                        ),
                        Positioned(
                          left: 5,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.maybePop(context),
                            child: Container(
                              width: 40,
                              padding:
                                  const EdgeInsets.only(left: 5, right: 10),
                              alignment: Alignment.centerLeft,
                              child: Image.asset(da(RImg.icBack),
                                  height: 18, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 6,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.of(context).push(
                              AppPageRoute(
                                  builder: (_) => const WxBillListPage()),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text('账单',
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: dc(0xFF333333),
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
            Expanded(
              child: ListenableBuilder(
                listenable: WxWalletStore.instance,
                builder: (context, _) {
                  final s = WxWalletStore.instance;
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay0,
                        title: '零钱',
                        bigIcon: true,
                        amount: '¥${_money(s.changeBalance)}',
                        onTap: () => Navigator.of(context).push(
                          AppPageRoute(
                              builder: (_) => const WxChangePage()),
                        ),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay9,
                        title: '经营账户',
                        onTap: () => _todo(context, '经营账户'),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay1,
                        title: '零钱通',
                        bigIcon: true,
                        yieldText: '收益率${s.throughYield.toStringAsFixed(2)}%',
                        amount: '¥${_money(s.throughBalance)}',
                        onTap: () => Navigator.of(context).push(
                          AppPageRoute(
                              builder: (_) => const WxWalletThroughPage()),
                        ),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay2,
                        title: '银行卡',
                        onTap: () => _todo(context, '银行卡'),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay4,
                        title: '亲属卡',
                        onTap: () => _todo(context, '亲属卡'),
                      ),
                      Container(height: 8, color: dc(0xFFEFEFEF)),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay3,
                        title: '支付分',
                        onTap: () => _todo(context, '支付分'),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay8,
                        title: '支付设置',
                        onTap: () => _todo(context, '支付设置'),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay7,
                        title: '身份信息',
                        onTap: () => _todo(context, '身份信息'),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay12,
                        title: '客服中心',
                        showDivider: false,
                        onTap: () => _todo(context, '客服中心'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required String icon,
    required String title,
    String? yieldText,
    String? amount,
    bool showDivider = true,
    bool bigIcon = false,
    required VoidCallback onTap,
  }) {
    final iconWidget = Image.asset(
      icon,
      width: bigIcon ? 20 : 18,
      height: bigIcon ? 20 : 18,
      fit: BoxFit.contain,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        color: dcCard,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Row(
                children: [
                  const SizedBox(width: 15),
                  // 零钱/零钱通图标加大并稍作压暗（bigIcon）
                  bigIcon
                      ? ColorFiltered(
                          colorFilter: const ColorFilter.matrix([
                            0.85, 0, 0, 0, 0, //
                            0, 0.85, 0, 0, 0, //
                            0, 0, 0.85, 0, 0, //
                            0, 0, 0, 1, 0, //
                          ]),
                          child: iconWidget,
                        )
                      : iconWidget,
                  const SizedBox(width: 15),
                  Text(title,
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF222222),
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: ['SourceHanSans'])),
                  if (yieldText != null) ...[
                    const SizedBox(width: 9),
                    Text(yieldText,
                        style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFFFA9E3F),
                            fontWeight: FontWeight.w500,
                            fontFamily: 'WeChatSans',
                            fontFamilyFallback: ['SourceHanSans'])),
                  ],
                  Expanded(child: Container()),
                  if (amount != null) ...[
                    // 余额：对标iOS截图——大一点点、细一点点、颜色浅一点
                    Text(amount,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF333333),
                            fontFamily: 'WeChatSans',
                            fontFamilyFallback: ['SourceHanSans'])),
                    const SizedBox(width: 8),
                  ],
                  Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: Image.asset(RImg.iconArrawRight,
                        width: 6, height: 12, fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
            if (showDivider)
              Positioned(
                left: 35,
                right: 0,
                bottom: 0,
                child: SizedBox(
                    height: 0.5, child: ColoredBox(color: dc(0xFFEDEDED))),
              ),
          ],
        ),
      ),
    );
  }

  String _money(int cents) => (cents / 100).toStringAsFixed(2);

  void _todo(BuildContext context, String t) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

/// 零钱页（对标 wei_act_wallet_detail.xml + WalletDetailActivity）
class WxChangePage extends StatefulWidget {
  const WxChangePage({super.key});

  @override
  State<WxChangePage> createState() => _WxChangePageState();
}

class _WxChangePageState extends State<WxChangePage> {
  int? _toCents(String s) {
    final v = double.tryParse(s);
    if (v == null) return null;
    return (v * 100).round();
  }

  /// 充值（原 WalletDetailActivity$d → withdrawMoneyDialog：balance + amount）
  Future<void> _recharge() async {
    final r = await showWxSaveMoneyDialog(context,
        title: '充值金额', hint: '输入充值金额');
    if (r == null) return;
    final cents = _toCents(r);
    if (r.isEmpty || cents == null || cents <= 0) {
      showAppToast(context, '请输入金额');
      return;
    }
    WxWalletStore.instance.rechargeChange(cents);
  }

  /// 提现（原 WalletDetailActivity$f：减余额）
  Future<void> _withdraw() async {
    final r = await showWxSaveMoneyDialog(context,
        title: '提现金额', hint: '输入提现金额');
    if (r == null) return;
    final cents = _toCents(r);
    if (r.isEmpty || cents == null || cents <= 0) {
      showAppToast(context, '请输入金额');
      return;
    }
    WxWalletStore.instance.withdrawChange(cents);
  }

  /// 点击橙色描述行 → BottomMenuDialog「编辑文字」
  /// （对标 WalletDetailActivity.showWalletActionDialog 约 594-608 行；
  /// 原第二项「开启/关闭冻结状态」本项目无冻结态逻辑，先不实现）
  void _showWalletActionDialog(BuildContext context) {
    showWxBottomMenu(context, items: const ['编辑文字'], onSelected: (i) {
      if (i == 0) _editDescribe(context);
    });
  }

  /// 「编辑文字」→ EditNameDialog「文本内容：」初始值=当前 describe → updateDesc
  /// （对标 showDescriptionEditDialog 约 581-592 行 + updateDesc 约 611-613 行）
  Future<void> _editDescribe(BuildContext context) async {
    final v = await showWxEditTextDialog(
      context,
      title: '文本内容：',
      appendColon: false,
      initial: WxWalletStore.instance.changeDescribe,
      hint: '',
    );
    if (v == null) return;
    WxWalletStore.instance.setChangeDescribe(v);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFF5F5F5),
        body: ListenableBuilder(
          listenable: WxWalletStore.instance,
          builder: (context, _) {
            final cents = WxWalletStore.instance.changeBalance;
            return Column(
              children: [
                StatusBarSpacer(color: dc(0xFFF5F5F5)),
                // rl_title：返回 + 右上「零钱明细」
                SizedBox(
                  height: 50,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 5,
                        top: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.maybePop(context),
                          child: Container(
                            width: 30,
                            height: 50,
                            padding: const EdgeInsets.all(10),
                            alignment: Alignment.center,
                            child: Image.asset(da(RImg.icBack),
                                height: 14, fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(context).push(AppPageRoute(
                              builder: (_) =>
                                  const WxWalletDetailHistoryPage())),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.only(right: 6),
                            child: Text('零钱明细 ',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: dc(0xFF111111),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // iv_pic 48x48 marginTop 46
                const SizedBox(height: 46),
                Image.asset(RImg.iconWechatChange,
                    width: 48, height: 48, fit: BoxFit.contain),
                // tv_money_text 15dip marginTop 35
                const SizedBox(height: 35),
                Text('我的零钱',
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF222222),
                        fontFamily: 'SourceHanSans')),
                // ll_money marginTop 10：¥ 25x43 + 42dip bold
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(da(RImg.iconMoneySymbol),
                        width: 25, height: 43, fit: BoxFit.contain),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text((cents / 100).toStringAsFixed(2),
                          style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: dc(0xFF222222),
                              fontFamily: 'WeChatSans',
                              fontFamilyFallback: ['SourceHanSans'])),
                    ),
                  ],
                ),
                // ll_title marginTop 12（宽 dp_0=MATCH_CONSTRAINT 占满整行、可点）：
                // tv_title 13dp #EDA150（文本 = balance_info.DESCRIBE）+ iv_right 箭头
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showWalletActionDialog(context),
                  child: SizedBox(
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(WxWalletStore.instance.changeDescribe,
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFFEDA150),
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 5),
                        Icon(Icons.chevron_right,
                            size: 12, color: dc(0xFFEDA150)),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                // 充值/提现按钮（原 ic_wallet_detail_button1/2_bg 图片）
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _recharge,
                  child: Image.asset(RImg.icWalletDetailButton1Bg,
                      width: 166, height: 43, fit: BoxFit.fill),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _withdraw,
                    child: Image.asset(da(RImg.icWalletDetailButton2Bg),
                        width: 166, height: 46, fit: BoxFit.fill),
                  ),
                ),
                const SizedBox(height: 76),
                // 底部：常见问题 + 本服务由财付通提供
                Text('常见问题',
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF616F95),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 10),
                Padding(
                  padding: EdgeInsets.only(bottom: 19),
                  child: Text('本服务由财付通提供',
                      style: TextStyle(
                          fontSize: 11,
                          color: dc(0xFFA6A6A6),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

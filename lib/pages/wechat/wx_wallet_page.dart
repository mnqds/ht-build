import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_wallet_store.dart';
import '../../res/app_transitions.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showWxEditTextDialog;
import 'wx_bank_cards_page.dart';
import 'wx_bill_list_page.dart';
import 'wx_identity_information_page.dart';
import 'wx_wallet_detail_history_page.dart';
import 'wx_recharge_withdraw_pages.dart';
import 'wx_wallet_through_page.dart';

/// 微信-钱包（原版星图 MuMu 实测 2026-12-19）：
/// 导航 #EAEAEA 高 71.7，标题 钱包 18sp Medium #191919，右「账单」16sp；
/// 页面 bg #EAEAEA；白底两大组：零钱(¥金额)/经营账户/零钱通(收益率0.90%)/银行卡/亲属卡，
/// 间隔 11.3dp；支付分/支付设置/身份信息/客服中心。行高 52.7dp，图标 22dp（左 15.7），
/// 标题 17sp Medium 起于 50.7dp，分割线左 50.7 #E5E5E5，箭头 17dp #B2B2B2 右 15。
class WxWalletPage extends StatelessWidget {
  const WxWalletPage({super.key});

  String _money(int cents) => (cents / 100).toStringAsFixed(2);

  void _todo(BuildContext context, String t) {
    HapticFeedback.selectionClick();
    showAppToast(context, '$t（模拟）');
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEAEAEA),
        body: Column(
          children: [
            ColoredBox(
              color: dc(0xFFEAEAEA),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEAEAEA)),
                  SizedBox(
                    height: 47.7,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('钱包',
                              style: TextStyle(
                                  fontSize: 18,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: dc(0xFF191919),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.maybePop(context);
                            },
                            child: Container(
                              width: 52,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 16),
                              child: Image.asset(RImg.wxNavBack,
                                  width: 21, height: 21, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).push(AppPageRoute(
                                  builder: (_) => const WxBillListPage()));
                            },
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.only(left: 10, right: 8),
                              child: Text('账单',
                                  style: TextStyle(
                                      fontSize: 15.5,
                                      height: 1.4,
                                      color: dc(0xFF191919),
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
                        amount: '¥${_money(s.changeBalance)}',
                        onTap: () => Navigator.of(context).push(
                            AppPageRoute(builder: (_) => const WxChangePage())),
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
                        yieldText:
                            '收益率${s.throughYield.toStringAsFixed(2)}%',
                        onTap: () => Navigator.of(context).push(AppPageRoute(
                            builder: (_) => const WxWalletThroughPage())),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay2,
                        title: '银行卡',
                        onTap: () => Navigator.of(context).push(AppPageRoute(
                            builder: (_) => const WxBankCardsPage())),
                      ),
                      _row(
                        context,
                        icon: RImg.iconWechatMinePay4,
                        title: '亲属卡',
                        showDivider: false,
                        onTap: () => _todo(context, '亲属卡'),
                      ),
                      Container(height: 11.3, color: dc(0xFFEAEAEA)),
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
                        onTap: () => Navigator.of(context).push(AppPageRoute(
                            builder: (_) => const WxIdentityInformationPage())),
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
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        height: 52.7,
        color: dcCard,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15.7, right: 15),
              child: Row(
                children: [
                  Image.asset(icon,
                      width: 22, height: 22, fit: BoxFit.contain),
                  const SizedBox(width: 13),
                  Text(title,
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF191919),
                          fontFamily: 'SourceHanSans')),
                  if (yieldText != null) ...[
                    const SizedBox(width: 8.7),
                    Text(yieldText,
                        style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFFFA9E3F),
                            fontFamily: 'SourceHanSans')),
                  ],
                  const Spacer(),
                  if (amount != null) ...[
                    Transform.translate(
                      offset: const Offset(0, -3),
                      child: Text(amount,
                          style: TextStyle(
                              fontSize: 15.5,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              color: dc(0xFF191919),
                              fontFamily: 'WeChatSans',
                              fontFamilyFallback: const ['SourceHanSans'])),
                    ),
                    const SizedBox(width: 8.3),
                  ],
                  Icon(Icons.chevron_right,
                      size: 17, color: dc(0xFFB2B2B2)),
                ],
              ),
            ),
            if (showDivider)
              Positioned(
                left: 50.7,
                right: 0,
                bottom: 0,
                child: SizedBox(
                    height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
              ),
          ],
        ),
      ),
    );
  }
}

/// 零钱页（原版星图 MuMu 实测 2026-12-19）：
/// 白底；右上「零钱明细」17sp Medium；黄色圆形 ¥ 图标 52.3dp（top 127.3）；
/// 「我的零钱」17sp Medium；金额 42sp WeChatSans；橙色说明 16.5sp；绿「充值」与
/// 浅灰「提现」按钮 185.3×49.3dp 圆角 4；底部蓝灰「常见问题」+ 灰色「本服务由财付通提供」。
class WxChangePage extends StatefulWidget {
  const WxChangePage({super.key});

  @override
  State<WxChangePage> createState() => _WxChangePageState();
}

class _WxChangePageState extends State<WxChangePage> {
  void _showWalletActionDialog(BuildContext context) {
    showWxBottomMenu(context, items: const ['编辑文字'], onSelected: (i) {
      if (i == 0) _editDescribe(context);
    });
  }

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
        backgroundColor: dcCard,
        body: ListenableBuilder(
          listenable: WxWalletStore.instance,
          builder: (context, _) {
            final cents = WxWalletStore.instance.changeBalance;
            return Column(
              children: [
                StatusBarSpacer(color: dcCard),
                SizedBox(
                  height: 47.7,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.maybePop(context);
                          },
                          child: Container(
                            width: 52,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.only(left: 16),
                            child: Image.asset(RImg.wxNavBack,
                                width: 21, height: 21, fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).push(AppPageRoute(
                                builder: (_) =>
                                    const WxWalletDetailHistoryPage()));
                          },
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.only(right: 14.7),
                            child: Text('零钱明细',
                                style: TextStyle(
                                    fontSize: 16.5,
                                    height: 1.4,
                                    fontWeight: FontWeight.w500,
                                    color: dc(0xFF191919),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 55.6),
                Container(
                  width: 52.3,
                  height: 52.3,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFC818),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text('¥',
                      style: TextStyle(
                          fontSize: 29,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFamily: 'WeChatSans')),
                ),
                const SizedBox(height: 35.4),
                Text('我的零钱',
                    style: TextStyle(
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: dc(0xFF191919),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 15.1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('¥',
                        style: TextStyle(
                            fontSize: 31,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF191919),
                            fontFamily: 'WeChatSans')),
                    const SizedBox(width: 2),
                    Text((cents / 100).toStringAsFixed(2),
                        style: TextStyle(
                            fontSize: 47,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF191919),
                            fontFamily: 'WeChatSans')),
                  ],
                ),
                const SizedBox(height: 14.3),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showWalletActionDialog(context),
                  child: Text(
                      WxWalletStore.instance.changeDescribe.isEmpty
                          ? '转入零钱通，能赚又能花'
                          : WxWalletStore.instance.changeDescribe,
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFFFF9900),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(height: 207.3),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).push(
                        AppPageRoute(builder: (_) => const WxRechargePage()));
                  },
                  child: Container(
                    width: 185.3,
                    height: 49.3,
                    decoration: BoxDecoration(
                      color: dc(0xFF07C160),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    alignment: Alignment.center,
                    child: const Text('充值',
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
                const SizedBox(height: 15.4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(context).push(
                        AppPageRoute(builder: (_) => const WxWithdrawPage()));
                  },
                  child: Container(
                    width: 185.3,
                    height: 49.3,
                    decoration: BoxDecoration(
                      color: dc(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    alignment: Alignment.center,
                    child: Text('提现',
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
                const SizedBox(height: 79.2),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showAppToast(context, '常见问题（模拟）');
                  },
                  child: Text('常见问题',
                      style: TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF576B95),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(height: 8.7),
                Text('本服务由财付通提供',
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: dc(0xFF999999),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 5),
              ],
            );
          },
        ),
      ),
    );
  }
}

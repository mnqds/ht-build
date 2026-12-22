import 'package:flutter/material.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxBottomMenu, showWxTimeSelect;
import '../alipay/zfb_pay_widgets.dart' show showZfbConfirmDialog;
import 'wx_bill_detail_page.dart';
import '../../res/secure_assets.dart';

/// 微信-零钱明细（对标 wei_act_wallet_detail_history.xml + item_wallet_detail_history
/// / item_wallet_detail_history_head + dy0 适配器 + WalletDetailHistoryActivity）
class WxWalletDetailHistoryPage extends StatelessWidget {
  const WxWalletDetailHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            _titleBar(context),
            // 列表
            Expanded(
              child: ListenableBuilder(
                listenable: WxWalletStore.instance,
                builder: (context, _) {
                  final list = WxWalletStore.instance.balanceDetails;
                  if (list.isEmpty) {
                    return Center(
                      child: Text('暂无明细',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFFA5A5A5),
                              fontFamily: 'SourceHanSans')),
                    );
                  }
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: _buildRows(context, list),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 对标 dy0：同 年+月 为一组，每组前插月份头（item_wallet_detail_history_head）
  List<Widget> _buildRows(BuildContext context, List<BalanceDetail> list) {
    final rows = <Widget>[];
    int? curYear, curMonth;
    for (var i = 0; i < list.length; i++) {
      final d = list[i];
      if (curYear != d.time.year || curMonth != d.time.month) {
        curYear = d.time.year;
        curMonth = d.time.month;
        rows.add(_monthHead(d.time));
      }
      rows.add(_item(context, d, i));
    }
    return rows;
  }

  /// 月份头（item_wallet_detail_history_head：h50 / #F7F7F7 / 左右 15）
  Widget _monthHead(DateTime t) {
    return Container(
      height: 50,
      color: dc(0xFFF7F7F7),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          Text('${t.year}年${t.month}月',
              style: TextStyle(
                  fontSize: 17,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          SecureImage.asset(RImg.icBillArrowDown,
              width: 10, height: 7, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, BalanceDetail d, int index) {
    final inMoney = d.changeType == 1;
    final sign = inMoney ? '+' : '-';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _showLongPressMenu(context, d, index),
      onTap: () {
        // 点击打开同笔账单详情（转账/红包入账时明细与账单同刻生成；充值/提现无账单不跳转）
        final b = WxWalletStore.instance.findMatchingBill(d);
        if (b == null) return;
        Navigator.of(context).push(AppPageRoute(
          builder: (_) => WxBillDetailPage(
            type: b.type,
            changeType: b.changeType,
            title: b.type == 1
                ? (b.changeType == 0
                    ? '微信红包-发给${b.title}'
                    : '微信红包-来自${b.title}')
                : (b.changeType == 0
                    ? '转账-转给${b.title}'
                    : '转账-来自${b.title}'),
            moneyCents: b.money,
            peerAvatar: b.peerAvatar,
            transferTime: b.time,
            collectTime: b.time,
          ),
        ));
      },
      child: Container(
        height: 73,
        color: dcCard,
        child: Stack(
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  // 对标 dy0 + 原版截图：转账=对方头像，红包=icon_wechat_pay_detail_top，
                  // 提现/充值=ic_wechat_withdraw_head_tip_bg
                  child: _icon(d),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: Text(d.describe,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          // 金额（对标 dy0：无¥符号；入账 + #FFEFB129，出账 - #333333）
                          Padding(
                            padding: const EdgeInsets.only(left: 5, right: 15),
                            child: Text(
                                '$sign${(d.changeMoney / 100).toStringAsFixed(2)}',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: inMoney
                                        ? const Color(0xFFEFB129)
                                        : dc(0xFF333333),
                                    fontFamily: 'WeChatSans',
                                    fontFamilyFallback: const [
                                      'SourceHanSans'
                                    ])),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      // 时间 + 右侧「零钱余额 X」（tv_time_detail / tv_money_detail）
                      Row(
                        children: [
                          Text(_timeText(d.time),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: dc(0xFFA5A5A5),
                                  fontFamily: 'SourceHanSans')),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.only(right: 15),
                            child: Text(
                                '零钱余额 ${(d.balance / 100).toStringAsFixed(2)}',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: dc(0xFFA5A5A5),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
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

  /// 行图标：转账=对方头像（圆形 44×44），红包=红信封，提现/充值=黄¥
  Widget _icon(BalanceDetail d) {
    if (d.describe.startsWith('转账') && d.peerAvatar != null) {
      return ClipOval(
        child: SecureImage.asset(d.peerAvatar!, width: 44, height: 44,
            fit: BoxFit.cover, errorBuilder: (_, __, ___) =>
                SecureImage.asset(RImg.iconWechatPayDetailTop, width: 44, height: 44,
                    fit: BoxFit.contain)),
      );
    }
    if (d.describe.startsWith('微信红包')) {
      return SecureImage.asset(RImg.iconWechatPayDetailTop, width: 44, height: 44,
          fit: BoxFit.contain);
    }
    return SecureImage.asset(RImg.icWechatWithdrawHeadTipBg, width: 44, height: 44,
        fit: BoxFit.contain);
  }

  /// 长按菜单（对标 WalletDetailActivity$b：BottomMenuDialog「修改时间 / 删除」）
  void _showLongPressMenu(BuildContext context, BalanceDetail d, int index) {
    showWxBottomMenu(context, items: const ['修改时间', '删除'], onSelected: (i) {
      if (i == 0) {
        showWxTimeSelect(context, title: '发送时间', onSelected: (t) {
          WxWalletStore.instance.updateDetailTime(index, t);
        });
      } else {
        showZfbConfirmDialog(context, content: '确认删除该消息吗？', onSure: () {
          WxWalletStore.instance.removeDetailAt(index);
        });
      }
    });
  }

  /// 对标 c0.getStandardTime：MM月dd日 HH:mm
  String _timeText(DateTime t) {
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${p2(t.month)}月${p2(t.day)}日 ${p2(t.hour)}:${p2(t.minute)}';
  }

  Widget _titleBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEFEFEF)),
        SizedBox(
          height: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                child: Text('零钱明细',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ),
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
                    padding: const EdgeInsets.all(2),
                    alignment: Alignment.center,
                    child: SecureImage.asset(RImg.iconWechatClose,
                        fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

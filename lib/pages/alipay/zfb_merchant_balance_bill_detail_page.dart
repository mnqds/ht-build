import 'package:flutter/material.dart';

import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 余额明细详情（原版 星图自媒体 · 商家版，实测 1080×2344 @3x）
/// 当 [billIndex] 非空时，详情跟随 ZfbBillStore 实时刷新，且各字段可点击编辑。
class ZfbMerchantBalanceBillDetailPage extends StatefulWidget {
  final int? billIndex; // 主列表索引（null → 只读 demo）
  final String title;
  final String amount;
  final bool income;
  final String time;
  final String account;
  final String txn;
  final String balance;

  const ZfbMerchantBalanceBillDetailPage({
    super.key,
    this.billIndex,
    required this.title,
    required this.amount,
    required this.income,
    required this.time,
    required this.account,
    required this.txn,
    required this.balance,
  });

  @override
  State<ZfbMerchantBalanceBillDetailPage> createState() =>
      _ZfbMerchantBalanceBillDetailPageState();
}

class _ZfbMerchantBalanceBillDetailPageState
    extends State<ZfbMerchantBalanceBillDetailPage> {
  static const Color _text = Color(0xFF222222);
  static const Color _hint = Color(0xFF999999);
  static const String _font = 'SourceHanSans';

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF2F3F4),
          body: Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top),
              _header(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ListenableBuilder(
                    listenable: ZfbBillStore.instance,
                    builder: (context, _) => _card(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 18, top: 11),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: Size(11, 20),
                    painter: _Chevron(color: _text, left: true, stroke: 1.8),
                  ),
                ),
              ),
            ),
          ),
          const Center(
            child: Text('余额明细详情',
                style: TextStyle(
                    fontSize: 16.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: _text,
                    fontFamily: _font)),
          ),
        ],
      ),
    );
  }

  ZfbBill? _liveBill() {
    final idx = widget.billIndex;
    final store = ZfbBillStore.instance;
    if (idx == null || idx < 0 || idx >= store.bills.length) return null;
    return store.bills[idx];
  }

  /// 主索引 → 过滤后（余额账单）的索引，用于交易号展示保持与列表一致
  int _filteredIndex(int mi) {
    int n = 0;
    final bills = ZfbBillStore.instance.bills;
    for (int i = 0; i < mi && i < bills.length; i++) {
      if (bills[i].isBalance) n++;
    }
    return n;
  }

  /// 该笔交易发生后的余额（倒推，与列表 _balanceRowAt 语义一致）
  int _balanceAfter(int mi) {
    int bal = ZfbThemeStore.instance.blackBalance;
    final bills = ZfbBillStore.instance.bills;
    for (int i = bills.length - 1; i >= mi; i--) {
      final b = bills[i];
      if (!b.isBalance) continue;
      bal -= (b.changeType == 1 ? 1 : -1) * b.money;
    }
    return bal;
  }

  Widget _card(BuildContext context) {
    final bill = _liveBill();
    final editable = bill != null;

    final String titleText;
    final String amountText;
    final bool income;
    final String timeText;
    final String accountText;
    final String txnText;
    final String balanceText;
    if (bill != null) {
      titleText = ZfbBillStore.balanceTitle(bill);
      income = bill.changeType == 1;
      amountText =
          '${income ? '+' : '-'}${ZfbThemeStore.fmtMoney(bill.money)}';
      timeText = ZfbBillStore.fmtFull(bill.transferTime);
      accountText = ZfbBillStore.balanceTitle(bill);
      txnText = ZfbBillStore.txnOf(bill, _filteredIndex(widget.billIndex!) + 1);
      balanceText =
          '¥${ZfbThemeStore.fmtMoney(_balanceAfter(widget.billIndex!)).replaceAll(',', '')}';
    } else {
      titleText = widget.title;
      amountText = widget.amount;
      income = widget.income;
      timeText = widget.time;
      accountText = widget.account;
      txnText = widget.txn;
      balanceText = '¥${widget.balance}';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12.7, 10, 12.7, 20),
      padding: const EdgeInsets.fromLTRB(10, 23.7, 10, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const ZfbYuanCircle(diameter: 35),
          const SizedBox(height: 17.2),
          Text(titleText,
              style: const TextStyle(
                  fontSize: 13.7,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: _text,
                  fontFamily: _font)),
          const SizedBox(height: 9.2),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: editable ? () => _editMoney(bill!) : null,
            child: Text(amountText,
                style: const TextStyle(
                    fontSize: 30.5,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: _text,
                    fontFamily: 'WeChatSans')),
          ),
          const SizedBox(height: 33.3),
          _row('支付时间', timeText,
              onTap: editable ? () => _editTime(bill!) : null),
          _row('交易类型', income ? '收入' : '支出',
              onTap: editable ? () => _editType(bill!) : null),
          _row('对方账户', accountText,
              onTap: editable ? () => _editAccount(bill!) : null),
          _row('交易号', txnText,
              maxLines: 2,
              valueFontSize: 12,
              valueLineHeight: 1.45,
              onTap: editable ? () => _editTxn(bill!) : null),
          _row('余额', balanceText),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {int maxLines = 1,
      VoidCallback? onTap,
      double valueFontSize = 13.5,
      double valueLineHeight = 1.4}) {
    final multi = maxLines > 1;
    Widget valueWidget = Text(value,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontSize: valueFontSize,
            height: valueLineHeight,
            fontWeight: FontWeight.w500,
            color: _text,
            fontFamily: _font));
    if (onTap != null) {
      valueWidget = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: valueWidget,
      );
    }
    return SizedBox(
      height: multi ? 40 : 28,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 102,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    color: _hint,
                    fontFamily: _font)),
          ),
          const SizedBox(width: 8),
          Expanded(child: valueWidget),
        ],
      ),
    );
  }

  // ---------- 编辑动作 ----------

  void _editMoney(ZfbBill bill) {
    showZfbMoneyEdit(
      context,
      title: '金额',
      hint: '请输入金额',
      onSure: (fen) =>
          ZfbBillStore.instance.updateMoney(widget.billIndex!, fen),
    );
  }

  Future<void> _editTime(ZfbBill bill) async {
    final r = await showWxEditTextDialog(
      context,
      title: '修改支付时间',
      hint: '2026-12-12 13:18:37',
      initial: ZfbBillStore.fmtFull(bill.transferTime),
    );
    if (r == null) return;
    final d = DateTime.tryParse(r.trim());
    if (d == null) {
      showAppToast(context, '时间格式有误');
      return;
    }
    ZfbBillStore.instance
        .updateTime(widget.billIndex!, d.millisecondsSinceEpoch);
  }

  void _editType(ZfbBill bill) {
    showWxBottomMenu(
      context,
      items: const ['收入', '支出'],
      onSelected: (i) => ZfbBillStore.instance
          .setChangeType(widget.billIndex!, i == 0 ? 1 : 0),
    );
  }

  Future<void> _editAccount(ZfbBill bill) async {
    final r = await showWxEditTextDialog(
      context,
      title: '修改对方账户',
      hint: '请输入对方账户',
      initial: ZfbBillStore.balanceTitle(bill),
    );
    if (r == null) return;
    ZfbBillStore.instance.updateTitle(widget.billIndex!, r);
  }

  Future<void> _editTxn(ZfbBill bill) async {
    final r = await showWxEditTextDialog(
      context,
      title: '修改交易号',
      hint: '请输入交易号',
      initial: ZfbBillStore.txnOf(bill, _filteredIndex(widget.billIndex!) + 1),
    );
    if (r == null) return;
    ZfbBillStore.instance.updateTxn(widget.billIndex!, r);
  }
}

class _Chevron extends CustomPainter {
  final Color color;
  final bool left;
  final double stroke;
  const _Chevron({required this.color, this.left = false, this.stroke = 1.2});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (left) {
      path.moveTo(size.width * 0.85, 0);
      path.lineTo(size.width * 0.15, size.height / 2);
      path.lineTo(size.width * 0.85, size.height);
    } else {
      path.moveTo(size.width * 0.15, 0);
      path.lineTo(size.width * 0.85, size.height / 2);
      path.lineTo(size.width * 0.15, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Chevron oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.left != left ||
      oldDelegate.stroke != stroke;
}

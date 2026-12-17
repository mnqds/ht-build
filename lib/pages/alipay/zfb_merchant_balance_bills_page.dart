import 'package:flutter/material.dart';

import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'zfb_merchant_balance_bill_detail_page.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 余额变动明细（原版 星图自媒体 · 商家版「全部」账单列表，实测 1080×2344 @3x）
/// 顶部标题 + 全部/支出/收入 分段 + 月份头 + 白卡明细（行点击进详情）
class ZfbMerchantBalanceBillsPage extends StatefulWidget {
  const ZfbMerchantBalanceBillsPage({super.key});

  @override
  State<ZfbMerchantBalanceBillsPage> createState() =>
      _ZfbMerchantBalanceBillsPageState();
}

class _ZfbMerchantBalanceBillsPageState
    extends State<ZfbMerchantBalanceBillsPage> {
  static const Color _text = Color(0xFF222222);
  static const Color _hint = Color(0xFF999999);
  static const Color _blue = Color(0xFF1677FF);
  static const Color _orange = Color(0xFFFE6010);
  static const String _font = 'SourceHanSans';
  static const String _num = 'WeChatSans';

  int _tab = 0;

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
              _tabs(),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge(
                      [ZfbThemeStore.instance, ZfbBillStore.instance]),
                  builder: (_, __) {
                    final rows = _filteredRows();
                    final groups = <String, List<_RowData>>{};
                    for (final r in rows) {
                      groups.putIfAbsent(r.month, () => []).add(r);
                    }
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        children: [
                          for (final entry in groups.entries) ...[
                            _monthHead(entry.key),
                            _card(entry.value),
                          ],
                          if (groups.isEmpty) const SizedBox(height: 200),
                        ],
                      ),
                    );
                  },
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
            child: Text('余额变动明细',
                style: TextStyle(
                    fontSize: 16.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: _text,
                    fontFamily: _font)),
          ),
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '开发中'),
                child: Row(
                  children: const [
                    Icon(Icons.headset_mic_outlined, size: 14, color: _text),
                    SizedBox(width: 3),
                    Text('我的客服',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            color: _text,
                            fontFamily: _font)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    return SizedBox(
      height: 38.7,
      child: Row(
        children: [
          _tabItem('全部', 0),
          _tabItem('支出', 1),
          _tabItem('收入', 2),
        ],
      ),
    );
  }

  Widget _tabItem(String label, int index) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = index),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Center(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 14.5,
                      height: 1.2,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? _blue : _text,
                      fontFamily: _font)),
            ),
            if (active)
              Container(
                width: 20,
                height: 3,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _monthHead(String month) {
    final m = month.contains('-') ? month.split('-').last : month;
    return Container(
      height: 53,
      padding: const EdgeInsets.only(left: 22),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text(m,
              style: const TextStyle(
                  fontSize: 21,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: _text,
                  fontFamily: 'WeChatSans')),
          const SizedBox(width: 1),
          const Text('月',
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.2,
                  color: _text,
                  fontFamily: _font)),
          const SizedBox(width: 2),
          const CustomPaint(
            size: Size(8, 5),
            painter:
                _Chevron(color: Color(0xFF999999), down: true, stroke: 1.1),
          ),
        ],
      ),
    );
  }

  Widget _card(List<_RowData> rows) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.push(
                  context,
                  ZfbSlideRoute(
                      builder: (_) => ZfbMerchantBalanceBillDetailPage(
                            billIndex: rows[i].masterIndex,
                            title: rows[i].title,
                            amount: rows[i].amount,
                            income: rows[i].income,
                            time: rows[i].time,
                            account: rows[i].title,
                            txn: rows[i].txn,
                            balance: rows[i].balance,
                          ))),
              onLongPress: rows[i].masterIndex != null
                  ? () => _deleteRow(rows[i].masterIndex!)
                  : null,
              child: SizedBox(height: 63.7, child: _rowView(rows[i])),
            ),
            if (i != rows.length - 1)
              Container(height: 0.67, color: const Color(0xFFF0F0F0)),
          ],
        ],
      ),
    );
  }

  Widget _rowView(_RowData r) {
    return Row(
      children: [
        r.head.isEmpty
            ? const ZfbYuanCircle(diameter: 26)
            : ClipOval(
                child: avatarImage(r.head, width: 28, height: 28),
              ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title,
                  style: const TextStyle(
                      fontSize: 14.5,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      color: _text,
                      fontFamily: _font)),
              const SizedBox(height: 5),
              Text(r.time,
                  style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.2,
                      color: _hint,
                      fontFamily: _font)),
            ],
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(r.amount,
                style: TextStyle(
                    fontSize: 16.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: r.income ? _orange : _text,
                    fontFamily: _num)),
            const SizedBox(height: 5),
            Text('余额 ${r.balance}元',
                style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.2,
                    color: _hint,
                    fontFamily: _font)),
          ],
        ),
      ],
    );
  }

  List<_RowData> _filteredRows() {
    final rows = _allRows();
    if (_tab == 1) return rows.where((r) => !r.income).toList();
    if (_tab == 2) return rows.where((r) => r.income).toList();
    return rows;
  }

  List<_RowData> _allRows() {
    final entries = ZfbBillStore.instance.bills
        .asMap()
        .entries
        .where((e) => e.value.isBalance)
        .toList();
    if (entries.isEmpty) return _demoRows();
    final bills = entries.map((e) => e.value).toList();

    // 与余额页一致：前 3 条按当前余额倒推该笔交易前余额
    var temp = ZfbThemeStore.instance.blackBalance;
    final backs = <String>[];
    for (var i = 0; i < bills.length; i++) {
      if (i < 3) {
        backs.add(ZfbThemeStore.fmtMoney(temp).replaceAll(',', ''));
        final b = bills[i];
        temp += b.changeType == 1 ? -b.money : b.money;
      } else {
        backs.add('0.00');
      }
    }
    return [
      for (var i = 0; i < bills.length; i++)
        _RowData(
          title: ZfbBillStore.balanceTitle(bills[i]),
          time: ZfbBillStore.fmtFull(bills[i].transferTime),
          amount:
              '${bills[i].changeType == 1 ? '+' : '-'}${ZfbThemeStore.fmtMoney(bills[i].money)}',
          balance: backs[i],
          income: bills[i].changeType == 1,
          head: bills[i].head,
          txn: _txnOf(bills[i].transferTime, i),
          month: _monthOf(bills[i].transferTime),
          masterIndex: entries[i].key,
        ),
    ];
  }

  void _deleteRow(int masterIndex) {
    showWxBottomMenu(
      context,
      items: const ['删除该条明细'],
      onSelected: (idx) {
        if (idx != 0) return;
        ZfbBillStore.instance.removeAt(masterIndex);
        showAppToast(context, '已删除');
      },
    );
  }

  /// 原版示例数据（无真实账单时，与截图一致）
  List<_RowData> _demoRows() {
    return const [
      _RowData(
        title: '发红包-退款',
        time: '2026-12-12 13:18:37',
        amount: '+158.00',
        balance: '1234555.89',
        income: true,
        head: '',
        txn: '20261212200040011359991984045799',
        month: '2026-12',
      ),
      _RowData(
        title: '转账收款-TestBZ',
        time: '2026-12-11 13:24:52',
        amount: '+88.00',
        balance: '1234397.89',
        income: true,
        head: RImg.rrAvatarFriend,
        txn: '20261211200040011359991984045799',
        month: '2026-12',
      ),
      _RowData(
        title: '发红包',
        time: '2026-12-11 13:18:37',
        amount: '-158.00',
        balance: '1234309.89',
        income: false,
        head: '',
        txn: '20261211200040011359991984045666',
        month: '2026-12',
      ),
      _RowData(
        title: '转账-TestBZ',
        time: '2026-12-11 01:36:09',
        amount: '-100.00',
        balance: '1234467.89',
        income: false,
        head: RImg.rrAvatarFriend,
        txn: '20261211200040011359991984045123',
        month: '2026-12',
      ),
    ];
  }

  static String _monthOf(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}';
  }

  static String _txnOf(int ms, int index) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final ymd =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return '${ymd}20004001135999198404${(5799 + index).toString().padLeft(4, '0')}';
  }
}

class _RowData {
  final String title;
  final String time;
  final String amount;
  final String balance;
  final bool income;
  final String head;
  final String txn;
  final String month;
  final int? masterIndex; // 主列表索引；demo 行为 null（不可编辑/删除）

  const _RowData({
    required this.title,
    required this.time,
    required this.amount,
    required this.balance,
    required this.income,
    required this.head,
    required this.txn,
    required this.month,
    this.masterIndex,
  });
}

class _Chevron extends CustomPainter {
  final Color color;
  final bool left;
  final bool down;
  final double stroke;
  const _Chevron({
    required this.color,
    this.left = false,
    this.down = false,
    this.stroke = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (down) {
      path.moveTo(0, size.height * 0.15);
      path.lineTo(size.width / 2, size.height * 0.85);
      path.lineTo(size.width, size.height * 0.15);
    } else if (left) {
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
      oldDelegate.down != down ||
      oldDelegate.stroke != stroke;
}

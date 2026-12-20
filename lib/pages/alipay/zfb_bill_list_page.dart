import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_bill_detail_page.dart';
import 'zfb_bill_edit_page.dart';
import 'zfb_scale.dart';

// ===========================================================================
// 账单数据（取自星图原版 1080×2344 实机截图）
// ===========================================================================

class _Tx {
  final String icon;
  final String title;
  final String category;
  final String time;
  final String amount;
  final bool income;
  final int billIndex;
  final String? status;
  const _Tx(this.icon, this.title, this.category, this.time, this.amount,
      this.income, this.billIndex,
      [this.status]);
}

class _MonthGroup {
  final String key;
  final String month;
  final String expense;
  final String income;
  final String saved;
  final List<_Tx> rows;
  const _MonthGroup(
      this.key, this.month, this.expense, this.income, this.saved, this.rows);
}

// 原版 9 月统计还包含未在列表中展开的历史收入；保留基数，修改时照常累加差额。
const Map<String, int> _incomeOffsetFen = {'2026-9': 888888};

String _billIcon(ZfbBill b) {
  final title = b.customTitle;
  if (title.startsWith('转账-林晓楠')) return 'ali_bl_avatar_lin.png';
  if (b.payNote == '生活服务') return 'ali_bl_icon_phone.png';
  if (b.payNote == '餐饮美食') return 'ali_bl_icon_food.png';
  if (b.payNote == '退款') return 'ali_bl_icon_refund.png';
  if (b.type == 1) {
    return b.changeType == 1
        ? 'ali_bl_icon_rp_green.png'
        : 'ali_bl_icon_rp_orange.png';
  }
  return b.changeType == 1
      ? 'ali_bl_avatar_testbz.png'
      : 'ali_bl_avatar_testbz2.png';
}

String? _billStatus(ZfbBill b) {
  final t = b.customTitle;
  if (b.tradeStatus.isNotEmpty) {
    return b.tradeStatus == '交易成功' ? null : b.tradeStatus;
  }
  if (t.startsWith('发红包-退款') || t.startsWith('退款-商品售后') || b.payNote == '退款') {
    return '退款成功';
  }
  if (t.startsWith('红包-发给')) return '已退款';
  if (t.startsWith('Xingu/')) return '等待确认收货';
  return null;
}

bool _matchBillFilter(ZfbBill b, String filter) {
  if (filter == '全部') return true;
  final t = billListTitleText(b);
  final st = _billStatus(b);
  switch (filter) {
    case '支出':
      return b.changeType != 1;
    case '转账':
      return t.contains('转账');
    case '退款':
      return t.contains('退款') || (st != null && st.contains('退款'));
    case '订单':
      return t.startsWith('Xingu') ||
          t.contains('订单') ||
          (st != null && st.contains('收货'));
  }
  return true;
}

List<_MonthGroup> _buildBillGroups(
    {String filter = '全部', String? monthOnly, String keyword = ''}) {
  final bills = ZfbBillStore.instance.bills;
  final kw = keyword.trim();
  final entries = <MapEntry<int, ZfbBill>>[
    for (int i = 0; i < bills.length; i++)
      if (_matchBillFilter(bills[i], filter) &&
          (kw.isEmpty ||
              billListTitleText(bills[i]).contains(kw) ||
              billListSubtitleText(bills[i]).contains(kw) ||
              ZfbThemeStore.fmtMoney(bills[i].money).contains(kw)))
        MapEntry(i, bills[i]),
  ]..sort((a, b) => b.value.transferTime.compareTo(a.value.transferTime));
  final byMonth = <String, List<MapEntry<int, ZfbBill>>>{};
  for (final e in entries) {
    final d = DateTime.fromMillisecondsSinceEpoch(e.value.transferTime);
    byMonth.putIfAbsent('${d.year}-${d.month}', () => []).add(e);
  }
  final full = filter == '全部' && kw.isEmpty;
  final result = <_MonthGroup>[];
  for (final entry in byMonth.entries) {
    var expense = 0;
    var income = 0;
    final rows = <_Tx>[];
    for (final e in entry.value) {
      final b = e.value;
      if (b.includeInStats) {
        if (b.changeType == 1) {
          income += b.money;
        } else {
          expense += b.money;
        }
      }
      rows.add(_Tx(
        _billIcon(b),
        billListTitleText(b),
        billListSubtitleText(b),
        ZfbBillStore.fmtListTime(b.transferTime),
        '${b.changeType == 1 ? '+' : '-'}${ZfbThemeStore.fmtMoney(b.money)}',
        b.changeType == 1,
        e.key,
        _billStatus(b),
      ));
    }
    if (rows.isEmpty) continue;
    if (monthOnly != null && monthOnly != entry.key) continue;
    if (full) income += _incomeOffsetFen[entry.key] ?? 0;
    final first = DateTime.fromMillisecondsSinceEpoch(
        entry.value.first.value.transferTime);
    final store = ZfbBillStore.instance;
    final expOv = full ? store.monthExpense[entry.key] : null;
    final incOv = full ? store.monthIncome[entry.key] : null;
    final savedOv = full ? (store.monthSaved[entry.key] ?? 0) : 0;
    result.add(_MonthGroup(
      entry.key,
      '${first.year}年${first.month}月',
      ZfbThemeStore.fmtMoney(expOv ?? expense),
      ZfbThemeStore.fmtMoney(incOv ?? income),
      ZfbThemeStore.fmtMoney(savedOv),
      rows,
    ));
  }
  return result;
}

class _MonthHeaderDelegate extends SliverPersistentHeaderDelegate {
  _MonthHeaderDelegate({required this.child, required this.extent});
  final Widget child;
  final double extent;

  @override
  double get minExtent => extent;
  @override
  double get maxExtent => extent;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_MonthHeaderDelegate oldDelegate) =>
      oldDelegate.child != child || oldDelegate.extent != extent;
}

// ===========================================================================
// 账单列表页
// ===========================================================================

class ZfbBillListPage extends StatefulWidget {
  const ZfbBillListPage({super.key});

  static int? _parseFen(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    final v = double.tryParse(t.replaceAll(',', ''));
    if (v == null || !v.isFinite || v < 0) return null;
    return (v * 100).round();
  }

  @override
  State<ZfbBillListPage> createState() => _ZfbBillListPageState();
}

class _ZfbBillListPageState extends State<ZfbBillListPage> {
  static const _img = 'assets/img/';
  static const _pageBg = Color(0xFFF5F5F5);
  static const _chips = ['全部', '支出', '转账', '退款', '订单'];

  String _filter = '全部';
  String? _selectedMonth;
  String _keyword = '';

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    double D(num v) => v * w / 1080;
    // 安全区高于模拟器状态栏(24dp)时，顶部固定头部整体下移（1080 设计像素）
    final extraTop = ((MediaQuery.paddingOf(context).top - 24.0) * 1080 / w)
        .clamp(0.0, 999.0);
    // 底部安全区（iOS 横条）抬高悬浮胶囊，避免贴住 Home Indicator
    final safeBottomPx =
        (MediaQuery.paddingOf(context).bottom * 1080 / w).clamp(0.0, 999.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _pageBg,
      ),
      child: Scaffold(
        backgroundColor: _pageBg,
        body: Stack(
          children: [
            // 月份头吸顶于筛选行下方，卡片在其下滚动。
            Positioned(
              left: 0,
              right: 0,
              top: D(370 + extraTop),
              bottom: 0,
              child: ListenableBuilder(
                listenable: ZfbBillStore.instance,
                builder: (context, _) {
                  final groups = _buildBillGroups(
                      filter: _filter,
                      monthOnly: _selectedMonth,
                      keyword: _keyword);
                  return CustomScrollView(
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      for (int i = 0; i < groups.length; i++) ...[
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _MonthHeaderDelegate(
                            extent: D(135),
                            child: _monthHeader(context, D, groups[i]),
                          ),
                        ),
                        SliverToBoxAdapter(child: _card(context, D, groups[i])),
                        if (i < groups.length - 1)
                          SliverToBoxAdapter(
                            child: SizedBox(height: D(76)),
                          ),
                      ],
                      SliverToBoxAdapter(
                        child: Column(
                          children: [
                            SizedBox(height: D(70)),
                            Center(
                              child: Text(
                                groups.isEmpty ? '暂无相关账单' : '没有更多了',
                                style: TextStyle(
                                  fontSize: D(36),
                                  height: 1,
                                  color: const Color(0xFFB0B0B0),
                                  fontFamily: 'SourceHanSans',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            SizedBox(height: D(260)),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // 固定头部
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: D(308 + extraTop),
              child: Padding(
                padding: EdgeInsets.only(top: D(extraTop)),
                child: _header(context, D),
              ),
            ),
            // 底部「列表 | 分析」浮动胶囊
            Positioned(
              left: D(250),
              top: D(2172 - safeBottomPx),
              width: D(582),
              height: D(148),
              child: _tabCapsule(context, D),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ 头部
  Widget _header(BuildContext context, double Function(double) d) {
    return Container(
      color: _pageBg,
      child: Stack(
        children: [
          // 返回
          Positioned(
            left: d(36),
            top: d(92),
            width: d(72),
            height: d(80),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Center(
                child: CustomPaint(
                  size: Size(d(34), d(62)),
                  painter: _ChevronPainter(
                    color: const Color(0xFF333333),
                    stroke: d(6),
                  ),
                ),
              ),
            ),
          ),
          // 搜索框
          Positioned(
            left: d(126),
            top: d(80),
            width: d(342),
            height: d(100),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showSearchSheet(context),
              child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(d(50)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: d(16),
                    top: d(21),
                    width: d(58),
                    height: d(58),
                    child: CustomPaint(
                      painter: _SearchPainter(
                        color: const Color(0xFF9A9A9A),
                        stroke: d(5),
                      ),
                    ),
                  ),
                  Positioned(
                    left: d(87),
                    top: d(30),
                    child: Text(
                      '搜索交易…',
                      style: TextStyle(
                        fontSize: d(40),
                        height: 1,
                        color: const Color(0xFF999999),
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
          // 贴纸提醒胶囊
          Positioned(
            left: d(484),
            top: d(82),
            width: d(425),
            height: d(99),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '暂无待领取贴纸'),
              child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFD8F5FD),
                borderRadius: BorderRadius.circular(d(50)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: d(4),
                    top: d(2),
                    width: d(108),
                    height: d(94),
                    child: Image.asset(
                      '${_img}ali_bl_sticker_head.png',
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                    ),
                  ),
                  Positioned(
                    left: d(113),
                    top: d(32),
                    child: Text(
                      '你有贴纸待领取',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: d(36),
                        height: 1,
                        letterSpacing: d(-1.3),
                        color: const Color(0xFF333333),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Positioned(
                    right: d(34),
                    top: d(37),
                    child: Transform.flip(
                      flipX: true,
                      child: CustomPaint(
                        size: Size(d(14), d(24)),
                        painter: _ChevronPainter(
                          color: const Color(0xFF6B7A85),
                          stroke: d(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
          // 更多
          Positioned(
            left: d(920),
            top: d(80),
            width: d(140),
            height: d(100),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showMoreSheet(context),
              child: Center(
                child: CustomPaint(
                  size: Size(d(60), d(13)),
                  painter: _DotsPainter(color: const Color(0xFF333333)),
                ),
              ),
            ),
          ),
          // 筛选行（横向裁切 + 右侧「筛选」）
          Positioned(
            left: 0,
            top: d(214),
            width: d(850),
            height: d(94),
            child: ClipRect(
              child: Stack(
                children: [
                  for (int i = 0; i < 5; i++)
                    Positioned(
                      left: d(36 + i * 186.0),
                      top: 0,
                      width: d(156),
                      height: d(94),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _filter = _chips[i]),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(d(47)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _chips[i],
                            style: TextStyle(
                              fontSize: d(40),
                              height: 1,
                              fontFamily: 'SourceHanSans',
                              color: _filter == _chips[i]
                                  ? const Color(0xFF1677FF)
                                  : const Color(0xFF333333),
                              fontWeight: _filter == _chips[i]
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: d(206),
            width: d(250),
            height: d(110),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showTypeSheet(context),
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: d(55)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '筛选',
                        style: TextStyle(
                          fontSize: d(40),
                          height: 1,
                          color: const Color(0xFF666666),
                          fontFamily: 'SourceHanSans',
                        ),
                      ),
                      SizedBox(width: d(18)),
                      CustomPaint(
                        size: Size(d(30), d(30)),
                        painter: _TrianglePainter(color: const Color(0xFF333333)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------- 月份分组（头部+卡片）
  static int? _parseFen(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    final v = double.tryParse(t.replaceAll(',', ''));
    if (v == null || !v.isFinite || v < 0) return null;
    return (v * 100).round();
  }

  Future<void> _editMonthStat(BuildContext context, String monthKey,
      String label, int? overrideFen) async {
    final monthNo = monthKey.split('-').last;
    final isExpense = label == '支出';
    final initial =
        overrideFen == null ? '' : (overrideFen / 100).toStringAsFixed(2);
    final r = await showZfbEditDialog(
      context,
      title: isExpense ? '修改$monthNo月支出' : '修改$monthNo月收入',
      hint: '留空则按账单自动统计',
      initial: initial,
      numeric: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      confirmValidator: (t) {
        final s = t.trim();
        if (s.isEmpty) return true;
        return _parseFen(s) != null;
      },
    );
    if (r == null) return;
    final fen = _parseFen(r);
    if (isExpense) {
      ZfbBillStore.instance.setMonthExpense(monthKey, fen);
    } else {
      ZfbBillStore.instance.setMonthIncome(monthKey, fen);
    }
  }

  Future<void> _editMonthSaved(
      BuildContext context, String monthKey, int curFen) async {
    final initial = curFen == 0 ? '' : (curFen / 100).toStringAsFixed(2);
    final r = await showZfbEditDialog(
      context,
      title: '修改本月已省',
      hint: '例如 12.50，留空为 0.00',
      initial: initial,
      numeric: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      confirmValidator: (t) {
        final s = t.trim();
        if (s.isEmpty) return true;
        return _parseFen(s) != null;
      },
    );
    if (r == null) return;
    ZfbBillStore.instance.setMonthSaved(monthKey, _parseFen(r) ?? 0);
  }

  // ---------------------------------------------------------- 筛选类型操作表
  void _showTypeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        double D(num v) => v * w / 1080;
        void pop() => Navigator.of(ctx).pop();
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(D(36))),
          ),
          padding: EdgeInsets.only(bottom: D(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: D(42)),
              Text(
                '选择账单类型',
                style: TextStyle(
                  fontSize: D(34),
                  height: 1,
                  color: const Color(0xFF9A9EA6),
                  fontFamily: 'SourceHanSans',
                ),
              ),
              SizedBox(height: D(28)),
              Divider(height: D(1), color: const Color(0xFFF0F0F0)),
              for (final label in _chips)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    pop();
                    setState(() => _filter = label);
                  },
                  child: Column(
                    children: [
                      SizedBox(
                        height: D(148),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: D(44),
                              height: 1,
                              fontWeight: FontWeight.w600,
                              color: _filter == label
                                  ? const Color(0xFF1677FF)
                                  : const Color(0xFF1A1A1A),
                              fontFamily: 'SourceHanSans',
                            ),
                          ),
                        ),
                      ),
                      Divider(height: D(1), color: const Color(0xFFF0F0F0)),
                    ],
                  ),
                ),
              SizedBox(height: D(30)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: pop,
                child: SizedBox(
                  height: D(130),
                  child: Center(
                    child: Text(
                      '取消',
                      style: TextStyle(
                        fontSize: D(44),
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1A1A),
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------- 月份选择面板
  void _showMonthPicker(BuildContext context) {
    final now = DateTime.now();
    int selYear = now.year;
    int selMonth = now.month;
    if (_selectedMonth != null) {
      final parts = _selectedMonth!.split('-');
      if (parts.length == 2) {
        selYear = int.tryParse(parts[0]) ?? selYear;
        selMonth = int.tryParse(parts[1]) ?? selMonth;
      }
    }
    final years = [for (int y = 2020; y <= 2032; y++) y];
    final months = [for (int m = 1; m <= 12; m++) m];
    int yIdx = years.indexOf(selYear).clamp(0, years.length - 1);
    int mIdx = (selMonth - 1).clamp(0, 11);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        double D(num v) => v * w / 1080;
        final safeBottom = MediaQuery.paddingOf(ctx).bottom;
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final yearCtrl = FixedExtentScrollController(initialItem: yIdx);
            final monthCtrl = FixedExtentScrollController(initialItem: mIdx);
            Widget wheel({
              required List<int> items,
              required FixedExtentScrollController ctrl,
              required ValueChanged<int> onChanged,
            }) {
              return Expanded(
                child: ListWheelScrollView.useDelegate(
                  controller: ctrl,
                  itemExtent: D(110),
                  diameterRatio: 1.7,
                  perspective: 0.003,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: onChanged,
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: items.length,
                    builder: (_, i) => Center(
                      child: Text(
                        '${items[i]}',
                        style: TextStyle(
                          fontSize: D(46),
                          height: 1,
                          color: const Color(0xFF333333),
                          fontFamily: 'SourceHanSans',
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            return Container(
              height: D(1130) + safeBottom,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(D(34))),
              ),
              padding: EdgeInsets.only(bottom: safeBottom),
              child: Column(
                children: [
                  SizedBox(height: D(44)),
                  SizedBox(
                    height: D(74),
                    child: Stack(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '月份选择',
                                  style: TextStyle(
                                    fontSize: D(36),
                                    height: 1,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1A1A1A),
                                  ),
                                ),
                                SizedBox(height: D(16)),
                                Container(
                                  width: D(152),
                                  height: D(5),
                                  color: const Color(0xFF1677FF),
                                ),
                              ],
                            ),
                            SizedBox(width: D(56)),
                            Padding(
                              padding: EdgeInsets.only(bottom: D(21)),
                              child: Text(
                                '自定义时间',
                                style: TextStyle(
                                  fontSize: D(36),
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          right: D(28),
                          top: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.of(ctx).pop(),
                            child: Icon(Icons.close,
                                size: D(46), color: const Color(0xFF999999)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: D(1), color: const Color(0xFFF0F0F0)),
                  SizedBox(
                    height: D(620),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // 选中行浅灰高亮
                        IgnorePointer(
                          child: Row(
                            children: [
                              SizedBox(width: D(18)),
                              Expanded(
                                child: Container(
                                  height: D(94),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(D(8)),
                                  ),
                                ),
                              ),
                              SizedBox(width: D(18)),
                              Expanded(
                                child: Container(
                                  height: D(94),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(D(8)),
                                  ),
                                ),
                              ),
                              SizedBox(width: D(18)),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            SizedBox(width: D(18)),
                            wheel(
                              items: years,
                              ctrl: yearCtrl,
                              onChanged: (i) => selYear = years[i],
                            ),
                            SizedBox(width: D(36)),
                            wheel(
                              items: months,
                              ctrl: monthCtrl,
                              onChanged: (i) => selMonth = months[i],
                            ),
                            SizedBox(width: D(18)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: D(34)),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.of(ctx).pop();
                        setState(() {
                          _filter = '全部';
                          _keyword = '';
                          _selectedMonth = '$selYear-$selMonth';
                        });
                      },
                      child: Container(
                        height: D(104),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1677FF),
                          borderRadius: BorderRadius.circular(D(6)),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '确定',
                          style: TextStyle(
                            fontSize: D(40),
                            height: 1,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: D(36)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _selectedMonth = null;
                        _filter = '全部';
                        _keyword = '';
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: D(40), vertical: D(10)),
                      child: Text(
                        '查看全部账单',
                        style: TextStyle(
                          fontSize: D(38),
                          height: 1,
                          color: const Color(0xFF1677FF),
                          fontFamily: 'SourceHanSans',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: D(20)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ---------------------------------------------------------- 搜索交易
  void _showSearchSheet(BuildContext context) {
    final ctrl = TextEditingController(text: _keyword);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        double D(num v) => v * w / 1080;
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(D(34))),
            ),
            padding: EdgeInsets.fromLTRB(D(34), D(40), D(34), D(40)),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: D(92),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(D(46)),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: D(30)),
                    alignment: Alignment.center,
                    child: TextField(
                      controller: ctrl,
                      autofocus: true,
                      style: TextStyle(fontSize: D(38), height: 1.2),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: '搜索交易对象、金额',
                        hintStyle: TextStyle(
                            fontSize: D(38), color: const Color(0xFF9A9A9A)),
                      ),
                      onSubmitted: (v) {
                        Navigator.of(ctx).pop();
                        setState(() {
                          _keyword = v.trim();
                          _selectedMonth = null;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(width: D(22)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      _keyword = ctrl.text.trim();
                      _selectedMonth = null;
                    });
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: D(20)),
                    child: Text(
                      '搜索',
                      style: TextStyle(
                        fontSize: D(40),
                        height: 1,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1677FF),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------- 更多
  void _showMoreSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        double D(num v) => v * w / 1080;
        void pop() => Navigator.of(ctx).pop();
        const items = ['账单分类管理', '开具交易流水证明', '导出账单'];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(D(36))),
          ),
          padding: EdgeInsets.only(bottom: D(30)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: D(28)),
              for (final label in items)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    pop();
                    showAppToast(context, '$label暂未开放');
                  },
                  child: Column(
                    children: [
                      SizedBox(
                        height: D(130),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: D(42),
                              height: 1,
                              color: const Color(0xFF1A1A1A),
                              fontFamily: 'SourceHanSans',
                            ),
                          ),
                        ),
                      ),
                      Divider(height: D(1), color: const Color(0xFFF0F0F0)),
                    ],
                  ),
                ),
              SizedBox(height: D(26)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: pop,
                child: SizedBox(
                  height: D(124),
                  child: Center(
                    child: Text(
                      '取消',
                      style: TextStyle(
                        fontSize: D(42),
                        height: 1,
                        color: const Color(0xFF1A1A1A),
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _monthHeader(
      BuildContext context, double Function(double) d, _MonthGroup g) {
    final store = ZfbBillStore.instance;
    return ColoredBox(
      color: _pageBg,
      child: SizedBox(
        height: d(135),
        child: Stack(
          children: [
            Positioned(
              right: d(40),
              top: d(2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _statLine(context, d, '支出', g.expense,
                      monthKey: g.key,
                      overrideFen: store.monthExpense[g.key]),
                  SizedBox(height: d(7)),
                  _statLine(context, d, '收入', g.income,
                      saved: g.saved,
                      savedFen: store.monthSaved[g.key] ?? 0,
                      monthKey: g.key,
                      overrideFen: store.monthIncome[g.key]),
                ],
              ),
            ),
            Positioned(
              left: d(36),
              top: d(20),
              height: d(90),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showMonthPicker(context),
                child: Padding(
                  padding: EdgeInsets.only(top: d(20)),
                  child: Row(
                    children: [
                      Text(
                        g.month,
                        style: TextStyle(
                          fontSize: d(51),
                          height: 1,
                          color: const Color(0xFF222222),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: d(14)),
                      CustomPaint(
                        size: Size(d(26), d(18)),
                        painter: _DownTrianglePainter(
                          color: const Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, double Function(double) d, _MonthGroup g) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: d(44)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < g.rows.length; i++)
            _row(context, d, g.rows[i], i == g.rows.length - 1),
        ],
      ),
    );
  }

  Widget _statLine(
    BuildContext context,
    double Function(double) d,
    String label,
    String value, {
    String? saved,
    int savedFen = 0,
    required String monthKey,
    int? overrideFen,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () =>
              _editMonthStat(context, monthKey, label, overrideFen),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: d(38),
                  height: 1,
                  color: const Color(0xFF8F8F8F),
                  fontFamily: 'SourceHanSans',
                ),
              ),
              SizedBox(width: d(7)),
              Text(
                value,
                style: TextStyle(
                  fontSize: d(38),
                  height: 1,
                  color: const Color(0xFF333333),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (saved != null) ...[
          SizedBox(width: d(20)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _editMonthSaved(context, monthKey, savedFen),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '省',
                  style: TextStyle(
                    fontSize: d(38),
                    height: 1,
                    color: const Color(0xFF8F8F8F),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
                SizedBox(width: d(4)),
                Text(
                  saved,
                  style: TextStyle(
                    fontSize: d(38),
                    height: 1,
                    color: const Color(0xFFF63C4A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: d(6)),
                Transform.flip(
                  flipX: true,
                  child: CustomPaint(
                    size: Size(d(14), d(24)),
                    painter: _ChevronPainter(
                      color: const Color(0xFF9A9A9A),
                      stroke: d(3.4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(
      BuildContext context, double Function(double) d, _Tx t, bool last) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final store = ZfbBillStore.instance;
        if (t.billIndex < 0 || t.billIndex >= store.bills.length) return;
        Navigator.of(context).push(
          ZfbSlideRoute<void>(
            builder: (_) => ZfbBillDetailPage(
              bill: store.bills[t.billIndex],
              billIndex: t.billIndex,
            ),
          ),
        );
      },
      onLongPress: () => showZfbBillActionSheet(context, t.billIndex),
      child: SizedBox(
        height: d(312),
        child: Stack(
          children: [
            Positioned(
              left: d(29),
              top: d(59),
              width: d(92),
              height: d(92),
              child: Image.asset(
                '${_img}${t.icon}',
                fit: BoxFit.fill,
                filterQuality: FilterQuality.none,
              ),
            ),
            Positioned(
              left: d(156),
              top: d(71),
              child: Text(
                t.title,
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontSize: d(44),
                  height: 1,
                  color: const Color(0xFF333333),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Positioned(
              left: d(156),
              top: d(152),
              child: Text(
                t.category,
                style: TextStyle(
                  fontSize: d(38),
                  height: 1,
                  color: const Color(0xFF999999),
                  fontFamily: 'SourceHanSans',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Positioned(
              left: d(156),
              top: d(225),
              child: Text(
                t.time,
                style: TextStyle(
                  fontSize: d(36),
                  height: 1,
                  color: const Color(0xFF999999),
                ),
              ),
            ),
            Positioned(
              right: d(32),
              top: d(71),
              child: Text(
                t.amount,
                style: TextStyle(
                  fontSize: d(49),
                  height: 1,
                  color: t.income
                      ? const Color(0xFFF63C4A)
                      : const Color(0xFF333333),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (t.status != null)
              Positioned(
                right: d(32),
                top: d(152),
                child: Text(
                  t.status!,
                  style: TextStyle(
                    fontSize: d(38),
                    height: 1,
                    color: const Color(0xFFFF8F1F),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            if (!last)
              Positioned(
                left: d(149),
                right: 0,
                bottom: 0,
                child: Container(height: d(1), color: const Color(0xFFEEEEEE)),
              ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------- 底部列表/分析胶囊
  Widget _tabCapsule(BuildContext context, double Function(double) d) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(74)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: d(24),
            offset: Offset(0, d(6)),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 选中态浅蓝渐变段
          Positioned(
            left: d(12),
            top: d(10),
            width: d(275),
            height: d(128),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEDF7FD), Color(0xFFEAECFB)],
                ),
                borderRadius: BorderRadius.circular(d(64)),
              ),
            ),
          ),
          Positioned(
            left: d(46),
            top: d(28),
            width: d(92),
            height: d(90),
            child: Image.asset(
              '${_img}ali_bl_icon_list.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
          ),
          Positioned(
            left: d(137),
            top: d(52),
            child: Text(
              '列表',
              style: TextStyle(
                fontSize: d(40),
                height: 1,
                color: const Color(0xFF2E3035),
                fontFamily: 'SourceHanSans',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            left: d(334),
            top: d(32),
            width: d(100),
            height: d(100),
            child: Image.asset(
              '${_img}ali_bl_icon_pie.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
          ),
          Positioned(
            left: d(444),
            top: d(52),
            child: Text(
              '分析',
              style: TextStyle(
                fontSize: d(40),
                height: 1,
                color: const Color(0xFF98ACB9),
                fontFamily: 'SourceHanSans',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // 点击区
          Positioned(
            left: d(12),
            top: d(10),
            width: d(275),
            height: d(128),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
            ),
          ),
          Positioned(
            left: d(300),
            top: d(10),
            width: d(270),
            height: d(128),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).push(
                ZfbSlideRoute<void>(
                  builder: (_) => const ZfbBillAnalysisPage(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 自绘小图标
class _ChevronPainter extends CustomPainter {
  _ChevronPainter({required this.color, required this.stroke});
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width, stroke / 2)
      ..lineTo(stroke / 2, size.height / 2)
      ..lineTo(size.width, size.height - stroke / 2);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.color != color || old.stroke != stroke;
}

class _SearchPainter extends CustomPainter {
  _SearchPainter({required this.color, required this.stroke});
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final r = size.width * 0.34;
    final c = Offset(size.width * 0.40, size.height * 0.40);
    canvas.drawCircle(c, r, p);
    canvas.drawLine(
      Offset(c.dx + r * 0.72, c.dy + r * 0.72),
      Offset(size.width * 0.96, size.height * 0.96),
      p,
    );
  }

  @override
  bool shouldRepaint(_SearchPainter old) =>
      old.color != color || old.stroke != stroke;
}

class _DotsPainter extends CustomPainter {
  _DotsPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final r = size.height / 2;
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(r + i * (size.width - size.height) / 2, size.height / 2),
        r,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final w = size.width * 0.9;
    final h = size.height * 0.64;
    final path = Path()
      ..moveTo((size.width - w) / 2, (size.height - h) / 2)
      ..lineTo((size.width + w) / 2, (size.height - h) / 2)
      ..lineTo(size.width / 2, (size.height + h) / 2)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

class _DownTrianglePainter extends CustomPainter {
  _DownTrianglePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final r = size.height * 0.28;
    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(
          size.width, 0, size.width - r * 0.5, size.height * 0.55)
      ..lineTo(size.width / 2 + r * 0.2, size.height)
      ..lineTo(size.width / 2 - r * 0.2, size.height)
      ..lineTo(r * 0.5, size.height * 0.55)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_DownTrianglePainter old) => old.color != color;
}

// ===========================================================================
// 账单分析页（周度 / 月度 / 年度）
// ===========================================================================

class _AnalysisCategory {
  final String name;
  final int money;
  final int count;
  const _AnalysisCategory(this.name, this.money, this.count);
}

class _AnalysisTx {
  final int billIndex;
  final String title;
  final String subtitle;
  final int money;
  final String time;
  final bool income;
  const _AnalysisTx(this.billIndex, this.title, this.subtitle, this.money,
      this.time, this.income);
}

class _AnalysisData {
  final int period;
  final bool income;
  final int total;
  final int count;
  final Map<int, int> daily; // 12 月按日汇总（月度日历）
  final List<_AnalysisCategory> categories;
  final List<_AnalysisTx> txns;
  final List<int> monthly; // 2026 年 1~12 月
  final List<int> weekDays; // 本周 12.14-12.20，周一~周日
  final List<int> lastWeekDays; // 上周同日
  final int lastWeekTotal;
  final int yearTotal;
  final int prevMonthTotal;
  final int? countOverride;

  _AnalysisData({
    required this.period,
    required this.income,
    required this.total,
    required this.count,
    required this.daily,
    required this.categories,
    required this.txns,
    required this.monthly,
    required this.weekDays,
    required this.lastWeekDays,
    required this.lastWeekTotal,
    required this.yearTotal,
    required this.prevMonthTotal,
    this.countOverride,
  });

  // 本月小结图表：8 月~12 月五个月均值
  int get monthAvg {
    var sum = 0;
    for (int m = 8; m <= 12; m++) {
      sum += monthly[m - 1];
    }
    return (sum / 5).round();
  }

  // 年度对比：12 个月均值
  int get yearAvg => (yearTotal / 12).round();

  int get monthTotal => monthly[11];

  // 本月小结统计项
  int statCount(bool big, String keyword) {
    var n = 0;
    for (final t in txns) {
      if (big) {
        if (t.money >= 100000) n++;
      } else if (t.title.contains(keyword) || t.subtitle.contains(keyword)) {
        n++;
      }
    }
    return n;
  }

  static String _fmtTxTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String p(int v) => v.toString().padLeft(2, '0');
    return '${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}';
  }

  factory _AnalysisData.fromStore(int period, bool income) {
    // 原版 9 月还包含未在列表中展开的历史收入（收钱码收款 **华）
    const int hiddenMonth = 9;
    const int hiddenFen = 888888;
    final bills = ZfbBillStore.instance.bills;
    final monthly = List<int>.filled(12, 0);
    final weekDays = List<int>.filled(7, 0);
    final lastWeekDays = List<int>.filled(7, 0);
    final daily = <int, int>{};
    final catMoney = <String, int>{};
    final catCount = <String, int>{};
    final txns = <_AnalysisTx>[];
    var lastWeekTotal = 0;
    var prevMonthTotal = 0;
    final weekStart = DateTime(2026, 12, 14);
    final weekEnd = DateTime(2026, 12, 21);
    final lastWeekStart = DateTime(2026, 12, 7);

    for (int i = 0; i < bills.length; i++) {
      final b = bills[i];
      if (!b.includeInStats) continue;
      if ((b.changeType == 1) != income) continue;
      final d = DateTime.fromMillisecondsSinceEpoch(b.transferTime);
      if (d.year != 2026) continue;
      monthly[d.month - 1] += b.money;
      if (d.month == 11) prevMonthTotal += b.money;
      if (!d.isBefore(weekStart) && d.isBefore(weekEnd)) {
        weekDays[d.weekday - 1] += b.money;
      } else if (!d.isBefore(lastWeekStart) && d.isBefore(weekStart)) {
        lastWeekDays[d.weekday - 1] += b.money;
        lastWeekTotal += b.money;
      }
      final inPeriod = switch (period) {
        0 => !d.isBefore(weekStart) && d.isBefore(weekEnd),
        1 => d.month == 12,
        _ => true,
      };
      if (!inPeriod) continue;
      if (period == 1) daily[d.day] = (daily[d.day] ?? 0) + b.money;
      final rawSub = billListSubtitleText(b);
      final cat = rawSub.isEmpty ? '其他' : rawSub;
      catMoney[cat] = (catMoney[cat] ?? 0) + b.money;
      catCount[cat] = (catCount[cat] ?? 0) + 1;
      txns.add(_AnalysisTx(
        i,
        billListTitleText(b),
        cat,
        b.money,
        _fmtTxTime(b.transferTime),
        income,
      ));
    }

    if (income) {
      monthly[hiddenMonth - 1] += hiddenFen;
      if (period == 2) {
        txns.add(const _AnalysisTx(-1, '收钱码收款-来自**华', '经营收入', 888888,
            '09-04 22:41', true));
      }
    }

    // 原版排行按金额从高到低展示，金额相同按时间新→旧
    txns.sort((a, b) {
      final c = b.money.compareTo(a.money);
      if (c != 0) return c;
      return b.time.compareTo(a.time);
    });
    final categories = [
      for (final e in catMoney.entries)
        _AnalysisCategory(e.key, e.value, catCount[e.key] ?? 0),
    ]..sort((a, b) => b.money.compareTo(a.money));

    // 人工改数：账单页与分析页共用的月度金额/笔数覆盖
    final st = ZfbBillStore.instance;
    final ovMap = income ? st.monthIncome : st.monthExpense;
    for (int m = 1; m <= 12; m++) {
      final v = ovMap['2026-$m'];
      if (v != null) monthly[m - 1] = v;
    }
    if (!income) {
      final pv = st.monthExpense['2026-11'];
      if (pv != null) prevMonthTotal = pv;
    }

    final yearTotal = monthly.fold<int>(0, (a, b) => a + b);
    final total = switch (period) {
      0 => weekDays.fold<int>(0, (a, b) => a + b),
      1 => monthly[11],
      _ => yearTotal,
    };

    return _AnalysisData(
      period: period,
      income: income,
      total: total,
      count: txns.length,
      daily: daily,
      categories: categories,
      txns: txns,
      monthly: monthly,
      weekDays: weekDays,
      lastWeekDays: lastWeekDays,
      lastWeekTotal: lastWeekTotal,
      yearTotal: yearTotal,
      prevMonthTotal: prevMonthTotal,
      countOverride: period == 1 ? st.monthCount['2026-12'] : null,
    );
  }
}

class _RingSlice {
  final double fraction;
  final String label;
  final double? calloutAngle;
  final bool calloutRight;
  const _RingSlice(this.fraction, this.label,
      {this.calloutAngle, this.calloutRight = true});
}

class _CategoryRingPainter extends CustomPainter {
  final List<_RingSlice> slices;
  final double unit;
  const _CategoryRingPainter(this.slices, this.unit);

  static const colors = [
    Color(0xFF1683F8),
    Color(0xFF77B7F7),
    Color(0xFFA9D4FA),
    Color(0xFFC7E2FC),
    Color(0xFFDBECFE),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    double D(num v) => v * unit;
    final center = Offset(size.width / 2, size.height * 0.5);
    final outer = size.height * 0.42;
    final stroke = outer * 0.36;
    final ringRadius = outer - stroke / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final ringRect = Rect.fromCircle(center: center, radius: ringRadius);
    final totalF = slices.fold<double>(0, (a, s) => a + s.fraction);
    if (slices.isEmpty || totalF <= 0) {
      paint.color = const Color(0xFFE8EEF5);
      canvas.drawArc(ringRect, 0, math.pi * 2, false, paint);
      return;
    }
    var start = -math.pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final sweep = slices[i].fraction / totalF * math.pi * 2;
      paint.color = colors[i % colors.length];
      canvas.drawArc(ringRect, start, sweep, false, paint);
      start += sweep;
    }
    if (slices.length > 1) {
      final sepPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = D(3)
        ..strokeCap = StrokeCap.round;
      var a = -math.pi / 2;
      final innerR = outer - stroke;
      for (var i = 0; i < slices.length; i++) {
        final p1 = Offset(
          center.dx + math.cos(a) * innerR,
          center.dy + math.sin(a) * innerR,
        );
        final p2 = Offset(
          center.dx + math.cos(a) * outer,
          center.dy + math.sin(a) * outer,
        );
        canvas.drawLine(p1, p2, sepPaint);
        a += slices[i].fraction / totalF * math.pi * 2;
      }
    }
    void callout(int idx, double angle, bool right) {
      final label = slices[idx].label;
      final anchor = Offset(
        center.dx + math.cos(angle) * outer,
        center.dy + math.sin(angle) * outer,
      );
      final linePaint = Paint()
        ..color = const Color(0xFFB8C2CE)
        ..strokeWidth = D(1.6);
      final y = anchor.dy;
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: D(22),
            height: 1,
            color: const Color(0xFF8A8F99),
            fontFamily: 'SourceHanSans',
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: D(260));
      double endX;
      if (right) {
        final elbowX = center.dx + outer + D(36);
        endX = math.min(size.width - D(12), center.dx + outer + D(230));
        if (endX < elbowX + D(60)) endX = math.min(size.width - D(12), elbowX + D(60));
        canvas.drawLine(anchor, Offset(elbowX, y), linePaint);
        canvas.drawLine(Offset(elbowX, y), Offset(endX, y), linePaint);
        var ty = y - tp.height - D(14);
        if (ty < D(4)) ty = y + D(10);
        tp.paint(canvas, Offset(endX - tp.width, ty));
      } else {
        final elbowX = center.dx - outer - D(36);
        endX = math.max(D(12), center.dx - outer - D(230));
        if (endX > elbowX - D(60)) endX = math.max(D(12), elbowX - D(60));
        canvas.drawLine(anchor, Offset(elbowX, y), linePaint);
        canvas.drawLine(Offset(elbowX, y), Offset(endX, y), linePaint);
        var ty = y - tp.height - D(14);
        if (ty < D(4)) ty = y + D(10);
        tp.paint(canvas, Offset(endX, ty));
      }
    }

    for (int i = 0; i < slices.length && i < 2; i++) {
      final s = slices[i];
      if (s.calloutAngle != null) {
        callout(i, s.calloutAngle!, s.calloutRight);
      }
    }
  }

  @override
  bool shouldRepaint(_CategoryRingPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.unit != unit;
}

class ZfbBillAnalysisPage extends StatefulWidget {
  const ZfbBillAnalysisPage({super.key});

  @override
  State<ZfbBillAnalysisPage> createState() => _ZfbBillAnalysisPageState();
}

class _ZfbBillAnalysisPageState extends State<ZfbBillAnalysisPage> {
  static const _img = 'assets/img/ali_bill_';
  static const _na = 'assets/img/';

  int _period = 1; // 0 周度 / 1 月度 / 2 年度
  bool _income = false; // false 支出 / true 收入
  int _monthSub = 0; // 0 月度小结 / 1 支出分类 / 2 省钱建议
  int _yearSub = 0; // 0 支出分类 / 1 月度对比 / 2 省钱建议

  // 展开状态（切换周期/收支时重置）
  bool _rankExpanded = false;
  bool _catExpanded = false;
  bool _calExpanded = false;
  bool _compareOn = false;
  bool _noticeHidden = false; // 月度支出顶部“投资理财不计入统计”提示卡
  int? _selectedMonth; // 年度对比选中月份（1~12）

  // 周度无真实数据时的示例排行（原版支持点击修改名称/分类/金额/日期）
  final Map<bool, List<Map<String, String>>> _sampleRanks = {
    false: [
      {'title': '示例交易1', 'category': '支出', 'amount': '0.00', 'time': '12-14 00:00'},
      {'title': '示例交易2', 'category': '支出', 'amount': '0.00', 'time': '12-14 00:00'},
      {'title': '示例交易3', 'category': '支出', 'amount': '0.00', 'time': '12-14 00:00'},
    ],
    true: [
      {'title': '示例交易1', 'category': '收入', 'amount': '0.00', 'time': '12-14 00:00'},
      {'title': '示例交易2', 'category': '收入', 'amount': '0.00', 'time': '12-14 00:00'},
      {'title': '示例交易3', 'category': '收入', 'amount': '0.00', 'time': '12-14 00:00'},
    ],
  };
  // 周度无真实支出时的示例分类（可添加分类/修改占比/恢复自动分类）
  final List<Map<String, dynamic>> _sampleCats = [
    {'name': '转账红包', 'pct': 24.0},
    {'name': '服饰装扮', 'pct': 13.0},
    {'name': '餐饮美食', 'pct': 44.0},
  ];

  Future<void> _editSampleField({
    required String title,
    required String initial,
    required ValueChanged<String> onOk,
  }) async {
    final ctrl = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        double D(num v) => v * w / 1080;
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Container(
            width: D(864),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(D(36)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      D(72), D(78), D(72), D(42)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: D(42),
                          height: 1.2,
                          color: const Color(0xFF202021),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: D(44)),
                      TextField(
                        controller: ctrl,
                        autofocus: true,
                        style: TextStyle(
                          fontSize: D(40),
                          height: 1.2,
                          color: const Color(0xFF202021),
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF6F6F6),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: D(20), vertical: D(24)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(D(8)),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                    height: D(1), thickness: D(1), color: const Color(0xFFE9E9E9)),
                SizedBox(
                  height: D(150),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Center(
                            child: Text(
                              '取消',
                              style: TextStyle(
                                fontSize: D(40),
                                height: 1,
                                color: const Color(0xFF202021),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: D(1),
                        height: D(150),
                        color: const Color(0xFFE9E9E9),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop(ctrl.text.trim()),
                          child: Center(
                            child: Text(
                              '确定',
                              style: TextStyle(
                                fontSize: D(40),
                                height: 1,
                                color: const Color(0xFF3866E0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    Future.delayed(const Duration(milliseconds: 500), ctrl.dispose);
    if (result != null && result.isNotEmpty) onOk(result);
  }

  void _editSamplePct(int index) {
    final cat = _sampleCats[index];
    _editSampleField(
      title: '修改占比',
      initial: (cat['pct'] as double).toStringAsFixed(0),
      onOk: (v) {
        final parsed = double.tryParse(v.replaceAll('%', '').trim());
        if (parsed == null) return;
        setState(() => cat['pct'] = parsed.clamp(0.0, 100.0));
      },
    );
  }

  void _showAddCategorySheet() {
    final items = <String>[
      '信用借还',
      '文化休闲',
      '餐饮美食（修改占比）',
      '日用百货',
      '转账红包（修改占比）',
      '服饰装扮（修改占比）',
      '恢复自动分类',
      '取消',
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final w = MediaQuery.sizeOf(ctx).width;
        double D(num v) => v * w / 1080;
        void pop() => Navigator.of(ctx).pop();
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(D(36))),
          ),
          padding: EdgeInsets.only(bottom: D(36)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: D(46)),
              Text(
                '添加支出分类',
                style: TextStyle(
                  fontSize: D(32),
                  height: 1.2,
                  color: const Color(0xFF9A9EA6),
                ),
              ),
              SizedBox(height: D(28)),
              for (final label in items) ...[
                if (label == '取消')
                  SizedBox(height: D(24))
                else
                  Divider(height: D(1), color: const Color(0xFFF2F2F2)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (label == '取消') {
                      pop();
                      return;
                    }
                    if (label == '恢复自动分类') {
                      pop();
                      setState(() {
                        _sampleCats
                          ..clear()
                          ..addAll([
                            {'name': '转账红包', 'pct': 24.0},
                            {'name': '服饰装扮', 'pct': 13.0},
                            {'name': '餐饮美食', 'pct': 44.0},
                          ]);
                      });
                      return;
                    }
                    if (label.contains('修改占比')) {
                      final name = label.replaceAll('（修改占比）', '');
                      final idx =
                          _sampleCats.indexWhere((e) => e['name'] == name);
                      pop();
                      if (idx >= 0) _editSamplePct(idx);
                      return;
                    }
                    pop();
                    setState(() {
                      _sampleCats.add({'name': label, 'pct': 10.0});
                    });
                  },
                  child: SizedBox(
                    height: D(142),
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: D(42),
                          height: 1,
                          color: const Color(0xFF202021),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // 子 tab 锚点
  final GlobalKey _monthCatKey = GlobalKey();
  final GlobalKey _monthSavingKey = GlobalKey();
  final GlobalKey _yearCatKey = GlobalKey();
  final GlobalKey _yearCompareKey = GlobalKey();
  final GlobalKey _yearSavingKey = GlobalKey();

  final ScrollController _sc = ScrollController();
  bool _subPinned = false;

  @override
  void initState() {
    super.initState();
    _sc.addListener(_onScroll);
  }

  bool get _hasTabs => (_period == 1 || _period == 2) && !_income;

  // 滚动内容顶部留白(336) + banner(280) + 间距(23) - 吸顶位置(336) = 303
  static const double _tabsPinOffset = 378;

  void _onScroll() {
    final width = MediaQuery.maybeSizeOf(context)?.width;
    if (width == null) return;
    final pinned =
        _hasTabs && _sc.hasClients && _sc.offset >= _tabsPinOffset * width / 1080;
    if (pinned != _subPinned) setState(() => _subPinned = pinned);
  }

  void _resetExpansion() {
    _rankExpanded = false;
    _catExpanded = false;
    _calExpanded = false;
    _compareOn = false;
    _selectedMonth = null;
    _monthSub = 0;
    _yearSub = 0;
  }

  void _changePeriod(int period) {
    setState(() {
      _period = period;
      _subPinned = false;
      _resetExpansion();
    });
    if (_sc.hasClients) _sc.jumpTo(0);
  }

  void _changeIncome(bool income) {
    setState(() {
      _income = income;
      _subPinned = false;
      _resetExpansion();
    });
    if (_sc.hasClients) _sc.jumpTo(0);
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key, {bool top = false}) {
    if (!_sc.hasClients) return;
    if (top) {
      _sc.animateTo(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
      );
      return;
    }
    final ctx = key.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null) return;
    final width = MediaQuery.sizeOf(context).width;
    final inset = (310 + 88 + 18) * width / 1080;
    final gy = box.localToGlobal(Offset.zero).dy;
    final target =
        (_sc.offset + gy - inset).clamp(0.0, _sc.position.maxScrollExtent);
    _sc.animateTo(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  void _scrollToSub(int i) {
    if (_period == 2) {
      setState(() => _yearSub = i);
      _scrollToKey(
        [ _yearCatKey, _yearCompareKey, _yearSavingKey ][i],
        top: i == 0,
      );
      return;
    }
    setState(() => _monthSub = i);
    if (i == 0) {
      _scrollToKey(_monthCatKey, top: true);
    } else if (i == 1) {
      _scrollToKey(_monthCatKey);
    } else {
      _scrollToKey(_monthSavingKey);
    }
  }

  /// 分析页「点击修改 / 查看统计设置」底部操作表（原版：修改支出金额 / 修改账单笔数 / 取消）
  Future<void> _showAnalysisEditSheet() async {
    final u = MediaQuery.sizeOf(context).width / 1080.0;
    double d(double v) => v * u;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      isScrollControlled: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        Widget item(String text, VoidCallback onTap) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                height: d(152),
                alignment: Alignment.center,
                color: Colors.white,
                child: Text(text,
                    style: TextStyle(
                        fontSize: d(48),
                        height: 1.0,
                        color: const Color(0xFF1A1A1A),
                        fontFamily: 'SourceHanSans')),
              ),
            );
        return SafeArea(
          top: false,
          child: Container(
            color: const Color(0xFFF5F5F5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(d(30))),
                  child: Column(
                    children: [
                      item('修改支出金额', () {
                        Navigator.pop(ctx);
                        _editAnalysisAmount();
                      }),
                      Container(
                          height: d(1.5), color: const Color(0xFFE5E5E5)),
                      item('修改账单笔数', () {
                        Navigator.pop(ctx);
                        _editAnalysisCount();
                      }),
                    ],
                  ),
                ),
                SizedBox(height: d(22)),
                item('取消', () => Navigator.pop(ctx)),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editAnalysisAmount() async {
    final data = _AnalysisData.fromStore(1, _income);
    final r = await showZfbEditDialog(
      context,
      title: _income ? '修改收入金额' : '修改支出金额',
      initial: ZfbThemeStore.fmtMoney(data.total).replaceAll(',', ''),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      confirmValidator: (t) => ZfbBillListPage._parseFen(t) != null,
    );
    if (r == null) return;
    final fen = ZfbBillListPage._parseFen(r);
    if (fen == null) return;
    if (_income) {
      ZfbBillStore.instance.setMonthIncome('2026-12', fen);
    } else {
      ZfbBillStore.instance.setMonthExpense('2026-12', fen);
    }
  }

  Future<void> _editAnalysisCount() async {
    final data = _AnalysisData.fromStore(1, false);
    final cur = data.countOverride ?? data.count;
    final r = await showZfbEditDialog(
      context,
      title: '修改账单笔数',
      initial: '$cur',
      keyboardType: TextInputType.number,
      confirmValidator: (t) {
        final v = int.tryParse(t.trim());
        return v != null && v >= 0;
      },
    );
    if (r == null) return;
    final v = int.tryParse(r.trim());
    if (v == null) return;
    ZfbBillStore.instance.setMonthCount('2026-12', v);
  }

  Future<void> _editMonthBudget() async {
    final store = ZfbBillStore.instance;
    final r = await showZfbEditDialog(
      context,
      title: '修改每月预算',
      initial: (store.monthBudgetFen / 100).toStringAsFixed(2),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      confirmValidator: (t) => ZfbBillListPage._parseFen(t) != null,
    );
    if (r == null) return;
    final fen = ZfbBillListPage._parseFen(r);
    if (fen == null) return;
    store.setMonthBudget(fen);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    double D(num v) => v * width / 1080;
    double P(num v) => v * width / 1170;

    Widget txt(
      String s,
      double size,
      Color color, {
      FontWeight? weight,
      String? family,
      double letter = 0,
    }) =>
        Text(
          s,
          maxLines: 1,
          style: TextStyle(
            fontSize: size,
            height: 1,
            color: color,
            fontWeight: weight,
            fontFamily: family,
            letterSpacing: letter,
          ),
        );

    String fmt(int fen) => ZfbThemeStore.fmtMoney(fen).replaceAll(',', '');

    // ------------------------------------------------------------- 支出 / 收入
    Widget toggleControl() {
      const unsel = Color(0xFF55595D);
      return Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _changeIncome(false),
            child: Container(
              width: D(140),
              height: D(87),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _income ? Colors.transparent : const Color(0xFF8A9DB5),
                borderRadius: BorderRadius.circular(D(43.5)),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: D(9)),
                child: txt(
                  '支出',
                  D(39),
                  _income ? unsel : Colors.white,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _changeIncome(true),
            child: Container(
              width: D(140),
              height: D(87),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _income ? const Color(0xFF8A9DB5) : Colors.transparent,
                borderRadius: BorderRadius.circular(D(43.5)),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: D(9)),
                child: txt(
                  '收入',
                  D(39),
                  _income ? Colors.white : unsel,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    }

    Widget sideTriangle({required bool left}) => Transform.rotate(
          angle: left ? math.pi / 2 : -math.pi / 2,
          child: CustomPaint(
            size: Size(D(13), D(11)),
            painter: _DownTrianglePainter(color: const Color(0xFFA0A6AE)),
          ),
        );

    // ------------------------------------------------------------- 周度日期行（随内容滚动）
    Widget weekDateRow() {
      return Row(
        children: [
          sideTriangle(left: true),
          SizedBox(width: D(22)),
          txt(
            '本周12月14日-12月20日',
            D(36),
            const Color(0xFF202021),
            weight: FontWeight.w600,
          ),
          SizedBox(width: D(14)),
          sideTriangle(left: false),
        ],
      );
    }

    // 周度时日期行与收支切换跟随内容滚动（与滚动内容同层）
    Widget weekScrollHead() {
      return SizedBox(
        height: D(125),
        child: Stack(
          children: [
            Positioned(
              left: D(64),
              top: D(28),
              child: weekDateRow(),
            ),
            Positioned(
              right: D(35),
              top: D(0),
              child: toggleControl(),
            ),
          ],
        ),
      );
    }

    // ------------------------------------------------------------- 固定头部
    Widget header({bool withDate = true}) {
      const tabTitles = ['周度', '月度', '年度'];
      const tabCenters = [395.0, 585.0, 774.0];
      return Stack(
        children: [
          // 返回
          Positioned(
            left: D(24),
            top: D(86),
            width: D(80),
            height: D(96),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Center(
                child: CustomPaint(
                  size: Size(D(24), D(42)),
                  painter: _ChevronPainter(
                    color: const Color(0xFF202021),
                    stroke: D(4),
                  ),
                ),
              ),
            ),
          ),
          // 周期 tab
          for (int i = 0; i < 3; i++)
            Positioned(
              left: P(tabCenters[i] - 120),
              top: D(105),
              width: P(240),
              height: D(64),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _changePeriod(i),
                child: Center(
                  child: txt(
                    tabTitles[i],
                    D(44),
                    const Color(0xFF202021),
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          // 选中周期下划线
          Positioned(
            left: P(tabCenters[_period]) - D(28),
            top: D(169),
            width: D(56),
            height: D(5),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(D(2.5)),
              ),
            ),
          ),
          // 更多
          Positioned(
            left: D(990),
            top: D(129),
            width: D(47),
            height: D(12),
            child: CustomPaint(
              painter: _DotsPainter(color: const Color(0xFF202021)),
            ),
          ),
          // 日期（月度/年度吸顶）
          if (withDate)
            Positioned(
              left: D(43),
              top: D(244),
              height: D(60),
              child: Row(
                children: [
                  txt(
                    _period == 1 ? '2026年12月' : '2026年',
                    D(43),
                    const Color(0xFF202021),
                    weight: FontWeight.w600,
                    family: 'PingFangSC',
                  ),
                  SizedBox(width: D(12)),
                  CustomPaint(
                    size: Size(D(21), D(14)),
                    painter: _DownTrianglePainter(
                      color: const Color(0xFF202021),
                    ),
                  ),
                ],
              ),
            ),
          // 支出 / 收入（月度/年度吸顶）
          if (withDate)
            Positioned(
              right: D(35),
              top: D(223),
              height: D(87),
              child: toggleControl(),
            ),
        ],
      );
    }

    // ------------------------------------------------------------- 子 tab
    Widget subTabs({required bool apk}) {
      final titles = _period == 2
          ? ['支出分类', '月度对比', '省钱建议']
          : ['月度小结', '支出分类', '省钱建议'];
      final idx = _period == 2 ? _yearSub : _monthSub;
      const centers = [179.0, 540.0, 900.0];
      return SizedBox(
        height: D(132),
        child: Stack(
          children: [
            for (int i = 0; i < 3; i++)
              Positioned(
                left: D(centers[i] - 140),
                top: D(47),
                width: D(280),
                height: D(50),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _scrollToSub(i),
                  child: Center(
                    child: txt(
                      titles[i],
                      D(36),
                      idx == i
                          ? const Color(0xFF1A1A1A)
                          : const Color(0xFF333333),
                      weight: idx == i ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 180),
              left: D(centers[idx] - 37),
              top: D(110),
              width: D(74),
              height: D(5),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  borderRadius: BorderRadius.circular(D(2.5)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // -------------------------------------------------- 月度小结卡（日历补绘）
    Widget _calCell(
      double Function(num) D,
      String day, {
      bool isToday = false,
      bool isPink = false,
      String amount = '-',
    }) {
      if (day.isEmpty) {
        return SizedBox(width: D(118), height: D(122));
      }
      return Container(
        width: D(118),
        height: D(122),
        decoration: BoxDecoration(
          color: isToday
              ? const Color(0xFF5B8EF7)
              : isPink
                  ? const Color(0xFFFFE1E6)
                  : const Color(0xFFEDF3FA),
          borderRadius: BorderRadius.circular(D(24)),
        ),
        child: Column(
          children: [
            SizedBox(height: D(isToday ? 40 : 26)),
            Text(
              day,
              style: TextStyle(
                fontSize: D(isToday ? 34 : 32),
                height: 1,
                color: isToday ? Colors.white : const Color(0xFF202021),
                fontFamily: 'SourceHanSans',
                fontWeight: FontWeight.w500,
              ),
            ),
            if (!isToday) ...[
              SizedBox(height: D(20)),
              Text(
                amount,
                style: TextStyle(
                  fontSize: D(24),
                  height: 1,
                  color: const Color(0xFF9A9A9A),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ],
          ],
        ),
      );
    }

    Widget calendar(_AnalysisData data) {
      const rows = <List<String>>[
        ['6', '7', '8', '9', '10', '11', '12'],
        ['13', '14', '15', '今天', '17', '18', '19'],
        ['20', '21', '22', '23', '24', '25', '26'],
        ['27', '28', '29', '30', '31', '', ''],
      ];
      const weekNames = ['日', '一', '二', '三', '四', '五', '六'];
      final visible = _calExpanded ? 4 : 2;
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final w in weekNames)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: D(5)),
                  child: SizedBox(
                    width: D(118),
                    child: Center(
                      child: txt(w, D(26), const Color(0xFF6B6F76)),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: D(20)),
          for (int r = 0; r < visible; r++)
            Padding(
              padding: EdgeInsets.only(top: D(r == 0 ? 0 : 14)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int c = 0; c < 7; c++)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: D(5)),
                      child: _calCell(
                        D,
                        rows[r][c],
                        isToday: rows[r][c] == '今天',
                        isPink: !_income &&
                            (data.daily[int.tryParse(rows[r][c]) ?? 0] ?? 0) >
                                0,
                        amount:
                            (data.daily[int.tryParse(rows[r][c]) ?? 0] ?? 0) >
                                    0
                                ? fmt(
                                    data.daily[int.parse(rows[r][c])]!)
                                : '-',
                      ),
                    ),
                ],
              ),
            ),
          SizedBox(height: D(26)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _calExpanded = !_calExpanded),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                txt(
                  _calExpanded ? '收起' : '展开全部',
                  D(28),
                  const Color(0xFF8A8F99),
                ),
                SizedBox(width: D(8)),
                Transform.rotate(
                  angle: _calExpanded ? math.pi / 2 : -math.pi / 2,
                  child: CustomPaint(
                    size: Size(D(20), D(12)),
                    painter: _ChevronPainter(
                      color: const Color(0xFF8A8F99),
                      stroke: D(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    Widget analysisBanner(_AnalysisData data) {
      final week = _period == 0;
      final year = _period == 2;
      final blue = week || year;
      return Container(
        width: double.infinity,
        height: D(338),
        margin: EdgeInsets.symmetric(horizontal: D(36)),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: blue
                ? const [Color(0xFFD9EEFF), Color(0xFFD2E8FB)]
                : const [Color(0xFFFFEAD4), Color(0xFFFFDFC2)],
          ),
          borderRadius: BorderRadius.circular(D(34)),
        ),
        child: Stack(
          children: [
            if (year)
              Positioned(
                right: D(24),
                top: D(36),
                child: Text(
                  '2026',
                  style: TextStyle(
                    fontSize: D(130),
                    height: 1,
                    color: Colors.white.withOpacity(0.72),
                    fontWeight: FontWeight.w600,
                    fontFamily: 'SourceHanSans',
                    letterSpacing: D(2),
                  ),
                ),
              ),
            if (week)
              Positioned(
                left: D(784),
                top: D(92),
                width: D(160),
                height: D(150),
                child: Image.asset(
                  _income
                      ? '${_na}ali_an_week_inc_art.png'
                      : '${_na}ali_an_week_art.png',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
            if (_period == 1)
              Positioned(
                right: D(16),
                bottom: _income ? D(20) : D(12),
                width: _income ? D(428) : D(485),
                height: _income ? D(232) : D(285),
                child: Image.asset(
                  _income
                      ? '${_na}ali_an_month_inc_art.png'
                      : '${_na}ali_an_banner_art.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                  filterQuality: FilterQuality.none,
                ),
              ),
            if (week)
              Positioned(
                left: D(515),
                top: D(38),
                height: D(82),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: D(28)),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(D(41)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      txt('较上周', D(28), const Color(0xFF5A6B7C)),
                      SizedBox(width: D(10)),
                      txt(
                        '↑',
                        D(28),
                        const Color(0xFFF63C4A),
                        weight: FontWeight.w700,
                      ),
                      txt(
                        '${fmt((data.total - data.lastWeekTotal).abs())}元',
                        D(28),
                        const Color(0xFFF63C4A),
                        weight: FontWeight.w600,
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              left: D(42),
              top: D(141),
              width: D(520),
              height: D(84),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _period == 1
                    ? () {
                        _editAnalysisAmount();
                      }
                    : null,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: txt(
                      '¥${fmt(data.total)}',
                      D(72),
                      const Color(0xFF171717),
                      weight: FontWeight.w600,
                      family: 'AlipayNumber',
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: D(43),
              top: D(247),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showAnalysisEditSheet,
                child: txt(
                  '共${data.countOverride ?? data.count}笔  查看统计设置 ›',
                  D(30),
                  blue ? const Color(0xFF6B7C8E) : const Color(0xFF91887F),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget summaryBars(_AnalysisData data) {
      final values = [for (int m = 8; m <= 12; m++) data.monthly[m - 1]];
      final maxV = values.fold<int>(0, math.max);
      final avg = data.monthAvg;
      final scaleMax = math.max(maxV, avg) * 1.25;
      final barAreaH = D(236);
      final topPad = D(40);
      double yOf(int v) =>
          scaleMax <= 0 ? 0 : (v / scaleMax).clamp(0.0, 1.0) * barAreaH;
      final avgY = topPad + barAreaH - yOf(avg);
      return Column(
        children: [
          SizedBox(
            height: topPad + barAreaH + D(2),
            child: LayoutBuilder(
              builder: (ctx, c) {
                final colW = c.maxWidth / 5;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: avgY,
                      child: CustomPaint(
                        size: Size(c.maxWidth, D(2)),
                        painter: _DashLinePainter(
                          color: const Color(0xFFBFC4CC),
                          stroke: D(1.4),
                        ),
                      ),
                    ),
                    Positioned(
                      left: D(8),
                      top: avgY - D(26),
                      child: ColoredBox(
                        color: Colors.white,
                        child: txt(
                          fmt(avg),
                          D(22),
                          const Color(0xFF333333),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: D(1.5),
                      child: const ColoredBox(color: Color(0xFFE5E8ED)),
                    ),
                    for (int i = 0; i < 5; i++)
                      Positioned(
                        left: colW * i,
                        width: colW,
                        bottom: 0,
                        height: topPad + barAreaH,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: (colW - D(40)) / 2,
                              bottom: D(1),
                              width: D(40),
                              height: math.max(yOf(values[i]), values[i] > 0 ? D(10) : 0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: i == 4
                                      ? const Color(0xFF1677FF)
                                      : const Color(0xFFB9DAFE),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(D(16)),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: math.max(yOf(values[i]) + D(12), D(96)),
                              child: Center(
                                child: txt(
                                  '¥${fmt(values[i])}',
                                  D(22),
                                  const Color(0xFF333333),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: D(12)),
          Row(
            children: [
              for (int m = 8; m <= 12; m++)
                Expanded(
                  child: Center(
                    child: txt(
                      '$m月',
                      D(26),
                      m == 12
                          ? const Color(0xFF1677FF)
                          : const Color(0xFF333333),
                      weight: m == 12 ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: D(20)),
          Center(
            child: txt(
              '－ 月${_income ? "收入" : "支出"}均值',
              D(24),
              const Color(0xFF8A8F99),
            ),
          ),
        ],
      );
    }

    Widget summaryStatBox(String label, int value, double boxWidth) {
      return Container(
        width: boxWidth,
        height: D(192),
        padding: EdgeInsets.fromLTRB(D(24), D(30), D(24), D(40)),
        decoration: BoxDecoration(
          color: const Color(0xFFEDF3FA),
          borderRadius: BorderRadius.circular(D(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            txt(
              label,
              D(30),
              const Color(0xFF303338),
              weight: FontWeight.w600,
            ),
            txt(
              '$value',
              D(70),
              const Color(0xFF202021),
              weight: FontWeight.w600,
              family: 'AlipayNumber',
            ),
          ],
        ),
      );
    }

    Widget monthSummary(_AnalysisData data) {
      final labels = _income
          ? ['大额收入', '退款', '薪酬']
          : ['大额消费', '自动扣款', '先用后付', '分期付款'];
      final values = _income
          ? [
              data.statCount(true, ''),
              data.statCount(false, '退款'),
              data.statCount(false, '薪酬'),
            ]
          : [
              data.statCount(true, ''),
              data.statCount(false, '自动'),
              data.statCount(false, '先用后付'),
              data.statCount(false, '分期'),
            ];
      final innerWidth = 1080 - 72 - 80.0;
      final gap = D(14);
      final boxWidth =
          D((innerWidth - 14.0 * (labels.length - 1)) / labels.length);
      final diff = data.monthTotal - data.prevMonthTotal;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(D(40), D(43), D(40), D(36)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(D(32)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Transform.translate(
                  offset: Offset(-D(4.5), 0),
                  child: Image.asset(
                    '${_img}cal_icon.png',
                    width: D(60),
                    height: D(60),
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(width: D(2)),
                txt(
                  '月度小结',
                  D(43),
                  const Color(0xFF202021),
                  weight: FontWeight.w700,
                ),
                const Spacer(),
                if (!_income)
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: D(20), vertical: D(10)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5FB),
                      borderRadius: BorderRadius.circular(D(24)),
                    ),
                    child: txt(
                      '+ 订阅周报',
                      D(24),
                      const Color(0xFF4A4F57),
                    ),
                  ),
              ],
            ),
            if (!_income) ...[
              SizedBox(height: D(42)),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: diff > 0
                          ? '• 本月目前支出增长不少，对比上月同期的支出增加了 ${fmt(diff)} 元，'
                          : diff < 0
                              ? '• 本月目前支出有所减少，对比上月同期减少了 ${fmt(-diff)} 元，'
                              : '• 本月目前支出与上月同期持平，',
                    ),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _editMonthBudget,
                        child: Text(
                          '设置每月预算',
                          style: TextStyle(
                            fontSize: D(32),
                            height: 1.95,
                            color: const Color(0xFF1677FF),
                            fontFamily: 'SourceHanSans',
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                style: TextStyle(
                  fontSize: D(32),
                  height: 1.95,
                  color: const Color(0xFF202021),
                  fontFamily: 'SourceHanSans',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            SizedBox(height: D(38)),
            Row(
              children: [
                for (int i = 0; i < labels.length; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  summaryStatBox(labels[i], values[i], boxWidth),
                ],
              ],
            ),
            SizedBox(height: D(48)),
            summaryBars(data),
            SizedBox(height: D(18)),
            calendar(data),
            SizedBox(height: D(10)),
          ],
        ),
      );
    }

    Widget whiteCard({required Widget child, EdgeInsets? padding}) {
      return Container(
        width: double.infinity,
        padding: padding ?? EdgeInsets.all(D(40)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(D(32)),
        ),
        child: child,
      );
    }

    Widget downHint(String label, {bool up = false}) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          txt(label, D(28), const Color(0xFF8A8F99)),
          SizedBox(width: D(8)),
          Transform.rotate(
            angle: up ? math.pi / 2 : -math.pi / 2,
            child: CustomPaint(
              size: Size(D(20), D(12)),
              painter: _ChevronPainter(
                color: const Color(0xFF8A8F99),
                stroke: D(3),
              ),
            ),
          ),
        ],
      );
    }

    Widget smallArrow() => Transform.flip(
          flipX: true,
          child: CustomPaint(
            size: Size(D(14), D(24)),
            painter: _ChevronPainter(
              color: const Color(0xFFADB4BD),
              stroke: D(3),
            ),
          ),
        );

    Widget categoryCard(_AnalysisData data, {String compareLabel = '对比上月', bool showBullet = true}) {
      final placeholder = data.txns.isEmpty && !_income && _period == 0;
      final cats = data.categories;
      final slices = <_RingSlice>[];
      if (placeholder) {
        for (int i = 0; i < _sampleCats.length; i++) {
          final name = _sampleCats[i]['name'] as String;
          final pct = _sampleCats[i]['pct'] as double;
          slices.add(_RingSlice(
            pct,
            '$name ${pct.toStringAsFixed(1)}%',
            calloutAngle: i == 0
                ? -math.pi * 0.30
                : i == 1
                    ? -math.pi * 0.06
                    : null,
            calloutRight: true,
          ));
        }
      } else {
        final dominant =
            cats.length > 1 && cats[0].money > cats[1].money * 3;
        for (int i = 0; i < cats.length; i++) {
          final c = cats[i];
          final pct = data.total == 0
              ? '0.0'
              : (c.money / data.total * 100).toStringAsFixed(1);
          slices.add(_RingSlice(
            c.money.toDouble(),
            '${c.name} $pct%',
            calloutAngle: i == 0
                ? (dominant ? math.pi * 0.14 : -math.pi * 0.30)
                : i == 1
                    ? (dominant ? -math.pi * 0.32 : -math.pi * 0.06)
                    : null,
            calloutRight: i == 0 || !dominant,
          ));
        }
      }
      String sampleTopName = '餐饮美食';
      if (placeholder && _sampleCats.isNotEmpty) {
        var top = _sampleCats.first;
        for (final c in _sampleCats) {
          if ((c['pct'] as double) > (top['pct'] as double)) top = c;
        }
        sampleTopName = top['name'] as String;
      }
      final bullet = placeholder
          ? '• $sampleTopName分类的消费占比最高，也是变化较大的类目。'
          : cats.isEmpty
              ? '• 当前周期暂无支出分类数据。'
              : '• ${cats.first.name}分类的消费占比最高，也是变化较大的类目。';
      final totalRows = placeholder ? _sampleCats.length : cats.length;
      final showExpand = placeholder || cats.length > 3;
      final visible = _catExpanded ? totalRows : math.min(3, totalRows);

      Widget listRow(int idx, String left, String right) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: D(21)),
          child: Row(
            children: [
              Expanded(
                child: txt(
                  '$idx.$left',
                  D(30),
                  const Color(0xFF202021),
                  weight: FontWeight.w500,
                ),
              ),
              txt(
                right,
                D(28),
                const Color(0xFF202021),
                weight: FontWeight.w600,
              ),
              SizedBox(width: D(10)),
              smallArrow(),
            ],
          ),
        );
      }

      final rows = <Widget>[];
      if (!placeholder && cats.isEmpty) {
        rows.add(Padding(
          padding: EdgeInsets.symmetric(vertical: D(24)),
          child: Center(
            child: txt('暂无数据', D(30), const Color(0xFF9A9A9A)),
          ),
        ));
      } else if (placeholder) {
        for (int i = 0; i < visible; i++) {
          final name = _sampleCats[i]['name'] as String;
          final pct = _sampleCats[i]['pct'] as double;
          rows.add(GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _editSamplePct(i),
            child: listRow(
              i + 1,
              '$name ${pct.toStringAsFixed(1)}%',
              '¥0.00(0笔)',
            ),
          ));
        }
      } else {
        for (int i = 0; i < visible; i++) {
          final c = cats[i];
          final pct = data.total == 0
              ? '0.0'
              : (c.money / data.total * 100).toStringAsFixed(1);
          rows.add(listRow(
            i + 1,
            '${c.name} $pct%',
            '¥${fmt(c.money)}(${c.count}笔)',
          ));
        }
      }

      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(40), D(40), D(40), D(36)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Transform.translate(
                        offset: Offset(-D(4.5), 0),
                        child: Image.asset(
                          '${_na}ali_an_icon_category.png',
                          width: D(60),
                          height: D(60),
                          fit: BoxFit.contain,
                        ),
                      ),
                      SizedBox(width: D(2)),
                      txt(
                        '支出分类',
                        D(43),
                        const Color(0xFF202021),
                        weight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _compareOn = !_compareOn),
                  child: Row(
                    children: [
                      txt(compareLabel, D(26), const Color(0xFF9A9A9A)),
                      SizedBox(width: D(12)),
                      Container(
                        width: D(58),
                        height: D(32),
                        padding: EdgeInsets.all(D(4)),
                        decoration: BoxDecoration(
                          color: _compareOn
                              ? const Color(0xFF1677FF)
                              : const Color(0xFFE9EDF3),
                          borderRadius: BorderRadius.circular(D(16)),
                        ),
                        child: Align(
                          alignment: _compareOn
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            width: D(24),
                            height: D(24),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (showBullet) ...[
              SizedBox(height: D(34)),
              Text(
                bullet,
                style: TextStyle(
                  fontSize: D(30),
                  height: 1.4,
                  color: const Color(0xFF202021),
                  fontFamily: 'SourceHanSans',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            SizedBox(height: D(showBullet ? 24 : 40)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: placeholder ? _showAddCategorySheet : null,
              child: SizedBox(
                width: double.infinity,
                height: D(520),
                child: CustomPaint(
                  painter: _CategoryRingPainter(slices, D(1)),
                ),
              ),
            ),
            SizedBox(height: D(36)),
            ...rows,
            if (showExpand) ...[
              SizedBox(height: D(26)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _catExpanded = !_catExpanded),
                child: downHint(_catExpanded ? '收起' : '展开全部', up: _catExpanded),
              ),
              SizedBox(height: D(6)),
            ],
          ],
        ),
      );
    }

    Widget rankRow(
      int rank,
      String title,
      String subtitle,
      String amount,
      String time, {
      Widget? leading,
      VoidCallback? onTitle,
      VoidCallback? onSubtitle,
      VoidCallback? onAmount,
      VoidCallback? onTime,
    }) {
      Widget wrap(Widget child, VoidCallback? onTap) {
        if (onTap == null) return child;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: child,
        );
      }

      return Container(
        margin: EdgeInsets.only(bottom: D(18)),
        padding: EdgeInsets.fromLTRB(D(24), D(24), D(24), D(24)),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5FB),
          borderRadius: BorderRadius.circular(D(24)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: D(62),
              child: leading ??
                  Align(
                    alignment: Alignment.centerLeft,
                    child: txt(
                      '$rank',
                      D(34),
                      const Color(0xFF202021),
                      weight: FontWeight.w700,
                      family: 'AlipayNumber',
                    ),
                  ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  wrap(
                    txt(
                      title,
                      D(31),
                      const Color(0xFF202021),
                      weight: FontWeight.w500,
                    ),
                    onTitle,
                  ),
                  SizedBox(height: D(14)),
                  wrap(
                    txt(subtitle, D(25), const Color(0xFF8A8F99)),
                    onSubtitle,
                  ),
                ],
              ),
            ),
            SizedBox(width: D(12)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                wrap(
                  txt(
                    amount,
                    D(31),
                    const Color(0xFF202021),
                    weight: FontWeight.w600,
                    family: 'AlipayNumber',
                  ),
                  onAmount,
                ),
                SizedBox(height: D(14)),
                wrap(
                  txt(time, D(23), const Color(0xFF8A8F99)),
                  onTime,
                ),
              ],
            ),
          ],
        ),
      );
    }

    Widget rankCard(_AnalysisData data) {
      final placeholder = data.txns.isEmpty && _period == 0;
      final items = data.txns;
      final showExpand = items.length > 3;
      final visible = _rankExpanded ? items.length : math.min(3, items.length);
      final rows = <Widget>[];
      if (placeholder) {
        final sample = _sampleRanks[_income]!;
        for (int i = 0; i < sample.length; i++) {
          final item = sample[i];
          rows.add(rankRow(
            i + 1,
            item['title']!,
            item['category']!,
            '¥${item['amount']}',
            item['time']!,
            onTitle: () => _editSampleField(
              title: '修改排行名称',
              initial: item['title']!,
              onOk: (v) => setState(() => item['title'] = v),
            ),
            onSubtitle: () => _editSampleField(
              title: '修改排行分类',
              initial: item['category']!,
              onOk: (v) => setState(() => item['category'] = v),
            ),
            onAmount: () => _editSampleField(
              title: '修改排行金额',
              initial: item['amount']!,
              onOk: (v) {
                final n = double.tryParse(v.replaceAll('¥', '').replaceAll(',', '').trim());
                if (n == null) return;
                setState(() => item['amount'] = n.toStringAsFixed(2));
              },
            ),
            onTime: () => _editSampleField(
              title: '修改排行日期',
              initial: item['time']!,
              onOk: (v) => setState(() => item['time'] = v),
            ),
          ));
        }
      } else if (items.isEmpty) {
        rows.add(Padding(
          padding: EdgeInsets.symmetric(vertical: D(40)),
          child: Center(
            child: txt('暂无数据', D(30), const Color(0xFF9A9A9A)),
          ),
        ));
      } else {
        for (int i = 0; i < visible; i++) {
          final t = items[i];
          rows.add(rankRow(
            i + 1,
            t.title,
            t.subtitle,
            '¥${fmt(t.money)}',
            t.time,
          ));
        }
      }
      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(28), D(40), D(28), D(28)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: D(4)),
              child: Row(
                children: [
                  Icon(
                    Icons.bar_chart_rounded,
                    size: D(48),
                    color: const Color(0xFF202021),
                  ),
                  SizedBox(width: D(8)),
                  txt(
                    _income ? '收入排行' : '支出排行',
                    D(43),
                    const Color(0xFF202021),
                    weight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            SizedBox(height: D(32)),
            ...rows,
            if (showExpand) ...[
              SizedBox(height: D(6)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _rankExpanded = !_rankExpanded),
                child: downHint(_rankExpanded ? '收起' : '展开全部', up: _rankExpanded),
              ),
              SizedBox(height: D(10)),
            ],
          ],
        ),
      );
    }

    Widget compareCard(_AnalysisData data) {
      final values = data.monthly;
      var maxMonth = 1;
      for (int i = 2; i <= 12; i++) {
        if (values[i - 1] > values[maxMonth - 1]) maxMonth = i;
      }
      final selected = _selectedMonth ?? maxMonth;
      final maxV = values.fold<int>(0, math.max);
      final avg = data.yearAvg;
      final barAreaH = D(300);
      final topPad = D(136);
      final scaleMax = math.max(maxV, avg) * 1.06;
      double yOf(int v) => scaleMax <= 0
          ? 0
          : (v / scaleMax).clamp(0.0, 1.0) * barAreaH;
      final avgY = topPad + barAreaH - yOf(avg);
      final chartH = topPad + barAreaH + D(4);
      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(32), D(40), D(32), D(34)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: D(8)),
              child: Row(
                children: [
                  Transform.translate(
                    offset: Offset(-D(4.5), 0),
                    child: Image.asset(
                      '${_img}cal_icon.png',
                      width: D(60),
                      height: D(60),
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(width: D(2)),
                  txt(
                    '月度对比',
                    D(43),
                    const Color(0xFF202021),
                    weight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            SizedBox(height: D(36)),
            SizedBox(
              height: chartH,
              child: LayoutBuilder(
                builder: (ctx, c) {
                  final colW = c.maxWidth / 12;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: avgY,
                        child: CustomPaint(
                          size: Size(c.maxWidth, D(2)),
                          painter: _DashLinePainter(
                            color: const Color(0xFFBFC4CC),
                            stroke: D(1.4),
                          ),
                        ),
                      ),
                      Positioned(
                        left: D(8),
                        top: avgY - D(32),
                        child: ColoredBox(
                          color: Colors.white,
                          child: txt(
                            fmt(avg),
                            D(22),
                            const Color(0xFF333333),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: D(1.5),
                        child: const ColoredBox(color: Color(0xFFE5E8ED)),
                      ),
                      for (int i = 0; i < 12; i++)
                        Positioned(
                          left: colW * i,
                          width: colW,
                          bottom: 0,
                          height: chartH,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _selectedMonth = i + 1),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  left: (colW - D(28)) / 2,
                                  bottom: D(1),
                                  width: D(28),
                                  height: yOf(values[i]),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: i + 1 == selected
                                          ? const Color(0xFF1677FF)
                                          : const Color(0xFFBFDEFF),
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(D(12)),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      // 选中月份气泡
                      Positioned(
                        left: (colW * (selected - 1) + colW / 2 - D(96))
                            .clamp(0.0, c.maxWidth - D(192)),
                        top: (topPad + barAreaH - yOf(values[selected - 1]) - D(98))
                            .clamp(0.0, chartH - D(90)),
                        width: D(192),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: D(14), vertical: D(10)),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1677FF),
                            borderRadius: BorderRadius.circular(D(16)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              txt(
                                '2026年$selected月',
                                D(22),
                                Colors.white,
                                weight: FontWeight.w500,
                              ),
                              SizedBox(height: D(8)),
                              txt(
                                '¥${fmt(values[selected - 1])} ›',
                                D(22),
                                Colors.white,
                                weight: FontWeight.w600,
                                family: 'AlipayNumber',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: D(14)),
            Row(
              children: [
                for (int m = 1; m <= 12; m++)
                  Expanded(
                    child: Center(
                      child: txt(
                        '$m',
                        D(24),
                        m == selected
                            ? const Color(0xFF1677FF)
                            : const Color(0xFF8A8F99),
                        weight: m == selected ? FontWeight.w600 : FontWeight.w400,
                        family: 'AlipayNumber',
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: D(20)),
            Center(
              child: txt(
                '－ 月${_income ? "收入" : "支出"}均值',
                D(24),
                const Color(0xFF8A8F99),
              ),
            ),
          ],
        ),
      );
    }

    Widget cityCard(_AnalysisData data) {
      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(40), D(40), D(40), D(32)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: D(48),
                  color: const Color(0xFF202021),
                ),
                SizedBox(width: D(8)),
                txt(
                  '城市解锁',
                  D(43),
                  const Color(0xFF202021),
                  weight: FontWeight.w700,
                ),
              ],
            ),
            SizedBox(height: D(30)),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: '• 已经在1个城市使用线下支付，'),
                  TextSpan(
                    text: '东莞',
                    style: TextStyle(
                      color: const Color(0xFF1677FF),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(text: '是你消费最多的城市'),
                ],
              ),
              style: TextStyle(
                fontSize: D(30),
                height: 1.4,
                color: const Color(0xFF202021),
                fontFamily: 'SourceHanSans',
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: D(30)),
            Container(
              width: double.infinity,
              height: D(400),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF4F8FE), Color(0xFFE9F1FB)],
                ),
                borderRadius: BorderRadius.circular(D(24)),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CitySkylinePainter(
                        color: const Color(0xFFDCE9F8),
                        unit: D(1),
                      ),
                    ),
                  ),
                  Positioned(
                    top: D(96),
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        txt(
                          '${data.count}笔',
                          D(26),
                          const Color(0xFF1677FF),
                          weight: FontWeight.w600,
                        ),
                        SizedBox(height: D(8)),
                        txt(
                          '东莞',
                          D(84),
                          const Color(0xFF1677FF),
                          weight: FontWeight.w700,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: D(24),
                    bottom: D(20),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: D(26),
                          color: const Color(0xFF8A8F99),
                        ),
                        SizedBox(width: D(6)),
                        txt('01/01', D(24), const Color(0xFF8A8F99)),
                      ],
                    ),
                  ),
                  Positioned(
                    right: D(24),
                    bottom: D(20),
                    child: txt('2026', D(24), const Color(0xFF8A8F99)),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget payMethodCard(_AnalysisData data) {
      var hbMoney = 0;
      var hbCount = 0;
      var jtMoney = 0;
      var jtCount = 0;
      for (final b in ZfbBillStore.instance.bills) {
        if (!b.includeInStats || b.changeType == 1) continue;
        if (b.payMethod.contains('花呗')) {
          hbMoney += b.money;
          hbCount++;
        } else if (b.payMethod.contains('交通') ||
            b.payMethod.contains('储蓄卡')) {
          jtMoney += b.money;
          jtCount++;
        }
      }
      Widget row(String asset, String name, int money, int count) {
        return Container(
          height: D(116),
          padding: EdgeInsets.symmetric(horizontal: D(26)),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5FB),
            borderRadius: BorderRadius.circular(D(28)),
          ),
          child: Row(
            children: [
              Image.asset(
                '${_na}$asset',
                width: D(52),
                height: D(52),
                fit: BoxFit.contain,
              ),
              SizedBox(width: D(24)),
              Expanded(
                child: txt(
                  name,
                  D(32),
                  const Color(0xFF202021),
                  weight: FontWeight.w500,
                ),
              ),
              txt(
                '¥${fmt(money)}($count笔)',
                D(28),
                const Color(0xFF202021),
                weight: FontWeight.w600,
              ),
              SizedBox(width: D(14)),
              smallArrow(),
            ],
          ),
        );
      }

      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(40), D(40), D(40), D(36)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.credit_card,
                  size: D(44),
                  color: const Color(0xFF202021),
                ),
                SizedBox(width: D(14)),
                txt(
                  '支出方式',
                  D(43),
                  const Color(0xFF202021),
                  weight: FontWeight.w700,
                ),
              ],
            ),
            SizedBox(height: D(32)),
            row('ali_paycode_method_huabei.png', '花呗', hbMoney, hbCount),
            SizedBox(height: D(18)),
            row('icon_bank_logo_com2.png', '交通银行储蓄卡(6666)', jtMoney, jtCount),
          ],
        ),
      );
    }

    Widget savingCard(_AnalysisData data, {required bool yearly}) {
      const tops = [
        '花呗立减',
        '到店支付立减券',
        '网上消费红包',
      ];
      Widget stat(String label, String value, String sub) {
        return Expanded(
          child: Column(
            children: [
              txt(label, D(28), const Color(0xFF3D4147), weight: FontWeight.w500),
              SizedBox(height: D(18)),
              txt(
                value,
                D(50),
                const Color(0xFF202021),
                weight: FontWeight.w600,
                family: 'AlipayNumber',
              ),
              SizedBox(height: D(16)),
              txt(sub, D(24), const Color(0xFF8A8F99)),
            ],
          ),
        );
      }

      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(40), D(40), D(40), D(36)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.savings_outlined,
                  size: D(44),
                  color: const Color(0xFF202021),
                ),
                SizedBox(width: D(14)),
                txt(
                  '省钱建议',
                  D(43),
                  const Color(0xFF202021),
                  weight: FontWeight.w700,
                ),
              ],
            ),
            SizedBox(height: D(44)),
            Row(
              children: [
                stat(
                  yearly ? '今年已省 ›' : '本月已省 ›',
                  '0.00',
                  '已省0笔',
                ),
                stat(
                  yearly ? '最省月份 ›' : '最省日 ›',
                  yearly ? '1月' : '12月31日',
                  '省下0.00元',
                ),
              ],
            ),
            SizedBox(height: D(42)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: D(24), vertical: D(18)),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5FB),
                borderRadius: BorderRadius.circular(D(24)),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < tops.length; i++)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: D(12)),
                      child: Row(
                        children: [
                          SizedBox(
                            width: D(86),
                            child: txt(
                              'TOP${i + 1}',
                              D(25),
                              const Color(0xFF9AA5B1),
                              weight: FontWeight.w600,
                              family: 'AlipayNumber',
                            ),
                          ),
                          Expanded(
                            child: txt(
                              tops[i],
                              D(29),
                              const Color(0xFF202021),
                              weight: FontWeight.w500,
                            ),
                          ),
                          txt(
                            '已省0.00元',
                            D(25),
                            const Color(0xFFF2637A),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget moreAnalysisCard() {
      return Container(
        width: double.infinity,
        height: D(142),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFF6E5), Color(0xFFFFF9EF)],
          ),
          borderRadius: BorderRadius.circular(D(28)),
        ),
        child: Stack(
          children: [
            Positioned(
              left: D(34),
              top: 0,
              bottom: 0,
              child: Row(
                children: [
                  txt(
                    '更多分析',
                    D(34),
                    const Color(0xFF202021),
                    weight: FontWeight.w600,
                  ),
                  SizedBox(width: D(18)),
                  txt('理财分析', D(26), const Color(0xFF8A8F99)),
                ],
              ),
            ),
            Positioned(
              right: D(26),
              top: D(22),
              child: Icon(
                Icons.savings_rounded,
                size: D(88),
                color: const Color(0xFFFFD37A),
              ),
            ),
          ],
        ),
      );
    }

    Widget listEnd() {
      return Column(
        children: [
          SizedBox(
            width: P(1170),
            height: D(90),
            child: Image.asset(
              '${_na}ali_an_foot.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
          ),
          SizedBox(height: D(120)),
        ],
      );
    }

    // 周度小结卡
    Widget weekSummary(_AnalysisData data) {
      final weekNames = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      final dates = ['12.14', '12.15', '今天', '12.17', '12.18', '12.19', '12.20'];
      final maxV = math.max(
        data.weekDays.fold<int>(0, math.max),
        data.lastWeekDays.fold<int>(0, math.max),
      );
      final barH = D(410);
      double hOf(int v) => maxV <= 0 ? 0 : (v / maxV) * barH;
      return whiteCard(
        padding: EdgeInsets.fromLTRB(D(40), D(40), D(36), D(34)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Transform.translate(
                  offset: Offset(-D(4.5), 0),
                  child: Image.asset(
                    '${_img}cal_icon.png',
                    width: D(60),
                    height: D(60),
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(width: D(2)),
                txt(
                  '一周小结',
                  D(43),
                  const Color(0xFF202021),
                  weight: FontWeight.w700,
                ),
              ],
            ),
            SizedBox(height: D(34)),
            Row(
              children: [
                Container(
                  width: D(12),
                  height: D(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFA9CFFB),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: D(10)),
                txt('上周', D(26), const Color(0xFF8A8F99)),
                SizedBox(width: D(36)),
                Container(
                  width: D(12),
                  height: D(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1677FF),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: D(10)),
                txt(
                  '本周',
                  D(26),
                  const Color(0xFF202021),
                  weight: FontWeight.w500,
                ),
              ],
            ),
            SizedBox(height: D(12)),
            SizedBox(
              height: barH + D(2),
              child: LayoutBuilder(
                builder: (ctx, c) {
                  final colW = c.maxWidth / 7;
                  return Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: D(1.5),
                        child: const ColoredBox(color: Color(0xFFE5E8ED)),
                      ),
                      for (int i = 0; i < 7; i++)
                        Positioned(
                          left: colW * i,
                          width: colW,
                          bottom: 0,
                          height: barH,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: D(18),
                                height: hOf(data.lastWeekDays[i]),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFB9DAFE),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(D(9)),
                                  ),
                                ),
                              ),
                              SizedBox(width: D(8)),
                              Container(
                                width: D(18),
                                height: hOf(data.weekDays[i]),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1677FF),
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(D(9)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: D(16)),
            Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: txt(weekNames[i], D(23), const Color(0xFF6B6F76)),
                    ),
                  ),
              ],
            ),
            SizedBox(height: D(16)),
            Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: D(4)),
                      child: Container(
                        height: D(124),
                        decoration: BoxDecoration(
                          color: i == 2
                              ? const Color(0xFF6F9CF9)
                              : const Color(0xFFF0F4FA),
                          borderRadius: BorderRadius.circular(D(22)),
                        ),
                        child: Column(
                          children: [
                            SizedBox(height: D(28)),
                            txt(
                              dates[i],
                              D(25),
                              i == 2
                                  ? Colors.white
                                  : const Color(0xFF202021),
                              weight: FontWeight.w500,
                            ),
                            SizedBox(height: D(20)),
                            txt(
                              fmt(data.weekDays[i]),
                              D(21),
                              i == 2
                                  ? Colors.white
                                  : const Color(0xFF8A8F99),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    // ------------------------------------------------------------- 滚动内容
    Widget scrollContent() {
      final data = _AnalysisData.fromStore(_period, _income);
      Widget gap([double v = 36]) => SizedBox(height: D(v));
      Widget section(Widget child, {Key? key}) => Padding(
            key: key,
            padding: EdgeInsets.symmetric(horizontal: D(36)),
            child: child,
          );

      // 原版实测：白卡 726..884、左右各留 36、上方小三角指向横幅；
      // 第一行黑体提示 + 第二行蓝色“点击修改”，右上 X 可关闭。
      Widget investNotice() => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: D(88),
                top: -D(15),
                child: CustomPaint(
                  size: Size(D(38), D(15)),
                  painter: _NoticeArrowPainter(),
                ),
              ),
              Container(
                height: D(158),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(D(16)),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: D(36),
                      top: D(41),
                      right: D(80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '有投资理财交易默认不计入收支统计。如需加入统计，请',
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.visible,
                            style: TextStyle(
                              fontSize: D(36),
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF111111),
                              fontFamily: 'SourceHanSans',
                              decoration: TextDecoration.none,
                            ),
                          ),
                          SizedBox(height: D(14)),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _showAnalysisEditSheet,
                            child: Text(
                              '点击修改',
                              style: TextStyle(
                                fontSize: D(36),
                                height: 1.0,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1677FF),
                                fontFamily: 'SourceHanSans',
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: D(124),
                      top: D(39),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _noticeHidden = true),
                        child: Icon(Icons.close,
                            size: D(34), color: const Color(0xFF9A9A9A)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

      if (_period == 0) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            weekScrollHead(),
            analysisBanner(data),
            gap(40),
            section(weekSummary(data)),
            gap(36),
            section(rankCard(data)),
            if (!_income) ...[
              gap(36),
              section(categoryCard(data, compareLabel: '对比上周')),
            ],
            gap(20),
            listEnd(),
          ],
        );
      }
      if (_period == 1 && !_income) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            analysisBanner(data),
            if (_noticeHidden)
              gap(28)
            else ...[
              gap(40),
              section(investNotice()),
              gap(33),
            ],
            subTabs(apk: true),
            gap(9),
            section(monthSummary(data)),
            gap(36),
            section(categoryCard(data, compareLabel: '对比上月'), key: _monthCatKey),
            gap(36),
            section(payMethodCard(data)),
            gap(36),
            section(savingCard(data, yearly: false), key: _monthSavingKey),
            gap(20),
            listEnd(),
          ],
        );
      }
      if (_period == 1 && _income) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            analysisBanner(data),
            gap(40),
            section(monthSummary(data)),
            gap(36),
            section(rankCard(data)),
            gap(20),
            listEnd(),
          ],
        );
      }
      if (_period == 2 && _income) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            analysisBanner(data),
            gap(40),
            section(compareCard(data)),
            gap(36),
            section(rankCard(data)),
            gap(36),
            section(moreAnalysisCard()),
            gap(20),
            listEnd(),
          ],
        );
      }
      // 年度支出
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          analysisBanner(data),
          gap(28),
          subTabs(apk: true),
          gap(9),
          section(
            categoryCard(data, compareLabel: '对比上年', showBullet: false),
            key: _yearCatKey,
          ),
          gap(36),
          section(compareCard(data), key: _yearCompareKey),
          gap(36),
          section(cityCard(data)),
          gap(36),
          section(rankCard(data)),
          gap(36),
          section(payMethodCard(data)),
          gap(36),
          section(savingCard(data, yearly: true), key: _yearSavingKey),
          gap(36),
          section(moreAnalysisCard()),
          gap(20),
          listEnd(),
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFF0F5F9),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F5F9),
        body: Stack(
          children: [
            // 背景渐变
            Positioned.fill(
              child: Container(color: const Color(0xFFF0F5F9)),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: D(420),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF6F9FC), Color(0xFFF0F5F9)],
                  ),
                ),
              ),
            ),
            // 滚动内容
            Positioned.fill(
              child: ListenableBuilder(
                listenable: ZfbBillStore.instance,
                builder: (context, _) => SingleChildScrollView(
                  controller: _sc,
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: _period == 0 ? D(223) : D(348),
                  ),
                  child: scrollContent(),
                ),
              ),
            ),
            if (_subPinned && _hasTabs)
              Positioned(
                top: D(306),
                left: 0,
                right: 0,
                child: ColoredBox(
                  color: const Color(0xFFF0F5F9),
                  child: Padding(
                    padding: EdgeInsets.only(top: D(30)),
                    child: subTabs(apk: true),
                  ),
                ),
              ),
            // 固定头部（遮挡滚动内容）
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _period == 0 ? D(188) : D(310),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF7FAFD), Color(0xFFEEF3F7)],
                  ),
                ),
                child: header(withDate: _period != 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashLinePainter extends CustomPainter {
  _DashLinePainter({required this.color, required this.stroke});
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = stroke;
    final y = size.height / 2;
    final dash = stroke * 4;
    final gap = stroke * 3;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        p,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashLinePainter old) =>
      old.color != color || old.stroke != stroke;
}

class _CitySkylinePainter extends CustomPainter {
  _CitySkylinePainter({required this.color, required this.unit});
  final Color color;
  final double unit;

  @override
  void paint(Canvas canvas, Size size) {
    double D(num v) => v * unit;
    final p = Paint()..color = color.withOpacity(0.55);
    final p2 = Paint()..color = color.withOpacity(0.35);
    final buildings = <List<double>>[
      [90, 86, 120],
      [200, 70, 200],
      [290, 110, 150],
      [430, 78, 240],
      [530, 96, 170],
      [660, 82, 220],
      [770, 104, 140],
      [890, 92, 110],
    ];
    for (int i = 0; i < buildings.length; i++) {
      final b = buildings[i];
      final x = D(b[0]) * size.width / D(1080);
      final w = D(b[1]) * size.width / D(1080);
      final h = D(b[2]);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, w, h),
          Radius.circular(D(8)),
        ),
        i.isEven ? p : p2,
      );
    }
  }

  @override
  bool shouldRepaint(_CitySkylinePainter old) =>
      old.color != color || old.unit != unit;
}

/// 账单分析页提示卡顶部白色小三角（指向横幅）。
class _NoticeArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

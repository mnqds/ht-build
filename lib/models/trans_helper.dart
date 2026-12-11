import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/app_persist.dart';

/// 转账助手卡片类型（对标竞品截图）：
/// summary=转账收款汇总通知 daily=收款日报 weekly=收款周报 monthly=收款月报
/// time=时间条（同微信支付页「新增时间」）
enum TransHelperCardType { summary, daily, weekly, monthly, time }

/// 日报时间范围：yesterday=昨日 today=今日（周报/月报不用）
enum TransHelperDailyScope { yesterday, today }

/// 转账助手页面生成的卡片数据
class TransHelperCard {
  TransHelperCardType type;
  TransHelperDailyScope scope;
  DateTime sendTime; // 汇总通知「发送时间」
  double total; // 大金额（总额）
  double received; // 「收款」金额（说明文本用）
  double amount; // 转账金额（汇总通知详情行用）
  int count; // 收款笔数（汇总）
  String person; // 转账人（汇总）
  int month; // 月份（说明文本用）

  TransHelperCard({
    required this.type,
    this.scope = TransHelperDailyScope.yesterday,
    DateTime? sendTime,
    this.total = 100.00,
    this.received = 100.00,
    this.amount = 100.00,
    this.count = 1,
    this.person = '他',
    this.month = 7,
  }) : sendTime = sendTime ?? DateTime.now();

  // ---- 展示文案（句式全部来自截图） ----

  String get title => switch (type) {
        TransHelperCardType.summary => '转账收款汇总通知',
        TransHelperCardType.daily => '收款日报',
        TransHelperCardType.weekly => '收款周报',
        TransHelperCardType.monthly => '收款月报',
        TransHelperCardType.time => '',
      };

  /// 大金额上方标签：今日收款总额:/昨日收款总额:/上周收款总额:/上个月收款总额:
  String get totalLabel => switch (type) {
        TransHelperCardType.summary => '今日收款总额',
        TransHelperCardType.daily => scope == TransHelperDailyScope.today
            ? '今日收款总额'
            : '昨日收款总额',
        TransHelperCardType.weekly => '上周收款总额',
        TransHelperCardType.monthly => '上个月收款总额',
        TransHelperCardType.time => '',
      };

  /// 「说明」文本：daily/weekly='7月已收款¥100.00元'，monthly='7月收入较6月有提升'
  String get note {
    final prev = month <= 1 ? 12 : month - 1;
    return switch (type) {
      TransHelperCardType.monthly => '$month月收入较$prev月有提升',
      _ => '$month月已收款¥${received.toStringAsFixed(2)}元',
    };
  }

  /// 汇总行：今日收款1笔
  String get summaryLine => '今日收款$count笔';

  /// 详情行（橙色）：他向你转账 100.00 元，点击可备注订单信息
  String get detailLine =>
      '$person向你转账 ${amount.toStringAsFixed(2)} 元，点击可备注订单信息';

  /// 卡片时间：10月17日 23:02
  String get timeLabel =>
      '${sendTime.month}月${sendTime.day}日 '
      '${sendTime.hour.toString().padLeft(2, '0')}:'
      '${sendTime.minute.toString().padLeft(2, '0')}';

  /// 发送时间输入框文本：2026-10-17 23:03:34
  String get sendTimeFull =>
      '${sendTime.year.toString().padLeft(4, '0')}-'
      '${sendTime.month.toString().padLeft(2, '0')}-'
      '${sendTime.day.toString().padLeft(2, '0')} '
      '${sendTime.hour.toString().padLeft(2, '0')}:'
      '${sendTime.minute.toString().padLeft(2, '0')}:'
      '${sendTime.second.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'type': type.index,
        'scope': scope.index,
        'sendTime': sendTime.millisecondsSinceEpoch,
        'total': total,
        'received': received,
        'amount': amount,
        'count': count,
        'person': person,
        'month': month,
      };

  static TransHelperCard fromJson(Map<String, dynamic> m) => TransHelperCard(
        type: TransHelperCardType.values[m['type'] as int? ?? 0],
        scope: TransHelperDailyScope.values[m['scope'] as int? ?? 0],
        sendTime: DateTime.fromMillisecondsSinceEpoch(m['sendTime'] as int? ?? 0),
        total: (m['total'] as num?)?.toDouble() ?? 100.00,
        received: (m['received'] as num?)?.toDouble() ?? 100.00,
        amount: (m['amount'] as num?)?.toDouble() ?? 100.00,
        count: m['count'] as int? ?? 1,
        person: m['person'] as String? ?? '他',
        month: m['month'] as int? ?? 7,
      );
}

/// 转账助手卡片 store（新增的卡片插到最前，持久化到 SharedPreferences）
class TransHelperStore extends ChangeNotifier {
  TransHelperStore._();
  static final TransHelperStore instance = TransHelperStore._();

  final List<TransHelperCard> cards = [];
  bool persistLoading = false;

  void add(TransHelperCard c) {
    cards.insert(0, c);
    _changed();
  }

  void update() => _changed();

  void remove(TransHelperCard c) {
    cards.remove(c);
    _changed();
  }

  void _changed() {
    if (persistLoading) return;
    notifyListeners();
    AppPersist.instance.saveTransHelper();
  }

  void loadFromJson(String? s) {
    cards.clear();
    if (s == null || s.isEmpty) return;
    try {
      final arr = jsonDecode(s) as List<dynamic>;
      for (final e in arr) {
        if (e is Map<String, dynamic>) cards.add(TransHelperCard.fromJson(e));
      }
    } catch (_) {}
  }
}

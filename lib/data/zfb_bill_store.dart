import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 支付宝账单（原 BillDetailEntity：zfb_bill_detail / zfb_balance_bill 表）
class ZfbBill {
  final int type; // 1红包 2转账 3群收款 4二维码收付款 5自定义
  final int changeType; // 1收入 0支出
  final String title; // billTitle
  final String head; // billHead 头像/图片路径（空→无）
  final int transferTime; // ms
  final int money; // 分
  final String payNote; // 账单类型（Spinner aliBillType 项）
  final int isShowCode; // 是否显示扫码退款 0/1
  final bool isBalance; // createType==2 → 余额页账单（zfb_balance_bill）

  const ZfbBill({
    required this.type,
    required this.changeType,
    required this.title,
    this.head = '',
    required this.transferTime,
    required this.money,
    this.payNote = '转账红包',
    this.isShowCode = 0,
    required this.isBalance,
  });
}

/// 单例账单仓库，页面用 ListenableBuilder 监听刷新
class ZfbBillStore extends ChangeNotifier {
  ZfbBillStore._();
  static final ZfbBillStore instance = ZfbBillStore._();

  final List<ZfbBill> bills = [];

  void add(ZfbBill b) {
    bills.insert(0, b);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= bills.length) return;
    bills.removeAt(index);
    notifyListeners();
  }

  /// 加载中标志：load 时不触发 save
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveZfbBills();
    });
  }

  List<ZfbBill> billsOf(bool balance) =>
      bills.where((b) => b.isBalance == balance).toList();

  /// 余额页账单标题（原 ln2.updateTitle）
  static String balanceTitle(ZfbBill b) {
    switch (b.type) {
      case 1:
        return b.changeType == 1 ? '收到普通红包' : '发普通红包';
      case 2:
        return '转账-${b.title}';
      case 4:
        return b.changeType == 1 ? '二维码收款-来自${b.title}' : '扫二维码付款-给${b.title}';
      case 5:
        return '扫二维码付款-给${b.title}';
      case 3:
        return '群收款-${b.title}';
      default:
        return b.title;
    }
  }

  /// 账单页标题（原 nn2）
  static String listTitle(ZfbBill b) {
    if (b.changeType == 0) {
      switch (b.type) {
        case 1:
          return '微信红包-发给${b.title}';
        case 2:
          return '转账-转给${b.title}';
        case 4:
          return '扫付款码付款-给${b.title}';
        default:
          return b.title;
      }
    }
    switch (b.type) {
      case 1:
        return '微信红包-来自${b.title}';
      case 2:
        return '转账-来自${b.title}';
      case 4:
        return '付款码收款-来自${b.title}';
      default:
        return b.title;
    }
  }

  /// 原 k12.getMillon = yyyy-MM-dd HH:mm:ss（余额页时间）
  static String fmtFull(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final p = (int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} '
        '${p(d.hour)}:${p(d.minute)}:${p(d.second)}';
  }

  /// 原 nn2 时间：昨天→「昨天 HH:mm」/ 今天→「今天 HH:mm」/ 其他→「MM-dd HH:mm」
  static String fmtListTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final p = (int v) => v.toString().padLeft(2, '0');
    final hm = '${p(d.hour)}:${p(d.minute)}';
    final today = d.year == now.year && d.month == now.month && d.day == now.day;
    final yest = DateTime(now.year, now.month, now.day - 1);
    final isYest =
        d.year == yest.year && d.month == yest.month && d.day == yest.day;
    if (isYest) return '昨天 $hm';
    if (today) return '今天 $hm';
    return '${p(d.month)}-${p(d.day)} $hm';
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../res/r_img.dart';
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
  final String remark; // 转账备注
  final bool includeInStats; // 是否计入收支统计
  final String customTitle; // 非空时覆盖 balanceTitle/listTitle 的计算结果（保留原版默认文案）
  final String txn; // 非空时作为交易号展示（空→按 transferTime 自动生成）
  // ---- 原版「编辑账单」页字段 ----
  final bool showNameArrow; // 名称右箭头
  final bool showStatusArrow; // 状态右箭头
  final bool showListStatus; // 账单列表：显示交易状态
  final String tradeStatus; // 交易状态（空→按标题推导）
  final String listTitleOverride; // 列表显示标题（空→customTitle）
  final String listSubtitleOverride; // 列表分类文字（空→payNote）
  final bool showOrderCode; // 显示订单号条码
  final bool showMiniProgram; // 商家小程序
  final bool showOrderDetail; // 订单详情
  final bool showConsumeFootprint; // 我的消费图鉴入口
  final bool showSatisfaction; // 显示消费满意度评分
  final String payMethod; // 收款方式
  final List<String> bottomFeatures; // 底部功能预览
  final String tag; // 账单标签
  final bool showTradeDetail; // 交易详情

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
    this.remark = '转账',
    this.includeInStats = true,
    this.customTitle = '',
    this.txn = '',
    this.showNameArrow = true,
    this.showStatusArrow = false,
    this.showListStatus = false,
    this.tradeStatus = '',
    this.listTitleOverride = '',
    this.listSubtitleOverride = '',
    this.showOrderCode = true,
    this.showMiniProgram = false,
    this.showOrderDetail = false,
    this.showConsumeFootprint = true,
    this.showSatisfaction = false,
    this.payMethod = '余额',
    this.bottomFeatures = const ['联系收款方', '查看往来记录', '往来流水证明', '申请电子回单'],
    this.tag = '',
    this.showTradeDetail = false,
  });

  ZfbBill copyWith({
    int? type,
    int? changeType,
    String? title,
    String? head,
    int? transferTime,
    int? money,
    String? payNote,
    int? isShowCode,
    bool? isBalance,
    String? remark,
    bool? includeInStats,
    String? customTitle,
    String? txn,
    bool? showNameArrow,
    bool? showStatusArrow,
    bool? showListStatus,
    String? tradeStatus,
    String? listTitleOverride,
    String? listSubtitleOverride,
    bool? showOrderCode,
    bool? showMiniProgram,
    bool? showOrderDetail,
    bool? showConsumeFootprint,
    bool? showSatisfaction,
    String? payMethod,
    List<String>? bottomFeatures,
    String? tag,
    bool? showTradeDetail,
  }) {
    return ZfbBill(
      type: type ?? this.type,
      changeType: changeType ?? this.changeType,
      title: title ?? this.title,
      head: head ?? this.head,
      transferTime: transferTime ?? this.transferTime,
      money: money ?? this.money,
      payNote: payNote ?? this.payNote,
      isShowCode: isShowCode ?? this.isShowCode,
      isBalance: isBalance ?? this.isBalance,
      remark: remark ?? this.remark,
      includeInStats: includeInStats ?? this.includeInStats,
      customTitle: customTitle ?? this.customTitle,
      txn: txn ?? this.txn,
      showNameArrow: showNameArrow ?? this.showNameArrow,
      showStatusArrow: showStatusArrow ?? this.showStatusArrow,
      showListStatus: showListStatus ?? this.showListStatus,
      tradeStatus: tradeStatus ?? this.tradeStatus,
      listTitleOverride: listTitleOverride ?? this.listTitleOverride,
      listSubtitleOverride: listSubtitleOverride ?? this.listSubtitleOverride,
      showOrderCode: showOrderCode ?? this.showOrderCode,
      showMiniProgram: showMiniProgram ?? this.showMiniProgram,
      showOrderDetail: showOrderDetail ?? this.showOrderDetail,
      showConsumeFootprint: showConsumeFootprint ?? this.showConsumeFootprint,
      showSatisfaction: showSatisfaction ?? this.showSatisfaction,
      payMethod: payMethod ?? this.payMethod,
      bottomFeatures: bottomFeatures ?? this.bottomFeatures,
      tag: tag ?? this.tag,
      showTradeDetail: showTradeDetail ?? this.showTradeDetail,
    );
  }
}

/// 单例账单仓库，页面用 ListenableBuilder 监听刷新
class ZfbBillStore extends ChangeNotifier {
  ZfbBillStore._();
  static final ZfbBillStore instance = ZfbBillStore._();

  final List<ZfbBill> bills = [];

  // ---------- 月度统计人工改数（账单页/分析页「修改数据」） ----------
  // key 为 'yyyy-M'（如 '2026-12'）；值单位为分。存在即覆盖自动统计。
  final Map<String, int> monthExpense = {};
  final Map<String, int> monthIncome = {};
  final Map<String, int> monthSaved = {};
  final Map<String, int> monthCount = {};
  int monthBudgetFen = 0;

  void setMonthExpense(String key, int? fen) {
    if (fen == null) {
      monthExpense.remove(key);
    } else {
      monthExpense[key] = fen;
    }
    notifyListeners();
  }

  void setMonthIncome(String key, int? fen) {
    if (fen == null) {
      monthIncome.remove(key);
    } else {
      monthIncome[key] = fen;
    }
    notifyListeners();
  }

  void setMonthSaved(String key, int? fen) {
    if (fen == null || fen == 0) {
      monthSaved.remove(key);
    } else {
      monthSaved[key] = fen;
    }
    notifyListeners();
  }

  void setMonthCount(String key, int? count) {
    if (count == null) {
      monthCount.remove(key);
    } else {
      monthCount[key] = count;
    }
    notifyListeners();
  }

  void setMonthBudget(int fen) {
    monthBudgetFen = fen;
    notifyListeners();
  }

  void add(ZfbBill b) {
    bills.insert(0, b);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= bills.length) return;
    bills.removeAt(index);
    notifyListeners();
  }

  // ---------- 单条修改（修改数据功能） ----------

  void _mutate(int index, ZfbBill Function(ZfbBill) f) {
    if (index < 0 || index >= bills.length) return;
    bills[index] = f(bills[index]);
    notifyListeners();
  }

  void updateMoney(int index, int fen) =>
      _mutate(index, (b) => b.copyWith(money: fen));

  void updateTime(int index, int ms) =>
      _mutate(index, (b) => b.copyWith(transferTime: ms));

  void setChangeType(int index, int changeType) =>
      _mutate(index, (b) => b.copyWith(changeType: changeType));

  /// 修改对方账户：同时更新底层 title 与展示用 customTitle
  void updateTitle(int index, String title) {
    final t = title.trim();
    if (t.isEmpty) return;
    _mutate(index, (b) => b.copyWith(title: t, customTitle: t));
  }

  void updateTxn(int index, String txn) =>
      _mutate(index, (b) => b.copyWith(txn: txn.trim()));

  void updateHead(int index, String head) =>
      _mutate(index, (b) => b.copyWith(head: head));

  void updatePayNote(int index, String payNote) =>
      _mutate(index, (b) => b.copyWith(payNote: payNote));

  void updateRemark(int index, String remark) =>
      _mutate(index, (b) => b.copyWith(remark: remark));

  void updateIncludeInStats(int index, bool include) =>
      _mutate(index, (b) => b.copyWith(includeInStats: include));

  /// 通用字段补丁，供原版「编辑账单」页使用。
  void patch(int index, ZfbBill Function(ZfbBill) f) => _mutate(index, f);

  /// 仅修改交易方名称（区别于「列表显示标题」）。
  void updatePartyName(int index, String name) {
    final t = name.trim();
    if (t.isEmpty) return;
    _mutate(index, (b) => b.copyWith(title: t));
  }

  /// 修改对方账户，保留「转账-xxx」「红包-发给xxx」等列表标题结构。
  void updateAccount(int index, String account) {
    final t = account.trim();
    if (t.isEmpty) return;
    _mutate(index, (b) {
      var custom = b.customTitle;
      if (custom.isNotEmpty && b.title.isNotEmpty) {
        custom = custom.replaceAll(b.title, t);
      }
      return b.copyWith(title: t, customTitle: custom);
    });
  }

  /// 首次启动播种默认余额明细（保留原版截图文案，customTitle 精确覆盖）。
  /// 仅当无任何持久化数据时由 AppPersist.loadZfbBills 调用。
  void seedDefault() {
    if (bills.isNotEmpty) return;
    bills.addAll([
      ZfbBill(
        type: 1,
        changeType: 1,
        title: 'TestBZ',
        transferTime: _dt(2026, 12, 12, 13, 18, 37),
        money: 15800,
        isBalance: true,
        remark: '红包',
        customTitle: '发红包-退款',
      ),
      ZfbBill(
        type: 2,
        changeType: 1,
        title: 'TestBZ',
        head: RImg.rrAvatarFriend,
        transferTime: _dt(2026, 12, 11, 13, 24, 52),
        money: 8800,
        isBalance: true,
        customTitle: '转账-TestBZ',
      ),
      ZfbBill(
        type: 1,
        changeType: 0,
        title: 'TestBZ',
        transferTime: _dt(2026, 12, 11, 13, 18, 37),
        money: 15800,
        isBalance: true,
        customTitle: '红包-发给TestBZ',
      ),
      ZfbBill(
        type: 2,
        changeType: 0,
        title: 'TestBZ',
        head: RImg.rrAvatarFriend,
        transferTime: _dt(2026, 12, 11, 1, 36, 9),
        money: 10000,
        isBalance: true,
        customTitle: '转账-TestBZ',
      ),
      ZfbBill(
        type: 2,
        changeType: 1,
        title: '林晓楠',
        head: RImg.rrAvatarFriend,
        transferTime: _dt(2026, 9, 4, 22, 49, 0),
        money: 20000,
        isBalance: true,
        customTitle: '转账-林晓楠',
      ),
      ZfbBill(
        type: 5,
        changeType: 0,
        title: '星图数码',
        transferTime: _dt(2026, 9, 4, 22, 36, 0),
        money: 999999,
        payNote: '生活服务',
        isBalance: true,
        customTitle: 'Xingu/星图数码 X17 Pro M...',
      ),
      ZfbBill(
        type: 4,
        changeType: 0,
        title: '**思',
        transferTime: _dt(2026, 8, 1, 5, 29, 0),
        money: 5000,
        payNote: '餐饮美食',
        isBalance: true,
        customTitle: '扫二维码付款-给**思',
      ),
      ZfbBill(
        type: 1,
        changeType: 1,
        title: '商品售后',
        transferTime: _dt(2026, 7, 18, 18, 28, 0),
        money: 18888,
        payNote: '退款',
        isBalance: true,
        customTitle: '退款-商品售后',
      ),
    ]);
    notifyListeners();
  }

  static int _dt(int y, int m, int d, int h, int min, int s) =>
      DateTime(y, m, d, h, min, s).millisecondsSinceEpoch;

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
    if (b.customTitle.isNotEmpty) return b.customTitle;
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
    if (b.customTitle.isNotEmpty) return b.customTitle;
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
    final today =
        d.year == now.year && d.month == now.month && d.day == now.day;
    final yest = DateTime(now.year, now.month, now.day - 1);
    final isYest =
        d.year == yest.year && d.month == yest.month && d.day == yest.day;
    if (isYest) return '昨天 $hm';
    if (today) return '今天 $hm';
    return '${p(d.month)}-${p(d.day)} $hm';
  }

  /// 交易号：bill.txn 非空直接用，否则按 transferTime 生成（与原版一致）。
  static String txnOf(ZfbBill b, int index) {
    if (b.txn.isNotEmpty) return b.txn;
    final d = DateTime.fromMillisecondsSinceEpoch(b.transferTime);
    final ymd =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return '${ymd}20004001135999198404${(5799 + index).toString().padLeft(4, '0')}';
  }
}

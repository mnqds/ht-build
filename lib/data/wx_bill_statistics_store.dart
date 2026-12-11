import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 收支统计可变数据层，对标原 APK ha（bill_month / bill_month_user / bill_year 持久化）。
///
/// 原 BillMonthFragment.initBillData / BillYearFragment.initBillData：
/// 首次访问某月/某年时生成随机金额（(nextInt(10000)+100)*100 分）并落库，之后复用。
/// 柱状图月度数据（bill_month_detail 表）：2014-01 起每月一条，
/// 缺失时随机 (nextInt(30000)+100)*100 分。
class WxBillStatisticsStore extends ChangeNotifier {
  WxBillStatisticsStore._();
  static final WxBillStatisticsStore instance = WxBillStatisticsStore._();

  final Random _random = Random();

  /// 月账单分类标题（对标 BillMonthFragment.initBillData 顺序）
  static const List<String> monthExpenditureTitles = [
    '转账', '微信红包', '消费支出', '支付群收款', '亲属卡交易', '二维码收款',
  ];
  static const List<String> monthIncomeTitles = [
    '转账', '微信红包', '退款', '二维码收款', '其他', '经营收款',
  ];
  static const List<String> monthOtherTitles = [
    '零钱充值', '零钱提现', '零钱通转入', '零钱通转出', '信用卡还款',
  ];

  /// 年账单分类标题（对标 BillYearFragment.initBillData 顺序）
  static const List<String> yearExpenditureTitles = [
    '转账', '消费支出', '发红包', '支付群收款', '亲属卡交易',
  ];
  static const List<String> yearIncomeTitles = [
    '收转账', '退款', '收红包', '二维码收款', '其他', '经营收款',
  ];
  static const List<String> yearOtherTitles = [
    '零钱充值', '零钱提现', '零钱通转入', '零钱通转出', '信用卡还款',
  ];

  /// 月账单数据：key = '年-月'
  final Map<String, MonthStatData> _months = {};

  /// 年账单数据：key = '年'
  final Map<String, YearStatData> _years = {};

  /// 柱状图月度收支（bill_month_detail：2014-01 至今，每元每月 in/out）
  final List<BarMonth> _barMonths = [];

  List<BarMonth> get barMonths {
    _ensureBars();
    return _barMonths;
  }

  void _ensureBars() {
    if (_barMonths.isNotEmpty) return;
    final now = DateTime.now();
    for (int y = 2014; y <= now.year; y++) {
      final lastMonth = y == now.year ? now.month : 12;
      for (int m = 1; m <= lastMonth; m++) {
        _barMonths.add(BarMonth(
          year: y,
          month: m,
          moneyIn: (_random.nextInt(30000) + 100) * 100,
          moneyOut: (_random.nextInt(30000) + 100) * 100,
        ));
      }
    }
  }

  /// 某月数据（首次访问随机生成，对标 ha.getBillMonth 空时新建）
  MonthStatData monthData(int year, int month) {
    final key = '$year-$month';
    return _months.putIfAbsent(key, () {
      int r() => (_random.nextInt(10000) + 100) * 100;
      return MonthStatData(
        expenditure: {
          for (final t in monthExpenditureTitles) t: r(),
        },
        income: {
          for (final t in monthIncomeTitles) t: r(),
        },
        other: {
          for (final t in monthOtherTitles) t: r(),
        },
      );
    });
  }

  /// 某年数据（对标 ha.getBillYear）
  YearStatData yearData(int year) {
    final key = '$year';
    return _years.putIfAbsent(key, () {
      int r() => (_random.nextInt(10000) + 100) * 100;
      return YearStatData(
        expenditure: {
          for (final t in yearExpenditureTitles) t: r(),
        },
        income: {
          for (final t in yearIncomeTitles) t: r(),
        },
        other: {
          for (final t in yearOtherTitles) t: r(),
        },
      );
    });
  }

  /// 修改月账单构成金额（原 billConstituteDialog OnSure → saveBillMonth）
  void setMonthCat(int year, int month, int billType, String title, int cents) {
    final d = monthData(year, month);
    final map = billType == 1
        ? d.expenditure
        : billType == 2
            ? d.income
            : d.other;
    map[title] = cents;
    notifyListeners();
  }

  /// 修改年账单构成金额（原 saveBillYear）
  void setYearCat(int year, int billType, String title, int cents) {
    final d = yearData(year);
    final map = billType == 1
        ? d.expenditure
        : billType == 2
            ? d.income
            : d.other;
    map[title] = cents;
    notifyListeners();
  }

  /// 交易笔数（原 ha.saveMonthTransactionNum / saveYearTransactionNum，默认 0）
  int monthCount(int year, int month, int billType) =>
      monthData(year, month).counts[billType] ?? 0;

  void setMonthCount(int year, int month, int billType, int n) {
    monthData(year, month).counts[billType] = n;
    notifyListeners();
  }

  int yearCount(int year, int billType) =>
      yearData(year).counts[billType] ?? 0;

  void setYearCount(int year, int billType, int n) {
    yearData(year).counts[billType] = n;
    notifyListeners();
  }

  /// 月账单总金额 = 对应构成各项之和（编辑构成项后自动联动）
  int monthTotal(int year, int month, int billType) {
    final d = monthData(year, month);
    final map = billType == 1
        ? d.expenditure
        : billType == 2
            ? d.income
            : d.other;
    return map.values.fold(0, (s, v) => s + v);
  }

  // ---- 年账单总金额：始终 = 构成之和（编辑构成项后自动联动，无手动覆盖）----

  /// 年账单总金额（构成累加）
  int yearTotal(int year, int billType) {
    final d = yearData(year);
    final map = billType == 1
        ? d.expenditure
        : billType == 2
            ? d.income
            : d.other;
    return map.values.fold(0, (s, v) => s + v);
  }

  /// 修改柱状图某月金额（原 la 弹窗 OnSure → updateBillMoney）
  void setBarMoney(int year, int month, int billType, int cents) {
    _ensureBars();
    for (final b in barMonths) {
      if (b.year == year && b.month == month) {
        if (billType == 2) {
          b.moneyIn = cents;
        } else {
          b.moneyOut = cents;
        }
        break;
      }
    }
    notifyListeners();
  }

  /// 排行榜用户添加条目（对标 ha.getBillMonthUser(year, month, 1).getBeans()）
  List<BillRankItem> ranking(int year, int month) =>
      monthData(year, month).ranking;

  void addRanking(int year, int month, BillRankItem item) {
    final list = ranking(year, month);
    item.currPos = list.isEmpty ? 1 : list.last.currPos + 1;
    list.add(item);
    notifyListeners();
  }

  void removeRanking(int year, int month, int currPos) {
    ranking(year, month).removeWhere((e) => e.currPos == currPos);
    notifyListeners();
  }

  /// 序列化为可 JSON 编码的结构（AppPersist.saveBillStatistics 用）
  Map<String, dynamic> toPersistJson() {
    return {
      'months': {
        for (final e in _months.entries)
          e.key: {
            'expenditure': Map.of(e.value.expenditure),
            'income': Map.of(e.value.income),
            'other': Map.of(e.value.other),
            'counts': {
              for (final c in e.value.counts.entries) '${c.key}': c.value,
            },
            'ranking': [
              for (final r in e.value.ranking)
                {
                  'currPos': r.currPos,
                  'headUrl': r.headUrl,
                  'title': r.title,
                  'money': r.money,
                },
            ],
          },
      },
      'years': {
        for (final e in _years.entries)
          e.key: {
            'expenditure': Map.of(e.value.expenditure),
            'income': Map.of(e.value.income),
            'other': Map.of(e.value.other),
            'counts': {
              for (final c in e.value.counts.entries) '${c.key}': c.value,
            },
          },
      },
      'bars': [
        for (final b in _barMonths)
          {
            'year': b.year,
            'month': b.month,
            'moneyIn': b.moneyIn,
            'moneyOut': b.moneyOut,
          },
      ],
    };
  }

  static Map<String, int> _readCat(Object? v) {
    final out = <String, int>{};
    if (v is Map) {
      v.forEach((k, val) {
        if (val is int) {
          out['$k'] = val;
        } else {
          out['$k'] = int.tryParse('$val') ?? 0;
        }
      });
    }
    return out;
  }

  static void _readCounts(Map<int, int> dst, Object? v) {
    if (v is Map) {
      v.forEach((k, val) {
        final t = int.tryParse('$k');
        if (t != null && val is int) dst[t] = val;
      });
    }
  }

  /// 从持久化恢复（AppPersist.loadBillStatistics 调用，外部已 try-catch）
  void restoreFromPersist(Map<String, dynamic> m) {
    _months.clear();
    final months = m['months'];
    if (months is Map) {
      months.forEach((k, v) {
        if (v is! Map) return;
        final d = MonthStatData(
          expenditure: _readCat(v['expenditure']),
          income: _readCat(v['income']),
          other: _readCat(v['other']),
        );
        _readCounts(d.counts, v['counts']);
        final rk = v['ranking'];
        if (rk is List) {
          for (final r in rk) {
            if (r is! Map) continue;
            d.ranking.add(BillRankItem(
              currPos: r['currPos'] as int? ?? 0,
              headUrl: r['headUrl'] as String? ?? '',
              title: r['title'] as String? ?? '',
              money: r['money'] as int? ?? 0,
            ));
          }
        }
        _months['$k'] = d;
      });
    }
    _years.clear();
    final years = m['years'];
    if (years is Map) {
      years.forEach((k, v) {
        if (v is! Map) return;
        final d = YearStatData(
          expenditure: _readCat(v['expenditure']),
          income: _readCat(v['income']),
          other: _readCat(v['other']),
        );
        _readCounts(d.counts, v['counts']);
        _years['$k'] = d;
      });
    }
    _barMonths.clear();
    final bars = m['bars'];
    if (bars is List) {
      for (final b in bars) {
        if (b is! Map) continue;
        _barMonths.add(BarMonth(
          year: b['year'] as int? ?? 0,
          month: b['month'] as int? ?? 0,
          moneyIn: b['moneyIn'] as int? ?? 0,
          moneyOut: b['moneyOut'] as int? ?? 0,
        ));
      }
    }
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
      AppPersist.instance.saveBillStatistics();
    });
  }
}

/// 月账单数据（对标 ja bean + ra bean）
class MonthStatData {
  /// 支出构成：title → 金额（分）
  final Map<String, int> expenditure;

  /// 收入构成
  final Map<String, int> income;

  /// 其他构成（个人资金流转）
  final Map<String, int> other;

  /// 交易笔数：billType(1支出/2收入/0其他) → 笔数（原默认 0）
  final Map<int, int> counts = {};

  /// 排行榜用户添加条目（原 ra.getBeans()）
  final List<BillRankItem> ranking = [];

  MonthStatData({
    required this.expenditure,
    required this.income,
    required this.other,
  });
}

/// 年账单数据（对标 qa bean）
class YearStatData {
  final Map<String, int> expenditure;
  final Map<String, int> income;
  final Map<String, int> other;
  final Map<int, int> counts = {};

  YearStatData({
    required this.expenditure,
    required this.income,
    required this.other,
  });
}

/// 柱状图月度收支（对标 WechatBillMonthMoneyEntity，金额为分）
class BarMonth {
  final int year;
  final int month;
  int moneyIn;
  int moneyOut;
  BarMonth({
    required this.year,
    required this.month,
    required this.moneyIn,
    required this.moneyOut,
  });
}

/// 排行榜条目（对标 BillYearItemBean：currPos + headUrl + title + money）
class BillRankItem {
  int currPos;
  String headUrl;
  String title;
  int money; // 分
  BillRankItem({
    this.currPos = 0,
    this.headUrl = '',
    required this.title,
    required this.money,
  });
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';
import 'zfb_theme_store.dart';

/// 支付宝「银行卡」页数据（对标原版，全部可编辑 + 持久化）。
class ZfbBankStore extends ChangeNotifier {
  ZfbBankStore._();
  static final ZfbBankStore instance = ZfbBankStore._();

  int cardCount = 26; // 张银行卡
  int monthSpendCents = 1286000; // 本月累计支出（分）= 12,860.00
  int savedCents = 11659; // 累计已省（分）= 116.59
  int promoMaxCents = 1000; // 立减金最多减（分）= 10.0
  String promoBank = '兴业银行储蓄卡';
  String promoCondition = '满1.0元可享';

  // 卡堆两张
  String card1Name = '交通银行';
  String card1Type = '储蓄卡';
  String card1Last4 = '6666';
  String card2Name = '工商银行';
  String card2Type = '信用卡';
  String card2Last4 = '8888';

  // 通知行
  String notice1Text = '浦发银行(2281) 有收入';
  String notice1Tail = '11-01';
  String notice2Text = '光大银行信用卡(9368)需重新绑定后恢复使用';

  // ---------- setters ----------
  void setCardCount(int v) {
    cardCount = v;
    notifyListeners();
  }

  void setMonthSpend(int fen) {
    monthSpendCents = fen;
    notifyListeners();
  }

  void setSaved(int fen) {
    savedCents = fen;
    notifyListeners();
  }

  void setPromoMax(int fen) {
    promoMaxCents = fen;
    notifyListeners();
  }

  void setPromoBank(String s) {
    promoBank = s.trim().isEmpty ? promoBank : s.trim();
    notifyListeners();
  }

  void setPromoCondition(String s) {
    promoCondition = s.trim().isEmpty ? promoCondition : s.trim();
    notifyListeners();
  }

  void setCard(int which, {String? name, String? type, String? last4}) {
    if (which == 1) {
      if (name != null && name.trim().isNotEmpty) card1Name = name.trim();
      if (type != null && type.trim().isNotEmpty) card1Type = type.trim();
      if (last4 != null && last4.trim().isNotEmpty) card1Last4 = last4.trim();
    } else {
      if (name != null && name.trim().isNotEmpty) card2Name = name.trim();
      if (type != null && type.trim().isNotEmpty) card2Type = type.trim();
      if (last4 != null && last4.trim().isNotEmpty) card2Last4 = last4.trim();
    }
    notifyListeners();
  }

  void setNotice1({String? text, String? tail}) {
    if (text != null) notice1Text = text;
    if (tail != null) notice1Tail = tail;
    notifyListeners();
  }

  void setNotice2(String text) {
    notice2Text = text.trim().isEmpty ? notice2Text : text.trim();
    notifyListeners();
  }

  // ---------- 持久化 ----------
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveZfbBank();
    });
  }

  // ---------- 格式化 ----------
  static String fmtMoney(int cents) => ZfbThemeStore.fmtMoney(cents);

  /// 立减金「最多减」展示：保留一位小数（对标原版 10.0）
  static String fmtOneDecimal(int fen) => (fen / 100.0).toStringAsFixed(1);
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 微信钱包可变数据层（内存态），对标原 APK balance_info 表。
/// BALANCE_TYPE=1 零钱 / 2 零钱通。金额单位均为「分」。
class WxWalletStore extends ChangeNotifier {
  WxWalletStore._();
  static final WxWalletStore instance = WxWalletStore._();

  /// 零钱余额（分）：原版星图初始 ¥522.24
  int changeBalance = 52224;

  /// 零钱描述文案（原版星图初始文案）
  String changeDescribe = '转入零钱通，能赚又能花';

  /// 零钱通余额（分）
  int throughBalance = 0;

  /// 7日年化收益率（百分比数值，原版星图初始 0.90%）
  double throughYield = 0.9;

  /// 累计收益（分）
  int throughEarnings = 0;

  /// 当前购买产品
  String throughProduct = '富国富钱包';

  /// 昨日收益（元）
  double yesterdayEarnings = 0.0;

  /// 理财通「活期理财」收益率（字符串，如 "1.66"）
  String licaiRate = '1.66';

  /// 理财通「定期理财」最高收益率（字符串，如 "3.43"）
  String licaiMaxRate = '3.43';

  /// 零钱明细列表（对标 balance_detail 表，最新在前）
  final List<BalanceDetail> balanceDetails = [];

  /// [balance] 为本笔变动后的钱包余额（分），对标 balance_list.BALANCE 列
  void _addDetail(int cents, int type, String desc, int balance,
      {String? peerAvatar}) {
    balanceDetails.insert(0, BalanceDetail(
      changeMoney: cents,
      changeType: type,
      describe: desc,
      balance: balance,
      time: DateTime.now(),
      peerAvatar: peerAvatar,
    ));
    notifyListeners();
  }

  /// 账单列表（对标 bill_detail 表 CHAT_ID=0，最新在前）
  final List<BillDetail> bills = [];

  /// 生成一条账单（转账/红包/商户消费等）。
  /// [title] 对标 BillTitle：红包/转账时为对方昵称；[peerAvatar] 仅转账账单头用。
  /// [time] 对标 billDetail.transferTime（用户选择的时间），缺省取当前时间。
  void addBill(int type, String title, int money, int changeType,
      {String? peerAvatar, DateTime? time}) {
    bills.insert(0, BillDetail(
      type: type,
      title: title,
      money: money,
      changeType: changeType,
      peerAvatar: peerAvatar,
      time: time ?? DateTime.now(),
    ));
    notifyListeners();
  }

  // ---------------- 红包 / 转账 资金联动（对标 WechatDetailActivity.updateWallet + createBillInfo） ----------------

  /// 发红包（零钱支出）：余额-、零钱明细「微信红包-发给X」支出、账单 type1 支出
  void redPacketOut(int cents, String peerName) {
    changeBalance -= cents;
    _addDetail(cents, 0, '微信红包-发给$peerName', changeBalance);
    addBill(1, peerName, cents, 0);
  }

  /// 领取红包（零钱收入）：余额+、零钱明细「微信红包-来自X」收入、账单 type1 收入
  void redPacketIn(int cents, String peerName) {
    changeBalance += cents;
    _addDetail(cents, 1, '微信红包-来自$peerName', changeBalance);
    addBill(1, peerName, cents, 1);
  }

  /// 发起转账（零钱支出）：余额-、零钱明细「转账-转给X」支出、账单 type2 支出（账单头=对方头像）
  void transMoneyOut(int cents, String peerName, String peerAvatar) {
    changeBalance -= cents;
    _addDetail(cents, 0, '转账-转给$peerName', changeBalance,
        peerAvatar: peerAvatar);
    addBill(2, peerName, cents, 0, peerAvatar: peerAvatar);
  }

  /// 确认收款（零钱收入）：余额+、零钱明细「转账-来自X」收入、账单 type2 收入（账单头=对方头像）
  void transMoneyIn(int cents, String peerName, String peerAvatar) {
    changeBalance += cents;
    _addDetail(cents, 1, '转账-来自$peerName', changeBalance,
        peerAvatar: peerAvatar);
    addBill(2, peerName, cents, 1, peerAvatar: peerAvatar);
  }

  // ---------------- 零钱 ----------------

  /// 充值（原 WalletDetailActivity.onKeyDoneClicked：balance + amount）
  void rechargeChange(int cents, {String bankCard = '农业银行(9217)'}) {
    changeBalance += cents;
    _addDetail(cents, 1, '零钱充值-来自$bankCard', changeBalance);
  }

  /// 提现（减余额）
  void withdrawChange(int cents, {String bankCard = '农业银行(9217)'}) {
    changeBalance -= cents;
    _addDetail(cents, 0, '零钱提现-到$bankCard', changeBalance);
  }

  /// 修改零钱页描述文案（对标 WalletDetailActivity.updateDesc：
  /// update balance_info set DESCRIBE=?；保存后 notifyListeners 触发持久化钩子）
  void setChangeDescribe(String v) {
    changeDescribe = v;
    notifyListeners();
  }

  // ---------------- 零钱通 ----------------

  /// 转入（原 WalletThroughActivity$c：balance + amount）
  void transferIn(int cents) {
    throughBalance += cents;
    _addDetail(cents, 1, '转入', throughBalance);
  }

  /// 转出（原 WalletThroughActivity$d：balance - amount）
  void transferOut(int cents) {
    throughBalance -= cents;
    _addDetail(cents, 0, '转出', throughBalance);
  }

  /// 零钱明细点击时查找同笔账单（转账/红包入账时明细与账单同刻生成）。
  /// 匹配规则：金额相同 + 收支方向相同 + 时间差 5 秒内；充值/提现等无账单返回 null。
  BillDetail? findMatchingBill(BalanceDetail d) {
    for (final b in bills) {
      if (b.money == d.changeMoney &&
          b.changeType == d.changeType &&
          b.time.difference(d.time).abs().inSeconds < 5) {
        return b;
      }
    }
    return null;
  }

  /// 长按删除明细（对标 WalletDetailActivity$h：delete from balance_list where ID=?，
  /// 只删记录不动 balance_info 余额）
  void removeDetailAt(int index) {
    if (index < 0 || index >= balanceDetails.length) return;
    balanceDetails.removeAt(index);
    notifyListeners();
  }

  /// 长按修改时间（对标 changeTimeClick：update balance_list set CREATE_TIME=?）
  void updateDetailTime(int index, DateTime t) {
    if (index < 0 || index >= balanceDetails.length) return;
    final d = balanceDetails[index];
    balanceDetails[index] = BalanceDetail(
      changeMoney: d.changeMoney,
      changeType: d.changeType,
      describe: d.describe,
      balance: d.balance,
      time: t,
      peerAvatar: d.peerAvatar,
    );
    notifyListeners();
  }

  void setThroughYield(double v) {
    throughYield = v;
    notifyListeners();
  }

  void setThroughEarnings(int cents) {
    throughEarnings = cents;
    notifyListeners();
  }

  void setThroughProduct(String v) {
    throughProduct = v;
    notifyListeners();
  }

  void setYesterdayEarnings(double v) {
    yesterdayEarnings = v;
    notifyListeners();
  }

  void setLicaiRate(String v) {
    licaiRate = v;
    notifyListeners();
  }

  void setLicaiMaxRate(String v) {
    licaiMaxRate = v;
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
      AppPersist.instance.saveWallet();
    });
  }
}

/// 零钱明细（对标 BalanceDetailEntity）
class BalanceDetail {
  /// 变动金额（分），正数=入账，负数=出账
  final int changeMoney;

  /// 1=充值/转入，0=提现/转出
  final int changeType;

  final String describe;

  /// 本笔变动后的钱包余额（分），对标 balance_list.BALANCE
  final int balance;

  final DateTime time;

  /// 对方头像资源路径（转账明细行用；红包/充值/提现为 null）
  final String? peerAvatar;

  const BalanceDetail({
    required this.changeMoney,
    required this.changeType,
    required this.describe,
    required this.balance,
    required this.time,
    this.peerAvatar,
  });
}

/// 微信支付账单（对标 BillDetailEntity，CHAT_ID=0 的独立账单）
class BillDetail {
  /// 1=红包 2=转账 5=商户消费 8=充值提现 等
  final int type;

  final String title;

  /// 金额（分）
  final int money;

  /// 0=支出 1=收入
  final int changeType;

  /// 对方头像资源路径（仅转账账单头使用；红包账单头固定为红包图标）
  final String? peerAvatar;

  final DateTime time;

  const BillDetail({
    required this.type,
    required this.title,
    required this.money,
    required this.changeType,
    this.peerAvatar,
    required this.time,
  });
}

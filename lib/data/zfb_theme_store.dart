import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 支付宝"新样式"（黑金版）开关状态。
/// 原 App 设置页「是否显示新样式」开关：开启后主界面 4 个 tab 切换到黑金版。
/// 单一实例 + ChangeNotifier，页面用 ListenableBuilder 监听刷新。
class ZfbThemeStore extends ChangeNotifier {
  ZfbThemeStore._();
  static final ZfbThemeStore instance = ZfbThemeStore._();

  bool isBlack = false;

  void setBlack(bool v) {
    if (isBlack == v) return;
    isBlack = v;
    notifyListeners();
  }

  void toggle() => setBlack(!isBlack);

  // ---- 新版黑金首页（1206px 实机基准）----
  String blackAddress = '北京';
  String blackWeather = '晴';
  int blackTemp = 20;
  String blackSearchText = '水电缴费';
  bool blackPureMode = false;
  String blackRecentCount = '';
  String blackRecentName = '芝麻企业信用';
  String blackRecentSummary = '有新实力标了，获取可展现企业强劲的市场销售实力证明';
  String blackRecentTime = '刚刚';
  String blackRecentSecondText = '1条常看';
  String blackRecentSecondLabel = '需关注';
  String blackBadgeTravel = '做任务';
  String blackBadgeJiebei = '审批快';
  String blackBadgeCreditCard = '可分期';

  void setBlackWeather(String address, String weather, int temp) {
    setBlackHome(address: address, weather: weather, temp: temp);
  }

  void setBlackHome({
    String? address,
    String? weather,
    int? temp,
    String? searchText,
    bool? pureMode,
    String? recentCount,
    String? recentName,
    String? recentSummary,
    String? recentTime,
    String? recentSecondText,
    String? recentSecondLabel,
    String? badgeTravel,
    String? badgeJiebei,
    String? badgeCreditCard,
  }) {
    blackAddress = address ?? blackAddress;
    blackWeather = weather ?? blackWeather;
    blackTemp = temp ?? blackTemp;
    blackSearchText = searchText ?? blackSearchText;
    blackPureMode = pureMode ?? blackPureMode;
    blackRecentCount = recentCount ?? blackRecentCount;
    blackRecentName = recentName ?? blackRecentName;
    blackRecentSummary = recentSummary ?? blackRecentSummary;
    blackRecentTime = recentTime ?? blackRecentTime;
    blackRecentSecondText = recentSecondText ?? blackRecentSecondText;
    blackRecentSecondLabel = recentSecondLabel ?? blackRecentSecondLabel;
    blackBadgeTravel = badgeTravel ?? blackBadgeTravel;
    blackBadgeJiebei = badgeJiebei ?? blackBadgeJiebei;
    blackBadgeCreditCard = badgeCreditCard ?? blackBadgeCreditCard;
    notifyListeners();
  }

  // ---- 新版星图理财页（金额单位：分）----
  int blackMoneyTotal = 52177890;
  String blackMoneyTotalText = ''; // 自定义余额原文，支持中文和负数
  int blackEarn = 3235;
  int blackFamilyNum = 7;
  int blackYueBao = 767210;
  int blackYueBaoEarn = 140; // 余额宝子页面收益
  int blackDingQi = 16195013;
  int blackDingQiEarn = 2964;
  int blackFund = 4577420;
  int blackFundEarn = -1000;
  int blackGold = 13159322;
  int blackGoldEarn = 2408;
  int blackBangNiTou = 4727958;
  int blackBangNiTouEarn = 865;
  // 总资产「三笔钱」中的活期/稳健收益（原版独立展示值）
  int blackHuQiEarn = 1122;
  int blackWenJianEarn = 2009;
  int blackSecurity = 0; // 旧版券商理财字段，供其他页面使用
  int blackHuaBei = 2000000;
  int blackJieBei = 10000000;
  int blackBeiYongJin = 200000;
  int blackJieBeiRate = 400;
  // 0 V1、1 V1先享版、2 V2、3 V3、4 普通蓝色、5 S1、6 S2
  int blackLevel = 0;
  String blackLicaiName = 'LinXiaoSi';
  // 理财师名字 / 头像（理财页与总资产页共用，可在页面内点击修改）
  String blackAdvisorName = '李佳';
  String blackAdvisorAvatar =
      'assets/img/xingtu_ali_wealth_advisor-cartoon-4.jpg';
  void setAdvisor({String? name, String? avatar}) {
    if (name != null && name.isNotEmpty) blackAdvisorName = name;
    if (avatar != null && avatar.isNotEmpty) blackAdvisorAvatar = avatar;
    notifyListeners();
  }

  String blackZhishu = '9,332.45';
  String blackIdxVal1 = '2961.18';
  String blackIdxChg1 = '+0.74%';
  String blackIdxVal2 = '51362.13';
  String blackIdxChg2 = '+0.02%';
  String blackIdxVal3 = '27039.73';
  String blackIdxChg3 = '+0.01%';

  void setBlackLicai({
    int? moneyTotal,
    String? moneyTotalText,
    int? earn,
    int? familyNum,
    int? balance,
    int? yueBao,
    int? yueBaoEarn,
    int? dingQi,
    int? dingQiEarn,
    int? fund,
    int? fundEarn,
    int? gold,
    int? goldEarn,
    int? bangNiTou,
    int? bangNiTouEarn,
    int? huQiEarn,
    int? wenJianEarn,
    int? security,
    int? huaBei,
    int? jieBei,
    int? beiYongJin,
    int? jieBeiRate,
    int? level,
    String? licaiName,
    String? zhishu,
    String? idxVal1,
    String? idxChg1,
    String? idxVal2,
    String? idxChg2,
    String? idxVal3,
    String? idxChg3,
  }) {
    blackMoneyTotal = moneyTotal ?? blackMoneyTotal;
    blackMoneyTotalText = moneyTotalText ?? blackMoneyTotalText;
    blackEarn = earn ?? blackEarn;
    blackFamilyNum = familyNum ?? blackFamilyNum;
    blackBalance = balance ?? blackBalance;
    blackYueBao = yueBao ?? blackYueBao;
    blackYueBaoEarn = yueBaoEarn ?? blackYueBaoEarn;
    blackDingQi = dingQi ?? blackDingQi;
    blackDingQiEarn = dingQiEarn ?? blackDingQiEarn;
    blackFund = fund ?? blackFund;
    blackFundEarn = fundEarn ?? blackFundEarn;
    blackGold = gold ?? blackGold;
    blackGoldEarn = goldEarn ?? blackGoldEarn;
    blackBangNiTou = bangNiTou ?? blackBangNiTou;
    blackBangNiTouEarn = bangNiTouEarn ?? blackBangNiTouEarn;
    blackHuQiEarn = huQiEarn ?? blackHuQiEarn;
    blackWenJianEarn = wenJianEarn ?? blackWenJianEarn;
    blackSecurity = security ?? blackSecurity;
    blackHuaBei = huaBei ?? blackHuaBei;
    blackJieBei = jieBei ?? blackJieBei;
    blackBeiYongJin = beiYongJin ?? blackBeiYongJin;
    blackJieBeiRate = jieBeiRate ?? blackJieBeiRate;
    blackLevel = level ?? blackLevel;
    blackLicaiName = licaiName ?? blackLicaiName;
    blackZhishu = zhishu ?? blackZhishu;
    blackIdxVal1 = idxVal1 ?? blackIdxVal1;
    blackIdxChg1 = idxChg1 ?? blackIdxChg1;
    blackIdxVal2 = idxVal2 ?? blackIdxVal2;
    blackIdxChg2 = idxChg2 ?? blackIdxChg2;
    blackIdxVal3 = idxVal3 ?? blackIdxVal3;
    blackIdxChg3 = idxChg3 ?? blackIdxChg3;
    notifyListeners();
  }

  // ---- 视频 tab（原 ZfbMain2(Black)Fragment，两版共用 no1.d.e 图片路径）----
  String zfbVideoPath = '';

  void setZfbVideoPath(String p) {
    zfbVideoPath = p;
    notifyListeners();
  }

  // ---- 正常版首页截图（原 ZfbMain0Fragment，no1.d.c 图片路径）----
  String zfbHomePath = '';

  void setZfbHomePath(String p) {
    zfbHomePath = p;
    notifyListeners();
  }

  // ---- 余额宝背景图（原 YuEBaoActivity initImage，no1.d.v 图片路径）----
  String yuebaoBg = '';

  void setYuebaoBg(String p) {
    yuebaoBg = p;
    notifyListeners();
  }

  // ---- 余额宝七日年化收益率（原 YuEBaoActivity，可编辑）----
  String yuebaoRate = '0.9650';

  void setYuebaoRate(String rate) {
    yuebaoRate = rate;
    notifyListeners();
  }

  // ---- 黑金我的（原 ZfbMain4BlackFragment）----
  String blackMineHead = ''; // 头像（空→默认头像）
  String blackMineName = ''; // 昵称
  String blackMinePhone = ''; // 原始手机号（空→显示 188******88）
  bool blackIsNew = true; // 体验新版 no1.d.d0（原IPA默认新版布局）
  /// 支付银行卡（原IPA「添加银行」页可改，支付密码弹窗回显）
  String blackBankName = '交通银行';
  String blackBankLast4 = '6666';

  void setBlackBank({String? name, String? last4}) {
    if (name != null) blackBankName = name;
    if (last4 != null) blackBankLast4 = last4;
    notifyListeners();
  }

  // ---- 商家服务（可修改数据）----
  String blackMerchantAccountName = '幻图'; // 顶部商家账号名
  String blackMerchantInfoTip = '你的信息未完善，完善后方便顾客联系';
  String blackMerchantName = '小牛';
  int blackMerchantTodayFen = 0; // 今日收款金额（分）
  int blackMerchantTodayCount = 0; // 今日收款笔数
  int blackMerchantPoints = 0; // 商家积分
  int blackMerchantStoreFen = 0; // 门店面板收款金额（分）
  int blackMerchantStoreCount = 0; // 门店面板收款笔数
  int blackMerchantToolCount = 1; // 我的收钱工具数量
  String blackMerchantAssistantTime = '23小时前';

  void setMerchant({
    String? accountName,
    String? infoTip,
    String? name,
    int? todayFen,
    int? todayCount,
    int? points,
    int? storeFen,
    int? storeCount,
    int? toolCount,
    String? assistantTime,
  }) {
    blackMerchantAccountName = accountName ?? blackMerchantAccountName;
    blackMerchantInfoTip = infoTip ?? blackMerchantInfoTip;
    blackMerchantName = name ?? blackMerchantName;
    blackMerchantTodayFen = todayFen ?? blackMerchantTodayFen;
    blackMerchantTodayCount = todayCount ?? blackMerchantTodayCount;
    blackMerchantPoints = points ?? blackMerchantPoints;
    blackMerchantStoreFen = storeFen ?? blackMerchantStoreFen;
    blackMerchantStoreCount = storeCount ?? blackMerchantStoreCount;
    blackMerchantToolCount = toolCount ?? blackMerchantToolCount;
    blackMerchantAssistantTime = assistantTime ?? blackMerchantAssistantTime;
    notifyListeners();
  }

  /// c0 商家服务原始值：原设置页读默认 false、我的页读默认 true，用可空复现
  bool? blackBusinessRaw;
  bool get blackIsBusiness => blackBusinessRaw ?? true;
  int blackGrade = 0; // 会员等级 no1.d.j：0-1大众 2黄金 3铂金 4钻石（对标原IPA截图：铂金）
  int blackJifen = 11; // 积分 no1.d.k

  void setBlackMine({
    String? head,
    String? name,
    String? phone,
    bool? isNew,
    bool? isBusiness,
    int? grade,
    int? jifen,
  }) {
    blackMineHead = head ?? blackMineHead;
    blackMineName = name ?? blackMineName;
    blackMinePhone = phone ?? blackMinePhone;
    blackIsNew = isNew ?? blackIsNew;
    blackBusinessRaw = isBusiness ?? blackBusinessRaw;
    blackGrade = grade ?? blackGrade;
    blackJifen = jifen ?? blackJifen;
    notifyListeners();
  }

  // ---- 资金/信用页共享数据（对标原 SP no1.d.*，金额单位：分）----
  int blackBalance = 12750966; // 余额 no1.d.p（总资产页/余额页/理财页共用）
  int blackYuebaoTotalEarn = 888888; // 余额宝累计收益 no1.d.y
  int blackYuebaoZan = 0; // 余额宝「攒着」金额（分）
  int blackAntUsed = 0; // 花呗已用额度 no1.d.z
  int blackAntTotal = 0; // 花呗总额度 no1.d.A
  int blackAntSingle = 0; // 花呗消费 no1.d.B
  int blackAntSpendTime = DateTime.now().millisecondsSinceEpoch; // 消费时间 no1.d.C
  int blackAntDueDate =
      DateTime.now().millisecondsSinceEpoch; // 还款日 no1.d.D（取日）
  int blackAntMonth = 0; // 花呗应还月份（0=自动下月，1-12=指定月份）
  int blackZhimaScore = 350; // 芝麻分 no1.d.E
  int blackZhimaSeed = 0; // 芝麻粒 no1.d.H
  int blackZhimaProgress = 1; // 攒分进度% no1.d.K
  int blackZhimaReportTime =
      DateTime.now().millisecondsSinceEpoch; // 月报时间 no1.d.I
  int blackZhimaRepayTime =
      DateTime.now().millisecondsSinceEpoch; // 还款时间 no1.d.J
  bool blackShowBalanceTip = true; // 显示隐藏信息提示 no1.d.s
  String blackBalanceTip = ''; // 提示消息 no1.d.r（空→「点击领取2元支付红包」）
  String blackZhimaQuota = '2.40万'; // 芝麻页-可用额度
  String blackZhimaDiscount = '2820元'; // 芝麻页-可享优惠
  String blackZhimaPrivilege = '1项'; // 芝麻页-可用特权

  void setBlackFinance({
    int? balance,
    int? yuebaoTotalEarn,
    int? yuebaoZan,
    int? antUsed,
    int? antTotal,
    int? antSingle,
    int? antSpendTime,
    int? antDueDate,
    int? antMonth,
    int? zhimaScore,
    int? zhimaSeed,
    int? zhimaProgress,
    int? zhimaReportTime,
    int? zhimaRepayTime,
    bool? showBalanceTip,
    String? balanceTip,
    String? zhimaQuota,
    String? zhimaDiscount,
    String? zhimaPrivilege,
  }) {
    if (balance != null) blackBalance = balance;
    if (yuebaoTotalEarn != null) blackYuebaoTotalEarn = yuebaoTotalEarn;
    if (yuebaoZan != null) blackYuebaoZan = yuebaoZan;
    if (antUsed != null) blackAntUsed = antUsed;
    if (antTotal != null) blackAntTotal = antTotal;
    if (antSingle != null) blackAntSingle = antSingle;
    if (antSpendTime != null) blackAntSpendTime = antSpendTime;
    if (antDueDate != null) blackAntDueDate = antDueDate;
    if (antMonth != null) blackAntMonth = antMonth;
    if (zhimaScore != null) blackZhimaScore = zhimaScore;
    if (zhimaSeed != null) blackZhimaSeed = zhimaSeed;
    if (zhimaProgress != null) blackZhimaProgress = zhimaProgress;
    if (zhimaReportTime != null) blackZhimaReportTime = zhimaReportTime;
    if (zhimaRepayTime != null) blackZhimaRepayTime = zhimaRepayTime;
    if (showBalanceTip != null) blackShowBalanceTip = showBalanceTip;
    if (balanceTip != null) blackBalanceTip = balanceTip;
    if (zhimaQuota != null) blackZhimaQuota = zhimaQuota;
    if (zhimaDiscount != null) blackZhimaDiscount = zhimaDiscount;
    if (zhimaPrivilege != null) blackZhimaPrivilege = zhimaPrivilege;
    notifyListeners();
  }

  /// DecimalFormat("###,###,###,##0.00")（分→元，千分位）
  static String fmtMoney(int cents) {
    final v = cents / 100.0;
    final neg = v < 0;
    final s = v.abs().toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final buf = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      buf.write(intPart[i]);
      final remain = intPart.length - i - 1;
      if (remain > 0 && remain % 3 == 0) buf.write(',');
    }
    return '${neg ? '-' : ''}$buf.${parts[1]}';
  }

  /// DecimalFormat("###,###,###,###")（分→元取整，千分位，无小数）
  static String fmtIntMoney(int cents) {
    final neg = cents < 0;
    final v = (cents.abs() / 100).round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < v.length; i++) {
      buf.write(v[i]);
      final remain = v.length - i - 1;
      if (remain > 0 && remain % 3 == 0) buf.write(',');
    }
    return '${neg ? '-' : ''}$buf';
  }

  /// 芝麻分信用等级文案（原 setCredit 分段，Z 控件带全角逗号前缀）
  static String zhimaLevel(int score) {
    if (score <= 530) return '，信用极差';
    if (score <= 590) return '，信用中等';
    if (score <= 650) return '，信用良好';
    if (score <= 710) return '，信用优秀';
    return '，信用极好';
  }

  /// 原 k12.getTimeText6 = MM月dd日
  static String fmtMonthDay(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final p = (int v) => v.toString().padLeft(2, '0');
    return '${p(d.month)}月${p(d.day)}日';
  }

  /// 原 k12.formatAlipayTime：今天→「上午 H:ss」/「下午 H:ss」（原串 H:ss 的 ss 为秒），
  /// 非今天→「yyyy/M/dd」
  static String fmtAlipayTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final p = (int v) => v.toString().padLeft(2, '0');
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return '${d.hour < 12 ? '上午' : '下午'} ${d.hour}:${p(d.second)}';
    }
    return '${d.year}/${d.month}/${p(d.day)}';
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
      AppPersist.instance.saveZfbTheme();
    });
  }
}

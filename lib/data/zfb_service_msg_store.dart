import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_persist.dart';

/// 支付宝「服务消息 / 支付消息」页全部数据（对标原版：列表可增删、每条可修改、持久化）。
///
/// 数据分三块：
/// - [v]   顶部固定区域（需关注·支付宝卡包 / 12月统计支出）
/// - [svc] 服务消息卡片列表
/// - [pay] 支付消息卡片列表
///
/// 卡片字段（Map<String,String>）：
/// - type：卡片样式（center/wealth/farm/…/merchant/transfer/star/…）
/// - 旧卡片沿用各自键名（cs*/w*/m*/t*/x*），新模板用通用键
///   name/time/title/label/money/hint/rows/r1k..r4k/link/rewardTitle/reward/pill…
class ZfbServiceMsgStore extends ChangeNotifier {
  ZfbServiceMsgStore._();
  static final ZfbServiceMsgStore instance = ZfbServiceMsgStore._();

  /// 顶部固定区域默认文案（键 → 文案）。
  static const Map<String, String> defaults = {
    // ---------- 服务消息：需关注 · 支付宝卡包 ----------
    'svcTag1': '需关注',
    'svcTag2': '支付宝卡包',
    'svcMore': '查看更多',
    'svcTitle': '你的红包待使用',
    'svcSub1': '红包提醒',
    'svcSub2': '线下支付立减',
    'svcBtn': '查看详情',
    // ---------- 支付消息：12月统计支出 ----------
    'stTitle': '12月统计支出',
    'stRight': '本月支出 ¥…较上月降低',
    'st1v': '6',
    'st1n': '大额消费',
    'st2v': '7',
    'st2n': '自动扣款',
    'st3v': '8',
    'st3n': '先用后付',
    'st4v': '9',
    'st4n': '分期付款',
  };

  final Map<String, String> v = Map<String, String>.of(defaults);

  static Map<String, String> _m(Map<String, String> x) =>
      Map<String, String>.from(x);

  // ------------------------------------------------------------ 默认卡片

  // 原版服务消息完整顺序（对标原版首屏+下滑采集 p15-p21）：
  // 庄园 → 花呗 → 森林 → 服务中心 → 财富 → 就业 → 卡包 → 余额宝
  static List<Map<String, String>> defaultSvc() =>
      [for (final i in const [0, 1, 2, 3, 4, 5, 6, 7]) _m(svcBank[i])];

  // 原版支付消息完整顺序（对标原版首屏+下滑采集）：
  // 提现 → 红包 → 商家周报 → 收到转账¥66.66 → 商家收款¥200 → 转账¥500 → 10086¥50 → 商家¥1500 → 星图优选
  static List<Map<String, String>> defaultPay() =>
      [for (final i in const [0, 1, 2, 4, 5, 3, 6, 7, 8]) _m(payBank[i])];

  final List<Map<String, String>> svc = defaultSvc();
  final List<Map<String, String>> pay = defaultPay();

  String operator [](String key) => v[key] ?? '';

  void set(String key, String value) {
    if (v[key] == value) return;
    v[key] = value;
    notifyListeners();
  }

  /// 修改某张卡片的字段
  void setMsg(Map<String, String> m, String key, String value) {
    if (m[key] == value) return;
    m[key] = value;
    notifyListeners();
  }

  /// 删除某条卡片消息
  void removeMsg(Map<String, String> m) {
    svc.remove(m);
    pay.remove(m);
    notifyListeners();
  }

  /// 重置为默认（调试用）
  void resetAll() {
    v
      ..clear()
      ..addAll(defaults);
    svc
      ..clear()
      ..addAll(defaultSvc());
    pay
      ..clear()
      ..addAll(defaultPay());
    notifyListeners();
  }

  /// 当前时间（原版批量添加使用 HH:mm）
  static String nowTimeText() {
    final n = DateTime.now();
    String two(int x) => x.toString().padLeft(2, '0');
    return '${two(n.hour)}:${two(n.minute)}';
  }

  /// 清空某个 tab（0 服务消息 / 1 支付消息，顶部固定区域保留）
  void clearTab(int tab) {
    (tab == 0 ? svc : pay).clear();
    notifyListeners();
  }

  /// 批量添加 10 条消息（模板轮转，时间固定对标原版 19:55 / 19:57；新消息插到列表最前）
  void addBatch(int tab) {
    final bank = tab == 0 ? svcBank : payBank;
    final t = tab == 0 ? '19:55' : '19:57';
    final list = <Map<String, String>>[];
    for (var i = 0; i < 10; i++) {
      final m = _m(bank[i % bank.length]);
      if (tab == 0) {
        m['csTime'] = t;
        m['wTime'] = t;
        m['time'] = t;
      } else {
        m['mTime'] = t;
        m['tTime'] = t;
        m['xTime'] = t;
        m['time'] = t;
      }
      list.add(m);
    }
    (tab == 0 ? svc : pay).insertAll(0, list);
    notifyListeners();
  }

  /// 按选定模板添加单条，返回新卡片（对标原版「选择消息类型」后插入）
  Map<String, String> addFrom(int tab, Map<String, String> tpl) {
    final m = _m(tpl);
    final t = tab == 0 ? '19:55' : '19:57';
    m['time'] = t;
    m['csTime'] = t;
    m['wTime'] = t;
    m['mTime'] = t;
    m['tTime'] = t;
    m['xTime'] = t;
    (tab == 0 ? svc : pay).insert(0, m);
    notifyListeners();
    return m;
  }

  // ------------------------------------------------------------ 模板库

  /// 服务消息模板
  static final List<Map<String, String>> svcBank = [
    _m({
      'type': 'farm',
      'name': '蚂蚁庄园',
      'time': '19:57',
      'title': '今日210克饲料待领取',
      'right': 'assets/img/zfb_msg_farm_chick.png',
      'rows': '2',
      'r1k': '温馨提醒',
      'r1v': '你又可以喂小鸡做好事了',
      'r2k': '本次奖励',
      'r2v': '点击领取60g食材',
      'r2c': 'orange',
      'r2pill': '去领取',
      'r2chev': '0',
      'link': '查看详情',
      'unsub': '1',
    }),
    _m({
      'type': 'simple',
      'name': '花呗',
      'time': '19:57',
      'title': '本月有花呗账单305.13元待还款',
      'rows': '2',
      'r1k': '剩余最低还款额',
      'r1v': '164.76元',
      'r2k': '还款日',
      'r2v': '12月09日',
      'lk': '100',
      'link': '查看详情',
      'unsub': '1',
      'avatar': 'assets/img/zfb_msg_huabei.png',
    }),
    _m({
      'type': 'farm',
      'name': '蚂蚁森林',
      'time': '19:57',
      'title': '你的20g能量成熟了',
      'right': 'assets/img/zfb_msg_forest_energy.png',
      'rows': '2',
      'r1k': '森林提醒',
      'r1v': '由到店付款产生，收下种真树>>',
      'r2k': '本次奖励',
      'r2v': '签到立即领取5-20g能量',
      'r2c': 'orange',
      'r2pill': '免费领',
      'r2chev': '0',
      'link': '查看详情',
      'unsub': '1',
      'avatar': 'assets/img/zfb_msg_forest.png',
    }),
    _m({
      'type': 'center',
      'csName': '支付宝服务中心',
      'csTime': '19:57',
      'csTitle': '银行卡收款通知',
      'csLabel': '到账通知',
      'csBody': '**华通过支付宝向你的银行卡（尾号8888）转账50.00元已到账，如有疑问请咨询银行确认。',
      'csLink': '我也要转账',
    }),
    _m({
      'type': 'wealth',
      'wName': '蚂蚁财富',
      'wTime': '19:57',
      'wLabel': '昨日收益',
      'wTotal': '+266.66',
      'w1n': '灵活取用',
      'w1v': '+100.00',
      'w2n': '稳健理财',
      'w2v': '+66.66',
      'w3n': '进阶理财',
      'w3v': '+100.00',
      'wDate': '2026-09-04 总资产收益已更新',
      'wBonus': '恭喜获得月初好福利',
      'link': '查看详情',
      'rewardTitle': '本次奖励',
      'reward': '去领取',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝就业',
      'time': '19:57',
      'title': '乐放实业HR邀请你申请岗位',
      'rows': '3',
      'r1k': '岗位名称',
      'r1v': '天猫京东运营',
      'r2k': '岗位薪资',
      'r2v': '7500-8500元/月',
      'r3k': '工作城市',
      'r3v': '东莞市',
      'link': '查看详情',
      'unsub': '1',
      'avatar': 'assets/img/zfb_msg_job.png',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝卡包',
      'time': '19:57',
      'title': '9张券即将到期',
      'rows': '2',
      'r1k': '优惠信息',
      'r1v': '爆红包、网商账户红包等',
      'r2k': '到期时间',
      'r2v': '即将在3天内到期',
      'link': '查看详情',
      'unsub': '1',
      'avatar': 'assets/img/zfb_msg_cardbag.png',
    }),
    _m({
      'type': 'simple',
      'name': '余额宝',
      'time': '19:57',
      'title': '',
      'label': '昨日收益',
      'money': '+28.88',
      'hint': '',
      'rows': '2',
      'r1k': '收益日期',
      'r1v': '09-04余额宝收益',
      'r2k': '本次奖励',
      'r2v': '送你18元攒体验金',
      'r2c': 'orange',
      'link': '查看详情',
      'rewardTitle': '本次奖励',
      'reward': '去领取',
      'unsub': '1',
      'avatar': 'assets/img/zfb_msg_yuebao.png',
    }),
  ];

  /// 支付消息模板
  static final List<Map<String, String>> payBank = [
    _m({
      'type': 'simple',
      'name': '提现',
      'time': '19:57',
      'title': '',
      'label': '提现申请提交',
      'money': '¥1.00',
      'hint': '查看详情',
      'rows': '1',
      'r1k': '提现到',
      'r1v': '中国农业银行（3077）**鑫',
      'dots': '0',
      'unsub': '0',
      'avatar': 'assets/img/zfb_msg_withdraw.png',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝红包',
      'time': '19:57',
      'title': '',
      'label': '付款成功',
      'money': '¥ 1.00',
      'hint': '查看详情',
      'rows': '1',
      'r1k': '付款方式',
      'r1v': '账户余额',
      'dots': '0',
      'unsub': '0',
      'avatar': 'assets/img/zfb_msg_packet.png',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝商家服务',
      'time': '19:57',
      'title': '',
      'label': '上周二维码收款总计',
      'money': '¥4000.00',
      'rows': '4',
      'r1k': '收款数据',
      'r1v': '11月30日-12月6日收款¥4000.00，共3笔',
      'r2k': '顾客详情',
      'r2v': '新增顾客2人',
      'r3k': '经营提示',
      'r3v': '点击查看详细的收款分析',
      'r4k': '服务推荐',
      'r4v': '能收款的点单工具',
      'r4c': 'blue',
      'r4pill': '去了解',
      'link': '查看详情',
      'unsub': '1',
      'msz': '20',
      'avatar': 'assets/img/me_merchant.png',
    }),
    _m({
      'type': 'simple',
      'name': '转账',
      'time': '19:57',
      'title': '',
      'label': '转账成功',
      'money': '¥ 500.00',
      'hint': '查看详情',
      'rows': '2',
      'r1k': '付款方式',
      'r1v': '账户余额',
      'r2k': '对方账户',
      'r2v': '洪(**鑫) 178******08',
      'link': '转账凭证',
      'unsub': '0',
      'avatar': 'transfer',
    }),
    _m({
      'type': 'simple',
      'name': '转账',
      'time': '19:57',
      'title': '',
      'label': '收到一笔转账',
      'money': '¥ 66.66',
      'hint': '查看详情',
      'rows': '1',
      'r1k': '付款人',
      'r1v': '林小华 138******00',
      'rewardTitle': '支付奖励',
      'reward': '领2积分去兑红包',
      'unsub': '1',
      'avatar': 'transfer',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝商家服务',
      'time': '19:57',
      'title': '',
      'label': '收款金额',
      'money': '¥ 200.00',
      'rows': '3',
      'r1k': '经营数据',
      'r1v': '今日第1笔收入，共计¥200.00',
      'r2k': '经营信息',
      'r2v': '点击可查看今日收款情况',
      'r3k': '备注',
      'r3v': '支付宝收钱，安全有保障',
      'link': '查看该笔收款详情',
      'rewardTitle': '收款奖励',
      'reward': '去领取0.5元话费券',
      'unsub': '1',
      'avatar': 'assets/img/me_merchant.png',
    }),
    _m({
      'type': 'simple',
      'name': '中国移动10086',
      'time': '19:57',
      'title': '',
      'label': '付款成功',
      'money': '¥ 50.00',
      'hint': '查看详情',
      'rows': '2',
      'r1k': '付款方式',
      'r1v': '账户余额',
      'r2k': '交易对象',
      'r2v': '中国移动',
      'unsub': '0',
      'avatar': 'assets/img/zfb_msg_mobile.png',
    }),
    _m({
      'type': 'simple',
      'name': '商家',
      'time': '19:57',
      'title': '',
      'label': '付款成功',
      'money': '¥ 1500.00',
      'hint': '查看详情',
      'rows': '1',
      'r1k': '付款方式',
      'r1v': '账户余额',
      'rewardTitle': '本次奖励',
      'reward': '你有0.3元支付宝红包待领取',
      'unsub': '0',
      'avatar': 'assets/img/zfb_msg_shop.png',
    }),
    _m({
      'type': 'star',
      'xName': '星图优选',
      'xTime': '19:57',
      'xLabel': '付款成功',
      'xMoney': '¥ 9999.99',
      'xHint': '查看详情',
      'xk1': '付款方式',
      'xv1': '余额宝',
      'xk2': '交易对象',
      'xv2': '星图数码**店',
      'xReward': '限时领20积分',
    }),
    // 仅「选择消息类型」面板使用（原版面板另有提现到账成功 / 昨日·上周二维码收款总计）
    _m({
      'type': 'simple',
      'name': '提现',
      'time': '19:57',
      'title': '',
      'label': '提现到账成功',
      'money': '¥1.00',
      'hint': '查看详情',
      'rows': '1',
      'r1k': '提现到',
      'r1v': '中国农业银行（3077）**鑫',
      'dots': '0',
      'unsub': '0',
      'avatar': 'assets/img/zfb_msg_withdraw.png',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝商家服务',
      'time': '19:57',
      'title': '',
      'label': '昨日二维码收款总计',
      'money': '¥ 4000.00',
      'rows': '4',
      'r1k': '收款数据',
      'r1v': '昨日收款¥4000.00，共3笔',
      'r2k': '顾客详情',
      'r2v': '新增顾客2人',
      'r3k': '经营提示',
      'r3v': '点击查看详细的收款分析',
      'r4k': '服务推荐',
      'r4v': '能收款的点单工具',
      'r4c': 'blue',
      'r4pill': '去了解',
      'link': '查看详情',
      'unsub': '1',
      'msz': '20',
      'avatar': 'assets/img/me_merchant.png',
    }),
    _m({
      'type': 'simple',
      'name': '支付宝商家服务',
      'time': '19:57',
      'title': '',
      'label': '上周二维码收款总计',
      'money': '¥ 4000.00',
      'rows': '4',
      'r1k': '收款数据',
      'r1v': '上周收款¥4000.00，共3笔',
      'r2k': '顾客详情',
      'r2v': '新增顾客2人',
      'r3k': '经营提示',
      'r3v': '点击查看详细的收款分析',
      'r4k': '服务推荐',
      'r4v': '能收款的点单工具',
      'r4c': 'blue',
      'r4pill': '去了解',
      'link': '查看详情',
      'unsub': '1',
      'msz': '20',
      'avatar': 'assets/img/me_merchant.png',
    }),
  ];

  /// 「选择消息类型」面板条目顺序（值为模板库下标，对标原版实测顺序）
  static const List<int> payPickOrder = [5, 4, 8, 3, 7, 1, 6, 9, 0, 10, 11];
  static const List<int> svcPickOrder = [3, 4, 7, 6, 2, 5, 0, 1];

  // ------------------------------------------------------------ 持久化

  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveZfbServiceMsg();
    });
  }

  Map<String, dynamic> toJson() => {
        'v': v,
        'svc': svc,
        'pay': pay,
      };

  void fromJson(Map<String, dynamic> m) {
    persistLoading = true;
    v
      ..clear()
      ..addAll(defaults);
    final rawV = m['v'];
    if (rawV is Map) {
      rawV.forEach((k, val) {
        // 只恢复当前版本仍存在的键，避免历史字段回流
        if (k is String && val is String && defaults.containsKey(k)) {
          v[k] = val;
        }
      });
    }
    void loadList(String key, List<Map<String, String>> target,
        List<Map<String, String>> fallback) {
      final raw = m[key];
      target.clear();
      if (raw is List && raw.isNotEmpty) {
        for (final e in raw) {
          if (e is Map) {
            final mm = <String, String>{};
            e.forEach((k, val) {
              if (k is String && val is String) mm[k] = val;
            });
            if (mm.isNotEmpty) target.add(mm);
          }
        }
      }
      if (raw == null) target.addAll(fallback);
    }

    loadList('svc', svc, defaultSvc());
    loadList('pay', pay, defaultPay());
    persistLoading = false;
    notifyListeners();
  }
}

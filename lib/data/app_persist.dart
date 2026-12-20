import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/chat.dart';
import '../models/trans_helper.dart';
import '../res/r_img.dart';
import '../pages/alipay/tabs/zfb_black_messages_page.dart';
import 'wx_bill_statistics_store.dart';
import 'wx_chat_store.dart';
import 'wx_dark_store.dart';
import 'wx_moments_store.dart';
import 'wx_profile_store.dart';
import 'wx_sticker_store.dart';
import 'wx_wallet_store.dart';
import 'zfb_bank_store.dart';
import 'zfb_bill_store.dart';
import 'zfb_data.dart';
import 'zfb_service_msg_store.dart';
import 'zfb_theme_store.dart';
import 'zfb_transfer_store.dart';
import 'zfb_xiaohebao_store.dart';

/// 统一数据持久化：SharedPreferences 存 JSON。
/// 负责 profile / 小荷包 / 微信聊天数据 的 save & load。
class AppPersist {
  AppPersist._();
  static final AppPersist instance = AppPersist._();

  static const _kProfile = 'persist_profile';
  static const _kXiaohebao = 'persist_xiaohebao';
  static const _kChat = 'persist_chat_v1';
  static const _kTransHelper = 'persist_trans_helper_v1';
  static const _kWallet = 'persist_wallet_v1';
  static const _kZfbTheme = 'persist_zfb_theme_v1';
  static const _kMoments = 'persist_moments_v1';
  static const _kBillStats = 'persist_bill_stats_v1';
  static const _kZfbBills = 'persist_zfb_bills_v1';
  static const _kZfbBillMonthStats = 'persist_zfb_bill_month_stats_v1';
  static const _kZfbTransfer = 'persist_zfb_transfer_v1';
  static const _kZfbBank = 'persist_zfb_bank_v1';
  static const _kZfbServiceMsg = 'persist_zfb_service_msg_v1';
  static const _kZfbData = 'persist_zfb_data_v1';
  static const _kDark = 'persist_dark_v1';
  static const _kZfbBlackMsg = 'persist_zfb_black_msg_v1';
  static const _kWxStickers = 'persist_wx_stickers_v1';
  static const _kWxRefreshV4 = 'persist_wx_refresh_v4';

  SharedPreferences? _prefs;
  Future<SharedPreferences> get _sp async =>
      _prefs ??= await SharedPreferences.getInstance();

  // ---------------- Profile ----------------

  Future<void> saveProfile() async {
    final p = WxProfileStore.instance;
    final m = {
      'avatar': p.avatar,
      'name': p.name,
      'wxId': p.wxId,
      'sign': p.sign,
      'region': p.region,
      'gender': p.gender,
      'phone': p.phone,
      'pat': p.pat,
      'realName': p.realName,
    };
    (await _sp).setString(_kProfile, jsonEncode(m));
  }

  Future<void> loadProfile() async {
    final s = (await _sp).getString(_kProfile);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final p = WxProfileStore.instance;
      p.persistLoading = true;
      p.avatar = m['avatar'] as String? ?? p.avatar;
      p.name = m['name'] as String? ?? p.name;
      p.wxId = m['wxId'] as String? ?? p.wxId;
      p.sign = m['sign'] as String? ?? p.sign;
      p.region = m['region'] as String? ?? p.region;
      p.gender = m['gender'] as String? ?? p.gender;
      p.phone = m['phone'] as String? ?? p.phone;
      p.pat = m['pat'] as String? ?? p.pat;
      p.realName = m['realName'] as String? ?? p.realName;
      p.persistLoading = false;
      p.notifyListeners();
    } catch (_) {}
  }

  // ---------------- 小荷包 ----------------

  Future<void> saveXiaohebao() async {
    final list = ZfbXiaohebaoStore.instance.list;
    final arr = [
      for (final h in list)
        {
          'name': h.name,
          'cents': h.cents,
          'incomeCents': h.incomeCents,
          'emoji': h.emoji,
          'bg': h.bg,
          'avatars': h.avatars,
        },
    ];
    (await _sp).setString(_kXiaohebao, jsonEncode(arr));
  }

  Future<void> loadXiaohebao() async {
    final s = (await _sp).getString(_kXiaohebao);
    if (s == null || s.isEmpty) return;
    try {
      final arr = jsonDecode(s) as List;
      final store = ZfbXiaohebaoStore.instance;
      store.persistLoading = true;
      store.list.clear();
      for (final e in arr) {
        final m = e as Map<String, dynamic>;
        store.list.add(Hebao(
          name: m['name'] as String? ?? '小荷包',
          cents: m['cents'] as int? ?? 0,
          incomeCents: m['incomeCents'] as int? ?? 0,
          emoji: m['emoji'] as String? ?? '🏠',
          bg: m['bg'] as String? ?? '',
          avatars: (m['avatars'] as List?)?.cast<String>() ?? const [],
        ));
      }
      store.persistLoading = false;
      store.notifyListeners();
    } catch (_) {}
  }

  // ---------------- 微信聊天数据 ----------------

  Future<void> saveChat() async {
    final store = WxChatStore.instance;
    // 把 _messages map 同步回 session.messages，保证序列化时消息是最新的
    final sessions = store.sessions
        .map((s) => s.copyWith(messages: store.messagesOf(s.id)).toJson())
        .toList();
    final contacts = store.allContacts.map((c) => c.toJson()).toList();
    final friends = store.friends.map((c) => c.toJson()).toList();
    final m = {
      'sessions': sessions,
      'contacts': contacts,
      'friends': friends,
      'globalBackground': store.globalBackground,
      'loginState': store.loginState,
      'addressUnread': store.addressUnread,
      'momentsUnread': store.momentsUnread,
      'momentsRedOn': store.momentsRedOn,
      'corpContactsVisible': store.corpContactsVisible,
      'friendCountOverride': store.friendCountOverride,
      'blacklist': store.blacklist.map((c) => c.toJson()).toList(),
    };
    (await _sp).setString(_kChat, jsonEncode(m));
  }

  Future<void> loadChat() async {
    final s = (await _sp).getString(_kChat);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final store = WxChatStore.instance;
      final sessions = (m['sessions'] as List?)
              ?.map((e) => ChatSession.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final contacts = (m['contacts'] as List?)
              ?.map((e) => Contact.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
      final friends = (m['friends'] as List?)
          ?.map((e) => Contact.fromJson(e as Map<String, dynamic>))
          .toList();
      final blacklist = (m['blacklist'] as List?)
          ?.map((e) => Contact.fromJson(e as Map<String, dynamic>))
          .toList();
      store.persistLoading = true;
      store.restoreFromPersist(
        sessions: sessions,
        contacts: contacts,
        friends: friends,
        globalBackground: m['globalBackground'] as String? ?? '',
        loginState: m['loginState'] as int? ?? 1,
        addressUnread: m['addressUnread'] as int? ?? 0,
        momentsUnread: m['momentsUnread'] as int? ?? 0,
        momentsRedOn: m['momentsRedOn'] as bool? ?? false,
        corpContactsVisible: m['corpContactsVisible'] as bool? ?? false,
        friendCountOverride: m['friendCountOverride'] as int?,
        blacklist: blacklist,
      );
      store.persistLoading = false;
    } catch (_) {
      WxChatStore.instance.persistLoading = false;
    }
  }

  /// 启动时一次性加载所有持久化数据
  Future<void> loadAll() async {
    _hookLifecycle();
    await loadProfile();
    await loadXiaohebao();
    await loadChat();
    await loadTransHelper();
    await loadWallet();
    await loadZfbTheme();
    await loadMoments();
    await loadBillStatistics();
    await loadZfbBills();
    await loadZfbTransfer();
    await loadZfbBank();
    await loadZfbServiceMsg();
    await loadZfbData();
    await loadZfbBlackMsg();
    await loadWxStickers();
    await loadDark();
    await _refreshWxOnce();
  }

  /// 一次性校正：恢复微信登录态提示条与默认通讯录展示，并为空朋友圈补上原版示例动态。
  Future<void> _refreshWxOnce() async {
    final sp = await _sp;
    if (sp.getBool(_kWxRefreshV4) ?? false) return;
    final chat = WxChatStore.instance;
    chat.persistLoading = true;
    chat.loginState = 3;
    chat.corpContactsVisible = false;
    chat.persistLoading = false;
    chat.notifyListeners();
    final moments = WxMomentsStore.instance;
    if (moments.moments.isEmpty) {
      final p = WxProfileStore.instance;
      moments.restoreFromPersist([
        MomentItem(
          id: 'm_1',
          name: p.name.isEmpty ? '账号1' : p.name,
          avatar: p.avatar,
          text: '见过九宫格的朋友圈嘛\n点赞和评论都可随便编辑哦\n点击页面头部可批量添加朋友圈',
          images: [for (var i = 1; i <= 9; i++) 'assets/img/wx_moment_0$i.webp'],
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          location: '广州市·广州塔',
          likes: ['示例好友1', '示例好友2', '周一帆', '许星河', '苏晴', '顾夏', '叶子', '江南'],
          comments: ['示例好友1：拍得真好', '娱乐神器：九宫格绝了'],
          isMine: true,
        ),
      ], moments.coverPath);
      await saveMoments();
    }
    await saveChat();
    await sp.setBool(_kWxRefreshV4, true);
  }

  // ---------------- 深色模式 ----------------

  Future<void> saveDark() async {
    (await _sp).setBool(_kDark, WxDarkStore.instance.isDark);
  }

  Future<void> loadDark() async {
    final v = (await _sp).getBool(_kDark);
    if (v == null) return;
    WxDarkStore.instance.persistLoading = true;
    WxDarkStore.instance.isDark = v;
    WxDarkStore.instance.persistLoading = false;
  }

  /// 立即保存全部数据（App 退到后台时兜底，
  /// 主要覆盖 ZfbData 这类无 ChangeNotifier 的静态可变数据）
  Future<void> saveAll() async {
    await saveProfile();
    await saveXiaohebao();
    await saveChat();
    await saveTransHelper();
    await saveWallet();
    await saveZfbTheme();
    await saveMoments();
    await saveBillStatistics();
    await saveZfbBills();
    await saveZfbTransfer();
    await saveZfbBank();
    await saveZfbServiceMsg();
    await saveZfbData();
    await saveZfbBlackMsg();
    await saveWxStickers();
    await saveDark();
  }

  // ---------------- 微信表情包（自定义表情，本地持久化） ----------------

  Future<void> saveWxStickers() async {
    await (await _sp)
        .setString(_kWxStickers, jsonEncode(WxStickerStore.instance.items));
  }

  Future<void> loadWxStickers() async {
    final s = (await _sp).getString(_kWxStickers);
    if (s == null || s.isEmpty) return;
    try {
      final list = (jsonDecode(s) as List).cast<String>();
      WxStickerStore.instance.replaceAll(list);
    } catch (_) {
      // 数据损坏忽略
    }
  }

  bool _lifecycleHooked = false;
  void _hookLifecycle() {
    if (_lifecycleHooked) return;
    _lifecycleHooked = true;
    WidgetsBinding.instance.addObserver(_PersistLifecycleObserver());
  }

  // ---------------- 转账助手卡片 ----------------

  Future<void> saveTransHelper() async {
    final arr = TransHelperStore.instance.cards.map((c) => c.toJson()).toList();
    (await _sp).setString(_kTransHelper, jsonEncode(arr));
  }

  Future<void> loadTransHelper() async {
    final s = (await _sp).getString(_kTransHelper);
    final st = TransHelperStore.instance;
    st.persistLoading = true;
    st.loadFromJson(s);
    st.persistLoading = false;
  }

  // ---------------- 微信钱包 ----------------

  Future<void> saveWallet() async {
    final w = WxWalletStore.instance;
    final m = {
      'changeBalance': w.changeBalance,
      'changeDescribe': w.changeDescribe,
      'throughBalance': w.throughBalance,
      'throughYield': w.throughYield,
      'throughEarnings': w.throughEarnings,
      'throughProduct': w.throughProduct,
      'yesterdayEarnings': w.yesterdayEarnings,
      'licaiRate': w.licaiRate,
      'licaiMaxRate': w.licaiMaxRate,
      'balanceDetails': [
        for (final d in w.balanceDetails)
          {
            'changeMoney': d.changeMoney,
            'changeType': d.changeType,
            'describe': d.describe,
            'balance': d.balance,
            'time': d.time.millisecondsSinceEpoch,
            'peerAvatar': d.peerAvatar,
          },
      ],
      'bills': [
        for (final b in w.bills)
          {
            'type': b.type,
            'title': b.title,
            'money': b.money,
            'changeType': b.changeType,
            'peerAvatar': b.peerAvatar,
            'time': b.time.millisecondsSinceEpoch,
          },
      ],
    };
    (await _sp).setString(_kWallet, jsonEncode(m));
  }

  Future<void> loadWallet() async {
    final s = (await _sp).getString(_kWallet);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final w = WxWalletStore.instance;
      w.persistLoading = true;
      w.changeBalance = m['changeBalance'] as int? ?? w.changeBalance;
      w.changeDescribe = m['changeDescribe'] as String? ?? w.changeDescribe;
      w.throughBalance = m['throughBalance'] as int? ?? w.throughBalance;
      w.throughYield =
          (m['throughYield'] as num?)?.toDouble() ?? w.throughYield;
      w.throughEarnings = m['throughEarnings'] as int? ?? w.throughEarnings;
      w.throughProduct = m['throughProduct'] as String? ?? w.throughProduct;
      w.yesterdayEarnings =
          (m['yesterdayEarnings'] as num?)?.toDouble() ?? w.yesterdayEarnings;
      w.licaiRate = m['licaiRate'] as String? ?? w.licaiRate;
      w.licaiMaxRate = m['licaiMaxRate'] as String? ?? w.licaiMaxRate;
      w.balanceDetails.clear();
      for (final e in (m['balanceDetails'] as List?) ?? const []) {
        if (e is! Map) continue;
        w.balanceDetails.add(BalanceDetail(
          changeMoney: e['changeMoney'] as int? ?? 0,
          changeType: e['changeType'] as int? ?? 0,
          describe: e['describe'] as String? ?? '',
          balance: e['balance'] as int? ?? 0,
          time: DateTime.fromMillisecondsSinceEpoch(e['time'] as int? ?? 0),
          peerAvatar: e['peerAvatar'] as String?,
        ));
      }
      w.bills.clear();
      for (final e in (m['bills'] as List?) ?? const []) {
        if (e is! Map) continue;
        w.bills.add(BillDetail(
          type: e['type'] as int? ?? 0,
          title: e['title'] as String? ?? '',
          money: e['money'] as int? ?? 0,
          changeType: e['changeType'] as int? ?? 0,
          peerAvatar: e['peerAvatar'] as String?,
          time: DateTime.fromMillisecondsSinceEpoch(e['time'] as int? ?? 0),
        ));
      }
      w.persistLoading = false;
      w.notifyListeners();
    } catch (_) {
      WxWalletStore.instance.persistLoading = false;
    }
  }

  // ---------------- 支付宝黑金主题 ----------------

  Future<void> saveZfbTheme() async {
    final t = ZfbThemeStore.instance;
    final m = {
      'isBlack': t.isBlack,
      'blackHomeVisualVersion': 2,
      'blackAddress': t.blackAddress,
      'blackWeather': t.blackWeather,
      'blackTemp': t.blackTemp,
      'blackSearchText': t.blackSearchText,
      'blackPureMode': t.blackPureMode,
      'blackRecentCount': t.blackRecentCount,
      'blackRecentName': t.blackRecentName,
      'blackRecentSummary': t.blackRecentSummary,
      'blackRecentTime': t.blackRecentTime,
      'blackRecentSecondText': t.blackRecentSecondText,
      'blackRecentSecondLabel': t.blackRecentSecondLabel,
      'blackBadgeTravel': t.blackBadgeTravel,
      'blackBadgeJiebei': t.blackBadgeJiebei,
      'blackBadgeCreditCard': t.blackBadgeCreditCard,
      'blackMoneyTotal': t.blackMoneyTotal,
      'blackMoneyTotalText': t.blackMoneyTotalText,
      'blackEarn': t.blackEarn,
      'blackFamilyNum': t.blackFamilyNum,
      'blackYueBao': t.blackYueBao,
      'blackDingQi': t.blackDingQi,
      'blackDingQiEarn': t.blackDingQiEarn,
      'blackBangNiTou': t.blackBangNiTou,
      'blackBangNiTouEarn': t.blackBangNiTouEarn,
      'blackHuaBei': t.blackHuaBei,
      'blackBeiYongJin': t.blackBeiYongJin,
      'blackGoldEarn': t.blackGoldEarn,
      'blackYueBaoEarn': t.blackYueBaoEarn,
      'blackFund': t.blackFund,
      'blackFundEarn': t.blackFundEarn,
      'blackGold': t.blackGold,
      'blackSecurity': t.blackSecurity,
      'blackJieBei': t.blackJieBei,
      'blackJieBeiRate': t.blackJieBeiRate,
      'blackLevel': t.blackLevel,
      'blackLicaiName': t.blackLicaiName,
      'blackZhishu': t.blackZhishu,
      'blackIdxVal1': t.blackIdxVal1,
      'blackIdxChg1': t.blackIdxChg1,
      'blackIdxVal2': t.blackIdxVal2,
      'blackIdxChg2': t.blackIdxChg2,
      'blackIdxVal3': t.blackIdxVal3,
      'blackIdxChg3': t.blackIdxChg3,
      'zfbVideoPath': t.zfbVideoPath,
      'zfbHomePath': t.zfbHomePath,
      'yuebaoBg': t.yuebaoBg,
      'yuebaoRate': t.yuebaoRate,
      'blackMineHead': t.blackMineHead,
      'blackMineName': t.blackMineName,
      'blackMinePhone': t.blackMinePhone,
      'blackIsNew': t.blackIsNew,
      'blackBankName': t.blackBankName,
      'blackBankLast4': t.blackBankLast4,
      'blackBusinessRaw': t.blackBusinessRaw,
      'blackGrade': t.blackGrade,
      'blackJifen': t.blackJifen,
      'blackBalance': t.blackBalance,
      'blackYuebaoTotalEarn': t.blackYuebaoTotalEarn,
      'blackYuebaoZan': t.blackYuebaoZan,
      'blackAntUsed': t.blackAntUsed,
      'blackAntTotal': t.blackAntTotal,
      'blackAntSingle': t.blackAntSingle,
      'blackAntSpendTime': t.blackAntSpendTime,
      'blackAntDueDate': t.blackAntDueDate,
      'blackAntMonth': t.blackAntMonth,
      'blackZhimaScore': t.blackZhimaScore,
      'blackZhimaSeed': t.blackZhimaSeed,
      'blackZhimaProgress': t.blackZhimaProgress,
      'blackZhimaReportTime': t.blackZhimaReportTime,
      'blackZhimaRepayTime': t.blackZhimaRepayTime,
      'blackShowBalanceTip': t.blackShowBalanceTip,
      'blackBalanceTip': t.blackBalanceTip,
      'blackZhimaQuota': t.blackZhimaQuota,
      'blackZhimaDiscount': t.blackZhimaDiscount,
      'blackZhimaPrivilege': t.blackZhimaPrivilege,
    };
    (await _sp).setString(_kZfbTheme, jsonEncode(m));
  }

  Future<void> loadZfbTheme() async {
    final s = (await _sp).getString(_kZfbTheme);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final t = ZfbThemeStore.instance;
      t.persistLoading = true;
      t.isBlack = m['isBlack'] as bool? ?? t.isBlack;
      t.blackAddress = m['blackAddress'] as String? ?? t.blackAddress;
      t.blackWeather = m['blackWeather'] as String? ?? t.blackWeather;
      t.blackTemp = m['blackTemp'] as int? ?? t.blackTemp;
      if (m['blackHomeVisualVersion'] == null &&
          t.blackAddress == '北京' &&
          t.blackWeather == '晴' &&
          t.blackTemp == 25) {
        t.blackTemp = 20;
      }
      t.blackSearchText = m['blackSearchText'] as String? ?? t.blackSearchText;
      t.blackPureMode = m['blackPureMode'] as bool? ?? t.blackPureMode;
      t.blackRecentCount =
          m['blackRecentCount'] as String? ?? t.blackRecentCount;
      t.blackRecentName = m['blackRecentName'] as String? ?? t.blackRecentName;
      t.blackRecentSummary =
          m['blackRecentSummary'] as String? ?? t.blackRecentSummary;
      t.blackRecentTime = m['blackRecentTime'] as String? ?? t.blackRecentTime;
      t.blackRecentSecondText =
          m['blackRecentSecondText'] as String? ?? t.blackRecentSecondText;
      t.blackRecentSecondLabel =
          m['blackRecentSecondLabel'] as String? ?? t.blackRecentSecondLabel;
      t.blackBadgeTravel =
          m['blackBadgeTravel'] as String? ?? t.blackBadgeTravel;
      t.blackBadgeJiebei =
          m['blackBadgeJiebei'] as String? ?? t.blackBadgeJiebei;
      t.blackBadgeCreditCard =
          m['blackBadgeCreditCard'] as String? ?? t.blackBadgeCreditCard;
      t.blackMoneyTotal = m['blackMoneyTotal'] as int? ?? t.blackMoneyTotal;
      t.blackMoneyTotalText =
          m['blackMoneyTotalText'] as String? ?? t.blackMoneyTotalText;
      t.blackEarn = m['blackEarn'] as int? ?? t.blackEarn;
      t.blackFamilyNum = m['blackFamilyNum'] as int? ?? t.blackFamilyNum;
      t.blackYueBao = m['blackYueBao'] as int? ?? t.blackYueBao;
      t.blackYueBaoEarn = m['blackYueBaoEarn'] as int? ?? t.blackYueBaoEarn;
      t.blackDingQi = m['blackDingQi'] as int? ?? t.blackDingQi;
      t.blackDingQiEarn = m['blackDingQiEarn'] as int? ?? t.blackDingQiEarn;
      t.blackFund = m['blackFund'] as int? ?? t.blackFund;
      t.blackFundEarn = m['blackFundEarn'] as int? ?? t.blackFundEarn;
      t.blackGold = m['blackGold'] as int? ?? t.blackGold;
      t.blackGoldEarn = m['blackGoldEarn'] as int? ?? t.blackGoldEarn;
      t.blackBangNiTou = m['blackBangNiTou'] as int? ?? t.blackBangNiTou;
      t.blackBangNiTouEarn =
          m['blackBangNiTouEarn'] as int? ?? t.blackBangNiTouEarn;
      t.blackSecurity = m['blackSecurity'] as int? ?? t.blackSecurity;
      t.blackHuaBei = m['blackHuaBei'] as int? ?? t.blackHuaBei;
      t.blackJieBei = m['blackJieBei'] as int? ?? t.blackJieBei;
      t.blackBeiYongJin = m['blackBeiYongJin'] as int? ?? t.blackBeiYongJin;
      t.blackJieBeiRate = m['blackJieBeiRate'] as int? ?? t.blackJieBeiRate;
      t.blackLevel = m['blackLevel'] as int? ?? t.blackLevel;
      t.blackLicaiName = m['blackLicaiName'] as String? ?? t.blackLicaiName;
      t.blackZhishu = m['blackZhishu'] as String? ?? t.blackZhishu;
      t.blackIdxVal1 = m['blackIdxVal1'] as String? ?? t.blackIdxVal1;
      t.blackIdxChg1 = m['blackIdxChg1'] as String? ?? t.blackIdxChg1;
      t.blackIdxVal2 = m['blackIdxVal2'] as String? ?? t.blackIdxVal2;
      t.blackIdxChg2 = m['blackIdxChg2'] as String? ?? t.blackIdxChg2;
      t.blackIdxVal3 = m['blackIdxVal3'] as String? ?? t.blackIdxVal3;
      t.blackIdxChg3 = m['blackIdxChg3'] as String? ?? t.blackIdxChg3;
      t.zfbVideoPath = m['zfbVideoPath'] as String? ?? t.zfbVideoPath;
      t.zfbHomePath = m['zfbHomePath'] as String? ?? t.zfbHomePath;
      t.yuebaoBg = m['yuebaoBg'] as String? ?? t.yuebaoBg;
      t.yuebaoRate = m['yuebaoRate'] as String? ?? t.yuebaoRate;
      t.blackMineHead = m['blackMineHead'] as String? ?? t.blackMineHead;
      t.blackMineName = m['blackMineName'] as String? ?? t.blackMineName;
      t.blackMinePhone = m['blackMinePhone'] as String? ?? t.blackMinePhone;
      t.blackIsNew = m['blackIsNew'] as bool? ?? t.blackIsNew;
      t.blackBankName = m['blackBankName'] as String? ?? t.blackBankName;
      t.blackBankLast4 = m['blackBankLast4'] as String? ?? t.blackBankLast4;
      // 旧默认值（中国银行/9999）迁移到原版默认卡：交通银行储蓄卡(6666)
      if (t.blackBankName == '中国银行' && t.blackBankLast4 == '9999') {
        t.blackBankName = '交通银行';
        t.blackBankLast4 = '6666';
      }
      t.blackBusinessRaw = m['blackBusinessRaw'] as bool?;
      t.blackGrade = m['blackGrade'] as int? ?? t.blackGrade;
      t.blackJifen = m['blackJifen'] as int? ?? t.blackJifen;
      t.blackBalance = m['blackBalance'] as int? ?? t.blackBalance;
      t.blackYuebaoTotalEarn =
          m['blackYuebaoTotalEarn'] as int? ?? t.blackYuebaoTotalEarn;
      t.blackYuebaoZan = m['blackYuebaoZan'] as int? ?? t.blackYuebaoZan;
      t.blackAntUsed = m['blackAntUsed'] as int? ?? t.blackAntUsed;
      t.blackAntTotal = m['blackAntTotal'] as int? ?? t.blackAntTotal;
      t.blackAntSingle = m['blackAntSingle'] as int? ?? t.blackAntSingle;
      t.blackAntSpendTime =
          m['blackAntSpendTime'] as int? ?? t.blackAntSpendTime;
      t.blackAntDueDate = m['blackAntDueDate'] as int? ?? t.blackAntDueDate;
      t.blackAntMonth = m['blackAntMonth'] as int? ?? t.blackAntMonth;
      t.blackZhimaScore = m['blackZhimaScore'] as int? ?? t.blackZhimaScore;
      t.blackZhimaSeed = m['blackZhimaSeed'] as int? ?? t.blackZhimaSeed;
      t.blackZhimaProgress =
          m['blackZhimaProgress'] as int? ?? t.blackZhimaProgress;
      t.blackZhimaReportTime =
          m['blackZhimaReportTime'] as int? ?? t.blackZhimaReportTime;
      t.blackZhimaRepayTime =
          m['blackZhimaRepayTime'] as int? ?? t.blackZhimaRepayTime;
      t.blackShowBalanceTip =
          m['blackShowBalanceTip'] as bool? ?? t.blackShowBalanceTip;
      t.blackBalanceTip = m['blackBalanceTip'] as String? ?? t.blackBalanceTip;
      t.blackZhimaQuota = m['blackZhimaQuota'] as String? ?? t.blackZhimaQuota;
      t.blackZhimaDiscount =
          m['blackZhimaDiscount'] as String? ?? t.blackZhimaDiscount;
      t.blackZhimaPrivilege =
          m['blackZhimaPrivilege'] as String? ?? t.blackZhimaPrivilege;
      t.persistLoading = false;
      t.notifyListeners();
    } catch (_) {
      ZfbThemeStore.instance.persistLoading = false;
    }
  }

  // ---------------- 微信朋友圈 ----------------

  Future<void> saveMoments() async {
    final st = WxMomentsStore.instance;
    final m = {
      'cover': st.coverPath,
      'moments': [
        for (final e in st.moments)
          {
            'id': e.id,
            'name': e.name,
            'avatar': e.avatar,
            'text': e.text,
            'images': e.images,
            'createdAt': e.createdAt?.millisecondsSinceEpoch,
            'location': e.location,
            'likedByMe': e.likedByMe,
            'likes': e.likes,
            'comments': e.comments,
            'isMine': e.isMine,
          },
      ],
    };
    (await _sp).setString(_kMoments, jsonEncode(m));
  }

  Future<void> loadMoments() async {
    final s = (await _sp).getString(_kMoments);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final list = <MomentItem>[];
      for (final e in (m['moments'] as List?) ?? const []) {
        if (e is! Map) continue;
        list.add(MomentItem(
          id: e['id'] as String? ?? '',
          name: e['name'] as String? ?? '',
          avatar: e['avatar'] as String? ?? '',
          text: e['text'] as String? ?? '',
          images: (e['images'] as List?)?.cast<String>() ?? const [],
          createdAt: e['createdAt'] is int
              ? DateTime.fromMillisecondsSinceEpoch(e['createdAt'] as int)
              : null,
          location: e['location'] as String?,
          likedByMe: e['likedByMe'] as bool? ?? false,
          likes: (e['likes'] as List?)?.cast<String>() ?? const [],
          comments: (e['comments'] as List?)?.cast<String>() ?? const [],
          isMine: e['isMine'] as bool? ?? false,
        ));
      }
      final st = WxMomentsStore.instance;
      st.persistLoading = true;
      st.restoreFromPersist(list, m['cover'] as String?);
      st.persistLoading = false;
      st.notifyListeners();
    } catch (_) {
      WxMomentsStore.instance.persistLoading = false;
    }
  }

  // ---------------- 微信收支统计 ----------------

  Future<void> saveBillStatistics() async {
    final st = WxBillStatisticsStore.instance;
    (await _sp).setString(_kBillStats, jsonEncode(st.toPersistJson()));
  }

  Future<void> loadBillStatistics() async {
    final s = (await _sp).getString(_kBillStats);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final st = WxBillStatisticsStore.instance;
      st.persistLoading = true;
      st.restoreFromPersist(m);
      st.persistLoading = false;
      st.notifyListeners();
    } catch (_) {
      WxBillStatisticsStore.instance.persistLoading = false;
    }
  }

  // ---------------- 支付宝账单 ----------------

  Future<void> saveZfbBills() async {
    final st = ZfbBillStore.instance;
    final arr = [
      for (final b in st.bills)
        {
          'type': b.type,
          'changeType': b.changeType,
          'title': b.title,
          'head': b.head,
          'transferTime': b.transferTime,
          'money': b.money,
          'payNote': b.payNote,
          'isShowCode': b.isShowCode,
          'isBalance': b.isBalance,
          'remark': b.remark,
          'includeInStats': b.includeInStats,
          'customTitle': b.customTitle,
          'txn': b.txn,
          'showNameArrow': b.showNameArrow,
          'showStatusArrow': b.showStatusArrow,
          'showListStatus': b.showListStatus,
          'tradeStatus': b.tradeStatus,
          'listTitleOverride': b.listTitleOverride,
          'listSubtitleOverride': b.listSubtitleOverride,
          'showOrderCode': b.showOrderCode,
          'showMiniProgram': b.showMiniProgram,
          'showOrderDetail': b.showOrderDetail,
          'showConsumeFootprint': b.showConsumeFootprint,
          'showSatisfaction': b.showSatisfaction,
          'payMethod': b.payMethod,
          'bottomFeatures': b.bottomFeatures,
          'tag': b.tag,
          'showTradeDetail': b.showTradeDetail,
        },
    ];
    (await _sp).setString(_kZfbBills, jsonEncode(arr));
    await saveZfbBillMonthStats();
  }

  Future<void> saveZfbBillMonthStats() async {
    final st = ZfbBillStore.instance;
    (await _sp).setString(
        _kZfbBillMonthStats,
        jsonEncode({
          'expense': st.monthExpense,
          'income': st.monthIncome,
          'saved': st.monthSaved,
          'count': st.monthCount,
          'budget': st.monthBudgetFen,
        }));
  }

  Future<void> loadZfbBillMonthStats() async {
    final s = (await _sp).getString(_kZfbBillMonthStats);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s);
      if (m is! Map) return;
      final st = ZfbBillStore.instance;
      void fill(Map<String, int> dst, dynamic src) {
        dst.clear();
        if (src is Map) {
          src.forEach((k, v) {
            if (v is int) dst['$k'] = v;
          });
        }
      }

      fill(st.monthExpense, m['expense']);
      fill(st.monthIncome, m['income']);
      fill(st.monthSaved, m['saved']);
      fill(st.monthCount, m['count']);
      st.monthBudgetFen = m['budget'] is int ? m['budget'] as int : 0;
      st.notifyListeners();
    } catch (_) {}
  }

  Future<void> loadZfbBills() async {
    await loadZfbBillMonthStats();
    final s = (await _sp).getString(_kZfbBills);
    final st = ZfbBillStore.instance;
    if (s == null || s.isEmpty) {
      // 首次启动：播种原版默认余额明细（可编辑、持久化）
      st.bills.clear();
      st.seedDefault();
      await saveZfbBills();
      st.notifyListeners();
      return;
    }
    try {
      final arr = jsonDecode(s) as List;
      if (arr.isEmpty) {
        // 本地数据被重置成空数组时同样恢复默认账单，避免账单页空白
        st.bills.clear();
        st.seedDefault();
        await saveZfbBills();
        st.notifyListeners();
        return;
      }
      st.persistLoading = true;
      st.bills.clear();
      for (final e in arr) {
        if (e is! Map) continue;
        st.bills.add(ZfbBill(
          type: e['type'] as int? ?? 0,
          changeType: e['changeType'] as int? ?? 0,
          title: e['title'] as String? ?? '',
          head: e['head'] as String? ?? '',
          transferTime: e['transferTime'] as int? ?? 0,
          money: e['money'] as int? ?? 0,
          payNote: e['payNote'] as String? ?? '转账红包',
          isShowCode: e['isShowCode'] as int? ?? 0,
          isBalance: e['isBalance'] as bool? ?? false,
          remark: e['remark'] as String? ?? '转账',
          includeInStats: e['includeInStats'] as bool? ?? true,
          customTitle: e['customTitle'] as String? ?? '',
          txn: e['txn'] as String? ?? '',
          showNameArrow: e['showNameArrow'] as bool? ?? true,
          showStatusArrow: e['showStatusArrow'] as bool? ?? false,
          showListStatus: e['showListStatus'] as bool? ?? false,
          tradeStatus: e['tradeStatus'] as String? ?? '',
          listTitleOverride: e['listTitleOverride'] as String? ?? '',
          listSubtitleOverride: e['listSubtitleOverride'] as String? ?? '',
          showOrderCode: e['showOrderCode'] as bool? ?? true,
          showMiniProgram: e['showMiniProgram'] as bool? ?? false,
          showOrderDetail: e['showOrderDetail'] as bool? ?? false,
          showConsumeFootprint: e['showConsumeFootprint'] as bool? ?? true,
          showSatisfaction: e['showSatisfaction'] as bool? ?? false,
          payMethod: e['payMethod'] as String? ?? '余额',
          bottomFeatures: (e['bottomFeatures'] as List?)?.cast<String>() ??
              const ['联系收款方', '查看往来记录', '往来流水证明', '申请电子回单'],
          tag: e['tag'] as String? ?? '',
          showTradeDetail: e['showTradeDetail'] as bool? ?? false,
        ));
      }
      st.persistLoading = false;
      st.notifyListeners();
    } catch (_) {
      ZfbBillStore.instance.persistLoading = false;
    }
  }

  // ---------------- 支付宝转账记录（ZfbTransferStore） ----------------

  Future<void> saveZfbTransfer() async {
    final arr = [
      for (final r in ZfbTransferStore.instance.records) r.toJson(),
    ];
    (await _sp).setString(_kZfbTransfer, jsonEncode(arr));
  }

  Future<void> loadZfbTransfer() async {
    final s = (await _sp).getString(_kZfbTransfer);
    if (s == null || s.isEmpty) return;
    try {
      final arr = jsonDecode(s) as List;
      final st = ZfbTransferStore.instance;
      st.persistLoading = true;
      st.records.clear();
      for (final e in arr) {
        if (e is! Map) continue;
        st.records.add(TransferRecord.fromJson(Map<String, dynamic>.from(e)));
      }
      if (st.records.isEmpty) {
        // 兜底：至少保留一条默认记录
        st.records.add(TransferRecord(
          moneyCents: 8800,
          dateMs: DateTime(2026, 12, 11).millisecondsSinceEpoch,
          receiver: 'TestBZ(**思)',
          avatar: RImg.rrAvatarFriend,
          note: '',
        ));
      }
      st.persistLoading = false;
      st.notifyListeners();
    } catch (_) {
      ZfbTransferStore.instance.persistLoading = false;
    }
  }

  // ---------------- 支付宝服务/支付消息文案（ZfbServiceMsgStore） ----------------

  Future<void> saveZfbServiceMsg() async {
    (await _sp).setString(
        _kZfbServiceMsg, jsonEncode(ZfbServiceMsgStore.instance.toJson()));
  }

  Future<void> loadZfbServiceMsg() async {
    final s = (await _sp).getString(_kZfbServiceMsg);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s);
      if (m is Map) {
        ZfbServiceMsgStore.instance.fromJson(Map<String, dynamic>.from(m));
      }
    } catch (_) {}
  }

  // ---------------- 支付宝银行卡（ZfbBankStore） ----------------

  Future<void> saveZfbBank() async {
    final s = ZfbBankStore.instance;
    (await _sp).setString(
        _kZfbBank,
        jsonEncode({
          'cardCount': s.cardCount,
          'monthSpendCents': s.monthSpendCents,
          'savedCents': s.savedCents,
          'promoMaxCents': s.promoMaxCents,
          'promoBank': s.promoBank,
          'promoCondition': s.promoCondition,
          'card1Name': s.card1Name,
          'card1Type': s.card1Type,
          'card1Last4': s.card1Last4,
          'card2Name': s.card2Name,
          'card2Type': s.card2Type,
          'card2Last4': s.card2Last4,
          'notice1Text': s.notice1Text,
          'notice1Tail': s.notice1Tail,
          'notice2Text': s.notice2Text,
        }));
  }

  Future<void> loadZfbBank() async {
    final s = (await _sp).getString(_kZfbBank);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map;
      final bk = ZfbBankStore.instance;
      bk.persistLoading = true;
      bk.cardCount = m['cardCount'] as int? ?? 26;
      bk.monthSpendCents = m['monthSpendCents'] as int? ?? 1286000;
      bk.savedCents = m['savedCents'] as int? ?? 11659;
      bk.promoMaxCents = m['promoMaxCents'] as int? ?? 1000;
      bk.promoBank = m['promoBank'] as String? ?? '兴业银行储蓄卡';
      bk.promoCondition = m['promoCondition'] as String? ?? '满1.0元可享';
      bk.card1Name = m['card1Name'] as String? ?? '交通银行';
      bk.card1Type = m['card1Type'] as String? ?? '储蓄卡';
      bk.card1Last4 = m['card1Last4'] as String? ?? '6666';
      bk.card2Name = m['card2Name'] as String? ?? '工商银行';
      bk.card2Type = m['card2Type'] as String? ?? '信用卡';
      bk.card2Last4 = m['card2Last4'] as String? ?? '8888';
      bk.notice1Text = m['notice1Text'] as String? ?? '浦发银行(2281) 有收入';
      bk.notice1Tail = m['notice1Tail'] as String? ?? '11-01';
      bk.notice2Text = m['notice2Text'] as String? ?? '光大银行信用卡(9368)需重新绑定后恢复使用';
      bk.persistLoading = false;
      bk.notifyListeners();
    } catch (_) {
      ZfbBankStore.instance.persistLoading = false;
    }
  }

  // ---------------- 支付宝运行时聊天数据（ZfbData 静态可变字段） ----------------

  Timer? _zfbDataTimer;

  /// 聊天数据变更后延迟落盘（避免每条消息都全量序列化）
  void saveZfbDataSoon() {
    _zfbDataTimer?.cancel();
    _zfbDataTimer = Timer(const Duration(milliseconds: 600), saveZfbData);
  }

  Future<void> saveZfbData() async {
    final m = {
      'contacts': ZfbData.runtimeContacts.map((c) => c.toJson()).toList(),
      'messages': {
        for (final e in ZfbData.runtimeMessages.entries)
          e.key: e.value.map((x) => x.toJson()).toList(),
      },
      'chatBg': Map.of(ZfbData.runtimeChatBg),
      'showBigTransMoney': ZfbData.showBigTransMoney,
    };
    (await _sp).setString(_kZfbData, jsonEncode(m));
  }

  Future<void> loadZfbData() async {
    final s = (await _sp).getString(_kZfbData);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      ZfbData.runtimeContacts
        ..clear()
        ..addAll(((m['contacts'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Contact.fromJson(e.cast<String, dynamic>())));
      ZfbData.runtimeMessages.clear();
      final msgs = m['messages'];
      if (msgs is Map) {
        msgs.forEach((k, v) {
          if (v is! List) return;
          ZfbData.runtimeMessages['$k'] = v
              .whereType<Map>()
              .map((e) => ChatMessage.fromJson(e.cast<String, dynamic>()))
              .toList();
        });
      }
      ZfbData.runtimeChatBg.clear();
      final bg = m['chatBg'];
      if (bg is Map) {
        bg.forEach((k, v) {
          if (v is String) ZfbData.runtimeChatBg['$k'] = v;
        });
      }
      ZfbData.showBigTransMoney = m['showBigTransMoney'] as bool? ?? false;
    } catch (_) {}
  }

  // ---------------- 黑金消息会话列表 / 好友（ZfbBlackMsgStore 静态内存仓库） ----------------

  Timer? _blackMsgTimer;

  void saveZfbBlackMsgSoon() {
    _blackMsgTimer?.cancel();
    _blackMsgTimer = Timer(const Duration(milliseconds: 600), saveZfbBlackMsg);
  }

  Future<void> saveZfbBlackMsg() async {
    final st = ZfbBlackMsgStore.instance;
    final m = {
      'friends': st.friends.map((c) => c.toJson()).toList(),
      'tabUnread': st.tabUnread,
      'hideTopEntry': st.hideTopEntry,
      'hidePossible': st.hidePossible,
      'hideFollow': st.hideFollow,
      'hideLife': st.hideLife,
      'vipLevel': st.vipLevel,
      'entryLeftName': st.entryLeftName,
      'entryRightName': st.entryRightName,
      'recommends': st.recommends
          .map((r) => {
                'name': r.name,
                'remark': r.remark,
                'contactId': r.contactId,
                'avatar': r.avatar,
                'alipayAccount': r.alipayAccount,
                'desc': r.desc,
                'certified': r.certified,
                'certText': r.certText,
                'sex': r.sex,
                'applied': r.applied,
                'showAddFriend': r.showAddFriend,
                'starred': r.starred,
                'hideRealName': r.hideRealName,
                'hideMyMoments': r.hideMyMoments,
                'hideHerMoments': r.hideHerMoments,
                'blocked': r.blocked,
                'realName': r.realName,
                'region': r.region,
                'signature': r.signature,
              })
          .toList(),
      'sessions': st.sessions
          .map((s) => {
                'id': s.id,
                'contact': s.contact.toJson(),
                'message': s.message,
                'updateTime': s.updateTime.millisecondsSinceEpoch,
                'unread': s.unread,
                'stranger': s.stranger,
                'fontBlue': s.fontBlue,
                'isTop': s.isTop,
                'immunity': s.isMessageImmunity,
                'earpiece': s.isEarpiecePlay,
                'chevron': s.hasChevron,
                'twoLine': s.twoLine,
                'showTime': s.showTime,
                'timeText': s.timeText,
                'dotOnly': s.dotOnly,
                'line2Tag': s.line2Tag,
                'line2Text': s.line2Text,
                'hideLine2': s.hideLine2,
              })
          .toList(),
    };
    (await _sp).setString(_kZfbBlackMsg, jsonEncode(m));
  }

  Future<void> loadZfbBlackMsg() async {
    final s = (await _sp).getString(_kZfbBlackMsg);
    if (s == null || s.isEmpty) return;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final st = ZfbBlackMsgStore.instance;
      st.tabUnread = m['tabUnread'] as int? ?? 0;
      st.hideTopEntry = m['hideTopEntry'] as bool? ?? false;
      st.hidePossible = m['hidePossible'] as bool? ?? false;
      st.hideFollow = m['hideFollow'] as bool? ?? false;
      st.hideLife = m['hideLife'] as bool? ?? false;
      st.vipLevel = m['vipLevel'] as int? ?? 3;
      st.entryLeftName = m['entryLeftName'] as String? ?? '理财盘助手';
      st.entryRightName = m['entryRightName'] as String? ?? '全部';
      st.recommends
        ..clear()
        ..addAll(((m['recommends'] as List?) ?? const []).whereType<Map>().map(
              (e) => ZfbBlackRecommend(
                name: e['name'] as String? ?? '',
                remark: e['remark'] as String?,
                contactId: e['contactId'] as String?,
                avatar: e['avatar'] as String? ?? '',
                alipayAccount: e['alipayAccount'] as String? ?? '18888888888',
                desc: e['desc'] as String? ?? '最近收过款',
                certified: e['certified'] as bool? ?? true,
                certText: e['certText'] as String? ?? '已认证',
                sex: e['sex'] as int? ?? 0,
                applied: e['applied'] as String? ?? '',
                showAddFriend: e['showAddFriend'] as bool? ?? false,
                starred: e['starred'] as bool? ?? false,
                hideRealName: e['hideRealName'] as bool? ?? false,
                hideMyMoments: e['hideMyMoments'] as bool? ?? false,
                hideHerMoments: e['hideHerMoments'] as bool? ?? false,
                blocked: e['blocked'] as bool? ?? false,
                realName: e['realName'] as String? ?? '赵小思',
                region: e['region'] as String? ?? '广东 深圳',
                signature: e['signature'] as String? ?? '热爱生活~',
              ),
            ));
      st.friends
        ..clear()
        ..addAll(((m['friends'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => Contact.fromJson(e.cast<String, dynamic>())));
      st.sessions
        ..clear()
        ..addAll(((m['sessions'] as List?) ?? const []).whereType<Map>().map(
              (e) => ZfbBlackSession(
                id: e['id'] as String? ?? '',
                contact: Contact.fromJson(
                    (e['contact'] as Map?)?.cast<String, dynamic>() ??
                        const {}),
                message: e['message'] as String? ?? '',
                updateTime: DateTime.fromMillisecondsSinceEpoch(
                    e['updateTime'] as int? ?? 0),
                unread: e['unread'] as int? ?? 0,
                stranger: e['stranger'] as bool? ?? false,
                fontBlue: e['fontBlue'] as bool? ?? false,
                isTop: e['isTop'] as bool? ?? false,
                isMessageImmunity: e['immunity'] as bool? ?? false,
                isEarpiecePlay: e['earpiece'] as bool? ?? false,
                hasChevron: e['chevron'] as bool? ?? false,
                twoLine: e['twoLine'] as bool? ?? false,
                showTime: e['showTime'] as bool? ?? true,
                timeText: e['timeText'] as String?,
                dotOnly: e['dotOnly'] as bool? ?? false,
                line2Tag: e['line2Tag'] as String? ?? '[需关注]',
                line2Text: e['line2Text'] as String? ?? '',
                hideLine2: e['hideLine2'] as bool? ?? false,
              ),
            ));
      st.sortSessions();
      // 旧持久化兼容：系统会话名称与原版红点样式对齐
      for (final s in st.sessions) {
        if (s.id == 'zfb_black_box' && s.contact.name == '消息盒子') {
          s.contact = s.contact.copyWith(name: '通知消息');
        }
        if (s.id == 'zfb_black_follow') {
          s.dotOnly = true;
          if (s.unread == 0) s.unread = 1;
        }
      }
      // 兼容旧版本持久化（无会话/无推荐时允许重新写入原版默认数据）
      st.seeded = st.sessions.isNotEmpty || st.recommends.isNotEmpty;
    } catch (_) {}
  }
}

/// App 退到后台/销毁时兜底全量保存（覆盖无 ChangeNotifier 的 ZfbData）
class _PersistLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      AppPersist.instance.saveAll();
    }
  }
}

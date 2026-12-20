import 'dart:math';

import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/chat.dart';
import '../res/r_img.dart';
import 'app_persist.dart';
import 'wx_data.dart';

/// 微信模块的可变数据层（内存态）。
///
/// 原 App 是「界面交互模拟器」，核心能力是让用户修改/添加聊天数据来生成
/// 不同截图。这里把 WxData 里的写死数据拷贝成可变副本，页面通过
/// ListenableBuilder 监听本单例实现实时刷新。
class WxChatStore extends ChangeNotifier {
  WxChatStore._();
  static final WxChatStore instance = WxChatStore._();

  late List<ChatSession> _sessions;
  late Map<String, List<ChatMessage>> _messages;
  late List<Contact> _friends;
  late List<Contact> _contacts;

  /// 「新的朋友」分组（原 wechat_member_info IN_THREE_DAY / OUT_THREE_DAY）
  late List<Contact> _newFriendsIn; // 近三天
  late List<Contact> _newFriendsOut; // 三天前

  /// 全局聊天背景图片路径（原 no1.c.D，空=未设置）
  String globalBackground = '';

  /// 通讯录 tab 红点数字（原 no1.a.n）
  int addressUnread = 0;

  /// 朋友圈红点数字与开关（原 no1.c.k / no1.c.i）
  int momentsUnread = 0;
  bool momentsRedOn = false;

  /// 在线状态（原 wei_wechat_login_state）：
  /// 1 手机登陆(不显示状态条) 2 Mac微信已登陆 3 Windows微信已登陆
  /// 4 Mac微信已登陆，手机通知已关闭 5 Windows微信已登陆，手机通知已关闭
  int loginState = 3;

  void setLoginState(int v) {
    loginState = v;
    notifyListeners();
  }

  bool _inited = false;
  void _ensureInit() {
    if (_inited) return;
    _inited = true;
    // 首次载入为空（对标用户要求：删除预置好友，下载后什么都没有，全部由用户自行创建）
    _sessions = [];
    _messages = {};
    _friends = [
      for (final sec in WxData.addressSections) ...sec.contacts,
    ];
    _contacts = [];
    _newFriendsIn = [];
    _newFriendsOut = [];
  }

  Contact contactOf(String id) {
    _ensureInit();
    for (final c in _contacts) {
      if (c.id == id) return c;
    }
    return WxData.self;
  }

  /// 所有用户创建的联系人（用于持久化）
  List<Contact> get allContacts {
    _ensureInit();
    return _contacts;
  }

  /// 从持久化数据恢复（覆盖内存态）
  void restoreFromPersist({
    required List<ChatSession> sessions,
    required List<Contact> contacts,
    List<Contact>? friends,
    required String globalBackground,
    required int loginState,
    required int addressUnread,
    required int momentsUnread,
    required bool momentsRedOn,
    bool? corpContactsVisible,
    int? friendCountOverride,
    List<Contact>? blacklist,
  }) {
    _ensureInit();
    _sessions = sessions;
    _contacts = contacts;
    if (friends != null) {
      _friends = friends;
    }
    if (corpContactsVisible != null) this.corpContactsVisible = corpContactsVisible;
    this.friendCountOverride = friendCountOverride;
    if (blacklist != null) this.blacklist = blacklist;
    _messages = {
      for (final s in sessions) s.id: List<ChatMessage>.from(s.messages),
    };
    this.globalBackground = globalBackground;
    this.loginState = loginState;
    this.addressUnread = addressUnread;
    this.momentsUnread = momentsUnread;
    this.momentsRedOn = momentsRedOn;
    notifyListeners();
  }

  /// 持久化加载中标志：load 时不触发 save
  bool persistLoading = false;
  Timer? _saveTimer;

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (persistLoading) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 500), () {
      AppPersist.instance.saveChat();
    });
  }

  /// 通讯录「管理好友」数据：企业微信联系人开关 / 修改好友数量 / 黑名单
  bool corpContactsVisible = false;
  int? friendCountOverride;
  List<Contact> blacklist = [];

  /// 原版「我的企业及企业联系人」3 位联系人
  List<Contact> get corpContacts => const [
        Contact(
            id: 'corp_xinghe',
            name: '星河科技',
            avatar: 'assets/img/wx_corp1.png',
            wxId: 'xinghe_tech',
            region: '广东 深圳',
            source: '来自企业微信'),
        Contact(
            id: 'corp_yuanshan',
            name: '远山工作室',
            avatar: 'assets/img/wx_corp2.png',
            wxId: 'yuanshan_studio',
            region: '广东 深圳',
            source: '来自企业微信'),
        Contact(
            id: 'corp_qiyewx',
            name: '企业微信团队',
            avatar: 'assets/img/wx_corp3.png',
            wxId: 'work_wechat',
            region: '广东 深圳',
            source: '来自企业微信'),
      ];

  int get displayFriendCount {
    _ensureInit();
    return friendCountOverride ?? friends.length;
  }

  void setCorpContactsVisible(bool v) {
    corpContactsVisible = v;
    notifyListeners();
  }

  void setFriendCountOverride(int? v) {
    friendCountOverride = v;
    notifyListeners();
  }

  void addToBlacklist(Contact c) {
    if (blacklist.any((e) => e.id == c.id)) return;
    blacklist = [...blacklist, c];
    notifyListeners();
  }

  void removeFromBlacklist(String id) {
    blacklist = blacklist.where((e) => e.id != id).toList();
    notifyListeners();
  }

  bool isBlacklisted(String id) => blacklist.any((e) => e.id == id);

  void addContact(Contact c) {
    _ensureInit();
    _contacts.add(c);
    notifyListeners();
  }

  List<Contact> get friends {
    _ensureInit();
    return _friends;
  }

  int get friendsCount {
    _ensureInit();
    return _friends.length;
  }

  List<ChatSession> get sessions {
    _ensureInit();
    return _sessions;
  }

  ChatSession? sessionOf(String id) {
    _ensureInit();
    for (final s in _sessions) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// 按会话名称查找（原按 CHAT_TYPE 去重，名称即类型标识：微信支付/群发助手等）
  ChatSession? sessionByName(String name) {
    _ensureInit();
    for (final s in _sessions) {
      if (contactOf(s.contactId).name == name) return s;
    }
    return null;
  }

  List<ChatMessage> messagesOf(String sessionId) {
    _ensureInit();
    return _messages[sessionId] ?? const [];
  }

  // ---------------- 消息操作 ----------------

  /// 修改某条消息（用 copyWith 生成新对象，整条替换）
  void updateMessage(String sessionId, String msgId, ChatMessage newMsg) {
    _ensureInit();
    final list = _messages[sessionId];
    if (list == null) return;
    final i = list.indexWhere((m) => m.id == msgId);
    if (i < 0) return;
    list[i] = newMsg;
    _syncSessionDigest(sessionId);
    notifyListeners();
  }

  /// 删除某条消息
  void deleteMessage(String sessionId, String msgId) {
    _ensureInit();
    final list = _messages[sessionId];
    if (list == null) return;
    list.removeWhere((m) => m.id == msgId);
    _syncSessionDigest(sessionId);
    notifyListeners();
  }

  /// 追加一条消息（发送/插入）
  void addMessage(String sessionId, ChatMessage m) {
    _ensureInit();
    _messages.putIfAbsent(sessionId, () => []).add(m);
    _syncSessionDigest(sessionId);
    notifyListeners();
  }

  /// 消息互换：交换两条消息在列表中的位置，内容与发送者保持不变
  void swapMessages(String sessionId, String idA, String idB) {
    _ensureInit();
    final list = _messages[sessionId];
    if (list == null) return;
    final ia = list.indexWhere((m) => m.id == idA);
    final ib = list.indexWhere((m) => m.id == idB);
    if (ia < 0 || ib < 0 || ia == ib) return;
    final tmp = list[ia];
    list[ia] = list[ib];
    list[ib] = tmp;
    _syncSessionDigest(sessionId);
    notifyListeners();
  }

  /// 排序聊天内容：按 ReorderableListView 的下标重排
  void reorderMessages(String sessionId, int oldIndex, int newIndex) {
    _ensureInit();
    final list = _messages[sessionId];
    if (list == null) return;
    if (newIndex > oldIndex) newIndex -= 1;
    if (oldIndex < 0 || oldIndex >= list.length) return;
    if (newIndex < 0) newIndex = 0;
    if (newIndex >= list.length) newIndex = list.length - 1;
    final it = list.removeAt(oldIndex);
    list.insert(newIndex, it);
    _syncSessionDigest(sessionId);
    notifyListeners();
  }

  /// 在 [afterId] 紧随其后插入一条（对标 createTransferResultMessage：
  /// sort = queryNextMessageSort(原消息)，结果消息紧跟原转账消息）
  void insertMessageAfter(String sessionId, String afterId, ChatMessage m) {
    _ensureInit();
    final list = _messages[sessionId];
    if (list == null) {
      addMessage(sessionId, m);
      return;
    }
    final i = list.indexWhere((x) => x.id == afterId);
    if (i < 0) {
      list.add(m);
    } else {
      list.insert(i + 1, m);
    }
    _syncSessionDigest(sessionId);
    notifyListeners();
  }

  // ---------------- 微信支付消息（原 WechatPayActivity 的 payAdapter 数据） ----------------
  final List<WxPayMsg> payMessages = [];

  void addPayMessage(WxPayMsg m) {
    payMessages.add(m);
    // 原 WechatPayActivity$k.run()：type 12 提现发起后会自动再生成一条 type 13 到账消息
    if (m.type == 12) {
      payMessages.add(WxPayMsg(
        type: 13,
        transferTime: m.transferTime,
        collectionTime: DateTime.now(),
        money: m.money,
        payMethod: m.payMethod,
        payBank: m.payBank,
        payBankNum: m.payBankNum,
      ));
    }
    // 原 i.run()：新增后同步「微信支付」会话 MESSAGE + UPDATE_TIME（置顶）
    _syncPaySession(m.type == 12 ? 13 : m.type, m.money);
    notifyListeners();
  }

  /// 对标 WechatPayActivity.i.run()：仅 type 13 / 4 / 5 更新会话摘要
  void _syncPaySession(int effectiveType, String money) {
    final digest = _payDigestOf(effectiveType, money);
    if (digest == null) return;
    _ensureInit();
    final i = _sessions.indexWhere((s) => contactOf(s.contactId).name == '微信支付');
    if (i < 0) return;
    final s = _sessions.removeAt(i);
    _sessions.insert(0, s.copyWith(lastDigest: digest, timeText: '刚刚'));
  }

  /// 原 update wechat_chatlist set MESSAGE=? 的分支文案
  String? _payDigestOf(int type, String money) {
    switch (type) {
      case 13:
        return '零钱提现到账';
      case 4:
      case 5:
        final cents = int.tryParse(money) ?? 0;
        return '已支付¥${(cents / 100).toStringAsFixed(2)}';
      default:
        return null; // type 11 / 12 / 14 不更新会话
    }
  }

  void deletePayMessage(WxPayMsg m) {
    payMessages.remove(m);
    notifyListeners();
  }

  /// 原地替换一条支付消息（对标提现「编辑」回填后刷新列表）
  void updatePayMessage(WxPayMsg oldMsg, WxPayMsg newMsg) {
    final i = payMessages.indexOf(oldMsg);
    if (i < 0) return;
    payMessages[i] = newMsg;
    notifyListeners();
  }

  // ---------------- 会话操作 ----------------

  void togglePin(String sessionId) {
    _ensureInit();
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    _sessions[i] = _sessions[i].copyWith(pinned: !_sessions[i].pinned);
    notifyListeners();
  }

  void markRead(String sessionId) {
    _ensureInit();
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    _sessions[i] = _sessions[i].copyWith(unread: 0, digestRedDot: false);
    notifyListeners();
  }

  /// 设置未读个数（原「仅标为未读/设置未读个数」）
  void setUnread(String sessionId, int n) {
    _ensureInit();
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    _sessions[i] = _sessions[i].copyWith(unread: n);
    notifyListeners();
  }

  /// 修改会话时间文本（原「修改时间」）
  void setTimeText(String sessionId, String timeText) {
    _ensureInit();
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    _sessions[i] = _sessions[i].copyWith(timeText: timeText);
    notifyListeners();
  }

  void deleteSession(String sessionId) {
    _ensureInit();
    _sessions.removeWhere((s) => s.id == sessionId);
    _messages.remove(sessionId);
    notifyListeners();
  }

  void setDraft(String sessionId, String draft) {
    _ensureInit();
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    _sessions[i] = _sessions[i].copyWith(draft: draft);
    notifyListeners();
  }

  /// 清空所有会话（原「清空聊天列表」）
  void clearAllSessions() {
    _ensureInit();
    _sessions.clear();
    _messages.clear();
    notifyListeners();
  }

  /// 重置为默认数据（原「重置小微」）
  void reset() {
    _ensureInit();
    // 首次载入为空（对标用户要求：删除预置好友，下载后什么都没有，全部由用户自行创建）
    _sessions = [];
    _messages = {};
    _friends = [
      for (final sec in WxData.addressSections) ...sec.contacts,
    ];
    _contacts = [];
    _newFriendsIn = [];
    _newFriendsOut = [];
    payMessages.clear();
    globalBackground = '';
    addressUnread = 0;
    momentsUnread = 0;
    momentsRedOn = false;
    loginState = 3;
    notifyListeners();
  }

  /// 新建会话（创建单聊/群聊/公众号/助手等），插到列表头部
  void addSession(ChatSession session) {
    _ensureInit();
    _sessions.insert(0, session);
    _messages[session.id] = List.of(session.messages);
    notifyListeners();
  }

  /// 批量新建好友
  void addFriends(List<Contact> list) {
    _ensureInit();
    _friends.insertAll(0, list);
    notifyListeners();
  }

  /// 清空好友列表
  void clearFriends() {
    _ensureInit();
    _friends.clear();
    notifyListeners();
  }

  /// 修改好友资料（名字/备注等）
  void updateFriend(String id, Contact newContact) {
    _ensureInit();
    final fi = _friends.indexWhere((f) => f.id == id);
    if (fi >= 0) _friends[fi] = newContact;
    final ci = _contacts.indexWhere((c) => c.id == id);
    if (ci >= 0) _contacts[ci] = newContact;
    notifyListeners();
  }

  /// 保存好友状态（对标 AddFriendStateActivity.updateDataInfo：
  /// member 表 HAS_STATE=1/STATE_PIC/STATE_CONTENT/STATE_ADDRESS/STATE_BACKGROUND，
  /// 并同步单聊会话 wechat_chatlist.HAS_STATE/STATE_PIC）
  void setFriendState(
    String contactId, {
    required int statePic,
    required String content,
    required String address,
    required String background,
  }) {
    _ensureInit();
    Contact apply(Contact c) => c.copyWith(
          hasState: true,
          statePic: statePic,
          stateContent: content,
          stateAddress: address,
          stateBackground: background,
        );
    final fi = _friends.indexWhere((f) => f.id == contactId);
    if (fi >= 0) _friends[fi] = apply(_friends[fi]);
    final ci = _contacts.indexWhere((c) => c.id == contactId);
    if (ci >= 0) _contacts[ci] = apply(_contacts[ci]);
    for (var i = 0; i < _sessions.length; i++) {
      final s = _sessions[i];
      if (s.contactId == contactId && s.chatType == ChatType.single) {
        _sessions[i] = s.copyWith(hasState: true, statePic: statePic);
      }
    }
    notifyListeners();
  }

  /// 结束好友状态（对标 AddressBookDetailActivity.clearState：
  /// member 表 HAS_STATE=0,STATE_PIC=0，并同步清空单聊会话状态）
  void clearFriendState(String contactId) {
    _ensureInit();
    Contact apply(Contact c) => c.copyWith(
          hasState: false,
          statePic: 0,
          stateContent: '',
          stateAddress: '',
          stateBackground: '',
        );
    final fi = _friends.indexWhere((f) => f.id == contactId);
    if (fi >= 0) _friends[fi] = apply(_friends[fi]);
    final ci = _contacts.indexWhere((c) => c.id == contactId);
    if (ci >= 0) _contacts[ci] = apply(_contacts[ci]);
    for (var i = 0; i < _sessions.length; i++) {
      final s = _sessions[i];
      if (s.contactId == contactId && s.chatType == ChatType.single) {
        _sessions[i] = s.copyWith(hasState: false, statePic: 0);
      }
    }
    notifyListeners();
  }

  // ---------------- 新的朋友（原 AddFriendActivity：近三天/三天前） ----------------

  List<Contact> get newFriendsIn {
    _ensureInit();
    return _newFriendsIn;
  }

  List<Contact> get newFriendsOut {
    _ensureInit();
    return _newFriendsOut;
  }

  /// 新建一条「新的朋友」记录（原 sb2 保存）。
  /// [c] 已带 isAdded / isMeAdd；已添加的同时进入通讯录。
  void addNewFriend(Contact c) {
    _ensureInit();
    if (!_contacts.any((x) => x.id == c.id)) _contacts.add(c);
    if (c.inThreeDay) {
      _newFriendsIn.insert(0, c);
    } else {
      _newFriendsOut.insert(0, c);
    }
    if (c.isAdded && !_friends.any((f) => f.id == c.id)) {
      _friends.insert(0, c);
    }
    // 原版：添加成功后自动建立会话，含好友打招呼消息 + 系统提示
    if (c.isAdded && !_sessions.any((s) => s.contactId == c.id)) {
      final sid = 'gen_add_single_${DateTime.now().millisecondsSinceEpoch}';
      final note = c.applyNote ?? '';
      final greeting = note.isNotEmpty ? note : '我是${c.name}';
      final now = DateTime.now();
      final tipText =
          '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
      final msgs = <ChatMessage>[
        ChatMessage(
            id: '${sid}_t0', type: MsgType.timeTip, text: tipText),
        ChatMessage(
            id: '${sid}_m1',
            senderId: c.id,
            type: MsgType.text,
            text: greeting),
        ChatMessage(
            id: '${sid}_m2',
            type: MsgType.system,
            text: '你已添加了${c.name}，以上是打招呼的消息。'),
      ];
      _sessions.insert(
          0,
          ChatSession(
            id: sid,
            contactId: c.id,
            timeText: '刚刚',
            messages: msgs,
            lastDigest: greeting,
            lastUpdate: DateTime.now(),
          ));
      _messages[sid] = msgs;
    }
    notifyListeners();
  }

  /// 批量新建新朋友记录（原 wb2 → saveMembers，固定 isAdd=0）
  void addNewFriends(List<Contact> list) {
    _ensureInit();
    if (list.isEmpty) return;
    for (final c in list) {
      if (!_contacts.any((x) => x.id == c.id)) _contacts.add(c);
      if (c.inThreeDay) {
        _newFriendsIn.insert(0, c);
      } else {
        _newFriendsOut.insert(0, c);
      }
    }
    notifyListeners();
  }

  /// 接受好友请求（原「接受」：IS_ADD=1，加入通讯录）
  void acceptNewFriend(String id) {
    _ensureInit();
    Contact? target;
    for (final list in [_newFriendsIn, _newFriendsOut]) {
      final i = list.indexWhere((c) => c.id == id);
      if (i >= 0) {
        target = list[i].copyWith(isAdded: true);
        list[i] = target;
        break;
      }
    }
    if (target == null) return;
    final ci = _contacts.indexWhere((c) => c.id == id);
    if (ci >= 0) _contacts[ci] = target;
    if (!_friends.any((f) => f.id == id)) _friends.insert(0, target);
    notifyListeners();
  }

  /// 删除一条新的朋友记录（原长按 NormalDialog「删除」）
  void deleteNewFriend(String id) {
    _ensureInit();
    _newFriendsIn.removeWhere((c) => c.id == id);
    _newFriendsOut.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  /// 清空分组（原「清空列表」）
  void clearNewFriends({required bool inThreeDay}) {
    _ensureInit();
    if (inThreeDay) {
      _newFriendsIn.clear();
    } else {
      _newFriendsOut.clear();
    }
    notifyListeners();
  }

  /// 刷新分组（原「刷新列表」：静态模拟器无联网，直接通知刷新）
  void refreshNewFriends() {
    _ensureInit();
    notifyListeners();
  }

  // ---------------- 助手会话（原 addAssistant type 3/4/5/6） ----------------

  /// 按 CHAT_TYPE 查找助手会话（已存在也走回调，对标 e$a）
  ChatSession? sessionByChatType(int chatType) {
    _ensureInit();
    for (final s in _sessions) {
      if (s.chatType == chatType) return s;
    }
    return null;
  }

  /// 确保助手会话存在（原 e.run 插入固定名称/图标后递归 addAssistant）。
  /// 返回会话，导航由调用方决定。
  ChatSession ensureAssistant(int chatType) {
    _ensureInit();
    final exist = sessionByChatType(chatType);
    if (exist != null) return exist;

    final spec = _assistantSpecs[chatType]!;
    final id = 'assistant_$chatType';
    final contact = Contact(
      id: id,
      name: spec.$1,
      avatar: spec.$2,
      blueName: spec.$3,
    );
    _contacts.add(contact);
    final session = ChatSession(
      id: id,
      contactId: id,
      timeText: '刚刚',
      chatType: chatType,
    );
    _sessions.insert(0, session);
    _messages[id] = [];
    notifyListeners();
    return session;
  }

  /// type → (名称, 图标, 蓝色名称)。仅微信支付蓝名（setIsFontBlue(1)）
  static const Map<int, (String, String, bool)> _assistantSpecs = {
    ChatType.wechatPay: ('微信支付', RImg.icPayMessage, true),
    ChatType.transferHelper:
        ('微信转账助手', RImg.iconTransferAssistant, false),
    ChatType.groupAssistant:
        ('群发助手', RImg.icBulkMessageAssistant, false),
    ChatType.fileTransfer: ('文件传输助手', RImg.iconFileTransfer, false),
  };

  // ---------------- 公众号（原 addOffcialAccount / updateOffcialAccount） ----------------

  /// 新建或更新公众号会话（原 g$b 保存：chatType=2）。
  /// 返回会话（会话列表点击公众号会重新打开编辑弹窗）。
  ChatSession upsertOfficialAccount({
    String? existingId,
    required String name,
    required String avatar,
    required String digest,
    required bool blueFont,
    required bool muted,
    required bool pinned,
  }) {
    _ensureInit();
    if (existingId != null) {
      final si = _sessions.indexWhere((s) => s.id == existingId);
      if (si >= 0) {
        final old = _sessions[si];
        final updated = old.copyWith(
          lastDigest: digest,
          muted: muted,
          pinned: pinned,
          timeText: '刚刚',
        );
        _sessions.removeAt(si);
        _sessions.insert(pinned ? 0 : si, updated);
        final ci = _contacts.indexWhere((c) => c.id == old.contactId);
        if (ci >= 0) {
          _contacts[ci] = _contacts[ci].copyWith(
            name: name,
            avatar: avatar,
            blueName: blueFont,
          );
        }
        notifyListeners();
        return updated;
      }
    }
    final id = 'official_${DateTime.now().millisecondsSinceEpoch}';
    final contact = Contact(
      id: id,
      name: name,
      avatar: avatar,
      blueName: blueFont,
    );
    _contacts.add(contact);
    final session = ChatSession(
      id: id,
      contactId: id,
      timeText: '刚刚',
      chatType: ChatType.official,
      lastDigest: digest,
      muted: muted,
      pinned: pinned,
    );
    _sessions.insert(pinned ? 0 : 0, session);
    _messages[id] = [];
    notifyListeners();
    return session;
  }

  // ---------------- 全局聊天背景（原 no1.c.D） ----------------

  void setGlobalBackground(String path) {
    globalBackground = path;
    notifyListeners();
  }

  // ---------------- 红点设置（原 f62 → updateUnreadNum） ----------------

  /// 微信 tab 角标总数（原 getData 求和：所有会话 UNREAD_NUM 之和）
  int get totalChatUnread {
    _ensureInit();
    var sum = 0;
    for (final s in _sessions) {
      sum += s.unread;
    }
    return sum;
  }

  /// 红点设置回调（原 OnUnread(chat, address, moments)，-1=不修改）
  void setUnreadCounts({int chat = -1, int address = -1, int moments = -1}) {
    _ensureInit();
    if (chat >= 0) _distributeChatUnread(chat);
    if (address >= 0) addressUnread = address;
    if (moments >= 0) {
      momentsUnread = moments;
      momentsRedOn = moments > 0;
    }
    notifyListeners();
  }

  /// 对标 updateChatUnreadNum：按 UPDATE_TIME desc（即当前列表顺序）
  /// 在所有 CHAT_TYPE=0 单聊中随机递减分配，最后一个吃余数。
  void _distributeChatUnread(int total) {
    final targets =
        _sessions.where((s) => s.chatType == ChatType.single).toList();
    if (targets.isEmpty) return;
    final random = Random();
    var remaining = total;
    for (var i = 0; i < targets.length; i++) {
      int n;
      if (total == 0) {
        n = 0;
      } else if (i < targets.length - 1) {
        n = remaining > 0 ? random.nextInt(remaining + 1) : 0;
        remaining -= n;
      } else {
        n = remaining;
      }
      final si = _sessions.indexWhere((s) => s.id == targets[i].id);
      if (si >= 0) _sessions[si] = _sessions[si].copyWith(unread: n);
    }
  }

  // ---------------- 聊天详情页（对标 WechatDetailSettingActivity） ----------------

  /// 覆盖联系人昵称/头像（原 update wechat_member_info set NICK_NAME/HEAD_IMAGE）。
  /// 只写 nickName，不动 name —— 与原 App「nickName 空则回落 userName」一致。
  void updateContactProfile(
    String id, {
    String? nickName,
    String? avatar,
  }) {
    _ensureInit();
    final ci = _contacts.indexWhere((c) => c.id == id);
    if (ci >= 0) {
      final c = _contacts[ci];
      _contacts[ci] = c.copyWith(
        nickName: nickName,
        clearNickName: (nickName != null && nickName.isEmpty),
        avatar: avatar,
      );
      final fi = _friends.indexWhere((f) => f.id == id);
      if (fi >= 0) _friends[fi] = _contacts[ci];
    }
    notifyListeners();
  }

  /// 通用会话字段更新（原 updateSb / updateBackground 的统一入口）
  void updateSession(String sessionId, ChatSession Function(ChatSession) f) {
    _ensureInit();
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    _sessions[i] = f(_sessions[i]);
    notifyListeners();
  }

  /// 消息免打扰（原 IS_MESSAGE_IMMUNITY）
  void toggleMute(String sessionId) {
    updateSession(
      sessionId,
      (s) => s.copyWith(muted: !s.muted, digestRedDot: !s.muted),
    );
  }

  /// 清空某个会话的聊天内容（原 delete from wechat_chat_msg where CHAT_ID=?）
  void clearMessages(String sessionId) {
    _ensureInit();
    _messages[sessionId] = [];
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i >= 0) {
      _sessions[i] = _sessions[i].copyWith(lastDigest: '', unread: 0);
    }
    notifyListeners();
  }

  /// 设置/清除聊天背景（原 update CHAT_BACKGROUND，空串=清除）
  void setChatBackground(String sessionId, String path) {
    updateSession(sessionId, (s) => s.copyWith(chatBackground: path));
  }

  // 修改消息/会话后同步会话摘要
  void _syncSessionDigest(String sessionId) {
    final i = _sessions.indexWhere((s) => s.id == sessionId);
    if (i < 0) return;
    final list = _messages[sessionId] ?? const [];
    ChatMessage? last;
    for (final m in list.reversed) {
      if (m.type != MsgType.timeTip && m.type != MsgType.system) {
        last = m;
        break;
      }
    }
    // 对标原版：发送/修改消息同步刷新 wechat_chatlist.UPDATE_TIME，
    // 会话列表最右侧时间随之实时变化
    _sessions[i] = _sessions[i].copyWith(
      lastDigest: _digestOf(last),
      lastUpdate: DateTime.now(),
    );
  }

  String _digestOf(ChatMessage? m) {
    if (m == null) return '';
    switch (m.type) {
      case MsgType.text:
        return m.text;
      case MsgType.image:
        return '[图片]';
      case MsgType.voice:
        return '[语音]';
      case MsgType.videoCall:
        return '[视频通话]';
      case MsgType.video:
        return '[视频]';
      case MsgType.redPacket:
        return '[红包]${m.redPacketGreeting ?? ''}';
      case MsgType.transfer:
        // 对标原版：摘要 = 「[转账]」+ 卡片副文案（备注优先，否则按状态/侧向），
        // 列表层将「[转账]」前缀渲染为红色
        final isSelf = m.senderId == WxData.self.id;
        String sub;
        if (m.text.isNotEmpty) {
          sub = m.text;
        } else if (m.transState == TransferState.expired) {
          sub = '已过期';
        } else if (m.transState == TransferState.returned) {
          sub = m.duration == 1
              ? (isSelf ? '已被退还' : '已退还')
              : (isSelf ? '已退还' : '已被退还');
        } else if (m.transState == TransferState.collected) {
          sub = m.duration == 1
              ? (isSelf ? '已被接收' : '已收款')
              : (isSelf ? '已收款' : '已被接收');
        } else {
          sub = isSelf ? '你发起了一笔转账' : '请收款';
        }
        return '[转账]$sub';
      case MsgType.file:
        return '[文件] ${m.fileName ?? ''}';
      case MsgType.location:
        return '[位置] ${m.locationName ?? ''}';
      case MsgType.link:
        return '[链接] ${m.linkTitle ?? ''}';
      case MsgType.miniApp:
        return '[小程序] ${m.linkTitle ?? ''}';
      case MsgType.businessCard:
        return '[名片] ${m.cardName ?? ''}';
      case MsgType.sticker:
        // 对标 k.getMessageSummary：postType 10 → [动画表情]
        return '[动画表情]';
      case MsgType.system:
      case MsgType.timeTip:
      case MsgType.redPacketReceived:
      case MsgType.paymentReceive:
        return '';
    }
  }
}

/// 微信支付消息（对标 BillDetailEntity + nc2 payAdapter）
///
/// [type] 即原 `getItemViewType()` 返回的 `getType()`：
///  11 时间条 / 12 零钱提现发起 / 13 零钱提现已到账 / 14 收款到账通知 /
///  4 支付凭证 / 5 商家消费
class WxPayMsg {
  final int type;

  /// 转账时间（type 11 时间条取该值，其余为卡片内「提现时间」）
  final DateTime? transferTime;

  /// 到账时间
  final DateTime? collectionTime;

  /// 金额，单位「分」
  final String money;

  /// 收款到账笔数（type 14）
  final String? backCount;

  /// 收款到账总额，单位「分」（type 14）
  final String? backMoney;

  /// 支付方式：null/其他 零钱、1 零钱通、2 银行卡
  final int? payMethod;

  final String? payBank;
  final String? payBankNum;

  /// 收款方昵称
  final String? payeeName;

  /// img_pay 图片资源（billHead 为空时原 APK 回落到默认图标）
  final String? billHead;

  /// tv_money_type_two 文案（type 4 / 5）
  final String? billTitle;

  /// 收单机构（type 5）
  final String? acquirer;

  /// 商品名称（商家消费，nc2$a 判断是否跳账单详情）
  final String? goodsName;

  /// 商户全称（商家消费，nc2$a 判断是否跳账单详情）
  final String? shopAccount;

  const WxPayMsg({
    required this.type,
    this.transferTime,
    this.collectionTime,
    this.money = '',
    this.backCount,
    this.backMoney,
    this.payMethod,
    this.payBank,
    this.payBankNum,
    this.payeeName,
    this.billHead,
    this.billTitle,
    this.acquirer,
    this.goodsName,
    this.shopAccount,
  });

  /// 类型 11：列表时间条
  bool get isTime => type == 11;

  /// 类型 4 / 5：顶部使用商户头像而非纯文字头部
  bool get isBill => type == 4 || type == 5;
}

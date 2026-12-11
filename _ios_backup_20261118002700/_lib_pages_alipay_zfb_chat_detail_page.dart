import 'dart:math';
import 'dart:io';

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/app_persist.dart';
import '../../data/ios_preview_flag.dart';
import '../../data/zfb_bill_store.dart';
import '../../data/zfb_data.dart';
import '../../data/zfb_theme_store.dart';
import '../../models/chat.dart';
import '../../res/colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_chat_red_packet_create_page.dart';
import 'zfb_chat_setting_page.dart';
import 'zfb_create_trans_money_1_page.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_red_packet_detail_1_page.dart';
import 'zfb_red_packet_detail_2_page.dart';
import 'zfb_scale.dart';
import 'zfb_trans_money_detail_page.dart';
import 'zfb_trans_money_quick_page.dart';

/// 聊天详情（zfb_act_chat_detail.xml + ZfbChatDetailActivity）
class ZfbChatDetailPage extends StatefulWidget {
  final ChatSession session;
  const ZfbChatDetailPage({super.key, required this.session});

  @override
  State<ZfbChatDetailPage> createState() => _ZfbChatDetailPageState();
}

enum _Panel { none, emoji, more }

class _ZfbChatDetailPageState extends State<ZfbChatDetailPage> {
  late final TextEditingController _input;
  late final FocusNode _focus;
  late final ScrollController _scroll;
  late List<ChatMessage> _messages;
  _Panel _panel = _Panel.none;
  bool _peerRole = false; // 切换角色：true=以对方身份发送
  bool _showRoleBar = false; // 黄条是否显示（与角色状态解耦，1秒后自动隐藏）
  Timer? _roleTimer;
  int _morePage = 0;
  final PageController _moreCtrl = PageController();

  static const List<String> _emojis = [
    '😀', '😁', '😂', '🤣', '😃', '😄', '😅', '😆',
    '😉', '😊', '😋', '😎', '😍', '😘', '🥰', '😗',
    '🤗', '🤔', '🤨', '😐', '😑', '😶', '🙄', '😏',
    '😣', '😥', '😮', '🤐', '😯', '😪', '😫', '🥱',
    '😴', '😌', '😛', '😜', '😝', '🤤', '😒', '😓',
    '😔', '😕', '🙃', '🤑', '😲', '☹️', '🙁', '😖',
    '😞', '😟', '😤', '😢', '😭', '😦', '😧', '😨',
    '😩', '🤯', '😬', '😰', '😱', '🥵', '🥶', '😳',
    '🤪', '😵', '🥴', '😠', '😡', '🤬', '😷', '🤒',
    '👍', '👏', '🙏', '💪', '✌️', '🤝', '👌', '❤️',
    '🌹', '🎉', '🎁', '💯', '🔥', '⭐', '🌈', '☀️',
  ];

  bool get _hasText => _input.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _input = TextEditingController();
    _focus = FocusNode();
    _scroll = ScrollController();
    _messages = ZfbData.messagesOf(widget.session.id);
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _roleTimer?.cancel();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    _moreCtrl.dispose();
    super.dispose();
  }

  void _persist() {
    ZfbData.runtimeMessages[widget.session.id] = List.of(_messages);
    AppPersist.instance.saveZfbDataSoon();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut);
      }
    });
  }

  /// 切换发送角色：切到对方时显示黄条，1 秒后黄条自动隐藏，角色保持不变
  void _toggleRole() {
    _roleTimer?.cancel();
    setState(() {
      _peerRole = !_peerRole;
      _showRoleBar = _peerRole;
    });
    if (_peerRole) {
      _roleTimer = Timer(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() => _showRoleBar = false);
      });
    }
  }

  ChatMessage _newMsg({
    String? senderId,
    MsgType type = MsgType.text,
    String text = '',
    String amount = '',
    String? linkTitle,
    String? image,
    int voiceSeconds = 0,
    String? redPacketGreeting,
    int duration = 0,
  }) {
    return ChatMessage(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      senderId: senderId,
      type: type,
      text: text,
      amount: amount,
      linkTitle: linkTitle,
      image: image,
      voiceSeconds: voiceSeconds,
      redPacketGreeting: redPacketGreeting,
      duration: duration,
    );
  }

  void _add(ChatMessage m) {
    setState(() {
      _messages.add(m);
      _persist();
    });
    _scrollToBottom();
  }

  void _sendText([String? preset]) {
    final t = (preset ?? _input.text).trim();
    if (t.isEmpty) return;
    HapticFeedback.selectionClick();
    _add(_newMsg(
        senderId: _peerRole ? _peer.id : ZfbData.self.id, text: t));
    _input.clear();
  }

  void _pickImage() async {
    try {
      final picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 1024);
      if (picked == null) return;
      _add(_newMsg(
          senderId: _peerRole ? _peer.id : ZfbData.self.id,
          type: MsgType.image,
          image: picked.path));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final contact = _peer;
    return PageAnnotated(
      navBarColor: const Color(0xFFEDEDED),
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFEEEFF0),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFEEEFF0)),
              _titleBar(contact.name),
              const SizedBox(
                  height: 1, child: ColoredBox(color: Color(0xFFBFC0C1))),
              Expanded(
                child: Container(
                  color: const Color(0xFFEDEDED),
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.only(top: 2, bottom: 12),
                    itemCount: _messages.length +
                        (contact.isAdded ? 0 : 1) +
                        (_showRoleBar ? 1 : 0),
                    itemBuilder: (_, i) {
                      final showStranger = !contact.isAdded;
                      if (showStranger && i == 0) {
                        return _strangerBar(contact);
                      }
                      final roleIdx = showStranger ? 1 : 0;
                      if (_showRoleBar && i == roleIdx) {
                        return _roleBar(contact);
                      }
                      final msgIdx = i -
                          (showStranger ? 1 : 0) -
                          (_showRoleBar ? 1 : 0);
                      return _messageItem(_messages[msgIdx], contact);
                    },
                  ),
                ),
              ),
              // 对标原APK：键盘升起时快捷栏（图片/小视频/红包/转账）消失，收起后恢复。
              // 必须用 Offstage 隐藏，**不能**把整段从 children 里删掉：iOS 专有的快捷
              // 短语栏排在输入栏上方，删掉后输入栏下标前移会被 Flutter 当成新组件重建，
              // TextField 焦点丢失 → 键盘一闪就消失（安卓无前置快捷短语栏，故不复现）。
              // 原IPA（iOS）：快捷短语栏（你好/在干嘛/我来了/谢谢老板/OH）位于输入框上方
              if (Platform.isIOS || kIosPreview)
                Offstage(offstage: _keyboardUp, child: _quickPhraseBar()),
              _inputBar(),
              Offstage(
                offstage: _keyboardUp,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _shortcutBar(),
                    // 安卓对标原APK保留顶部分割线；iOS原IPA整区一体灰无分割线
                    if (!(Platform.isIOS || kIosPreview))
                      const SizedBox(
                          height: 1,
                          child: ColoredBox(color: Color(0xFFBFC0C1))),
                    // 快捷栏下方延伸区与聊天区同色 #EDEDED，消除底部色差
                    SizedBox(
                        height: MediaQuery.of(context).padding.bottom,
                        child: const ColoredBox(color: Color(0xFFEDEDED))),
                  ],
                ),
              ),
              if (_panel == _Panel.emoji) _emojiBoard(),
              if (_panel == _Panel.more) _moreBoard(),
            ],
          ),
        ),
      ),
    );
  }

  Contact get _peer => ZfbData.contactOf(widget.session.contactId);

  /// 系统键盘是否已升起（快捷短语栏/快捷栏据此隐藏；仅隐藏不删元素，避免输入栏被重建丢焦点）
  bool get _keyboardUp => WidgetsBinding.instance.platformDispatcher.views.first.viewInsets.bottom != 0;

  /// 黑金版「我」的身份（原 currWechatUser：我的页预置/编辑的用户数据）
  Contact get _meContact => Contact(
        id: ZfbData.self.id,
        name: ZfbThemeStore.instance.blackMineName,
        avatar: ZfbThemeStore.instance.blackMineHead.isEmpty
            ? RImg.iconWechatDefaultHeadImage
            : ZfbThemeStore.instance.blackMineHead,
        phone: ZfbThemeStore.instance.blackMinePhone,
      );

  // ---------------- 标题栏 ----------------
  Widget _titleBar(String title) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Positioned(
            left: 5,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: SizedBox(
                width: 35,
                height: 35,
                // 原IPA返回箭头约11pt（35盒内padding12）
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(RImg.icAlipayLeftArrow,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          // 原IPA：名字屏幕绝对居中偏上2pt（底层通栏居中，点击切换发送角色；
          // 左返回/右按钮在上层优先响应）
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // 对标原版 z0 点击 → changeSendUser() 切换发送角色
                onTap: _toggleRole,
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF333333),
                        fontWeight: FontWeight.w500,
                        fontFamily: 'SourceHanSans')),
              ),
              ),
            ),
          ),
          Positioned(
            right: 43,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: SizedBox(
                width: 30,
                height: 30,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Image.asset(RImg.iconAlipayChatBills,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Positioned(
            right: 10,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).push(AppPageRoute(
                  builder: (_) => ZfbChatSettingPage(
                    sessionId: widget.session.id,
                    contactId: widget.session.contactId,
                  ))),
              child: SizedBox(
                width: 28,
                height: 28,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Image.asset(RImg.bgAlipayChatPoint,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 陌生人条 ----------------
  Widget _strangerBar(Contact c) {
    return Container(
      height: 57,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: avatarImage(c.avatar, width: 40, height: 36,
                fit: BoxFit.cover),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('加为好友 ，转账、聊天更方便',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF000001),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final idx = ZfbData.runtimeContacts
                  .indexWhere((e) => e.id == c.id);
              if (idx >= 0) {
                ZfbData.runtimeContacts[idx] = c.copyWith(isAdded: true);
              }
              setState(() {});
            },
            child: Container(
              width: 46,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: const Color(0xFF168DE3), width: 1),
              ),
              child: const Text('添加',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF168DE3),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  /// 黄条 tv_curr_role：当前角色非自己时显示，点击切回自己
  Widget _roleBar(Contact c) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _roleTimer?.cancel();
        setState(() {
          _peerRole = false;
          _showRoleBar = false;
        });
      },
      child: Container(
        width: double.infinity,
        color: const Color(0xFFFFDA43),
        padding: const EdgeInsets.all(5),
        child: Text('当前的角色是"${c.name}"，点击切换回自己。',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ---------------- 消息 ----------------
  Widget _messageItem(ChatMessage m, Contact peer) {
    if (m.type == MsgType.timeTip) {
      // item_zfb_chat_detail_commons.xml：14sp #838383 居中，上下 margin 12，无背景框
      return GestureDetector(
        onLongPress: () => _longPressMenu(m),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(m.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF838383),
                  fontFamily: 'SourceHanSans')),
        ),
      );
    }
    if (m.type == MsgType.system) {
      // 同 commons：initSystemMessage Html.fromHtml + <font color='#1F8AD6'>
      return GestureDetector(
        onLongPress: () => _longPressMenu(m),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: m.text,
                  style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF838383),
                      fontFamily: 'SourceHanSans')),
              if (m.linkTitle != null && m.linkTitle!.isNotEmpty)
                TextSpan(
                    text: m.linkTitle,
                    style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1F8AD6),
                        fontFamily: 'SourceHanSans')),
            ]),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (m.type == MsgType.redPacketReceived) {
      return GestureDetector(
        onLongPress: () => _longPressMenu(m),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(RImg.iconRedPackageAlipaySamll,
                  width: 13, height: 16, fit: BoxFit.contain),
              const SizedBox(width: 3),
              Text(m.text,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999A9B),
                      fontFamily: 'SourceHanSans')),
              const Text('红包',
                  style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF178EEA),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ),
      );
    }
    final self = m.senderId == ZfbData.self.id;
    // 本人消息头像跟随「我的」页头像（blackMineHead），对方用会话头像
    final contact = self ? _meContact : peer;
    Widget bubble;
    switch (m.type) {
      case MsgType.transfer:
        bubble = _transferBubble(m, self);
        break;
      case MsgType.redPacket:
        bubble = _redPacketBubble(m);
        break;
      case MsgType.paymentReceive:
        bubble = _paymentReceiveBubble(m);
        break;
      case MsgType.voice:
        bubble = _voiceBubble(m, self);
        break;
      case MsgType.image:
        bubble = ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: avatarImage(m.image ?? RImg.iconWechatDefaultHeadImage,
              width: 150, height: 150, fit: BoxFit.cover),
        );
        break;
      default:
        bubble = _textBubble(m.text, self);
    }
    bubble = GestureDetector(
      onLongPress: () => _longPressMenu(m),
      child: bubble,
    );
    // 对标左右 item 布局：左侧头像 ml10 + 内容 ml6；右侧内容 mr6 + 头像 mr10
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!self) ...[
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(contact.avatar, width: 37, height: 37,
                  fit: BoxFit.cover),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Align(
              alignment: self ? Alignment.centerRight : Alignment.centerLeft,
              child: bubble,
            ),
          ),
          if (self) ...[
            const SizedBox(width: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: ListenableBuilder(
                listenable: ZfbThemeStore.instance,
                builder: (_, __) => avatarImage(_meContact.avatar,
                    width: 37, height: 37, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  Widget _textBubble(String text, bool self) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 250),
      padding: const EdgeInsets.fromLTRB(13, 8, 13, 10),
      decoration: BoxDecoration(
        color: self ? C.zfbBubbleBlue : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 16,
              height: 1.35,
              color: self ? Colors.white : Colors.black,
              fontFamily: 'SourceHanSans')),
    );
  }

  /// 语音气泡（item_zfb_chat_detail_voice_left.xml）：
  /// 左：白泡150×36(icon 13×17 ml12) + 「{n}''」14sp#a5a5a5 ml7；右镜像。
  Widget _voiceBubble(ChatMessage m, bool self) {
    final time = '${m.voiceSeconds}\'\'';
    final bubble = Container(
      width: 150,
      height: 36,
      alignment: self ? Alignment.centerRight : Alignment.centerLeft,
      padding: EdgeInsets.only(
          left: self ? 0 : 12, right: self ? 12 : 0),
      child: Image.asset(
          self
              ? RImg.iconAlipayVoiceMyself
              : RImg.iconAlipayVoiceOpponent,
          width: 13,
          height: 17,
          fit: BoxFit.contain),
      decoration: BoxDecoration(
        color: self ? C.zfbBubbleBlue : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: self
          ? [
              Text(time,
                  style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFA5A5A5),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 7),
              bubble,
            ]
          : [
              bubble,
              const SizedBox(width: 7),
              Text(time,
                  style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFFA5A5A5),
                      fontFamily: 'SourceHanSans')),
            ],
    );
  }

  String _fmtAmount(String raw) {
    final v = double.tryParse(raw);
    return v == null ? raw : fmtTransMoney(v);
  }

  /// 大卡随机文案（qn2.initTransMoney：nextInt(3) 取数组前 3 项）
  static const List<String> _bigTitles = [
    '移动积分兑转账红包',
    '有心意的送礼推荐',
    '最高得50元转账红包',
  ];
  static const List<String> _bigButtons = ['去看看', '去看看', '立即兑换'];
  static final Map<String, int> _bigIdxCache = {};

  int _bigIndex(ChatMessage m) =>
      _bigIdxCache.putIfAbsent(m.id, () => Random().nextInt(3));

  /// 转账副标题（qn2.initTransMoney）：备注 msgContent 优先；无备注时
  /// 自己→「转账给{姓名}」、对方→「{姓名}转账给你」，未添加按 IS_ADD 脱敏。
  String _transSubText(ChatMessage m, bool self) {
    if (m.text.isNotEmpty) return m.text;
    final p = _peer;
    final real = (p.realName != null && p.realName!.isNotEmpty)
        ? p.realName!
        : p.displayName;
    final label = p.isAdded
        ? real
        : real.length < 3
            ? '*${real.substring(real.length - 1)}'
            : '**${real.substring(real.length - 1)}';
    return self ? '转账给$label' : '$label转账给你';
  }

  /// tz0.toString()：分<10 补0、分尾为0去0（200→200.00、200.50→200.5、200.05→200.05）
  String _tz0Amount(String raw) {
    final v = double.tryParse(raw);
    if (v == null) return raw;
    final yuan = v.floor();
    final cents = ((v - yuan) * 100).round();
    final y = yuan.toString();
    if (cents == 0) return '$y.00';
    if (cents < 10) return '$y.0$cents';
    if (cents % 10 == 0) return '$y.${cents ~/ 10}';
    return '$y.$cents';
  }

  void _openTransDetail(ChatMessage m, bool self) {
    Navigator.of(context).push(AppPageRoute(
      builder: (_) => ZfbTransMoneyDetailPage(
        myself: self,
        amount: m.amount,
        note: m.text,
        peer: _peer,
        createTime: m.transTime ?? DateTime.now(),
        orderNo: (m.linkTitle == null || m.linkTitle!.isEmpty) ? '' : m.linkTitle!,
        payMethod:
            (m.linkImage == null || m.linkImage!.isEmpty) ? '' : m.linkImage!,
        billType: (m.linkDesc == null || m.linkDesc!.isEmpty) ? '' : m.linkDesc!,
        onUpdate: (String? note, String? orderNo, String? payMethod,
            String? billType, DateTime? time) {
          _replace(
              m,
              m.copyWith(
                  text: note,
                  linkTitle: orderNo,
                  linkImage: payMethod,
                  linkDesc: billType,
                  transTime: time));
        },
        onAccountUpdate: (name, phone) {
          final c = _peer;
          final i = ZfbData.runtimeContacts.indexWhere((e) => e.id == c.id);
          if (i >= 0) {
            ZfbData.runtimeContacts[i] = c.copyWith(name: name, phone: phone);
          }
          if (mounted) setState(() {});
        },
      ),
    ));
  }

  /// 转账气泡（item_zfb_chat_detail_trans_money_left/right.xml）
  /// 卡尺寸：恢复之前大小再小一点（0.6453w×0.95≈0.613w，内部偏移等比）
  Widget _transferBubble(ChatMessage m, bool self) {
    final money = '¥${_tz0Amount(m.amount)}';
    final sub = _transSubText(m, self);
    final cw = MediaQuery.of(context).size.width * 0.6434;
    final s = cw / 247; // 相对原 247dp 卡的缩放
    final moneyStyle = const TextStyle(
        fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans');
    final subStyle = TextStyle(
        fontSize: 14,
        color: self ? Colors.white : const Color(0xFFFFEBCE),
        fontFamily: 'SourceHanSans');
    final Widget card;
    if (ZfbData.showBigTransMoney) {
      final idx = _bigIndex(m);
      card = Container(
        width: cw,
        height: 186 * s,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(RImg.iconAlipayTransMoneyBgOpponent2Bg),
            fit: BoxFit.fill,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 60 * s,
              top: (self ? 9 : 10) * s,
              child: SizedBox(
                width: 163 * s,
                height: 22,
                child: Text(money, style: moneyStyle),
              ),
            ),
            Positioned(
              left: 60 * s,
              top: (self ? 34 : 36) * s,
              child: SizedBox(
                height: 18,
                child: Text(sub, style: subStyle),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 60 * s,
              child: Center(
                child: Text(_bigTitles[idx],
                    style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF985D0D),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 19 * s,
              child: Center(
                child: SizedBox(
                  width: 150 * s,
                  height: 34 * s,
                  child: Center(
                    child: Text(_bigButtons[idx],
                        style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // 常规转账卡：参考截图实测（402pt 基准）卡宽 259pt(0.6443w)、
      // 卡高/卡宽 0.332、圆角约 11pt、底部浅橙条高占卡高 0.28
      final cardW = MediaQuery.of(context).size.width * 0.6434;
      final cardH = cardW * 0.3320;
      final iconW = cardW * 0.1150; // 圆形 ¥ 图标（按参考图微调）
      final iconLeft = cardW * 0.0520;
      final textLeft = iconLeft + iconW + cardW * 0.0345;
      card = ClipRRect(
        borderRadius: BorderRadius.circular(cardW * 0.048),
        child: SizedBox(
          width: cardW,
          height: cardH,
          child: Stack(
            children: [
              const Positioned.fill(
                  child: ColoredBox(color: Color(0xFFFF9F17))),
              // 底部「转账 / 支」浅橙条
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: cardH * 0.28,
                child: Container(
                  color: const Color(0xFFFEBC5E),
                  child: Row(
                    children: [
                      SizedBox(width: cardW * 0.039),
                      const Text('转账',
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                      const Spacer(),
                      const Text('支',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                      SizedBox(width: cardW * 0.039),
                    ],
                  ),
                ),
              ),
              // 左侧圆形 ¥ 图标
              Positioned(
                left: iconLeft,
                top: cardH * 0.366 - iconW / 2,
                child: Image.asset(RImg.alipayTransIosIcon,
                    width: iconW, height: iconW, fit: BoxFit.fill),
              ),
              Positioned(
                left: textLeft,
                top: cardH * 0.107,
                child: Text(money,
                    style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
              Positioned(
                left: textLeft,
                top: cardH * 0.406,
                child: Text(sub,
                    style: TextStyle(
                        fontSize: 11,
                        color: self ? Colors.white : const Color(0xFFFFEBCE),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 点击整卡进入转账账单详情（qn2 e：um1.d.w 路由）
        GestureDetector(onTap: () => _openTransDetail(m, self), child: card),
        // 快捷回复：仅左布局存在，readState != 2 时显示
        if (!self && m.duration != 2)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('快捷回复',
                    style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFCDCDCD),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Image.asset(RImg.iconAlipayTransQuickReplyBg1,
                        width: 68, height: 65, fit: BoxFit.contain),
                    const SizedBox(width: 12),
                    Image.asset(RImg.iconAlipayTransQuickReplyBg2,
                        width: 68, height: 65, fit: BoxFit.contain),
                    const SizedBox(width: 12),
                    Image.asset(RImg.iconAlipayTransQuickReplyBg3,
                        width: 68, height: 65, fit: BoxFit.contain),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// 红包气泡（item_zfb_chat_detail_red_packet_left/right.xml）：整图 169×287
  /// 领取后（opened/expired）整卡变淡（对标原IPA截图：白化约55%）
  Widget _redPacketBubble(ChatMessage m) {
    final faded = m.redState != RedPacketState.unopened;
    // 恢复之前大小再小一点：0.378w×0.95≈0.36w（145×246 @402宽），高宽比按原图 287/169
    final w = MediaQuery.of(context).size.width * 0.4221;
    final h = w * 287 / 169;
    return GestureDetector(
      onTap: () => _onRedPacketTap(m),
      child: Opacity(
        opacity: faded ? 0.45 : 1.0,
        child: Image.asset(RImg.iconAlipayRedPackageBg2,
            width: w, height: h, fit: BoxFit.fill),
      ),
    );
  }

  void _onRedPacketTap(ChatMessage m) async {
    final peer = _peer;
    if (m.redState == RedPacketState.unopened) {
      if (m.senderId == ZfbData.self.id) {
        // 原 redPackageReceive→h0：本人红包直接领取（对方领取），600ms 后插入领取提示
        _markOpened(m, receiver: peer);
        Future.delayed(const Duration(milliseconds: 600), () {
          if (!mounted) return;
          // 原IPA：'XXX领取了你的' + 蓝色#1F8AD6「红包」（font标签→linkTitle）
          _add(_newMsg(
              type: MsgType.redPacketReceived,
              text: '${peer.displayName}领取了你的',
              linkTitle: '红包'));
        });
        return;
      }
      // 原 zo2 弹窗：开红包 → 1 秒动画后 dismiss 并进红包详情2（f0.goToRedPackageDetail）
      await showZfbRedPacketOpenDialog(
        context,
        avatar: peer.avatar,
        name: peer.displayName,
        message: m.redPacketGreeting ?? '',
        onOpen: () {
          _markOpened(m, receiver: ZfbData.self);
          Future.delayed(const Duration(milliseconds: 600), () {
            if (!mounted) return;
            _add(_newMsg(
                type: MsgType.redPacketReceived,
                text: '你领取了${peer.displayName}的',
                linkTitle: '红包'));
          });
        },
        onGoDetail: () {
          Navigator.of(context).push(AppPageRoute(
            builder: (_) => ZfbRedPacketDetail2Page(
              sender: peer,
              amount: m.amount,
              greeting: m.redPacketGreeting ?? '',
            ),
          ));
        },
      );
      return;
    }
    if (m.senderId == ZfbData.self.id) {
      Navigator.of(context).push(AppPageRoute(
        builder: (_) => ZfbRedPacketDetail1Page(record: m, sender: _meContact),
      ));
    } else {
      Navigator.of(context).push(AppPageRoute(
        builder: (_) => ZfbRedPacketDetail2Page(
          sender: peer,
          amount: m.amount,
          greeting: m.redPacketGreeting ?? '',
        ),
      ));
    }
  }

  void _markOpened(ChatMessage m, {Contact? receiver}) {
    final i = _messages.indexOf(m);
    if (i < 0) return;
    setState(() {
      _messages[i] = m.copyWith(
        redState: RedPacketState.opened,
        linkTitle: receiver?.displayName,
        linkImage: receiver?.avatar,
        transTime: DateTime.now(),
      );
      _persist();
    });
  }

  /// 收款账单气泡（item_zfb_chat_detail_payment_receive_left.xml）
  Widget _paymentReceiveBubble(ChatMessage m) {
    return GestureDetector(
      onTap: () => _onPaymentReceiveTap(m),
      child: Container(
        width: 247,
        height: 96.33,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(RImg.iconAlipayPaymentReceiveBg),
            fit: BoxFit.fill,
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 60,
              top: 10,
              child: Text('收款账单',
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
            const Positioned(
              left: 60,
              top: 36,
              child: Text('转账给你',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFCDE8FC),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  void _onPaymentReceiveTap(ChatMessage m) {
    if (m.duration != 0) return;
    final i = _messages.indexOf(m);
    if (i < 0) return;
    setState(() {
      _messages[i] = m.copyWith(duration: 1);
      _persist();
    });
    final self = m.senderId == ZfbData.self.id;
    final peer = _peer;
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _add(_newMsg(
          type: MsgType.system,
          text: self
              ? '你向${peer.name}支付${_fmtAmount(m.amount)}元 '
              : '${peer.name}向你支付${_fmtAmount(m.amount)}元 ',
          linkTitle: '详情'));
    });
  }

  // ---------------- 长按菜单 ----------------
  void _longPressMenu(ChatMessage m) {
    final isTransfer = m.type == MsgType.transfer;
    final items = <String>[];
    if (m.type == MsgType.text) items.addAll(['修改', '复制', '删除']);
    if (m.type == MsgType.voice ||
        m.type == MsgType.timeTip ||
        m.type == MsgType.system) {
      items.addAll(['修改', '删除']);
    }
    if (isTransfer) {
      items.addAll([
        '修改尺寸',
        m.duration == 1 ? '隐藏快捷回复' : '显示快捷回复',
        '删除'
      ]);
    }
    if (m.type == MsgType.redPacket || m.type == MsgType.redPacketReceived) {
      items.add('删除');
    }
    if (items.isEmpty) return;
    showZfbLongPressMenu(context, items: items, onSelected: (i) {
      final action = items[i];
      switch (action) {
        case '修改':
          _editMessage(m);
          break;
        case '复制':
          Clipboard.setData(ClipboardData(text: m.text));
          break;
        case '修改尺寸':
          // 全局切换（qn2.setShowBigTransMoney + oo1 no1.d.N）
          _bigIdxCache.remove(m.id);
          setState(() =>
              ZfbData.showBigTransMoney = !ZfbData.showBigTransMoney);
          AppPersist.instance.saveZfbDataSoon();
          break;
        case '显示快捷回复':
          _replace(m, m.copyWith(duration: 1));
          break;
        case '隐藏快捷回复':
          _replace(m, m.copyWith(duration: 2));
          break;
        case '删除':
          showZfbConfirmDialog(context, content: '确认删除该消息吗？', onSure: () {
            setState(() {
              _messages.remove(m);
              _persist();
            });
          });
          break;
      }
    });
  }

  void _replace(ChatMessage old, ChatMessage neu) {
    final i = _messages.indexOf(old);
    if (i < 0) return;
    setState(() {
      _messages[i] = neu;
      _persist();
    });
  }

  void _editMessage(ChatMessage m) {
    switch (m.type) {
      case MsgType.text:
        showWxEditTextDialog(context,
                title: '修改内容',
                hint: '',
                appendColon: false,
                initial: m.text)
            .then((v) {
          if (v == null || v.trim().isEmpty) return;
          _replace(m, m.copyWith(text: v.trim()));
        });
        break;
      case MsgType.timeTip:
        showWxTimeSelect(context, title: '发送时间', mode: 'all',
            onSelected: (dt) {
          _replace(m, m.copyWith(text: _formatTip(dt)));
        });
        break;
      case MsgType.voice:
        showZfbVoiceDialog(context, initial: '${m.voiceSeconds}')
            .then((v) {
          if (v == null) return;
          _replace(m, m.copyWith(voiceSeconds: v));
        });
        break;
      case MsgType.system:
        showZfbSystemMessageDialog(context,
                initialText: m.text, initialBlue: m.linkTitle ?? '')
            .then((v) {
          if (v == null) return;
          _replace(m, m.copyWith(text: v.$1, linkTitle: v.$2));
        });
        break;
      default:
        break;
    }
  }

  String _formatTip(DateTime t) {
    final p = (int v) => v.toString().padLeft(2, '0');
    // 对标原版时段前缀 + 12 小时制（如「中午12:05」）
    final h = t.hour;
    final String period;
    if (h < 6) {
      period = '凌晨';
    } else if (h < 9) {
      period = '早上';
    } else if (h < 12) {
      period = '上午';
    } else if (h < 13) {
      period = '中午';
    } else if (h < 18) {
      period = '下午';
    } else {
      period = '晚上';
    }
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$period$h12:${p(t.minute)}';
  }

  // ---------------- 输入栏 ----------------
  // 对标 layout_zfb_chat_detail_input_bar.xml：cl_input wrap_content，
  // EditText minHeight 33 + margin 上下 7 → 栏高 47；笑脸 26，输入框仅比图标大一点点
  Widget _inputBar() {
    final ios = Platform.isIOS || kIosPreview;
    return Container(
      // iOS原IPA：整区一体灰 #EDEDED（白输入框浮在灰底上）；安卓对标原APK #F5F6F7
      color: ios ? const Color(0xFFEDEDED) : const Color(0xFFF5F6F7),
      height: 47,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        children: [
          SizedBox(width: ios ? 10 : 8),
          GestureDetector(
            onTap: () {},
            child: Image.asset(RImg.iconAlipayChattingsMoreBoard0,
                width: 26.56, height: 26.56, fit: BoxFit.contain),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              // edt_input：白框 31dp（原IPA实测比原APK略矮），栏内上下各留 6.5
              constraints: const BoxConstraints(minHeight: 33, maxHeight: 120),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7.5),
              child: TextField(
                controller: _input,
                focusNode: _focus,
                minLines: 1,
                maxLines: 4,
                style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans'),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onTap: () => setState(() => _panel = _Panel.none),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              _focus.unfocus();
              setState(() =>
                  _panel = _panel == _Panel.emoji ? _Panel.none : _Panel.emoji);
            },
            child: Image.asset(RImg.iconAlipayChattingsMoreBoard1,
                width: 26, height: 26, fit: BoxFit.fill),
          ),
          // img_faces marginEnd dp_4
          const SizedBox(width: 4),
          SizedBox(
            width: 42,
            child: _hasText
                ? GestureDetector(
                    onTap: _sendText,
                    child: Container(
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF118EEA),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('发送',
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _focus.unfocus();
                      setState(() =>
                          _panel = _panel == _Panel.more
                              ? _Panel.none
                              : _Panel.more);
                    },
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: Image.asset(RImg.iconAlipayChattingsMoreBoard3,
                          fit: BoxFit.contain),
                    ),
                  ),
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }

  // ---------------- 快捷栏（常驻 63dp）----------------
  // 原IPA（iOS）输入栏上方快捷短语栏：白胶囊 emoji+文字，点击直接发送
  // 表情图为原IPA截图抠取的支付宝专属小黄脸（assets/img/zfb_phrase_1~5.png）
  static const _quickPhrases = [
    ('assets/img/zfb_phrase_1.png', '你好'),
    ('assets/img/zfb_phrase_2.png', '在干嘛'),
    ('assets/img/zfb_phrase_3.png', '我来了'),
    ('assets/img/zfb_phrase_4.png', '谢谢老板'),
    ('assets/img/zfb_phrase_5.png', 'OH'),
  ];

  Widget _quickPhraseBar() {
    // 原IPA实测（pt÷1.117换算）：栏高约41dp，白胶囊高25dp垂直居中，
    // 胶囊距输入栏底约8dp、距下方快捷图标约8dp
    return Container(
      height: 41,
      // 原IPA：短语栏与聊天区同灰 #EDEDED，仅胶囊白底
      color: const Color(0xFFEDEDED),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _quickPhrases.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (icon, text) = _quickPhrases[i];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _sendText(text),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE4E4E4)),
                ),
                alignment: Alignment.center,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset(icon, width: 16, height: 16, fit: BoxFit.contain),
                  const SizedBox(width: 4),
                  Text(text,
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _shortcutBar() {
    const items = [
      (RImg.iconAliChatImageBg, '图片'),
      (RImg.iconAliChatVideoBg, '小视频'),
      (RImg.iconAliChatRedPackageNewBg, '红包'),
      (RImg.iconAliChatTransMoneyNewBg, '转账'),
    ];
    final ios = Platform.isIOS || kIosPreview;
    return Container(
      // iOS原IPA实测：栏区约55dp、图标约22dp、图标与文字间距约6dp；
      // 安卓保持原APK 63dp/24dp
      height: ios ? 55 : 63,
      // 原IPA：快捷栏与聊天区同灰 #EDEDED，消除底部色差
      color: const Color(0xFFEDEDED),
      child: Row(
        children: [
          for (final it in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _onPanelAction(it.$2),
                child: Column(
                  children: [
                    SizedBox(height: ios ? 10 : 9),
                    Image.asset(it.$1,
                        width: ios ? 22 : 24,
                        height: ios ? 22 : 24,
                        fit: BoxFit.contain),
                    SizedBox(height: ios ? 6 : 4),
                    Text(it.$2,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black,
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- 更多面板（250dp，双页 + 圆点）----------------
  Widget _moreBoard() {
    const page1 = [
      (RImg.iconAlipayChatDetailMore0, '图片'),
      (RImg.iconAlipayChatDetailMore1, '小视频'),
      (RImg.iconAlipayChatDetailMore2, '转账'),
      (RImg.iconAlipayChatDetailMore3, '红包'),
      (RImg.iconAlipayChatDetailMore4, '亲情卡'),
      (RImg.iconAlipayChatDetailMore5, '收款'),
      (RImg.iconAlipayChatDetailMore6, '悄悄话'),
      (RImg.iconAlipayChatDetailMore7, '位置'),
    ];
    const page2 = [
      (RImg.iconAlipayChatDetailMore8, '系统消息'),
      (RImg.iconAlipayChatDetailMore9, '时间'),
      (RImg.iconAlipayChatDetailMore10, '语音'),
      (RImg.iconAlipayChatDetailMore11, '切换角色'),
      (RImg.iconAlipayChatDetailMore12, '快捷转账'),
    ];
    Widget page(List<(String, String)> items) => Column(
          children: [
            for (var r = 0; r < 2; r++)
              Row(
                children: [
                  for (var c = 0; c < 4; c++)
                    if (r * 4 + c < items.length)
                      _moreItem(items[r * 4 + c].$1, items[r * 4 + c].$2)
                    else
                      const SizedBox(width: 90, height: 100),
                ],
              ),
          ],
        );
    return SizedBox(
      height: 250,
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _moreCtrl,
              onPageChanged: (i) => setState(() => _morePage = i),
              children: [page(page1), page(page2)],
            ),
          ),
          // 双圆点
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        _morePage == 0 ? const Color(0xFF303030) : const Color(0xFFDEDEDE),
                  ),
                ),
                const SizedBox(width: 3),
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        _morePage == 1 ? const Color(0xFF303030) : const Color(0xFFDEDEDE),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _moreItem(String icon, String label) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onPanelAction(label),
      child: SizedBox(
        width: 90,
        height: 100,
        child: Column(
          children: [
            const SizedBox(height: 14),
            Image.asset(icon, width: 61, height: 61, fit: BoxFit.contain),
            const SizedBox(height: 7),
            Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF7B7B7B),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  // ---------------- 面板动作 ----------------
  void _onPanelAction(String name) {
    HapticFeedback.selectionClick();
    switch (name) {
      case '图片':
      case '小视频':
        _pickImage();
        break;
      case '红包':
        _openRedPacket();
        break;
      case '转账':
        _openTransfer();
        break;
      case '收款':
      case '快捷转账':
        Navigator.of(context).push(AppPageRoute(
            builder: (_) => const ZfbTransMoneyQuickPage()));
        break;
      case '系统消息':
        showZfbSystemMessageDialog(context).then((v) {
          if (v == null) return;
          _add(_newMsg(
              type: MsgType.system, text: v.$1, linkTitle: v.$2));
        });
        break;
      case '时间':
        showWxTimeSelect(context, title: '发送时间', mode: 'all',
            onSelected: (dt) {
          _add(_newMsg(type: MsgType.timeTip, text: _formatTip(dt)));
        });
        break;
      case '语音':
        showZfbVoiceDialog(context).then((v) {
          if (v == null || v <= 0) return;
          _add(_newMsg(
              senderId: _peerRole ? _peer.id : ZfbData.self.id,
              type: MsgType.voice,
              voiceSeconds: v));
        });
        break;
      case '切换角色':
        _toggleRole();
        break;
      default: // 亲情卡/悄悄话/位置：无动作
        break;
    }
  }

  void _openRedPacket() async {
    final res = await Navigator.of(context).push<Map>(
      AppPageRoute(
        builder: (_) =>
            ZfbChatRedPacketCreatePage(otherUser: _peer),
      ),
    );
    if (res == null) return;
    final senderIsMe = res['senderIsMe'] as bool? ?? true;
    final amount = res['amount'] as String? ?? '';
    final desc = res['desc'] as String? ?? '';
    _add(_newMsg(
      senderId: senderIsMe ? ZfbData.self.id : _peer.id,
      type: MsgType.redPacket,
      amount: amount,
      redPacketGreeting: desc,
    ));
  }

  void _openTransfer() async {
    final res = await Navigator.of(context).push<Map>(
      AppPageRoute(
        builder: (_) => ZfbCreateTransMoney1Page(peer: _peer),
      ),
    );
    if (res == null) return;
    final senderIsMe = res['senderIsMe'] as bool? ?? true;
    final amount = res['amount'] as String? ?? '';
    final content = res['content'] as String? ?? '';
    _add(_newMsg(
      senderId: senderIsMe ? ZfbData.self.id : _peer.id,
      type: MsgType.transfer,
      amount: amount,
      text: content,
      duration: 1,
    ));
    // 账单联动：转账成功写入账单（本人发出=支出，对方发来=收入）
    final fen = ((double.tryParse(amount) ?? 0) * 100).round();
    if (fen > 0) {
      ZfbBillStore.instance.add(ZfbBill(
        type: 2,
        changeType: senderIsMe ? 0 : 1,
        title: _peer.displayName,
        head: _peer.avatar,
        transferTime: DateTime.now().millisecondsSinceEpoch,
        money: fen,
        isBalance: false,
      ));
    }
    // 原版：支付成功后由创建页 pushReplacement 直接打开转账成功页
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _add(_newMsg(
          type: MsgType.system,
          text: senderIsMe ? '转账成功，' : '钱已入袋，',
          linkTitle: senderIsMe ? '马上通知TA' : '给对方回个话'));
    });
  }

  // ---------------- Emoji 面板 ----------------
  Widget _emojiBoard() {
    return Container(
      height: 300,
      color: const Color(0xFFF5F6F7),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: _emojis.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            _input.text = _input.text + _emojis[i];
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(_emojis[i], style: const TextStyle(fontSize: 22)),
          ),
        ),
      ),
    );
  }
}

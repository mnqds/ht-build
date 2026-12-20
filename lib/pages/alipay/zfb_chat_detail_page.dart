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
import 'tabs/zfb_black_messages_page.dart';

/// 聊天详情（zfb_act_chat_detail.xml + ZfbChatDetailActivity）
class ZfbChatDetailPage extends StatefulWidget {
  final ChatSession session;

  /// 黑金版聊天页（快捷栏「照片/灵感回复」、快捷回复 chips）
  final bool black;
  const ZfbChatDetailPage(
      {super.key, required this.session, this.black = false});

  @override
  State<ZfbChatDetailPage> createState() => _ZfbChatDetailPageState();
}

enum _Panel { none, emoji, more }

/// 黑金版自己消息气泡底色（原版截图实测 rgb(22,119,237)）
const Color _kBlackSelfBubble = Color(0xFF1677ED);

const _aliEmojiIds = <int>[
  1,
  2,
  3,
  4,
  5,
  6,
  9,
  10,
  11,
  12,
  13,
  14,
  15,
  17,
  18,
  19,
  21,
  22,
  23,
  24,
  25,
  27,
  28,
  29,
  30,
  31,
  32,
  34,
  35,
  36,
  37,
  38,
  39,
  40,
  41,
  42,
  43,
  46,
  47,
  48,
  49,
  50,
  51,
  52,
  53,
  54,
  56,
  57,
  58,
  59,
  60,
  61,
  62,
  64,
  65,
  66,
  67,
  68,
  69,
  70,
  73,
  74,
  75,
  76,
  77,
  78,
  81,
  83,
  86,
  87,
  89,
  90,
  91,
  93,
  94,
  95,
  96,
  97,
  101,
  102,
  103,
  104,
  105,
  106,
  107,
  108,
  109,
  111,
  113,
  115,
  119,
  121,
  122,
  123,
  124,
  125,
  126,
  130,
  131,
  132,
];
const _aliEmojiCodeBase = 0xE000;

String _aliEmojiAsset(int index) {
  final id = _aliEmojiIds[index].toString().padLeft(2, '0');
  return 'assets/img/ali_emoji/ali-emoji-$id.png';
}

List<InlineSpan> _aliEmojiSpans(String text, {double imageSize = 22}) {
  final spans = <InlineSpan>[];
  final plain = StringBuffer();
  void flush() {
    if (plain.isEmpty) return;
    spans.add(TextSpan(text: plain.toString()));
    plain.clear();
  }

  for (final rune in text.runes) {
    final index = rune - _aliEmojiCodeBase;
    if (index >= 0 && index < _aliEmojiIds.length) {
      flush();
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Image.asset(_aliEmojiAsset(index),
            width: imageSize, height: imageSize, fit: BoxFit.contain),
      ));
    } else {
      plain.writeCharCode(rune);
    }
  }
  flush();
  return spans;
}

String _aliEmojiPlainText(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final index = rune - _aliEmojiCodeBase;
    out.write(index >= 0 && index < _aliEmojiIds.length
        ? '[表情]'
        : String.fromCharCode(rune));
  }
  return out.toString();
}

class _AliEmojiEditingController extends TextEditingController {
  @override
  TextSpan buildTextSpan(
      {required BuildContext context,
      TextStyle? style,
      required bool withComposing}) {
    return TextSpan(
        style: style, children: _aliEmojiSpans(text, imageSize: 18));
  }
}

class _ZfbChatDetailPageState extends State<ZfbChatDetailPage> {
  late final TextEditingController _input;
  late final FocusNode _focus;
  late final ScrollController _scroll;
  late List<ChatMessage> _messages;
  _Panel _panel = _Panel.none;

  /// 消息互换：先选中的源消息，再点另一条完成互换（原版「消息互换」）
  ChatMessage? _swapSource;
  bool _peerRole = false; // 切换角色：true=以对方身份发送
  bool _showRoleBar = false; // 黄条是否显示（与角色状态解耦，1秒后自动隐藏）
  Timer? _roleTimer;
  int _morePage = 0;
  final PageController _moreCtrl = PageController();

  bool get _hasText => _input.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _input = _AliEmojiEditingController();
    _focus = FocusNode();
    _scroll = ScrollController();
    _messages = ZfbData.messagesOf(widget.session.id);
    _input.addListener(() => setState(() {}));
    // 进入会话定位到最新消息。ListView.builder 首帧的 maxScrollExtent 是估算值，
    // 竖向红包大卡这类高消息会被少算，故连跳两帧，避免底部被输入栏遮住。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scroll.hasClients) return;
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });
    });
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
            duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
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
    _add(_newMsg(senderId: _peerRole ? _peer.id : ZfbData.self.id, text: t));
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
      navBarColor:
          widget.black ? const Color(0xFFF6F6F6) : const Color(0xFFEDEDED),
      child: ZfbScale(
        child: Scaffold(
          backgroundColor:
              widget.black ? const Color(0xFFF6F6F6) : const Color(0xFFEEEFF0),
          body: Column(
            children: [
              StatusBarSpacer(
                  color: widget.black
                      ? const Color(0xFFF6F6F6)
                      : const Color(0xFFEEEFF0)),
              _titleBar(contact.displayName),
              if (!widget.black)
                const SizedBox(
                    height: 1, child: ColoredBox(color: Color(0xFFBFC0C1))),
              Expanded(
                child: Container(
                  color: widget.black
                      ? const Color(0xFFF6F6F6)
                      : const Color(0xFFEDEDED),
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
                      final msgIdx =
                          i - (showStranger ? 1 : 0) - (_showRoleBar ? 1 : 0);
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
              // 黑金版快捷回复 chips（原版安卓也有：你好/在干嘛/…/我在思考）
              if (widget.black)
                Offstage(
                    offstage: _keyboardUp || _panel != _Panel.none,
                    child: _blackQuickChips()),
              // 黑金版已有 _blackQuickChips，iOS 条不再叠加，否则出现两行重复短语
              if ((Platform.isIOS || kIosPreview) && !widget.black)
                Offstage(
                    offstage: _keyboardUp || _panel != _Panel.none,
                    child: _quickPhraseBar()),
              _inputBar(),
              Offstage(
                offstage: _keyboardUp || _panel != _Panel.none,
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
  bool get _keyboardUp =>
      WidgetsBinding
          .instance.platformDispatcher.views.first.viewInsets.bottom !=
      0;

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
                  child:
                      Image.asset(RImg.icAlipayLeftArrow, fit: BoxFit.contain),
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
                  // 原版：点击标题弹出聊天操作面板
                  onTap: _showChatActions,
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 17,
                          color: Color(0xFF111111),
                          fontWeight: FontWeight.w600,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ),
          Positioned(
            right: 53,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openTransfer,
              child: SizedBox(
                width: 30,
                height: 30,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                      widget.black
                          ? 'assets/img/zfb_chat_top_transfer.png'
                          : RImg.iconAlipayChatBills,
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
              onTap: _showChatActions,
              child: SizedBox(
                width: 28,
                height: 28,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child:
                      Image.asset(RImg.bgAlipayChatPoint, fit: BoxFit.contain),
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
            child:
                avatarImage(c.avatar, width: 40, height: 36, fit: BoxFit.cover),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('加为好友 ，转账、聊天更方便',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF000001),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final idx =
                  ZfbData.runtimeContacts.indexWhere((e) => e.id == c.id);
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
                      fontSize: 15,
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
        child: Text('当前的角色是"${c.displayName}"，点击切换回自己。',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 15,
                color: Colors.white,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ---------------- 消息 ----------------
  Widget _messageItem(ChatMessage m, Contact peer) {
    if (m.type == MsgType.timeTip) {
      // 原版实测：时间提示距顶更近，上下 margin 6
      return GestureDetector(
        onLongPress: () => _longPressMenu(m),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 11, bottom: 7),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(m.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF999999),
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
                      fontSize: 15,
                      color: Color(0xFF838383),
                      fontFamily: 'SourceHanSans')),
              if (m.linkTitle != null && m.linkTitle!.isNotEmpty)
                TextSpan(
                    text: m.linkTitle,
                    style: const TextStyle(
                        fontSize: 15,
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
      onTap: _swapSource == null ? null : () => _doSwap(m),
      onDoubleTap: m.type == MsgType.text ? _showSortMessages : null,
      child: bubble,
    );
    // 原版实测：头像 44dp 圆形、ml 10、头像与气泡间距 10、行距 5
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!self) ...[
            const SizedBox(width: 10),
            ClipOval(
              child: avatarImage(contact.avatar,
                  width: 44, height: 44, fit: BoxFit.cover),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Align(
              alignment: self ? Alignment.centerRight : Alignment.centerLeft,
              // 原版：气泡顶比头像低约 3dp
              child: Padding(
                  padding: const EdgeInsets.only(top: 3), child: bubble),
            ),
          ),
          if (self) ...[
            const SizedBox(width: 10),
            ClipOval(
              child: ListenableBuilder(
                listenable: ZfbThemeStore.instance,
                builder: (_, __) => avatarImage(_meContact.avatar,
                    width: 44, height: 44, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  /// 黑金版原版实测（1080px 截图，1dp=3px）：
  /// 自己蓝泡 194×121px=64.7×40.3dp、底色 #1677ED、圆角 10dp、
  /// 文字白色 17sp（「好的~」白字实测 124×45px，字宽≈51px=17dp）；
  /// 文字左内边距 34px≈11.3dp，上下内边距 9dp。
  Widget _textBubble(String text, bool self) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      decoration: BoxDecoration(
        color: self
            ? (widget.black ? _kBlackSelfBubble : C.zfbBubbleBlue)
            : Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text.rich(TextSpan(children: _aliEmojiSpans(text, imageSize: 21)),
          style: TextStyle(
              fontSize: 17,
              height: 1.3,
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
      padding: EdgeInsets.only(left: self ? 0 : 12, right: self ? 12 : 0),
      child: Image.asset(
          self ? RImg.iconAlipayVoiceMyself : RImg.iconAlipayVoiceOpponent,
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
                      fontSize: 15,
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
                      fontSize: 15,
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
        orderNo:
            (m.linkTitle == null || m.linkTitle!.isEmpty) ? '' : m.linkTitle!,
        payMethod:
            (m.linkImage == null || m.linkImage!.isEmpty) ? '' : m.linkImage!,
        billType:
            (m.linkDesc == null || m.linkDesc!.isEmpty) ? '' : m.linkDesc!,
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
    // 用半角「¥」：全角￥在系统中文字体里带尾随空隙，会出现「￥ 100.00」的缝
    final money = '¥${_tz0Amount(m.amount)}';
    final sub = _transSubText(m, self);
    final cw = MediaQuery.of(context).size.width * 0.6434;
    final s = cw / 247; // 相对原 247dp 卡的缩放
    final moneyStyle = const TextStyle(
        fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans');
    final subStyle = TextStyle(
        fontSize: 15,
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
                        fontSize: 15,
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
      // 原 APK 整卡背景（图标、圆角、底部转账条、支 logo 均来自原图）
      // 原版实测（1080px）：整卡 699×230px，宽高比 3.04，与素材同构（不再叠加自己侧
      // 的 myself_2_bg，否则会出现重影圆环与右侧多余箭头）；
      // 金额 15sp 白字（ink 高 29px），ink 左 0.193 卡宽、ink 顶 0.182 卡高；
      // 副标题 13sp #FFEBCE，ink 顶 0.295 卡高。
      // 原版金额用系统字体（Roboto）13sp：ink 高 25px、数字圆润；副标题 12sp 思源
      final cardW = MediaQuery.of(context).size.width * 0.6473;
      final cardH = cardW * 0.329;
      final textLeft = cardW * 0.198;
      card = SizedBox(
        width: cardW,
        height: cardH,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(RImg.iconAlipayTransMoneyBgFixed,
                  fit: BoxFit.fill),
            ),
            Positioned(
              left: textLeft,
              top: cardH * 0.175,
              child: Text(money,
                  style: const TextStyle(
                      fontSize: 13,
                      height: 1.0,
                      color: Colors.white,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w400)),
            ),
            Positioned(
              left: textLeft,
              top: cardH * 0.373,
              child: Text(sub,
                  style: TextStyle(
                      fontSize: 12,
                      height: 1.0,
                      color: self ? Colors.white : const Color(0xFFFFEBCE),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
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

  /// 支付宝聊天红包：原版为**竖向整卡**（不是横条）。
  /// 原版实测（1080px 截图）：卡 458×775px（宽高比 1.692），与素材
  /// icon_alipay_red_package_bg2（564×957，含開按钮与底部「红包」条）同构；
  /// 整卡叠约 50% 白色蒙层（实测 #F8A89D ≈ 素材 #F4523E 与白 5:5），
  /// 祝福语白字 13sp 居中，ink 底约在 0.888 卡高。
  Widget _redPacketBubble(ChatMessage m) {
    final w = MediaQuery.of(context).size.width * 0.4241;
    final h = w * 1.692;
    final radius = BorderRadius.circular(w * 0.017);
    final greeting = m.redPacketGreeting == null || m.redPacketGreeting!.isEmpty
        ? '恭喜发财'
        : m.redPacketGreeting!;
    return GestureDetector(
      onTap: () => _onRedPacketTap(m),
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          children: [
            // 整卡素材（封面、開按钮、底部红包条均来自原图）
            Positioned.fill(
              child: ClipRRect(
                borderRadius: radius,
                child: Image.asset(RImg.iconAlipayRedPackageBg2,
                    fit: BoxFit.fill),
              ),
            ),
            // 自定义/内置封面：覆盖上半部分，保留原版開按钮与底部红包条
            if (m.image != null && m.image!.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: h * 0.64,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: radius.topLeft),
                  child: avatarImage(m.image!,
                      width: w, height: h * 0.64, fit: BoxFit.cover),
                ),
              ),
            // 原版：红包未领取时保持原本的鲜红色；只有对方领取（opened）后才叠 50% 白色蒙层变淡粉
            if (m.redState == RedPacketState.opened)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                        color: const Color(0x80FFFFFF), borderRadius: radius),
                  ),
                ),
              ),
            // 祝福语：原版白字居中，ink 底距卡底 0.112 卡高
            Positioned(
              left: 0,
              right: 0,
              bottom: h * 0.104,
              child: Center(
                child: Text(greeting,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        height: 1.2,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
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
                      fontSize: 15,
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
              ? '你向${peer.displayName}支付${_fmtAmount(m.amount)}元 '
              : '${peer.displayName}向你支付${_fmtAmount(m.amount)}元 ',
          linkTitle: '详情'));
    });
  }

  // ---------------- 长按菜单 ----------------
  Future<void> _longPressMenu(ChatMessage m) async {
    final editable = m.type == MsgType.text ||
        m.type == MsgType.timeTip ||
        m.type == MsgType.voice ||
        m.type == MsgType.system;
    final items = [
      '复制',
      if (editable) '修改消息',
      '消息互换',
      '删除消息',
    ];
    final i = await _chatSheet(
      title: '消息操作',
      items: items,
      red: {items.length - 1},
    );
    if (i == null || !mounted) return;
    switch (items[i]) {
      case '复制':
        Clipboard.setData(ClipboardData(text: m.text));
        showAppToast(context, '已复制');
        break;
      case '修改消息':
        _editMessage(m);
        break;
      case '消息互换':
        setState(() => _swapSource = m);
        showAppToast(context, '请点击另一条消息完成互换');
        break;
      case '删除消息':
        setState(() {
          _messages.remove(m);
          _persist();
        });
        break;
    }
  }

  /// 消息互换：交换两条消息在列表中的位置与内容数据
  void _doSwap(ChatMessage target) {
    final src = _swapSource;
    if (src == null) return;
    final si = _messages.indexOf(src);
    final ti = _messages.indexOf(target);
    if (si < 0 || ti < 0) {
      setState(() => _swapSource = null);
      return;
    }
    if (si == ti) {
      setState(() => _swapSource = null);
      return;
    }
    setState(() {
      _messages[si] = target;
      _messages[ti] = src;
      _swapSource = null;
      _persist();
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
        showZfbEditDialog(context,
                title: '修改内容', hint: '', appendColon: false, initial: m.text)
            .then((v) {
          if (v == null || v.trim().isEmpty) return;
          _replace(m, m.copyWith(text: v.trim()));
        });
        break;
      case MsgType.timeTip:
        showWxTimeSelect(context, title: '发送时间', mode: 'all', onSelected: (dt) {
          _replace(m, m.copyWith(text: _formatTip(dt)));
        });
        break;
      case MsgType.voice:
        showZfbVoiceDialog(context, initial: '${m.voiceSeconds}').then((v) {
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
    // 黑金版时间分隔：星期 + 24 小时（如「周五 22:49」）
    if (widget.black) {
      const wd = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
      return '${wd[t.weekday - 1]} ${p(t.hour)}:${p(t.minute)}';
    }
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
    if (widget.black) return _blackInputBar();
    final ios = Platform.isIOS || kIosPreview;
    return Container(
      // iOS原IPA：整区一体灰 #EDEDED（白输入框浮在灰底上）；安卓对标原APK #F5F6F7
      color: ios
          ? const Color(0xFFEDEDED)
          : (widget.black ? const Color(0xFFF4F4F4) : const Color(0xFFF5F6F7)),
      height: widget.black ? 39 : 47,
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
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: widget.black ? '发送消息...' : null,
                  hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFB0B0B0),
                      fontFamily: 'SourceHanSans'),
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
              _scrollToBottom();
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
                              fontSize: 15,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _focus.unfocus();
                      setState(() => _panel =
                          _panel == _Panel.more ? _Panel.none : _Panel.more);
                      _scrollToBottom();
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

  /// 黑金版输入栏（原版实测）：整条白色胶囊 39dp 高、圆角 19.5，
  /// 内含语音、输入框、表情、加号；上方留 16dp 灰底
  Widget _blackInputBar() {
    return Container(
      color: const Color(0xFFF4F4F4),
      height: 51,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
      child: Container(
        height: 39,
        padding: const EdgeInsets.only(left: 12, right: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19.5),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => showAppToast(context, '语音（模拟）'),
              child: Image.asset('assets/img/zfb_chat_voice.png',
                  width: 22, height: 22, fit: BoxFit.contain),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _input,
                focusNode: _focus,
                minLines: 1,
                maxLines: 4,
                style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans'),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: '发送消息...',
                  hintStyle: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans'),
                ),
                onTap: () => setState(() => _panel = _Panel.none),
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _focus.unfocus();
                setState(() => _panel =
                    _panel == _Panel.emoji ? _Panel.none : _Panel.emoji);
                _scrollToBottom();
              },
              child: Image.asset(
                  _panel == _Panel.emoji
                      ? 'assets/img/zfb_chat_keyboard.png'
                      : 'assets/img/zfb_chat_emoji.png',
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain),
            ),
            const SizedBox(width: 15.5),
            _hasText
                ? GestureDetector(
                    onTap: _sendText,
                    child: const Text('发送',
                        style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF1677FF),
                            fontFamily: 'SourceHanSans')),
                  )
                : GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _focus.unfocus();
                      setState(() => _panel =
                          _panel == _Panel.more ? _Panel.none : _Panel.more);
                      _scrollToBottom();
                    },
                    child: Image.asset('assets/img/zfb_chat_plus.png',
                        width: 28, height: 28, fit: BoxFit.contain),
                  ),
          ],
        ),
      ),
    );
  }

  /// 黑金版快捷回复 chips（白胶囊 emoji+文字，四等分，位于输入框上方）
  Widget _blackQuickChips() {
    const chips = [
      ('assets/img/zfb_chat_q_nh.png', '你好'),
      ('assets/img/zfb_chat_q_zgm.png', '在干嘛'),
      ('assets/img/zfb_chat_q_wll.png', '我来了'),
      ('assets/img/zfb_chat_q_xxlb.png', '谢谢老板'),
      ('assets/img/zfb_chat_q_ok.png', 'OK'),
      ('assets/img/zfb_chat_q_azgc.png', '暗中观察'),
      ('assets/img/zfb_chat_q_wzsk.png', '我在思考'),
    ];
    return Container(
      height: 43,
      color: const Color(0xFFF6F6F6),
      padding: const EdgeInsets.only(top: 17, bottom: 4),
      alignment: Alignment.centerLeft,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = chips[i];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _sendText(c.$2),
            child: Container(
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(c.$1, width: 14, height: 14, fit: BoxFit.contain),
                  const SizedBox(width: 4),
                  Text(c.$2,
                      style: const TextStyle(
                          fontSize: 13,
                          height: 1.0,
                          color: Color(0xFF222222),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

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
    final items = widget.black
        ? const [
            ('assets/img/zfb_chat_photo.png', '照片'),
            ('assets/img/zfb_chat_inspire.png', '灵感回复'),
            ('assets/img/zfb_chat_redpacket.png', '红包'),
            ('assets/img/zfb_chat_transfer.png', '转账'),
          ]
        : const [
            (RImg.iconAliChatImageBg, '图片'),
            (RImg.iconAliChatVideoBg, '小视频'),
            (RImg.iconAliChatRedPackageNewBg, '红包'),
            (RImg.iconAliChatTransMoneyNewBg, '转账'),
          ];
    final ios = Platform.isIOS || kIosPreview;
    // 黑金版原版实测：栏高 61dp，图标 21dp，图标距顶 14，文字 13.5 #555
    return Container(
      height: ios ? 55 : (widget.black ? 61 : 63),
      color: widget.black ? const Color(0xFFF6F6F6) : const Color(0xFFEDEDED),
      child: Row(
        children: [
          for (final it in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _onPanelAction(it.$2),
                child: Column(
                  children: [
                    SizedBox(height: ios ? 10 : (widget.black ? 13 : 9)),
                    Image.asset(it.$1,
                        width: ios ? 22 : (widget.black ? 26 : 24),
                        height: ios ? 22 : (widget.black ? 26 : 24),
                        fit: BoxFit.contain),
                    SizedBox(height: ios ? 6 : (widget.black ? 8 : 4)),
                    Text(it.$2,
                        style: TextStyle(
                            fontSize: widget.black ? 11 : 11,
                            height: 1.0,
                            color: widget.black
                                ? const Color(0xFF555555)
                                : Colors.black,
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
      ('assets/img/zfb_chat_photo.png', '照片'),
      ('assets/img/zfb_chat_inspire.png', '灵感回复'),
      ('assets/img/zfb_chat_redpacket.png', '红包'),
      ('assets/img/zfb_chat_transfer.png', '转账'),
      ('assets/img/zfb_chat_panel_videocall.png', '视频通话'),
      ('assets/img/zfb_chat_panel_camera.png', '拍摄'),
      ('assets/img/zfb_chat_panel_family.png', '亲情卡'),
      ('assets/img/zfb_chat_panel_location.png', '位置'),
    ];
    // 原版视频实测：第 2 页为 悄悄话 / 消息互换 / 修改时间 / 系统消息 / 个人名片 / 收藏 / 自动回复
    const page2 = [
      ('assets/img/zfb_chat_panel2_whisper.png', '悄悄话'),
      ('assets/img/zfb_chat_panel2_swap.png', '消息互换'),
      ('assets/img/zfb_chat_panel2_time.png', '修改时间'),
      ('assets/img/zfb_chat_panel2_system.png', '系统消息'),
      ('assets/img/zfb_chat_panel2_card.png', '个人名片'),
      ('assets/img/zfb_chat_panel2_favorite.png', '收藏'),
      ('assets/img/zfb_chat_panel2_autoreply.png', '自动回复'),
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
      height: 204,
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
            margin: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _morePage == 0
                        ? const Color(0xFF303030)
                        : const Color(0xFFDEDEDE),
                  ),
                ),
                const SizedBox(width: 3),
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _morePage == 1
                        ? const Color(0xFF303030)
                        : const Color(0xFFDEDEDE),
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
    final raw = icon.startsWith('assets/img/zfb_chat_');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onPanelAction(label),
      child: SizedBox(
        width: 90,
        height: 94,
        child: Column(
          children: [
            const SizedBox(height: 20),
            raw
                ? Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE5E5E5)),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(icon,
                        width: 30, height: 30, fit: BoxFit.contain),
                  )
                : Image.asset(icon, width: 52, height: 52, fit: BoxFit.contain),
            const SizedBox(height: 5),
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
      case '照片':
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
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbTransMoneyQuickPage()));
        break;
      case '系统消息':
        showZfbSystemMessageDialog(context).then((v) {
          if (v == null) return;
          _add(_newMsg(type: MsgType.system, text: v.$1, linkTitle: v.$2));
        });
        break;
      case '时间':
      case '修改时间':
        showWxTimeSelect(context, title: '发送时间', mode: 'all', onSelected: (dt) {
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
        builder: (_) => ZfbChatRedPacketCreatePage(otherUser: _peer),
      ),
    );
    if (res == null) return;
    final senderIsMe = res['senderIsMe'] as bool? ?? true;
    final amount = res['amount'] as String? ?? '';
    final desc = res['desc'] as String? ?? '';
    final cover = res['cover'] as String? ?? '';
    _add(_newMsg(
      senderId: senderIsMe ? ZfbData.self.id : _peer.id,
      type: MsgType.redPacket,
      amount: amount,
      redPacketGreeting: desc,
      image: cover.isEmpty ? null : cover,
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

  // ---------------- 聊天操作面板（原版标题/「···」→ 6 项底部菜单） ----------------

  Future<int?> _chatSheet({
    String? title,
    required List<String> items,
    Map<int, String> subs = const {},
    Set<int> red = const {},
  }) {
    return showGeneralDialog<int>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'chat-actions',
      barrierColor: Colors.black.withOpacity(0.32),
      transitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (ctx, _, __) => ZfbScale(
        child: Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(ctx),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7F7F7),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        Container(
                          height: 26,
                          alignment: Alignment.center,
                          child: Text(title,
                              style: const TextStyle(
                                  fontSize: 14.5,
                                  color: Color(0xFF7A7A7A),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      for (var i = 0; i < items.length; i++) ...[
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx, i),
                          child: Container(
                            height: 51.3,
                            alignment: Alignment.center,
                            color: Colors.white,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(items[i],
                                    style: TextStyle(
                                        fontSize: 19,
                                        color: red.contains(i)
                                            ? const Color(0xFFFF3B30)
                                            : const Color(0xFF333333),
                                        fontFamily: 'SourceHanSans')),
                                if (subs[i] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(subs[i]!,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFFB4B4B4),
                                            fontFamily: 'SourceHanSans')),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (i < items.length - 1)
                          Container(height: 0.6, color: const Color(0xFFEFEFEF)),
                      ],
                      const SizedBox(height: 8),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          height: 51.3,
                          alignment: Alignment.center,
                          color: Colors.white,
                          child: const Text('取消',
                              style: TextStyle(
                                  fontSize: 19,
                                  color: Color(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showChatActions() async {
    final i = await _chatSheet(
      title: _peer.displayName,
      items: const ['查看好友资料', '切换发送人', '修改时间', '排序聊天内容', '清空聊天记录'],
      subs: {1: '当前: ${_peerRole ? _peer.displayName : '我'}'},
      red: {4},
    );
    if (i == null || !mounted) return;
    switch (i) {
      case 0:
        await pushZfbBlackFriendProfile(context, _peer);
        if (mounted) setState(() {});
        break;
      case 1:
        await _showSwitchSender();
        break;
      case 2:
        await _showModifyTime();
        break;
      case 3:
        await _showSortMessages();
        break;
      case 4:
        setState(() {
          _messages.clear();
          _persist();
        });
        break;
    }
  }

  /// 切换发送人：我 / 对方
  Future<void> _showSwitchSender() async {
    final i = await _chatSheet(items: ['我', _peer.displayName]);
    if (i == null || !mounted) return;
    setState(() {
      _peerRole = i == 1;
      _showRoleBar = _peerRole;
    });
    if (_peerRole) {
      _roleTimer?.cancel();
      _roleTimer = Timer(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() => _showRoleBar = false);
      });
    }
  }

  /// 修改时间：支付宝 6 列滚轮 + 确定
  Future<void> _showModifyTime() async {
    final now = DateTime.now();
    final res = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _AliTimePickerSheet(initial: now),
    );
    if (res == null || !mounted) return;
    String p(int v) => v.toString().padLeft(2, '0');
    final text = '${res.month}月${res.day}日 ${p(res.hour)}:${p(res.minute)}';
    setState(() {
      final idx = _messages.indexWhere((m) => m.type == MsgType.timeTip);
      if (idx >= 0) {
        _messages[idx] = ChatMessage(
            id: _messages[idx].id, type: MsgType.timeTip, text: text);
      } else {
        _messages.insert(
            0,
            ChatMessage(
                id: 'local_time_${DateTime.now().millisecondsSinceEpoch}',
                type: MsgType.timeTip,
                text: text));
      }
      _persist();
    });
  }

  String _sortLabel(ChatMessage m) {
    final who = m.senderId == null
        ? ''
        : (m.senderId == _peer.id ? '${_peer.displayName}：' : '我：');
    final body = m.type == MsgType.image
        ? '[图片]'
        : (m.type == MsgType.transfer
            ? '[转账]'
            : (m.type == MsgType.redPacket
                ? '[红包]'
                : _aliEmojiPlainText(m.text)));
    return '$who$body';
  }

  /// 排序聊天内容：消息排序弹窗（↑↓ 调整，完成保存）
  Future<void> _showSortMessages() async {
    final draft = List<ChatMessage>.of(_messages);
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: StatefulBuilder(
          builder: (ctx, setLocal) => SizedBox(
            height: 520,
            child: Column(
              children: [
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      const Text('消息排序',
                          style: TextStyle(
                              fontSize: 17,
                              color: Color(0xFF222222),
                              fontWeight: FontWeight.w500,
                              fontFamily: 'SourceHanSans')),
                      const Spacer(),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text('完成',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF1677FF),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                Expanded(
                  child: ListView.builder(
                    itemCount: draft.length,
                    itemBuilder: (_, i) {
                      final m = draft[i];
                      return Container(
                        decoration: const BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: Color(0xFFF0F0F0), width: 0.5)),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(_sortLabel(m),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: Color(0xFF333333),
                                      fontFamily: 'SourceHanSans')),
                            ),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: i == 0
                                  ? null
                                  : () => setLocal(() {
                                        final t = draft.removeAt(i);
                                        draft.insert(i - 1, t);
                                      }),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Icon(Icons.arrow_upward,
                                    size: 18,
                                    color: i == 0
                                        ? const Color(0xFFCCCCCC)
                                        : const Color(0xFF1677FF)),
                              ),
                            ),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: i == draft.length - 1
                                  ? null
                                  : () => setLocal(() {
                                        final t = draft.removeAt(i);
                                        draft.insert(i + 1, t);
                                      }),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Icon(Icons.arrow_downward,
                                    size: 18,
                                    color: i == draft.length - 1
                                        ? const Color(0xFFCCCCCC)
                                        : const Color(0xFF1677FF)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _messages = draft;
      _persist();
    });
  }

  // ---------------- Emoji 面板 ----------------
  Widget _emojiBoard() {
    void insertEmoji(int index) {
      HapticFeedback.selectionClick();
      final value =
          _input.text + String.fromCharCode(_aliEmojiCodeBase + index);
      _input.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length));
    }

    void deleteEmoji() {
      if (_input.text.isEmpty) return;
      HapticFeedback.selectionClick();
      final runes = _input.text.runes.toList()..removeLast();
      final value = String.fromCharCodes(runes);
      _input.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length));
    }

    return SizedBox(
      height: 336,
      child: Stack(
        children: [
          ColoredBox(
            color: const Color(0xFFF6F6F6),
            child: Column(
              children: [
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      const SizedBox(width: 8),
                      for (final icon in const [
                        'tab-add.png',
                        'tab-search.png',
                        'tab-base.png',
                        'tab-favorite.png',
                        'tab-setting.png',
                      ])
                        SizedBox(
                          width: 48,
                          child: Center(
                            child: Image.asset('assets/img/ali_emoji/$icon',
                                width: 25, height: 25, fit: BoxFit.contain),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 37,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(left: 22),
                      child: Text('全部表情',
                          style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: _aliEmojiIds.length + 1,
                    itemBuilder: (_, i) {
                      final isDelete = i == 32;
                      final emojiIndex = i < 32 ? i : i - 1;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            isDelete ? deleteEmoji() : insertEmoji(emojiIndex),
                        child: Center(
                          child: Image.asset(
                            isDelete
                                ? 'assets/img/ali_emoji/delete.png'
                                : _aliEmojiAsset(emojiIndex),
                            width: isDelete ? 26 : 32,
                            height: isDelete ? 26 : 32,
                            fit: BoxFit.contain,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            bottom: 12,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _sendText,
              child: Container(
                width: 58,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF1677FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('发送',
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 支付宝「修改时间」滚轮面板（年/月/日/时/分/秒 + 确定）
class _AliTimePickerSheet extends StatefulWidget {
  final DateTime initial;
  const _AliTimePickerSheet({required this.initial});

  @override
  State<_AliTimePickerSheet> createState() => _AliTimePickerSheetState();
}

class _AliTimePickerSheetState extends State<_AliTimePickerSheet> {
  static const _minYear = 2014;
  static const _maxYear = 2114;

  late int _year, _month, _day, _hour, _minute, _second;
  late final List<FixedExtentScrollController> _ctrls;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _year = t.year.clamp(_minYear, _maxYear);
    _month = t.month;
    _day = t.day;
    _hour = t.hour;
    _minute = t.minute;
    _second = t.second;
    _ctrls = [
      FixedExtentScrollController(initialItem: _year - _minYear),
      FixedExtentScrollController(initialItem: _month - 1),
      FixedExtentScrollController(initialItem: _day - 1),
      FixedExtentScrollController(initialItem: _hour),
      FixedExtentScrollController(initialItem: _minute),
      FixedExtentScrollController(initialItem: _second),
    ];
  }

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = DateTime(_year, _month + 1, 0).day;
    if (_day > days) _day = days;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('修改时间',
              style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 38,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Row(
                  children: [
                    _wheel(
                        0,
                        (_year - _minYear),
                        _maxYear - _minYear + 1,
                        (v) => setState(() => _year = v + _minYear),
                        (v) => '${v + _minYear}年'),
                    _wheel(
                        1,
                        _month - 1,
                        12,
                        (v) => setState(() {
                              _month = v + 1;
                              final d = DateTime(_year, _month + 1, 0).day;
                              if (_day > d) _day = d;
                            }),
                        (v) => '${v + 1}月'),
                    _wheel(
                        2,
                        _day - 1,
                        days,
                        (v) => setState(() => _day = v + 1),
                        (v) => '${v + 1}日'),
                    _wheel(3, _hour, 24, (v) => setState(() => _hour = v),
                        (v) => '${v}时'),
                    _wheel(4, _minute, 60, (v) => setState(() => _minute = v),
                        (v) => '${v}分'),
                    _wheel(5, _second, 60, (v) => setState(() => _second = v),
                        (v) => '${v}秒'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context,
                  DateTime(_year, _month, _day, _hour, _minute, _second)),
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF1677FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('确定',
                    style: TextStyle(
                        fontSize: 17,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _wheel(int slot, int index, int count, ValueChanged<int> onChanged,
      String Function(int) label) {
    return Expanded(
      child: ListWheelScrollView.useDelegate(
        itemExtent: 38,
        diameterRatio: 100,
        physics: const FixedExtentScrollPhysics(),
        controller: _ctrls[slot],
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: count,
          builder: (_, i) => Center(
            child: Text(label(i),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: const TextStyle(fontSize: 14, color: Color(0xFF333333))),
          ),
        ),
      ),
    );
  }
}

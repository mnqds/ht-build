import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/font_scale_store.dart';
import '../../data/ios_preview_flag.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_data.dart';
import '../../data/wx_profile_store.dart';
import '../../data/wx_sticker_store.dart';
import '../../data/wx_wallet_store.dart';
import '../../models/chat.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'wx_friend_profile_page.dart';
import 'wx_message_widgets.dart';
import 'wx_red_packet_detail_page.dart';
import 'wx_red_packet_page.dart';
import 'wx_red_packet_create_page.dart';
import 'wx_group_trans_create_page.dart';
import 'wx_transfer_page.dart';
import 'wx_money_input_page.dart';
import 'wx_wechat_detail_setting_page.dart';
import 'wx_location_search_page.dart';
import 'wx_location_web_view_page.dart';
import 'wx_select_address_book_page.dart';
import 'wx_wechat_edit_file_page.dart';
import 'wx_system_message_page.dart';
import 'wx_create_wechat_detail_link_page.dart';
import 'wx_virtual_video_page.dart';
import 'wx_video_call_page.dart';
import 'wx_voice_call_page.dart';
import 'wx_favorites_send_page.dart';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import '../../res/app_transitions.dart';

enum _Panel { none, emoji, more }

/// 表情面板内的两个 tab（对标 22.apk D1.M 两个图标：
/// 笑脸=表情键盘 C1，心形=添加的单个表情 E1）
enum _EmojiTab { emoji, sticker }

class WxChatDetailPage extends StatefulWidget {
  final ChatSession session;
  const WxChatDetailPage({super.key, required this.session});

  @override
  State<WxChatDetailPage> createState() => _WxChatDetailPageState();
}

class _WxChatDetailPageState extends State<WxChatDetailPage>
    with WidgetsBindingObserver {
  final TextEditingController _input = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  _Panel _panel = _Panel.none;
  int _morePage = 0;
  _EmojiTab _emojiTab = _EmojiTab.emoji;
  bool _voiceMode = false;
  int _seq = 0;

  /// 按住说话（对标 WechatDetailActivity$r2 OnTouchListener）：
  /// 按下 Timer(0ms 延迟,1000ms 周期) 计时（voiceTime 首次落地即 1），
  /// 上滑取消（dx<-100 && dy<-150 显示取消态），松手（正常）
  /// 插入 postType=3 语音消息 duration=计秒、MSG_CONTENT2=录音文件
  bool _recording = false;
  bool _cancelVoice = false;
  int _voiceSec = 0;
  Timer? _voiceTimer;

  /// 原 hasVoicePermission：麦克风授权且录音已启动时才带音频路径
  bool _hasVoicePermission = false;
  AudioRecorder? _recorder;
  String? _recordingPath;

  /// 原 jy0.P：当前正在播放的语音（-1 表示无）；此处用消息 id 表示
  String? _playingVoiceId;
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _playTimer;
  Offset _voiceStart = Offset.zero;

  /// 切换角色：true=以对方身份发送（原 changeSendUser，点击头像切换）
  bool _peerRole = false;

  /// 标题菜单「消息互换」选择态与「好友自动回复」文案
  bool _swapMode = false;
  ChatMessage? _swapSource;
  String _autoReply = '';

  /// 群聊角色：当前选中的发送成员 id（群聊切角色=选群内成员，
  /// 不是换成整个群聊；null 时回退会话 contactId 无意义，不会用到）
  String? _groupSenderId;

  /// 黄条是否显示（与角色状态解耦：切到对方时显示 1 秒自动隐藏，
  /// 点击黄条立即切回自己）
  bool _showRoleBar = false;
  Timer? _roleTimer;

  late Contact _peer;
  late final bool _isGroup;

  /// 投诉提示条是否已被本次进入手动关闭
  bool _complaintDismissed = false;

  /// 记录上一次 showComplaint 值，用于检测开关变化后重置 dismissed 状态
  bool _lastShowComplaint = false;

  @override
  void initState() {
    super.initState();
    _lastShowComplaint = widget.session.showComplaint;
    _peer = WxChatStore.instance.contactOf(widget.session.contactId);
    _isGroup = widget.session.isGroup;
    _seq = WxChatStore.instance.messagesOf(widget.session.id).length;
    _input.addListener(() => setState(() {}));
    _focus.addListener(() {
      if (_focus.hasFocus && _panel != _Panel.none) {
        setState(() => _panel = _Panel.none);
      }
    });
    WidgetsBinding.instance.addObserver(this);
    // 原 jy0 播放结束回调：audio播放完 → 停止动画（P=-1、CountDownManager.stop）
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingVoiceId = null);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _roleTimer?.cancel();
    _voiceTimer?.cancel();
    _playTimer?.cancel();
    _recorder?.dispose();
    _audioPlayer.dispose();
    _input.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// 切换发送角色：单聊切到对方时显示黄条，1 秒后黄条自动隐藏，角色保持不变；
  /// 群聊弹群成员选择器，选中哪个成员就以哪个成员身份发送（含自己）
  void _toggleRole() {
    if (_isGroup) {
      _showGroupRolePicker();
      return;
    }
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

  /// 群聊发送角色选择器：列出自己 + 群内全部成员，
  /// 选中后 _peerRole=true 且 _groupSenderId=该成员；选「我」则切回自己
  void _showGroupRolePicker() {
    final group = WxChatStore.instance.contactOf(widget.session.contactId);
    final members = <Contact>[
      WxData.self,
      for (final id in group.memberIds) WxChatStore.instance.contactOf(id),
    ];
    showAppSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(10),
        constraints: const BoxConstraints(maxHeight: 380),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: members.length,
          itemBuilder: (_, i) {
            final c = members[i];
            final selected = _peerRole &&
                (c.id == WxData.self.id
                    ? false
                    : _groupSenderId == c.id) ||
                (!_peerRole && c.id == WxData.self.id);
            return InkWell(
              onTap: () {
                Navigator.pop(ctx);
                _roleTimer?.cancel();
                setState(() {
                  if (c.id == WxData.self.id) {
                    _peerRole = false;
                    _groupSenderId = null;
                    _showRoleBar = false;
                  } else {
                    _peerRole = true;
                    _groupSenderId = c.id;
                    _showRoleBar = true;
                    _roleTimer = Timer(const Duration(seconds: 1), () {
                      if (!mounted) return;
                      setState(() => _showRoleBar = false);
                    });
                  }
                });
              },
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: avatarImage(c.avatar, width: 32, height: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        c.id == WxData.self.id ? '我' : c.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans'),
                      ),
                    ),
                    if (selected)
                      const Icon(Icons.check,
                          color: Color(0xFF07C160), size: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _jumpBottom() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  /// 右上「···」→ 聊天详情页（原 WechatDetailSettingActivity）
  Future<void> _openDetailSetting() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WxWechatDetailSettingPage(
          sessionId: widget.session.id,
          contactId: widget.session.contactId,
        ),
      ),
    );
    if (!mounted) return;
    // 回填被改写的昵称/头像（原 changeChatInfo 同步会话列表）
    setState(() {
      _peer = WxChatStore.instance.contactOf(widget.session.contactId);
    });
  }

  void _switchPanel(_Panel p) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_panel == p) {
        _panel = _Panel.none;
        _focus.requestFocus();
      } else {
        _panel = p;
        // 对标 showEmojiBoard：每次打开表情面板都默认回到表情键盘（C1）
        if (p == _Panel.emoji) _emojiTab = _EmojiTab.emoji;
        _focus.unfocus();
      }
    });
  }

  void _toggleVoice() {
    HapticFeedback.selectionClick();
    setState(() {
      _voiceMode = !_voiceMode;
      _panel = _Panel.none;
      if (_voiceMode) {
        _focus.unfocus();
      } else {
        _focus.requestFocus();
      }
    });
    // 对标 q2.onClick：切到语音输入时申请 RECORD_AUDIO（原 isEasyPermissions2），
    // 授权成功置 hasVoicePermission=true，否则提示「录音权限被拒绝~」
    if (_voiceMode && !_hasVoicePermission) {
      _requestVoicePermission();
    }
  }

  /// 对标 q2$a.onResult：i==1 → hasVoicePermission=true；否则 failToastShort
  Future<void> _requestVoicePermission() async {
    final status = await Permission.microphone.request();
    if (!mounted) return;
    if (status.isGranted) {
      _hasVoicePermission = true;
    } else {
      showAppToast(context, '录音权限被拒绝~');
    }
  }

  /// 按下：遮罩+计时（对标 r2 action==0：timer.schedule(task, 0L, 1000L)
  /// → voiceTime 首次立即置 1；hasVoicePermission 时 recorderStart 录音）
  Future<void> _startVoice(Offset pos) async {
    HapticFeedback.mediumImpact();
    _voiceStart = pos;
    // 原版 delay=0 的首个 tick 立即把 voiceTime 加到 1，故此处从 1 起算
    _voiceSec = 1;
    _cancelVoice = false;
    _voiceTimer?.cancel();
    _voiceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _voiceSec++;
    });
    setState(() => _recording = true);
    // 对标 r2 action==0：只有 hasVoicePermission 才 recorderStart（授权已在
    // 切到语音输入时申请），否则只计时、发送时无 MSG_CONTENT2
    if (_hasVoicePermission) await _startRecording();
  }

  /// 对标 r2 的 hasVoicePermission 分支：mrUtil.recorderStart()
  /// 录音文件对标原版 /咻一秀/wechat_voice_{时间戳}.aac（aac 编码）
  Future<void> _startRecording() async {
    _recordingPath = null;
    try {
      // 存应用文档目录（对标原版持久化的 /咻一秀/wechat_voice_*.aac 外部存储），
      // 避免临时目录被系统清理后「消息还在但音频没了」
      final dir = await getApplicationDocumentsDirectory();
      final path =
          '${dir.path}/wechat_voice_${DateTime.now().millisecondsSinceEpoch}.aac';
      final rec = AudioRecorder();
      await rec.start(
          const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      _recorder = rec;
      _recordingPath = path;
    } catch (_) {
      _recorder = null;
      _recordingPath = null;
    }
  }

  /// 松手（对标 r2 action==1）：
  /// A1(中央块)可见 → 正常发送 postType=3；B1(取消块)可见 → 只 recorderSave 不发送。
  /// [send]=false 对应原版未处理的 ACTION_CANCEL，仅停止录音不发送。
  Future<void> _endVoice({bool send = true}) async {
    _voiceTimer?.cancel();
    final sec = _voiceSec;
    final cancelled = _cancelVoice;
    setState(() {
      _recording = false;
      _cancelVoice = false;
    });
    // 原版无论发送/取消都会 recorderSave 释放录音
    String? path;
    if (_hasVoicePermission) {
      try {
        path = await _recorder?.stop();
      } catch (_) {
        path = null;
      }
    }
    _recorder = null;
    final recPath = path ?? _recordingPath;
    _recordingPath = null;
    if (!send || cancelled || sec < 1) return;
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.voice,
      voiceSeconds: sec,
      voicePath: recPath,
    ));
  }

  /// 语音气泡点击播放（对标 jy0.l.onClick）：
  /// 已有语音在播 → 取消当前播放且不再开新的；
  /// 有音频文件 → 真实播放（完成后停止动画）；
  /// 无音频文件但有时长 → 按 duration 每秒倒计时播动画。
  Future<void> _onVoiceTap(ChatMessage m) async {
    if (_playingVoiceId != null) {
      await _stopVoicePlay();
      return;
    }
    final path = m.voicePath ?? '';
    if (path.isNotEmpty && File(path).existsSync()) {
      try {
        _playingVoiceId = m.id;
        if (mounted) setState(() {});
        await _audioPlayer.play(DeviceFileSource(path));
        return; // 播放结束由 onPlayerComplete 回调清除状态
      } catch (_) {
        // 播放失败 → 退化到倒计时分支
      }
    }
    if (m.voiceSeconds > 0) {
      _playingVoiceId = m.id;
      if (mounted) setState(() {});
      // 原 CountDownManager.startCountDown(1, SECONDS, duration)
      _playTimer?.cancel();
      var left = m.voiceSeconds;
      _playTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        left--;
        if (left <= 0) {
          t.cancel();
          _playTimer = null;
          if (mounted) setState(() => _playingVoiceId = null);
        }
      });
    }
  }

  /// 停止当前语音播放（原版 audioPause + P=-1）
  Future<void> _stopVoicePlay() async {
    _playTimer?.cancel();
    _playTimer = null;
    try {
      await _audioPlayer.stop();
    } catch (_) {}
    if (mounted) setState(() => _playingVoiceId = null);
  }

  /// 录音遮罩（对标 cl_voice_wechat_bg：#99000000 全屏 + 底部 228dp 图 +
  /// 中央块 178x89 marginBottom300 / 取消块 83x89 左侧，GIF 100x50）
  Widget _recordingOverlay() {
    if (!_recording) return const SizedBox.shrink();
    return Positioned.fill(
      child: Container(
        color: const Color(0x99000000),
        child: Stack(
          children: [
            // img_wechat_voice_bottom：底部 228dp
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Image.asset(
                  _cancelVoice
                      ? RImg.iconWechatVoiceBottomBgClose2
                      : RImg.iconWechatVoiceBottomBg2,
                  height: 228,
                  fit: BoxFit.fill),
            ),
            // 正常态：icon_wechat_voice_center 178x89 居中 marginBottom300
            if (!_cancelVoice)
              Positioned(
                left: (MediaQuery.of(context).size.width - 178) / 2,
                bottom: 300,
                child: Container(
                  width: 178,
                  height: 89,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(bottom: 8),
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(RImg.iconWechatVoiceCenter),
                        fit: BoxFit.fill),
                  ),
                  child: Image.asset(RImg.iconWechatVoiceGifCenter,
                      width: 100, height: 50),
                ),
              ),
            // 取消态：icon_wechat_voice_close 83x89 左侧 marginLeft27
            if (_cancelVoice)
              Positioned(
                left: 27,
                bottom: 300,
                child: Container(
                  width: 83,
                  height: 89,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                        image: AssetImage(RImg.iconWechatVoiceClose),
                        fit: BoxFit.fill),
                  ),
                  child: Image.asset(RImg.iconWechatVoiceGifClose,
                      width: 100, height: 50),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _sendText() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    _input.clear();
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.text,
      text: t,
    ));
  }

  void _insertMessage(ChatMessage m, {String? senderId}) {
    final store = WxChatStore.instance;
    final s = store.sessionOf(widget.session.id);
    // 默认发送者跟随当前角色（原 changeSendUser：切换后新消息以对方发出）；
    // 群聊以选中的群成员身份发出，而不是以「整个群」发出
    final actualSender = senderId ??
        (_peerRole
            ? (_isGroup
                ? (_groupSenderId ?? widget.session.contactId)
                : widget.session.contactId)
            : WxData.self.id);
    final isSelf = actualSender == WxData.self.id;
    // 原版发送消息：与上一条时间条间隔超过 5 分钟时自动插入当前时间条
    if (m.type != MsgType.timeTip && m.type != MsgType.system) {
      DateTime? lastTip;
      for (final x in store.messagesOf(widget.session.id).reversed) {
        if (x.type == MsgType.timeTip) {
          lastTip = _parseWxTimeText(x.text);
          break;
        }
      }
      final now = DateTime.now();
      if (lastTip == null || now.difference(lastTip).inMinutes >= 5) {
        store.addMessage(
            widget.session.id,
            ChatMessage(
              id: 'local_time_${_seq++}',
              type: MsgType.timeTip,
              text: _weChatTimeFormat2(now),
            ));
      }
    }
    // 对标原 WechatDetailActivity：被对方删除(IS_DELETE_FRIEND)/拉黑(IS_UNFRIEND)时，
    // 本人发出的消息（postType != 8）插入后标记 IS_FAILED=1（气泡侧红色感叹号）
    final blocked = isSelf &&
        m.type != MsgType.system &&
        m.type != MsgType.timeTip &&
        ((s?.deleteFriend ?? false) || (s?.unfriend ?? false));
    store.addMessage(widget.session.id, m.copyWith(
      id: 'local_${_seq++}',
      senderId: actualSender,
      sendFailed: blocked || m.sendFailed,
    ));
    if (blocked) _insertFriendStateTip();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
  }

  /// 对标原 updateGroupMsg 分支（postType != 8 且发送人为本人）：
  /// 删除优先 → 「{name}开启了朋友验证…」+蓝色「发送朋友验证」(#566B95)；
  /// 否则拉黑 → 「消息已发出，但被对方拒收了。」
  void _insertFriendStateTip() {
    final s = WxChatStore.instance.sessionOf(widget.session.id);
    if (s == null) return;
    final String text;
    if (s.deleteFriend) {
      final name =
          WxChatStore.instance.contactOf(widget.session.contactId).displayName;
      text =
          "$name开启了朋友验证，你还不是他（她）朋友。请先发送朋友验证请求，对方通过后才能聊天。<font color='#566B95'>发送朋友验证</font>";
    } else {
      text = '消息已发出，但被对方拒收了。';
    }
    WxChatStore.instance.addMessage(widget.session.id, ChatMessage(
      id: '',
      type: MsgType.system,
      text: text,
    ));
  }

  /// 收款/退还后插入对侧镜像转账气泡（原 a2 新建消息 insert+addNewMsg）：
  /// 与原消息同金额，仅发送者为对侧，使两条气泡并存；
  /// 收款镜像 collected+duration=1，退还镜像 returned（READ_STATE=2）。
  ///
  /// duration 语义（转账气泡文案用）：duration==1 表示这笔转账「由我发起」，
  /// 从而发起方气泡显「已被接收」、接收方气泡显「已收款」（退还时同理）。
  /// 对方发起的转账收款，两侧都要传 0，否则文案会左右颠倒。
  void _insertTransferMirror(String senderId, String amount,
      {TransferState transState = TransferState.collected,
      int? duration}) {
    WxChatStore.instance.addMessage(
      widget.session.id,
      ChatMessage(
        id: 'local_trans_mirror_${DateTime.now().millisecondsSinceEpoch}_${_seq++}',
        senderId: senderId,
        type: MsgType.transfer,
        amount: amount,
        transState: transState,
        duration: duration ?? (transState == TransferState.collected ? 1 : 0),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        // 与顶部导航栏同色 #EAEAEA，聊天区背景无色差
        backgroundColor: C.wxTopBar,
        resizeToAvoidBottomInset: true,
        body: ListenableBuilder(
          listenable: WxChatStore.instance,
          builder: (context, _) {
            final fresh = WxChatStore.instance.sessionOf(widget.session.id) ?? widget.session;
            // 投诉提示开关从关→开时，重置手动关闭状态，使提示条立即出现
            if (fresh.showComplaint && !_lastShowComplaint) {
              _complaintDismissed = false;
            }
            _lastShowComplaint = fresh.showComplaint;
            return Stack(
        children: [
          Column(
        children: [
          _navBar(fresh),
          // 消息区背景：会话 CHAT_BACKGROUND 优先，空回落全局背景，centerCrop 铺满
          Expanded(
            child: Stack(
              children: [
                if (fresh.chatBackground.isNotEmpty)
                  Positioned.fill(
                    child: Image.file(File(fresh.chatBackground), fit: BoxFit.cover),
                  ),
                Positioned.fill(child: _messageList()),
              ],
            ),
          ),
          // 输入栏 + 手势条/导航条区域同一容器同色，彻底消除底部色差
          Container(
            color: C.wxInputBg,
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom +
                    (Platform.isIOS ? 8.5 : 0)),
            child: _inputBar(),
          ),
          if (_panel == _Panel.emoji) _emojiPanel(),
          if (_panel == _Panel.more) _morePanel(),
        ],
            ),
          _recordingOverlay(),
        ],
            );
          },
        ),
      ),
    );
  }

  // ---------------- 导航栏 ----------------
  /// 对标 WechatDetailActivity L3996-4002：chatType=1 群聊标题=群名(人数)，
  /// SHOW_MEMBER_NUM>0 用显示人数，否则用真实成员数
  String _chatTitle() {
    if (widget.session.chatType == ChatType.group) {
      final show = widget.session.showMemberNum;
      final n = show > 0 ? show : _peer.memberIds.length;
      return '${_peer.displayName}($n)';
    }
    return _peer.displayName;
  }

  /// 点击聊天标题弹出的底部菜单（原版 10 项 + 取消，白底黑字、分组灰缝）
  void _showChatTitleMenu() {
    HapticFeedback.selectionClick();
    final actions = <(String, VoidCallback)>[
      (
        '好友资料',
        () => Navigator.of(context).push(AppPageRoute(
              builder: (_) => WxFriendProfilePage(contact: _peer),
            ))
      ),
      ('消息互换', _startSwapMode),
      ('切换发送人', _toggleRole),
      ('好友自动回复', _openAutoReplyDialog),
      ('修改时间', _openChatTimeEditor),
      ('系统消息', _openSystemMessage),
      ('调节字体大小', _openFontSizeSheet),
      ('排序聊天内容', _openSortMessages),
      ('所有时间记录往前推移', () => _shiftAllTimes(const Duration(days: -1))),
      ('所有时间记录往后推移', () => _shiftAllTimes(const Duration(days: 1))),
    ];
    showAppDialog<void>(
      context: context,
      barrierColor: const Color(0x80000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(10)),
          child: Container(
            color: dc(0xFFEDEDED),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: dcCard,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Navigator.pop(ctx);
                            actions[i].$2();
                          },
                          child: Container(
                            width: double.infinity,
                            height: 56,
                            alignment: Alignment.center,
                            child: Text(actions[i].$1,
                                style: TextStyle(
                                    fontSize: 19,
                                    color: dc(0xFF191919),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                        if (i != actions.length - 1)
                          Container(
                            height: 0.5,
                            margin: const EdgeInsets.only(left: 12),
                            color: dc(0xFFE5E5E5),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    color: dcCard,
                    alignment: Alignment.center,
                    child: Text('取消',
                        style: TextStyle(
                            fontSize: 19,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startSwapMode() {
    setState(() {
      _swapMode = true;
      _swapSource = null;
      _panel = _Panel.none;
    });
    _toast('请点击要互换的两条消息');
  }

  Future<void> _openAutoReplyDialog() async {
    final v = await showWxEditTextDialog(
      context,
      title: '好友自动回复',
      initial: _autoReply,
      hint: '请输入自动回复内容',
    );
    if (v == null || !mounted) return;
    setState(() => _autoReply = v.trim());
    _toast(_autoReply.isEmpty ? '已关闭好友自动回复' : '已设置好友自动回复');
  }

  void _openChatTimeEditor() {
    final list = WxChatStore.instance.messagesOf(widget.session.id);
    ChatMessage? target;
    for (final m in list.reversed) {
      if (m.type == MsgType.timeTip) {
        target = m;
        break;
      }
    }
    if (target == null) {
      for (final m in list.reversed) {
        if (m.transTime != null) {
          target = m;
          break;
        }
      }
    }
    if (target == null) {
      _toast('暂无可修改的时间记录');
      return;
    }
    final msg = target;
    showWxTimeSelect(context, title: '修改时间', onSelected: (dt) {
      if (msg.type == MsgType.timeTip) {
        WxChatStore.instance.updateMessage(widget.session.id, msg.id,
            msg.copyWith(text: _weChatTimeFormat2(dt)));
      } else {
        WxChatStore.instance
            .updateMessage(widget.session.id, msg.id, msg.copyWith(transTime: dt));
      }
      _toast('修改时间成功');
    });
  }

  /// 点击聊天时间条 → 原版「修改时间」底部弹层（中文时间/删除此时间/
  /// 所有时间记录往前推移/所有时间记录往后推移/排序聊天内容/取消）
  void _showTimeTipSheet(ChatMessage m) {
    HapticFeedback.selectionClick();
    final sid = widget.session.id;
    Widget row(String label, VoidCallback onTap, {bool last = false}) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              height: 49.7,
              child: Center(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w500,
                        color: dc(0xFF111111),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          if (!last)
            Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: dc(0xFFEEEEEE)),
        ],
      );
    }

    showAppDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Text('修改时间',
                      style: TextStyle(
                          fontSize: 18,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 14),
                  child: Text('推荐使用这个，修改快速便捷',
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.2,
                          color: dc(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ),
                row('中文时间', () {
                  Navigator.pop(ctx);
                  showWxTimeSelect(context, title: '修改时间', onSelected: (dt) {
                    WxChatStore.instance.updateMessage(
                        sid, m.id, m.copyWith(text: _weChatTimeFormat2(dt)));
                    _toast('修改时间成功');
                  });
                }),
                row('删除此时间', () {
                  Navigator.pop(ctx);
                  WxChatStore.instance.deleteMessage(sid, m.id);
                  _toast('已删除此时间');
                }),
                row('所有时间记录往前推移', () {
                  Navigator.pop(ctx);
                  _shiftAllTimes(const Duration(days: -1));
                }),
                row('所有时间记录往后推移', () {
                  Navigator.pop(ctx);
                  _shiftAllTimes(const Duration(days: 1));
                }),
                row('排序聊天内容', () {
                  Navigator.pop(ctx);
                  _openSortMessages();
                }, last: true),
                Container(height: 8, color: dc(0xFFEDEDED)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    alignment: Alignment.center,
                    child: Text('取消',
                        style: TextStyle(
                            fontSize: 18.5,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openFontSizeSheet() {
    double v = FontScaleStore.instance.value;
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: StatefulBuilder(
          builder: (ctx, setSt) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('调节字体大小',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF191919),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('A',
                        style: TextStyle(
                            fontSize: 14,
                            color: dc(0xFF666666),
                            fontFamily: 'SourceHanSans')),
                    Expanded(
                      child: Slider(
                        value: v,
                        min: FontScaleStore.min,
                        max: FontScaleStore.max,
                        divisions: 6,
                        activeColor: const Color(0xFF07C160),
                        onChanged: (x) {
                          setSt(() => v = x);
                          FontScaleStore.instance.setScale(x);
                        },
                      ),
                    ),
                    Text('A',
                        style: TextStyle(
                            fontSize: 22,
                            color: dc(0xFF666666),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('完成',
                        style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF07C160),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _msgSummary(ChatMessage m) {
    switch (m.type) {
      case MsgType.text:
        return m.text.replaceAll(RegExp(r'<[^>]+>'), '');
      case MsgType.transfer:
        return '[转账] ¥${m.amount}';
      case MsgType.redPacket:
        return '[红包] ${m.redPacketGreeting ?? '恭喜发财，大吉大利'}';
      case MsgType.image:
        return '[图片]';
      case MsgType.voice:
        return '[语音] ${m.voiceSeconds}"';
      case MsgType.location:
        return '[位置] ${m.locationName ?? ''}';
      case MsgType.timeTip:
        return '[时间] ${m.text}';
      case MsgType.system:
        return '[系统] ${m.text.replaceAll(RegExp(r'<[^>]+>'), '')}';
      default:
        return '[${m.type.name}]';
    }
  }

  void _openSortMessages() {
    final sid = widget.session.id;
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: SizedBox(
          height: 460,
          child: StatefulBuilder(
            builder: (ctx, setSt) {
              final msgs = WxChatStore.instance.messagesOf(sid);
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text('排序聊天内容（拖动调整顺序）',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                  Expanded(
                    child: ReorderableListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: msgs.length,
                      onReorder: (o, n) {
                        WxChatStore.instance.reorderMessages(sid, o, n);
                        setSt(() {});
                      },
                      itemBuilder: (_, i) {
                        final m = msgs[i];
                        return Container(
                          key: ValueKey(m.id),
                          height: 44,
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                  color: dc(0xFFEEEEEE), width: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(_msgSummary(m),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: dc(0xFF333333),
                                        fontFamily: 'SourceHanSans')),
                              ),
                              Icon(Icons.drag_handle,
                                  size: 20, color: dc(0xFF999999)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _toast('排序已保存');
                    },
                    child: const Text('完成',
                        style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF07C160),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  DateTime? _parseWxTimeText(String text) {
    final now = DateTime.now();
    RegExpMatch? m;
    m = RegExp(r'^(\d{4})年(\d{1,2})月(\d{1,2})日 (\d{1,2}):(\d{2})$')
        .firstMatch(text);
    if (m != null) {
      return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!),
          int.parse(m[4]!), int.parse(m[5]!));
    }
    m = RegExp(r'^(\d{1,2})月(\d{1,2})日 (\d{1,2}):(\d{2})$').firstMatch(text);
    if (m != null) {
      return DateTime(now.year, int.parse(m[1]!), int.parse(m[2]!),
          int.parse(m[3]!), int.parse(m[4]!));
    }
    m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text);
    if (m != null) {
      return DateTime(now.year, now.month, now.day, int.parse(m[1]!),
          int.parse(m[2]!));
    }
    m = RegExp(r'^昨天 (\d{1,2}):(\d{2})$').firstMatch(text);
    if (m != null) {
      final d = now.subtract(const Duration(days: 1));
      return DateTime(
          d.year, d.month, d.day, int.parse(m[1]!), int.parse(m[2]!));
    }
    m = RegExp(r'^周[一二三四五六日] (\d{1,2}):(\d{2})$').firstMatch(text);
    if (m != null) {
      return DateTime(now.year, now.month, now.day, int.parse(m[1]!),
          int.parse(m[2]!));
    }
    return null;
  }

  void _shiftAllTimes(Duration delta) {
    final sid = widget.session.id;
    final list = [...WxChatStore.instance.messagesOf(sid)];
    var n = 0;
    for (final m in list) {
      if (m.type == MsgType.timeTip) {
        final dt = _parseWxTimeText(m.text);
        if (dt != null) {
          WxChatStore.instance.updateMessage(sid, m.id,
              m.copyWith(text: _weChatTimeFormat2(dt.add(delta))));
          n++;
        }
      } else if (m.transTime != null) {
        WxChatStore.instance.updateMessage(
            sid, m.id, m.copyWith(transTime: m.transTime!.add(delta)));
        n++;
      }
    }
    _toast(n > 0 ? '已推移 $n 条时间记录' : '暂无时间记录');
  }

  Widget _navBar(ChatSession session) {
    return Container(
      decoration: const BoxDecoration(
        color: C.wxTopBar,
        border: Border(
          bottom: BorderSide(color: C.wxLineE6, width: 0.4),
        ),
      ),
      child: Column(
        children: [
          StatusBarSpacer(color: C.wxTopBar),
          SizedBox(
            height: 40,
            child: Stack(
              children: [
                Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    // 原版：点击顶部名字弹出聊天功能菜单（好友资料/消息互换/切换发送人…）
                    onTap: _showChatTitleMenu,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 70),
                      child: Text(
                        _chatTitle(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w500,
                          color: C.wxNavTitle,
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: ['SourceHanSans'],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 6.7,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 30,
                        height: 35,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9.5, vertical: 7),
                        child: Image.asset(da(RImg.icBack),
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
                    onTap: _openDetailSetting,
                    child: Container(
                      width: 44,
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          3,
                          (_) => Container(
                            width: 3.67,
                            height: 3.67,
                            margin: const EdgeInsets.symmetric(horizontal: 0.94),
                            decoration: const BoxDecoration(
                                color: Color(0xFF1A1A1A),
                                shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (session.showComplaint && !_complaintDismissed)
            _complaintBanner(),
        ],
      ),
    );
  }

  /// 投诉提示条：对标截图——浅红底 + 红色感叹号图标 +
  /// 「请仔细核实对方身份，保护自身财产安全。」+ 「投诉」按钮 + × 关闭
  Widget _complaintBanner() {
    return Container(
      color: const Color(0xFFFEF0F0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // 红色感叹号圆圈图标
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: Color(0xFFFA5151),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text('!',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('请仔细核实对方身份，保护自身财产安全。',
                style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFBB1A1A),
                    fontFamily: 'SourceHanSans')),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '投诉已提交'),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text('投诉',
                  style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF576B95),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _complaintDismissed = true),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.close,
                  size: 16, color: Color(0xFFBB1A1A)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 消息列表 ----------------
  Widget _messageList() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        _focus.unfocus();
        if (_panel != _Panel.none) setState(() => _panel = _Panel.none);
      },
      child: ListenableBuilder(
        listenable: WxChatStore.instance,
        builder: (context, _) {
          final messages = WxChatStore.instance.messagesOf(widget.session.id);
          return ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            itemCount: messages.length + (_showRoleBar ? 1 : 0),
            itemBuilder: (_, i) {
              // 黄条（tv_curr_role）：切到对方角色时置顶显示，点击切回自己
              if (_showRoleBar && i == 0) return _roleBar();
              final m = messages[i - (_showRoleBar ? 1 : 0)];
              if (m.type == MsgType.timeTip) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showTimeTipSheet(m),
                  child: ChatTimeTip(m.text),
                );
              }
              if (m.type == MsgType.system) {
                return ChatSystemTip(m.text);
              }
              final isSelf = m.senderId == WxData.self.id;
              final sender = WxChatStore.instance.contactOf(m.senderId ?? 'me');
              final item = WxMessageItem(
                msg: m,
                isSelf: isSelf,
                isGroup: _isGroup,
                senderName: sender.displayName,
                // 自己气泡头像取「我」的资料头像（原 currUser 头像）
                avatar: isSelf ? WxProfileStore.instance.avatar : sender.avatar,
                // 点对方消息头像 → 好友主页（对标参考图：聊天页头像点击进入个人资料页）
                onAvatarTap: isSelf
                    ? null
                    : () => Navigator.of(context).push(AppPageRoute(
                          builder: (_) => WxFriendProfilePage(contact: sender),
                        )),
                onTap: () => _onMessageTap(m),
                onLongPress: () => _onMessageLongPress(m),
                // 正在播放的语音 → 气泡图标切原版播放动画 GIF（对标 jy0.P）
                isPlaying: m.type == MsgType.voice && _playingVoiceId == m.id,
              );
              // 「字体大小」设置只作用于纯文本消息气泡：红包卡/转账卡/语音等不受影响
              if (m.type != MsgType.text) return item;
              return ListenableBuilder(
                listenable: FontScaleStore.instance,
                builder: (_, __) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      textScaler:
                          TextScaler.linear(FontScaleStore.instance.value)),
                  child: item,
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 黄条 tv_curr_role：当前角色为对方时显示，点击切回自己
  Widget _roleBar() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _roleTimer?.cancel();
        setState(() {
          _peerRole = false;
          _groupSenderId = null;
          _showRoleBar = false;
        });
      },
      child: Container(
        width: double.infinity,
        color: const Color(0xFFFFDA43),
        padding: const EdgeInsets.all(5),
        child: Text('当前的角色是"${_roleName}"，点击切换回自己。',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 15,
                color: Colors.white,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  /// 黄条里的角色名：单聊=对方展示名；群聊=选中的群成员展示名
  String get _roleName {
    if (_isGroup && _groupSenderId != null) {
      return WxChatStore.instance.contactOf(_groupSenderId!).displayName;
    }
    return _peer.displayName;
  }

  // ---------------- 长按消息：复制/修改文本/切换角色/切换转账状态/修改时间/删除 ----------------
  void _onMessageLongPress(ChatMessage m) {
    HapticFeedback.mediumImpact();
    final canEditText = m.type == MsgType.text;
    final canEditAmount =
        m.type == MsgType.transfer || m.type == MsgType.redPacket;
    final isTransfer = m.type == MsgType.transfer;
    final canEditTime = m.type == MsgType.timeTip ||
        m.type == MsgType.transfer ||
        m.type == MsgType.redPacket;
    showAppSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canEditText)
              _menuItem('复制', () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(text: m.text));
                _toast('已复制');
              }),
            if (canEditText || canEditAmount)
              _menuItem('修改文本', () {
                Navigator.pop(ctx);
                _editMessage(m);
              }),
            _menuItem('切换角色', () {
              Navigator.pop(ctx);
              _switchRole(m);
            }),
            if (isTransfer)
              _menuItem('切换转账状态', () {
                Navigator.pop(ctx);
                _showTransferStateMenu(m);
              }),
            if (canEditTime)
              _menuItem('修改时间', () {
                Navigator.pop(ctx);
                _editMessageTime(m);
              }),
            if (m.type == MsgType.videoCall)
              _menuItem('通话状态', () {
                Navigator.pop(ctx);
                _showCallStateMenu(m);
              }),
            _menuItem('发送失败', () {
              Navigator.pop(ctx);
              _toggleSendFailed(m);
            }),
            _menuItem('删除', () {
              Navigator.pop(ctx);
              WxChatStore.instance.deleteMessage(widget.session.id, m.id);
            }),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 17,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
        ),
      ),
    );
  }

  Future<void> _editMessage(ChatMessage m) async {
    final isAmount =
        m.type == MsgType.transfer || m.type == MsgType.redPacket;
    final v = await showWxEditTextDialog(
      context,
      title: isAmount ? '金额' : '内容',
      initial: isAmount ? m.amount : m.text,
      hint: isAmount ? '请输入金额' : '请输入内容',
    );
    if (v == null || v.trim().isEmpty) return;
    if (isAmount) {
      WxChatStore.instance
          .updateMessage(widget.session.id, m.id, m.copyWith(amount: v.trim()));
    } else {
      WxChatStore.instance
          .updateMessage(widget.session.id, m.id, m.copyWith(text: v.trim()));
    }
  }

  /// 「切换角色」：单聊在「我」与「对方」之间切换发送者（原 menuChangeUser）；
  /// 群聊弹群成员选择器，可切换为群内任意成员（含自己）。
  /// 红包/转账：切到对方身份时重置为未领取，使新接收方可领取。
  void _switchRole(ChatMessage m) {
    if (_isGroup) {
      _showGroupSenderPicker(m);
      return;
    }
    final peerId = widget.session.contactId;
    final newSenderId =
        m.senderId == WxData.self.id ? peerId : WxData.self.id;
    var copy = m.copyWith(senderId: newSenderId);
    // 切给对方：重置红包/转账状态为未领取，使其可领取
    if (newSenderId != WxData.self.id) {
      if (m.type == MsgType.redPacket) {
        copy = copy.copyWith(redState: RedPacketState.unopened);
      } else if (m.type == MsgType.transfer) {
        copy = copy.copyWith(transState: TransferState.uncollected);
      }
    }
    WxChatStore.instance.updateMessage(widget.session.id, m.id, copy);
  }

  /// 群聊发送者选择器：列出自己 + 群内全部成员
  void _showGroupSenderPicker(ChatMessage m) {
    final group = WxChatStore.instance.contactOf(widget.session.contactId);
    final members = <Contact>[
      WxData.self,
      for (final id in group.memberIds) WxChatStore.instance.contactOf(id),
    ];
    showAppSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(10),
        constraints: const BoxConstraints(maxHeight: 380),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: members.length,
          itemBuilder: (_, i) {
            final c = members[i];
            final selected = m.senderId == c.id;
            return InkWell(
              onTap: () {
                Navigator.pop(ctx);
                var gcopy = m.copyWith(senderId: c.id);
                if (c.id != WxData.self.id) {
                  if (m.type == MsgType.redPacket) {
                    gcopy = gcopy.copyWith(redState: RedPacketState.unopened);
                  } else if (m.type == MsgType.transfer) {
                    gcopy = gcopy.copyWith(transState: TransferState.uncollected);
                  }
                }
                WxChatStore.instance
                    .updateMessage(widget.session.id, m.id, gcopy);
              },
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: avatarImage(c.avatar, width: 32, height: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        c.id == WxData.self.id ? '我' : c.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans'),
                      ),
                    ),
                    if (selected)
                      const Icon(Icons.check, color: Color(0xFF07C160), size: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// 「切换转账状态」（对标 showTransferStateDialog + changeTransferState）
  /// 绿色标题「切换转账状态」，当前状态带「✓ 」选中标记。
  /// 切换时联动维护紧随原消息的对侧结果气泡（createTransferResultMessage）。
  void _showTransferStateMenu(ChatMessage m) {
    HapticFeedback.selectionClick();
    const states = [
      TransferState.uncollected,
      TransferState.collected,
      TransferState.expired,
      TransferState.returned,
    ];
    showWxModernMenu(
      context,
      title: '切换转账状态',
      items: const ['未领取', '已领取', '已过期', '已退还'],
      selectedIndex: states.indexOf(m.transState),
      onSelected: (i) => _changeTransferState(m, states[i]),
    );
  }

  /// 对标 changeTransferState → s1.run：
  /// 1) 更新原消息 READ_STATE；
  /// 2) 非未领取态维护一条对侧结果气泡（linkMsgId 关联、senderId 交换、sort 紧随，
  ///    readState 同步），切回未领取时删除；
  /// 3) 已过期额外插入「时间条 + 系统通知」（createExpiredMessagePair），
  ///    离开过期态时一并删除。
  void _changeTransferState(ChatMessage m, TransferState state) {
    final store = WxChatStore.instance;
    final sid = widget.session.id;
    // duration==1 表示「由我发起」，仅影响已收款两侧文案；其余态为 0
    final dur = state == TransferState.collected
        ? (m.senderId == WxData.self.id ? 1 : 0)
        : 0;
    store.updateMessage(sid, m.id,
        m.copyWith(transState: state, duration: dur));

    final resultId = 'local_trans_result_${m.id}';
    final timeId = '${resultId}_time';
    final noticeId = '${resultId}_notice';

    // 切回未领取：删除全部联动消息
    if (state == TransferState.uncollected) {
      store.deleteMessage(sid, resultId);
      store.deleteMessage(sid, timeId);
      store.deleteMessage(sid, noticeId);
      return;
    }

    // 对侧发送者（findSingleTransferReceiverId）：本人发起→对方，他人发起→本人
    final String otherId;
    if (m.senderId == WxData.self.id) {
      if (widget.session.isGroup) {
        otherId = WxChatStore.instance
            .contactOf(widget.session.contactId)
            .memberIds
            .firstWhere((id) => id != WxData.self.id,
                orElse: () => widget.session.contactId);
      } else {
        otherId = widget.session.contactId;
      }
    } else {
      otherId = WxData.self.id;
    }

    final mirror = ChatMessage(
      id: resultId,
      senderId: otherId,
      type: MsgType.transfer,
      amount: m.amount,
      transState: state,
      duration: dur,
    );
    final resultExists =
        store.messagesOf(sid).any((x) => x.id == resultId);
    if (resultExists) {
      store.updateMessage(sid, resultId, mirror);
    } else {
      store.insertMessageAfter(sid, m.id, mirror);
    }

    if (state == TransferState.expired) {
      // 时间条：复用原消息上方最近一条时间条文本（resolveTransferDisplayTime
      // 查 postType=7），无则按转账时间格式化
      final list = store.messagesOf(sid);
      final idx = list.indexWhere((x) => x.id == m.id);
      String? timeText;
      if (idx >= 0) {
        for (var i = idx - 1; i >= 0; i--) {
          if (list[i].type == MsgType.timeTip) {
            timeText = list[i].text;
            break;
          }
        }
      }
      timeText ??= _weChatTimeFormat2(m.transTime ?? DateTime.now());

      if (!list.any((x) => x.id == timeId)) {
        store.insertMessageAfter(
            sid,
            resultId,
            ChatMessage(
              id: timeId,
              senderId: m.senderId,
              type: MsgType.timeTip,
              text: timeText,
            ));
      }
      if (!list.any((x) => x.id == noticeId)) {
        store.insertMessageAfter(
            sid,
            timeId,
            ChatMessage(
              id: noticeId,
              senderId: m.senderId,
              type: MsgType.system,
              text: "收款方24小时内未接收你的<font color='#576B95'>转账</font>，已过期",
            ));
      }
    } else {
      store.deleteMessage(sid, timeId);
      store.deleteMessage(sid, noticeId);
    }
  }

  /// 「修改时间」：时间条消息改显示文本；转账/红包改 transTime（账单详情联动）
  void _editMessageTime(ChatMessage m) {
    showWxTimeSelect(context, title: '发送时间', onSelected: (dt) {
      if (m.type == MsgType.timeTip) {
        WxChatStore.instance.updateMessage(
            widget.session.id, m.id, m.copyWith(text: _weChatTimeFormat2(dt)));
      } else {
        WxChatStore.instance.updateMessage(
            widget.session.id, m.id, m.copyWith(transTime: dt));
      }
    });
  }

  /// 「发送失败」：切换 IS_FAILED 标记（原 menuSendFailed）
  void _toggleSendFailed(ChatMessage m) {
    WxChatStore.instance.updateMessage(
        widget.session.id, m.id, m.copyWith(sendFailed: !m.sendFailed));
  }

  /// 通话状态切换（原 m0.onClick：BottomMenuDialog 7 项 → 更新 MSG_CONTENT）
  void _showCallStateMenu(ChatMessage m) {
    HapticFeedback.selectionClick();
    showWxBottomMenu(
      context,
      items: const [
        '已接听',
        '已取消',
        '已拒绝',
        '对方已取消',
        '对方忙线中',
        '对方已拒绝',
        '对方无应答',
      ],
      onSelected: (i) {
        const states = [
          '已接听',
          '已取消',
          '已拒绝',
          '对方已取消',
          '对方忙线中',
          '对方已拒绝',
          '对方无应答',
        ];
        WxChatStore.instance.updateMessage(
          widget.session.id,
          m.id,
          m.copyWith(callSuffix: states[i]),
        );
      },
    );
  }

  /// 原版星图：点击自己发出的红包/转账气泡 → 底部修改面板
  /// （白底黑字 19sp 粗体行 + 顶部灰色提示行 + ×；取消行上方 8dp 灰条）
  void _showBubbleModifySheet({
    required String hint,
    required List<(String, VoidCallback)> actions,
  }) {
    HapticFeedback.selectionClick();
    showAppDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 提示行：14sp #888888 + 右侧 ×
                SizedBox(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(hint,
                          style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF888888),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(width: 8),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: const Icon(Icons.close,
                            size: 16, color: Color(0xFF888888)),
                      ),
                    ],
                  ),
                ),
                for (final a in actions)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Navigator.pop(ctx);
                      a.$2();
                    },
                    child: Container(
                      width: double.infinity,
                      height: 46,
                      alignment: Alignment.center,
                      child: Text(a.$1,
                          style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                Container(height: 8, color: const Color(0xFFEDEDED)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    alignment: Alignment.center,
                    child: const Text('取消',
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 自己发的红包：修改展示状态（原版实测菜单）
  void _showRedPacketActionSheet(ChatMessage m) {
    final isSelf = m.senderId == WxData.self.id;
    final sender = WxChatStore.instance.contactOf(m.senderId ?? '');
    final fromName = isSelf ? WxProfileStore.instance.name : sender.displayName;
    final fromAvatar = isSelf ? WxProfileStore.instance.avatar : sender.avatar;
    _showBubbleModifySheet(
      hint: '可修改已发送红包的展示状态',
      actions: [
        (
          '查看详情',
          () => Navigator.of(context).push(AppPageRoute(
                builder: (_) => WxRedPacketDetailPage(
                  greeting: m.redPacketGreeting ?? '恭喜发财，大吉大利',
                  amount: m.amount,
                  fromName: fromName,
                  fromAvatar: fromAvatar,
                ),
              ))
        ),
        (
          '待领取',
          () => WxChatStore.instance.updateMessage(widget.session.id, m.id,
              m.copyWith(redState: RedPacketState.unopened))
        ),
        (
          '对方领取',
          () {
            WxChatStore.instance.updateMessage(widget.session.id, m.id,
                m.copyWith(redState: RedPacketState.opened));
            WxChatStore.instance.addMessage(widget.session.id, ChatMessage(
              id: '',
              type: MsgType.system,
              text: '${_peer.displayName}领取了你的红包',
            ));
            WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
          }
        ),
        (
          '设置为已过期',
          () => WxChatStore.instance.updateMessage(widget.session.id, m.id,
              m.copyWith(redState: RedPacketState.expired))
        ),
      ],
    );
  }

  /// 自己发的转账：修改状态（原版实测菜单）
  void _showTransferActionSheet(ChatMessage m) {
    String receiverName = _peer.displayName;
    if (_peer.memberIds.isNotEmpty) {
      for (final mid in _peer.memberIds) {
        if (mid != WxData.self.id) {
          receiverName = WxChatStore.instance.contactOf(mid).displayName;
          break;
        }
      }
    }
    void openDetail() {
      Navigator.of(context).push(AppPageRoute(
        builder: (_) => WxTransferDetailPage(
          amount: m.amount,
          fromName: receiverName,
          initCollected: m.transState == TransferState.collected,
          selfSent: true,
          state: m.transState,
          transTime: m.transTime,
        ),
      ));
    }

    _showBubbleModifySheet(
      hint: '可长按红包/转账等消息，进行修改',
      actions: [
        ('查看详情', openDetail),
        (
          '对方领取',
          () {
            if (m.transState != TransferState.uncollected) return;
            WxChatStore.instance.updateMessage(widget.session.id, m.id,
                m.copyWith(transState: TransferState.collected, duration: 1));
            _insertTransferMirror(widget.session.contactId, m.amount,
                transState: TransferState.collected, duration: 1);
          }
        ),
        (
          '对方拒收',
          () {
            WxChatStore.instance.updateMessage(widget.session.id, m.id,
                m.copyWith(transState: TransferState.returned, duration: 1));
            _insertTransferMirror(widget.session.contactId, m.amount,
                transState: TransferState.returned, duration: 1);
          }
        ),
        (
          '设置为已过期',
          () => WxChatStore.instance.updateMessage(widget.session.id, m.id,
              m.copyWith(transState: TransferState.expired, duration: 1))
        ),
      ],
    );
  }

  Future<void> _onMessageTap(ChatMessage m) async {
    HapticFeedback.selectionClick();
    if (_swapMode) {
      if (_swapSource == null) {
        setState(() => _swapSource = m);
        _toast('请选择第二条要互换的消息');
      } else if (_swapSource!.id == m.id) {
        _toast('请选择另一条消息');
      } else {
        WxChatStore.instance
            .swapMessages(widget.session.id, _swapSource!.id, m.id);
        setState(() {
          _swapMode = false;
          _swapSource = null;
        });
        _toast('消息已互换');
      }
      return;
    }
    if (m.type == MsgType.voice) {
      // 语音气泡点击 → 播放（对标 jy0.l.onClick：有在播则先取消，否则 audioPlay + 动画）
      await _onVoiceTap(m);
      return;
    }
    if (m.type == MsgType.redPacket) {
      final sender = WxChatStore.instance.contactOf(m.senderId ?? '');
      final isSelf = m.senderId == WxData.self.id;
      // 自己发的红包：头像/昵称取「我」的实时资料（原 currUser），
      // 否则取发送者联系人头像（避免一直显示 WxData.self 默认头像）
      final fromName = isSelf ? WxProfileStore.instance.name : sender.displayName;
      final fromAvatar = isSelf ? WxProfileStore.instance.avatar : sender.avatar;
      if (isSelf) {
        // 原版：自己发的红包点击 → 底部修改状态面板（查看详情/待领取/对方领取/设置为已过期）
        _showRedPacketActionSheet(m);
        return;
      }
      if (!isSelf && m.redState == RedPacketState.unopened) {
        // 对方发来且未拆：点击 → 弹拆包弹窗（对标 sz0/dialog_wechat_red_package），
        // 点开红包图时回写已领取（onImageClick）+ 零钱入账，1s 后进红包详情页
        await WxRedPacketPage.show(
          context,
          greeting: m.redPacketGreeting ?? '恭喜发财，大吉大利',
          amount: m.amount,
          fromName: fromName,
          fromAvatar: fromAvatar,
          onImageClick: () {
            WxChatStore.instance.updateMessage(widget.session.id, m.id,
                m.copyWith(redState: RedPacketState.opened));
            // 领取红包：零钱入账 + 零钱明细 + 账单收入
            WxWalletStore.instance.redPacketIn(_toCents(m.amount), fromName);
            WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
          },
        );
      } else if (isSelf && m.redState == RedPacketState.unopened) {
        // 本人发出且未拆：点击即模拟对方领取 → 插入「XX领取了你的红包」系统提示
        WxChatStore.instance.updateMessage(widget.session.id, m.id,
            m.copyWith(redState: RedPacketState.opened));
        WxChatStore.instance.addMessage(widget.session.id, ChatMessage(
          id: '',
          type: MsgType.system,
          text: '${_peer.displayName}领取了你的红包',
        ));
        WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
      } else {
        // 已拆开 / 已过期：进红包详情
        Navigator.of(context).push(AppPageRoute(
          builder: (_) => WxRedPacketDetailPage(
            greeting: m.redPacketGreeting ?? '恭喜发财，大吉大利',
            amount: m.amount,
            fromName: fromName,
            fromAvatar: fromAvatar,
          ),
        ));
      }
    } else if (m.type == MsgType.transfer &&
        m.senderId != WxData.self.id) {
      // 已过期：仅展示，不再进入收款/退还流程
      if (m.transState == TransferState.expired) return;
      final alreadyCollected = m.transState == TransferState.collected;
      if (alreadyCollected) {
        // 已收款 → 转账详情页（原 TransMoneyDetailActivity）
        Navigator.of(context).push(AppPageRoute(
          builder: (_) => WxTransferDetailPage(
            amount: m.amount,
            fromName: _peer.displayName,
            initCollected: true,
          ),
        ));
      } else {
        // 待收款/已退还：对标原 onTransMoneyClick（z1：1s loading →
        // TransMoneyDetailActivity）→ 详情页「收款/退还」操作后回写
        showAppDialog<void>(
          context: context,
          barrierDismissible: false,
          barrierColor: const Color(0x66000000),
          builder: (_) => Center(
            child: Image.asset(RImg.gifWechatLoadingPay,
                width: 122, height: 122),
          ),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (!mounted) return;
        Navigator.of(context).pop(); // 关闭 loading
        final collected = await Navigator.of(context).push<bool>(
          AppPageRoute(
            builder: (_) => WxTransferDetailPage(
              amount: m.amount,
              fromName: _peer.displayName,
            ),
          ),
        );
        if (!mounted || collected == null) return;
        if (collected) {
          // 收款（原 transType=1 → a2：READ_STATE=1 + 镜像消息 +
          // updateWallet postType13 收入）
          // 这笔转账由对方发起：两侧 duration 均为 0，使对方（发起方）气泡显
          // 「已被接收」、我方镜像气泡显「已收款」
          WxChatStore.instance.updateMessage(
              widget.session.id,
              m.id,
              m.copyWith(
                  transState: TransferState.collected, duration: 0));
          _insertTransferMirror(WxData.self.id, m.amount, duration: 0);
          // 确认收款：零钱入账 + 零钱明细 + 账单收入
          WxWalletStore.instance
              .transMoneyIn(_toCents(m.amount), _peer.displayName, _peer.avatar);
        } else {
          // 退还（原 transType=2 → a2：READ_STATE=2 + 镜像消息，不动零钱）
          WxChatStore.instance.updateMessage(widget.session.id, m.id,
              m.copyWith(transState: TransferState.returned));
          _insertTransferMirror(WxData.self.id, m.amount,
              transState: TransferState.returned);
        }
      }
    } else if (m.type == MsgType.transfer &&
        m.senderId == WxData.self.id) {
      // 原版：自己发的转账点击 → 底部修改状态面板
      // （查看详情/对方领取/对方拒收/设置为已过期）
      _showTransferActionSheet(m);
    } else if (m.type == MsgType.location) {
      // 查看位置（原点击进 LocationActivity 查看地图）
      Navigator.of(context).push(AppPageRoute(
        builder: (_) => const WxLocationWebViewPage(),
      ));
    } else if (m.type == MsgType.image && (m.image?.isNotEmpty ?? false)) {
      // 点击图片看大图（原 ShowImageActivity：全屏黑底可缩放）
      Navigator.of(context).push(AppPageRoute(
        fullscreenDialog: true,
        builder: (_) => _ImageBigView(src: m.image!),
      ));
    } else if (m.type == MsgType.text) {
      _editMessage(m);
    }
  }

  // ---------------- 输入栏 ----------------
  Widget _inputBar() {
    final canSend = _input.text.trim().isNotEmpty;
    // 输入栏高度略微抬高（43dp 输入框 + 上下 12dp），收起面板时占位「可按住 转文字」居中
    final showHint = _input.text.isEmpty && _panel == _Panel.none;
    return Container(
      color: C.wxInputBg,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(width: 13),
          GestureDetector(
            onTap: _toggleVoice,
            child: Image.asset(da(RImg.iconWechatInputbarRecord),
                width: 28, height: 28, fit: BoxFit.contain),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _voiceMode
                ? Listener(
                    onPointerDown: (e) => _startVoice(e.position),
                    onPointerMove: (e) {
                      final d = e.position - _voiceStart;
                      final cancel = d.dx < -100 && d.dy < -150;
                      if (cancel != _cancelVoice) {
                        setState(() => _cancelVoice = cancel);
                      }
                    },
                    onPointerUp: (_) => _endVoice(),
                    onPointerCancel: (_) => _endVoice(send: false),
                    child: Container(
                      height: 43,
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('按住 说话',
                          style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF1A1A1A),
                              fontFamily: 'SourceHanSans')),
                    ),
                  )
                : Container(
                    constraints: const BoxConstraints(
                        minHeight: 43, maxHeight: 132),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TextField(
                          controller: _input,
                          focusNode: _focus,
                          minLines: 1,
                          maxLines: 4,
                          textAlignVertical: TextAlignVertical.center,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF191919),
                              fontFamily: 'SourceHanSans'),
                          decoration: const InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        if (showHint)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: Text('可按住 转文字',
                                    maxLines: 1,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFFBFBFBF),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(width: 11),
          if (!canSend)
            GestureDetector(
              onTap: () => _switchPanel(_Panel.emoji),
              child: Image.asset(da(RImg.iconWechatInputbarFaces),
                  width: 28, height: 28, fit: BoxFit.contain),
            )
          else
            GestureDetector(
              onTap: _sendText,
              child: Container(
                width: 50,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.wxGreen,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('发送',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          const SizedBox(width: 13),
          if (!canSend)
            GestureDetector(
              onTap: () => _switchPanel(_Panel.more),
              child: Image.asset(da(RImg.iconWechatInputbarMore),
                  width: 30, height: 28, fit: BoxFit.contain),
            )
          else
            const SizedBox(width: 30, height: 28),
          const SizedBox(width: 13),
        ],
      ),
    );
  }

  // ---------------- 表情面板 ----------------
  /// 添加表情包（原 WechatDetailActivity.OnImageAdd：系统相包单选 → uploadFace 上传；
  /// 本项目无后端，改存本地，见 WxStickerStore）
  Future<void> _addSticker() async {
    try {
      final XFile? picked =
          await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted) return;
      WxStickerStore.instance.add(picked.path);
      setState(() {});
    } catch (_) {
      // 无相册权限等场景忽略
    }
  }

  /// 发表情包（对标 sendEmojiImage：postType 10；聊天里按屏宽 0.33 正方形显示）
  void _sendSticker(String path) {
    WxChatStore.instance.addMessage(widget.session.id, ChatMessage(
      id: 'local_${_seq++}',
      senderId: WxData.self.id,
      type: MsgType.sticker,
      image: path,
    ));
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
  }

  /// 表情面板（对标 22.apk：面板顶部 D1.M 为两个 tab 图标，
  /// 笑脸=表情键盘 C1（选中笑脸、心形置灰），心形=添加的单个表情 E1（反之））
  Widget _emojiPanel() {
    final stickerTab = _emojiTab == _EmojiTab.sticker;
    return Container(
      height: 300,
      // 对标 layout_tab_emoji_wechat.xml：面板底 #EFEFEF；
      // 上方 emoji 条 layout_wechat_detail_emoji_bar.xml 高 54dp、底 #F6F7F8
      color: dc(0xFFEFEFEF),
      child: Column(
        children: [
          // tab 条（D1.M：笑脸 / 心形各 40×40dp，紧邻无间距，垂直居中于 54dp）
          Container(
            height: 54,
            color: dc(0xFFF6F7F8),
            child: Padding(
              padding: const EdgeInsets.only(left: 18),
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _emojiTab = _EmojiTab.emoji);
                    },
                    child: Image.asset(
                        da(stickerTab
                            ? RImg.iconBottomSmilingFaceNo
                            : RImg.iconBottomSmilingFace),
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _emojiTab = _EmojiTab.sticker);
                    },
                    child: Image.asset(
                        da(stickerTab
                            ? RImg.iconBottomHeart
                            : RImg.iconBottomHeartNo),
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: stickerTab ? _stickerCollection() : _emojiGrid(),
          ),
        ],
      ),
    );
  }

  /// 表情键盘（对标 EmojiKeyBoard：8 列，emoji_wechat_cell 30×30dp、margin 5dp）
  Widget _emojiGrid() {
    const emojis = [
      '😀', '😁', '😂', '🤣', '😃', '😄', '😅', '😆',
      '😉', '😊', '😋', '😎', '😍', '😘', '🥰', '😗',
      '🤗', '🤔', '🤨', '😐', '😑', '😶', '🙄', '😏',
      '😣', '😥', '😮', '🤐', '😯', '😪', '😫', '🥱',
      '😴', '😌', '😛', '😜', '😝', '🤤', '😒', '😓',
      '😔', '😕', '🙃', '🤑', '😲', '☹️', '🙁', '😖',
      '😞', '😟', '😤', '😢', '😭', '😦', '😧', '😨',
      '😩', '🤯', '😬', '😰', '😱', '🥵', '🥶', '😳',
      '🤪', '😵', '🥴', '😠', '😡', '🤬', '😷', '🤒',
      '👍', '👎', '👌', '✌️', '🤝', '👏', '🙏', '💪',
      '❤️', '💔', '💕', '🌹', '🎉', '🎁', '💯', '🔥',
    ];
    return Padding(
      // layout_tab_emoji_wechat.xml：RecyclerView padding 15dp
      padding: const EdgeInsets.all(15),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: emojis.length,
        itemBuilder: (_, i) {
          return GestureDetector(
            onTap: () {
              _input.text = '${_input.text}${emojis[i]}';
              _input.selection =
                  TextSelection.collapsed(offset: _input.text.length);
              setState(() {});
            },
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(emojis[i], style: const TextStyle(fontSize: 26)),
            ),
          );
        },
      ),
    );
  }

  /// 添加的单个表情（对标 layout_wechat_detail_emoji_collection.xml：
  /// 标题「添加的单个表情」padding 10dp；RecyclerView 无 padding；
  /// GridLayoutManager 5 列；item_wechat_detail_sticker 80×80dp、图 60×60dp、
  /// fitCenter；第 0 项为 ic_wechat_detail_face_add_bg 添加按钮，长按删除）
  Widget _stickerCollection() {
    return ListenableBuilder(
      listenable: WxStickerStore.instance,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text('添加的单个表情',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const ClampingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5),
              itemCount: WxStickerStore.instance.items.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _addSticker,
                    child: Container(
                      width: 80,
                      height: 80,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(da(RImg.icWechatDetailFaceAddBg),
                          width: 60, height: 60, fit: BoxFit.contain),
                    ),
                  );
                }
                final path = WxStickerStore.instance.items[i - 1];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _sendSticker(path),
                  onLongPress: () => _confirmDeleteSticker(i - 1),
                  child: Container(
                    width: 80,
                    height: 80,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(10),
                    child: Image.file(File(path),
                        width: 60, height: 60, fit: BoxFit.contain),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 长按表情包：NormalDialog「是否删除当前表情」取消 / 确认
  /// （对标 WechatDetailActivity$a.OnImageDelete → deleteFaceList）
  void _confirmDeleteSticker(int index) {
    showAppDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (dialogCtx) => Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Text('是否删除当前表情',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(height: 0.5, color: dc(0xFFEEEEEE)),
            SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(dialogCtx),
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 15,
                                color: dc(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(width: 0.5, color: dc(0xFFEEEEEE)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        WxStickerStore.instance.removeAt(index);
                        Navigator.pop(dialogCtx);
                      },
                      child: Center(
                        child: Text('确认',
                            style: TextStyle(
                                fontSize: 15,
                                color: dc(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 更多面板 ----------------
  Widget _morePanel() {
    // 原版星图实测（2026-12-19）：两页各 8 项，白圆角方块 54dp + 黑色图标
    final page1 = <_MoreItem>[
      _MoreItem(RImg.wxActAlbum, '照片', _pickPhoto),
      _MoreItem(RImg.wxActCamera, '拍摄', _pickPhoto),
      _MoreItem(RImg.wxActVideoCall, '视频通话', _videoCall),
      _MoreItem(RImg.wxActLocation, '位置', _openLocation),
      _MoreItem(RImg.wxActRedPacket, '红包', _openRedPacket),
      _MoreItem(RImg.wxActGift, '礼物', _pickSendTime),
      _MoreItem(RImg.wxActTransfer, '转账', _openTransfer),
      _MoreItem(RImg.wxActVoiceInput, '语音输入', _toggleVoice),
    ];
    final page2 = <_MoreItem>[
      _MoreItem(RImg.wxActFavorite, '收藏', _openFavorites),
      _MoreItem(RImg.wxActContactCard, '个人名片', _openCard),
      _MoreItem(RImg.wxActFile, '文件', _openFile),
      _MoreItem(RImg.wxActAutoReply, '自动回复', _openAutoReplyDialog),
      _MoreItem(RImg.wxActMessageSwap, '消息互换', _startSwapMode),
      _MoreItem(RImg.wxActAddTime, '修改时间', _openChatTimeEditor),
      _MoreItem(RImg.wxActSystemMessage, '系统消息', _openSystemMessage),
      _MoreItem(RImg.wxActOtherMessage, '其他消息', _openOtherMessages,
          sub: '内含10种消息类型'),
    ];
    return Container(
      height: 237,
      color: C.wxBoardBg,
      child: Stack(
        children: [
          PageView(
            onPageChanged: (i) => setState(() => _morePage = i),
            children: [_moreGrid(page1), _moreGrid(page2)],
          ),
          // 底部两页指示点（原版实测：直径约 5.7dp，#6E6E6E / #CFCFCF）
          Positioned(
            left: 0,
            right: 0,
            bottom: 4,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 2; i++)
                  Container(
                    width: 5.7,
                    height: 5.7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _morePage == i
                          ? const Color(0xFF6E6E6E)
                          : const Color(0xFFCFCFCF),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _moreGrid(List<_MoreItem> items) {
    return Padding(
      padding: const EdgeInsets.only(top: 19, left: 26, right: 26),
      child: GridView.builder(
        padding: EdgeInsets.zero,
        itemCount: items.length,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisExtent: 101,
          crossAxisSpacing: 30.67,
          mainAxisSpacing: 0,
        ),
        itemBuilder: (_, i) {
          final it = items[i];
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: it.onTap,
            child: Column(
              children: [
                // 原版：54dp 白色圆角方块（圆角 10dp）+ 27dp 黑色图标（略下移）
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.only(top: 3),
                  child: it.iconWidget ??
                      Image.asset(it.icon,
                          width: 27, height: 27, fit: BoxFit.contain),
                ),
                const SizedBox(height: 10),
                Text(it.label,
                    style: const TextStyle(
                        fontSize: 12,
                        height: 1.0,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
                if (it.sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(it.sub!,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: const TextStyle(
                            fontSize: 8.5,
                            height: 1.0,
                            color: Color(0xFF6B7B99),
                            fontFamily: 'SourceHanSans')),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 从相册选择照片发送
  Future<void> _pickPhoto() async {
    try {
      final XFile? picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024);
      if (picked == null || !mounted) return;
      WxChatStore.instance.addMessage(widget.session.id, ChatMessage(
        id: 'local_${_seq++}',
        senderId: WxData.self.id,
        type: MsgType.image,
        image: picked.path,
      ));
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpBottom());
    } catch (_) {
      // 无相册权限等场景忽略
    }
  }

  /// 视频通话（原 onMoreItemClick "视频通话"：弹 xc2 底部菜单 → 视频通话/语音通话）
  /// 单聊：xc2 弹菜单；群聊：直接 voiceCallGroupClick
  void _videoCall() {
    HapticFeedback.selectionClick();
    showWxBottomMenu(
      context,
      items: const ['视频通话', '语音通话', '取消'],
      onSelected: (i) async {
        if (i == 2) return;
        final isVideo = i == 0;
        int duration = 0;
        if (isVideo) {
          duration = await Navigator.of(context).push<int>(AppPageRoute(
            builder: (_) => WxVideoCallPage(
              peerName: _peer.displayName,
              peerAvatar: _peer.avatar,
            ),
          )) ??
              0;
        } else {
          duration = await Navigator.of(context).push<int>(AppPageRoute(
            builder: (_) => WxVoiceCallPage(
              peerName: _peer.displayName,
              peerAvatar: _peer.avatar,
            ),
          )) ??
              0;
        }
        if (!mounted) return;
        // 对标 sendVoiceCall(callType, time)：msgContent=已接听 + duration + postType 6/4
        _insertMessage(ChatMessage(
          id: '',
          type: MsgType.videoCall,
          callIsVideo: isVideo,
          callSuffix: '已接听',
          voiceSeconds: duration,
        ));
        setState(() => _panel = _Panel.none);
      },
    );
  }

  /// 原版「更多-收藏」→ 发送收藏页（最近使用/图片与视频/链接/文件/聊天记录）
  Future<void> _openFavorites() async {
    setState(() => _panel = _Panel.none);
    final item = await Navigator.of(context).push<WxFavoriteItem>(
      AppPageRoute(builder: (_) => const WxFavoritesSendPage()),
    );
    if (item == null || !mounted) return;
    switch (item.kind) {
      case WxFavoriteKind.image:
      case WxFavoriteKind.video:
        _insertMessage(ChatMessage(
          id: '',
          type: MsgType.image,
          image: item.image,
        ));
        break;
      case WxFavoriteKind.note:
        _insertMessage(ChatMessage(
          id: '',
          type: MsgType.text,
          text: '${item.title}\n${item.desc}',
        ));
        break;
      case WxFavoriteKind.link:
        _insertMessage(ChatMessage(
          id: '',
          type: MsgType.link,
          text: item.title,
          linkTitle: item.title,
          linkDesc: item.desc,
          linkImage: item.image,
        ));
        break;
      case WxFavoriteKind.chatRecord:
        _insertMessage(ChatMessage(
          id: '',
          type: MsgType.text,
          text: '${item.title}\n${item.desc}',
        ));
        break;
    }
  }

  /// 原版「更多-其他消息」→ 选择你要发送的消息（10 种）
  void _openOtherMessages() {
    setState(() => _panel = _Panel.none);
    const items = <String>[
      '分享收藏',
      '分享小程序',
      '分享链接消息',
      '分享公众号名片',
      '分享服务号名片',
      '分享企业微信名片',
      '分享客服名片',
      '分享小店名片',
      '分享视频号名片',
      '分享视频号视频',
    ];
    showAppDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 56,
                  child: Center(
                    child: Text('选择你要发送的消息',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF444444),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
                Container(height: 0.5, color: dc(0xFFE5E5E5)),
                for (var r = 0; r < 5; r++)
                  Row(
                    children: [
                      for (var c = 0; c < 2; c++)
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              Navigator.pop(ctx);
                              _onOtherMessageSelected(items[r * 2 + c]);
                            },
                            child: Container(
                              height: 56.7,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                      color: dc(0xFFE5E5E5), width: 0.5),
                                  right: c == 0
                                      ? BorderSide(
                                          color: dc(0xFFE5E5E5), width: 0.5)
                                      : BorderSide.none,
                                ),
                              ),
                              child: Text(items[r * 2 + c],
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF111111),
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ),
                        ),
                    ],
                  ),
                Container(height: 8, color: const Color(0xFFEDEDED)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    alignment: Alignment.center,
                    child: const Text('取消',
                        style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onOtherMessageSelected(String label) {
    if (label == '分享收藏') {
      _openFavorites();
      return;
    }
    if (label == '分享链接消息') {
      _insertMessage(ChatMessage(
        id: '',
        type: MsgType.link,
        linkTitle: '新手手冲咖啡入门指南',
        linkDesc: 'example.com/coffee/guide',
        linkImage: RImg.wxFavItem2,
      ));
      return;
    }
    if (label == '分享小程序') {
      _insertMessage(ChatMessage(
        id: '',
        type: MsgType.miniApp,
        linkTitle: '星图星选',
        linkDesc: '发现更多好玩有趣的模拟功能',
      ));
      return;
    }
    if (label.contains('名片')) {
      final name = label.replaceAll('分享', '').replaceAll('名片', '');
      _insertMessage(ChatMessage(
        id: '',
        type: MsgType.businessCard,
        cardName: name,
      ));
      return;
    }
    // 视频号相关：发送文本+链接卡片模拟
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.link,
      linkTitle: label == '分享视频号视频' ? '视频号视频' : '星图视频号',
      linkDesc: '点击查看',
    ));
  }

  void _openRedPacket() {
    if (_isGroup) {
      // 群红包：对标 wei_act_create_red_packet + sendRedpacket（postType 14，
      // 完成直接发消息无支付；金额存 longitude；说明空则默认文案）
      Navigator.of(context)
          .push<WxGroupTransResult>(AppPageRoute(
        builder: (_) => WxGroupTransCreatePage(
            isTransfer: false, sessionId: widget.session.id),
      ))
          .then((r) {
        if (r == null || !mounted) return;
        _insertMessage(ChatMessage(
          id: 'local_red_${DateTime.now().millisecondsSinceEpoch}',
          senderId: r.senderId,
          type: MsgType.redPacket,
          amount: fmtTransMoney(r.amount),
          redPacketGreeting:
              r.note.isEmpty ? '恭喜发财，大吉大利' : r.note,
        ));
        setState(() => _panel = _Panel.none);
      });
      return;
    }
    final fr = WxChatStore.instance.sessionOf(widget.session.id)?.fraudRisk ?? widget.session.fraudRisk;
    Navigator.of(context)
        .push(AppPageRoute(
      builder: (_) => WxRedPacketCreatePage(fraudRisk: fr),
    ))
        .then((draft) {
      if (draft is WxRedPacketDraft) {
        _insertMessage(ChatMessage(
          id: 'local_red_${DateTime.now().millisecondsSinceEpoch}',
          type: MsgType.redPacket,
          amount: draft.amount,
          redPacketGreeting: draft.greeting,
        ));
        WxWalletStore.instance
            .redPacketOut(_toCents(draft.amount), _peer.displayName);
        // 同步生成一条微信支付凭证记录（微信支付页 / 账单）
        WxChatStore.instance.addPayMessage(WxPayMsg(
          type: 4,
          transferTime: DateTime.now(),
          money: _toCents(draft.amount).toString(),
          billTitle: '微信红包',
          payeeName: _peer.displayName,
        ));
        setState(() => _panel = _Panel.none);
      }
    });
  }

  void _openTransfer() {
    if (_isGroup) {
      // 群转账：对标 wei_act_create_red_packet(createType=2) + sendTransMoney
      // （postType 13、duration=0、说明直接存 text；完成直接发消息无支付）
      Navigator.of(context)
          .push<WxGroupTransResult>(AppPageRoute(
        builder: (_) => WxGroupTransCreatePage(
            isTransfer: true, sessionId: widget.session.id),
      ))
          .then((r) {
        if (r == null || !mounted) return;
        _insertMessage(ChatMessage(
          id: 'local_trans_${DateTime.now().millisecondsSinceEpoch}',
          senderId: r.senderId,
          type: MsgType.transfer,
          amount: fmtTransMoney(r.amount),
          text: r.note,
        ));
        setState(() => _panel = _Panel.none);
      });
      return;
    }
    final fr = WxChatStore.instance.sessionOf(widget.session.id)?.fraudRisk ?? widget.session.fraudRisk;
    Navigator.of(context)
        .push<({String amount, bool mine})>(AppPageRoute(
      builder: (_) => WxMoneyInputPage(
          peer: _peer, fraudRisk: fr),
    ))
        .then((r) {
      if (r == null) return;
      if (!mounted) return;
      // 原版 CreateTransMoneyActivity：支付成功由转账页 pushReplacement
      // 直接打开转账成功页(D) + setResult 回填本 await
      // （senderInfo 随 isMine：自己=对方发来的转账）
      if (r.mine) {
        // isMine=true（原 sendTransMoney(senderInfo=对方)）：插入好友发来的
        // 转账消息，不动钱包；点击确认收款后走 transMoneyIn 产生收入记录
        WxChatStore.instance.addMessage(widget.session.id, ChatMessage(
          id: 'local_trans_${DateTime.now().millisecondsSinceEpoch}',
          senderId: widget.session.contactId,
          type: MsgType.transfer,
          amount: r.amount,
        ));
      } else {
        _insertMessage(ChatMessage(
          id: 'local_trans_${DateTime.now().millisecondsSinceEpoch}',
          type: MsgType.transfer,
          amount: r.amount,
        ));
        WxWalletStore.instance.transMoneyOut(
            _toCents(r.amount), _peer.displayName, _peer.avatar);
        // 同步生成一条微信支付凭证记录（微信支付页 / 账单）
        WxChatStore.instance.addPayMessage(WxPayMsg(
          type: 4,
          transferTime: DateTime.now(),
          money: _toCents(r.amount).toString(),
          billTitle: '转账',
          payeeName: _peer.displayName,
        ));
      }
      setState(() => _panel = _Panel.none);
    });
  }

  /// 位置（原「位置」→ LocationActivity → sendLocation postType 11）
  Future<void> _openLocation() async {
    final r = await Navigator.of(context).push<WxLocationResult>(AppPageRoute(
      builder: (_) => const WxLocationSearchPage(),
    ));
    if (r == null || !mounted) return;
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.location,
      locationName: r.name,
      locationAddr: r.addr,
      locationLat: r.lat,
      locationLng: r.lng,
    ));
    setState(() => _panel = _Panel.none);
  }

  /// 礼物/我的收藏/发送时间（原均弹 TimeSelectDialog「发送时间」→ sendSystemTime postType 7）
  void _pickSendTime() {
    showWxTimeSelect(context, title: '发送时间', onSelected: (dt) {
      _insertMessage(ChatMessage(
        id: '',
        type: MsgType.timeTip,
        text: _weChatTimeFormat2(dt),
      ));
      setState(() => _panel = _Panel.none);
    });
  }

  /// 对标 k12.weChatTimeFormat2（24小时制）：
  /// 今天→HH:mm；昨天→昨天 HH:mm；本周→周X HH:mm；同年→M月d日 HH:mm；跨年→yyyy年M月d日 HH:mm
  String _weChatTimeFormat2(DateTime t) {
    final now = DateTime.now();
    String h2(int v) => v.toString().padLeft(2, '0');
    final hm = '${h2(t.hour)}:${h2(t.minute)}';

    final diffYear = t.year != now.year;
    final diffMonth = t.month != now.month;
    final diffDay = t.day != now.day;

    if (diffYear) return '${t.year}年${t.month}月${t.day}日 $hm';
    if (!diffMonth && !diffDay) return hm; // 今天

    final dayDiff = DateTime(now.year, now.month, now.day)
            .difference(DateTime(t.year, t.month, t.day))
            .inDays;

    if (!diffMonth && dayDiff == 1) return '昨天 $hm';

    // 周内（同月，1-6天前，且在本周内）
    final weekNames = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    // DateTime.weekday: 1=周一..7=周日
    final tWeek = t.weekday == 7 ? 8 : t.weekday; // 周日调到8以便比较
    final nowWeek = now.weekday == 7 ? 8 : now.weekday;
    if (!diffMonth && dayDiff > 0 && dayDiff <= 6 && nowWeek - tWeek > 0) {
      return '${weekNames[t.weekday - 1]} $hm';
    }

    return '${t.month}月${t.day}日 $hm';
  }

  /// 个人名片（原 → SelectAddressBookActivity type=1 → sendBusinessCard postType 9）
  Future<void> _openCard() async {
    final c = await Navigator.of(context).push<Contact>(AppPageRoute(
      builder: (_) => const WxSelectAddressBookPage(),
    ));
    if (c == null || !mounted) return;
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.businessCard,
      cardName: c.displayName,
      linkImage: c.avatar,
    ));
    setState(() => _panel = _Panel.none);
  }

  /// 消息撤回（原：当前发送人是本人 → BottomMenuDialog 两项 → sendSystemMessage postType 8）
  void _recall() {
    showWxBottomMenu(
      context,
      items: const ['你撤回了一条消息 重新编辑', '你撤回了一条消息'],
      onSelected: (i) {
        _insertMessage(ChatMessage(
          id: '',
          type: MsgType.system,
          text: i == 0
              ? "你撤回了一条消息 <font color='#566B95'>重新编辑</font>"
              : '你撤回了一条消息',
        ));
        setState(() => _panel = _Panel.none);
      },
    );
  }

  /// 发送文件（原 → WechatEditFileActivity → sendFile postType 16）
  Future<void> _openFile() async {
    final r = await Navigator.of(context).push<WxFileResult>(AppPageRoute(
      builder: (_) => const WxWechatEditFilePage(),
    ));
    if (r == null || !mounted) return;
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.file,
      fileName: r.name,
      fileSize: r.sizeLabel,
    ), senderId: r.senderIsSelf ? null : widget.session.contactId);
    setState(() => _panel = _Panel.none);
  }

  /// 系统消息（原 BottomMenuDialog [自定义系统消息, 模板系统消息]）
  void _openSystemMessage() {
    showWxBottomMenu(
      context,
      items: const ['自定义系统消息', '模板系统消息'],
      onSelected: (i) async {
        if (i == 0) {
          // 原 EditNameDialog：标题「系统消息:」hint「请输入自定义系统消息」
          final v = await showWxEditTextDialog(
            context,
            title: '系统消息',
            hint: '请输入自定义系统消息',
          );
          if (v == null || v.trim().isEmpty || !mounted) return;
          _insertMessage(ChatMessage(
            id: '',
            type: MsgType.system,
            text: v.trim(),
          ));
        } else {
          // 原跳模板系统消息页
          final msg = await Navigator.of(context).push<String>(AppPageRoute(
            builder: (_) => WxSystemMessagePage(
              chatType: _isGroup ? 1 : 0,
              peerName: _peer.displayName,
            ),
          ));
          if (msg != null && msg.isNotEmpty && mounted) {
            _insertMessage(ChatMessage(
              id: '',
              type: MsgType.system,
              text: msg,
            ));
          }
        }
        if (mounted) setState(() => _panel = _Panel.none);
      },
    );
  }

  /// 链接（原 BottomMenuDialog [发送小程序链接 linkType=3, 发送普通链接 1, 发送带app的链接 2]
  /// → CreateWechatDetailLinkActivity → sendLink）
  void _openLink() {
    showWxBottomMenu(
      context,
      items: const ['发送小程序链接', '发送普通链接', '发送带app的链接'],
      onSelected: (i) async {
        final linkType = i == 0 ? 3 : (i == 1 ? 1 : 2);
        final r = await Navigator.of(context).push<WxLinkResult>(AppPageRoute(
          builder: (_) => WxCreateWechatDetailLinkPage(linkType: linkType),
        ));
        if (r == null || !mounted) return;
        // 对标 sendLink + WechatMsgEntity 字段映射：
        // - MSG_CONTENT (text) = title (et_title 输入)
        // - MSG_CONTENT_2 (linkDesc) = desc (et_content 输入，linkType!=3 时)
        // - LINK_PIC (image) = appIcon (iv_app，linkType!=1 时)
        // - LINK_TITLE (linkTitle) = appName (et_app，linkType!=1 时)
        // - MSG_CONTENT_3 (linkImage) = linkImage (iv_image 150x150 链接预览图)
        _insertMessage(ChatMessage(
          id: '',
          type: r.linkType == 3 ? MsgType.miniApp : MsgType.link,
          text: r.title,
          linkDesc: r.desc,
          image: r.appIcon,
          linkTitle: r.appName,
          linkImage: r.linkImage,
        ));
        setState(() => _panel = _Panel.none);
      },
    );
  }

  /// 快捷转账（原 BottomMenuDialog [快捷红包发送, 快捷转账发送] → WechatRedPacketActivity）
  void _openQuickTrans() {
    showWxBottomMenu(
      context,
      items: const ['快捷红包发送', '快捷转账发送'],
      onSelected: (i) {
        if (i == 0) {
          _openRedPacket();
        } else {
          _openTransfer();
        }
      },
    );
  }

  /// 虚拟视频（原 → VirtualVideoActivity → sendVideo postType 5）
  Future<void> _openVirtualVideo() async {
    final r = await Navigator.of(context).push<WxVideoResult>(AppPageRoute(
      builder: (_) => const WxVirtualVideoPage(),
    ));
    if (r == null || !mounted) return;
    _insertMessage(ChatMessage(
      id: '',
      type: MsgType.video,
      image: r.cover,
      duration: r.seconds,
    ));
    setState(() => _panel = _Panel.none);
  }

  int _toCents(String s) {
    final v = double.tryParse(s);
    if (v == null) return 0;
    return (v * 100).round();
  }

  void _toast(String t) {
    HapticFeedback.selectionClick();
    showAppToast(context, t);
  }
}

class _MoreItem {
  final String icon;
  final String label;
  final VoidCallback onTap;
  final Widget? iconWidget;
  final String? sub;
  _MoreItem(this.icon, this.label, this.onTap, {this.iconWidget, this.sub});
}

/// 聊天图片大图查看（原 ShowImageActivity：全屏黑底 + 可缩放/拖动，点击返回）
class _ImageBigView extends StatelessWidget {
  final String src;
  const _ImageBigView({required this.src});

  @override
  Widget build(BuildContext context) {
    final image = src.startsWith('assets/')
        ? Image.asset(src, fit: BoxFit.contain)
        : Image.file(File(src), fit: BoxFit.contain);
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.maybePop(context),
          child: Center(
            child: InteractiveViewer(
              maxScale: 4.0,
              minScale: 0.5,
              child: image,
            ),
          ),
        ),
      ),
    );
  }
}

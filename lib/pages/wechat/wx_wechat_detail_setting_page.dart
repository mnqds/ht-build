import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_create_dialogs.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信「聊天详情」页（对标 wei_act_wechat_detail_setting.xml +
/// WechatDetailSettingActivity 的 6 开关 / 7 条 SQL 落库）。
///
/// 关键行为（全部来自原 Activity，未做任何自造）：
/// - `initData`：单聊时 otherUser = chatUsers 中 userId != currUser 的那位；
///   昵称回填 = nickName 为空取 userName；头像 CenterCrop + 圆角 0xa
/// - `img_local`（从相册）→ `fc1.getAlbum` → 改头像
/// - `img_net`（自动获取）→ `getRandomUsers(1)` 拉随机用户
/// - `tv_sure`（完成）→ updateInfo(head, edt_name) → update wechat_member_info
/// - 5 开关 → update wechat_chatlist 对应 IS_* 列
/// - 清空聊天内容 → delete from wechat_chat_msg where CHAT_ID=?
/// - 设置聊天背景 → update CHAT_BACKGROUND
class WxWechatDetailSettingPage extends StatefulWidget {
  const WxWechatDetailSettingPage({
    super.key,
    required this.sessionId,
    required this.contactId,
  });

  final String sessionId;
  final String contactId;

  @override
  State<WxWechatDetailSettingPage> createState() =>
      _WxWechatDetailSettingPageState();
}

class _WxWechatDetailSettingPageState
    extends State<WxWechatDetailSettingPage> {
  final _nameCtrl = TextEditingController();

  /// 本次进入后临时保留的头像，「完成」时才落库（原 updateInfo 的 head 参数）
  String? _pendingAvatar;

  @override
  void initState() {
    super.initState();
    final store = WxChatStore.instance;
    final c = store.contactOf(widget.contactId);
    // 原 initData：昵称空则取 userName，否则 nickName
    _nameCtrl.text = c.displayName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  WxChatStore get _store => WxChatStore.instance;

  Contact get _contact => _store.contactOf(widget.contactId);

  String get _avatar => _pendingAvatar ?? _contact.avatar;

  /// 「完成」→ updateInfo(head, nick)（原 g：仅非空字段落库），
  /// 成功后 toast「信息保存成功」再 finish（原 g$a）
  void _onSure() {
    if (_store.sessionOf(widget.sessionId)?.isGroup ?? false) {
      Navigator.maybePop(context);
      return;
    }
    final nick = _nameCtrl.text.trim();
    if (_pendingAvatar != null || nick.isNotEmpty) {
      _store.updateContactProfile(
        widget.contactId,
        nickName: nick.isEmpty ? null : nick,
        avatar: _pendingAvatar,
      );
    }
    showAppToast(context, '信息保存成功');
    Navigator.maybePop(context);
  }

  /// img_local：调系统相册真实选图
  Future<void> _pickFromGallery() async {
    HapticFeedback.selectionClick();
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
      );
      if (picked == null) return; // 用户取消选择
      if (!mounted) return;
      setState(() => _pendingAvatar = picked.path);
    } catch (e) {
      if (mounted) showAppToast(context, '读写存储权限被拒绝~');
    }
  }

  /// img_net：对标 getRandomUsers(1)，从晒一晒头像库+昵称库随机取；
  /// 原 observer e：随机用户 head + name 一起回填（头像预览 + 昵称输入框）
  void _randomFromNet() {
    HapticFeedback.selectionClick();
    final avatars = randomAvatars;
    final nicks = nicknames;
    final avatar = avatars[Random().nextInt(avatars.length)];
    final name = nicks.isNotEmpty
        ? nicks[Random().nextInt(nicks.length)].trim()
        : null;
    setState(() {
      _pendingAvatar = avatar;
      if (name != null) _nameCtrl.text = name;
    });
  }

  /// tv_clear_chat：NormalDialog「是否清空聊天内容」sure「清空」
  /// → 清空后 toast「清空聊天内容成功」（原 j$a）
  void _clearChat() {
    showAppDialog(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => _NormalConfirmDialog(
        message: '是否清空聊天内容',
        confirmText: '清空',
        onConfirm: () {
          _store.clearMessages(widget.sessionId);
          showAppToast(context, '清空聊天内容成功');
        },
      ),
    );
  }

  /// tv_clear_background：原 c 类 NormalDialog「是否清空聊天背景」
  /// 取消/清空 → updateBackground(null) → toast「清空背景成功」（原 i$a）
  void _clearChatBackground() {
    showAppDialog(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => _NormalConfirmDialog(
        message: '是否清空聊天背景',
        confirmText: '清空',
        onConfirm: () {
          _store.setChatBackground(widget.sessionId, '');
          showAppToast(context, '清空背景成功');
        },
      ),
    );
  }

  /// 原 b 类：相册选图 → updateBackground(path) → toast「设置背景成功」
  Future<void> _setChatBackground() async {
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1920,
      );
      if (picked == null || !mounted) return;
      _store.setChatBackground(widget.sessionId, picked.path);
      showAppToast(context, '设置背景成功');
    } catch (_) {
      if (mounted) showAppToast(context, '读写存储权限被拒绝~');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGroup =
        _store.sessionOf(widget.sessionId)?.isGroup ?? false;

    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            if (isGroup) return _groupBody();
            return _singleBody();
          },
        ),
      ),
    );
  }

  // ------------------------------ 单聊 ------------------------------

  Widget _singleBody() {
    return Column(
      children: [
        StatusBarSpacer(color: dcCard),
        _titleBar(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _avatarRow(),
                _nameEdit(),
                SizedBox(
                  height: 5,
                  child: ColoredBox(color: dc(0xFFF6F6F6)),
                ),
                _switchRow('置顶聊天', _store.sessionOf(widget.sessionId)?.pinned ?? false,
                    (v) => _store.togglePin(widget.sessionId)),
                _switchRow('消息免打扰',
                    _store.sessionOf(widget.sessionId)?.muted ?? false,
                    (v) => _store.toggleMute(widget.sessionId)),
                _switchRow(
                    '使用听筒播放',
                    _store.sessionOf(widget.sessionId)?.earpiecePlay ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(earpiecePlay: v))),
                _switchRow(
                    '显示视频动态',
                    _store.sessionOf(widget.sessionId)?.showVideo ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(showVideo: v))),
                _switchRow(
                    '被对方删除',
                    _store.sessionOf(widget.sessionId)?.deleteFriend ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(deleteFriend: v))),
                _switchRow(
                    '被对方拉黑',
                    _store.sessionOf(widget.sessionId)?.unfriend ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(unfriend: v))),
                _switchRow(
                    '欺诈风险禁止支付',
                    _store.sessionOf(widget.sessionId)?.fraudRisk ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(fraudRisk: v))),
                _switchRow(
                    '投诉提示',
                    _store.sessionOf(widget.sessionId)?.showComplaint ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(showComplaint: v))),
                SizedBox(
                  height: 5,
                  child: ColoredBox(color: dc(0xFFF6F6F6)),
                ),
                _arrowRow('设置聊天背景', _setChatBackground),
                _arrowRow('清除聊天背景', _clearChatBackground),
                _arrowRow('清空聊天内容', _clearChat),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------ 群聊 ------------------------------
  // 原 initData：otherUser == null（群聊）时把 P/R/w0/Q/v0/M 六个控件
  // 全部 setVisibility(GONE)，即 6 开关 + 头像 + 昵称整块都不显示。

  Widget _groupBody() {
    return Column(
      children: [
        StatusBarSpacer(color: dcCard),
        _titleBar(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 5),
                _switchRow('置顶聊天',
                    _store.sessionOf(widget.sessionId)?.pinned ?? false,
                    (v) => _store.togglePin(widget.sessionId)),
                _switchRow('消息免打扰',
                    _store.sessionOf(widget.sessionId)?.muted ?? false,
                    (v) => _store.toggleMute(widget.sessionId)),
                _switchRow(
                    '使用听筒播放',
                    _store.sessionOf(widget.sessionId)?.earpiecePlay ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(earpiecePlay: v))),
                _switchRow(
                    '显示视频动态',
                    _store.sessionOf(widget.sessionId)?.showVideo ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(showVideo: v))),
                _switchRow(
                    '被对方删除',
                    _store.sessionOf(widget.sessionId)?.deleteFriend ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(deleteFriend: v))),
                _switchRow(
                    '被对方拉黑',
                    _store.sessionOf(widget.sessionId)?.unfriend ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(unfriend: v))),
                _switchRow(
                    '欺诈风险禁止支付',
                    _store.sessionOf(widget.sessionId)?.fraudRisk ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(fraudRisk: v))),
                _switchRow(
                    '投诉提示',
                    _store.sessionOf(widget.sessionId)?.showComplaint ?? false,
                    (v) => _store.updateSession(widget.sessionId,
                        (s) => s.copyWith(showComplaint: v))),
                SizedBox(
                  height: 5,
                  child: ColoredBox(color: dc(0xFFF6F6F6)),
                ),
                _arrowRow('设置聊天背景', _setChatBackground),
                _arrowRow('清除聊天背景', _clearChatBackground),
                _arrowRow('清空聊天内容', _clearChat),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------ 公共组件 ------------------------------

  Widget _titleBar() {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 40,
                height: 30,
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.all(5),
                child: SecureImage.asset(da(RImg.icBack),
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('聊天详情',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF171717),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _onSure,
              child: Container(
                width: 60,
                height: 30,
                margin: const EdgeInsets.only(right: 20),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: SecureAssetImage(RImg.iconButtonBgYellow),
                    fit: BoxFit.fill,
                  ),
                ),
                child: const Text('完成',
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// img_net(40dp, padding 8, bg #fff1f1f1 圆形, marginTop 30)
  /// + img_icon(80×80, marginTop 15) + img_local(40dp, padding 5)
  Widget _avatarRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _avatarAction(
            icon: RImg.iconWechatCreateSingleNetImage,
            label: '自动获取',
            fontSize: 9,
            iconSize: 24,
            iconPadding: 8,
            onTap: _randomFromNet,
          ),
          const SizedBox(width: 12),
          // 原 Glide CenterCrop + RoundedCorners(0xa)
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: avatarImage(_avatar, width: 80, height: 80),
          ),
          const SizedBox(width: 12),
          _avatarAction(
            icon: RImg.iconWechatCreateSingleLocalImage,
            label: '从相册选择',
            fontSize: 10,
            iconSize: 30,
            iconPadding: 5,
            onTap: _pickFromGallery,
          ),
        ],
      ),
    );
  }

  Widget _avatarAction({
    required String icon,
    required String label,
    required double fontSize,
    required double iconSize,
    required double iconPadding,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            padding: EdgeInsets.all(iconPadding),
            decoration: BoxDecoration(
              color: dc(0xFFF1F1F1),
              shape: BoxShape.circle,
            ),
            child: SecureImage.asset(icon,
                width: iconSize, height: iconSize, fit: BoxFit.contain),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: fontSize,
                  color: dc(0xFF666666),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  /// edt_name：高 35dp，marginH 50，marginTop 20，
  /// bg_wechat_chat_stroke_rect_4_707070，paddingH dp_10，11sp #333333
  /// 截图显示框内为「昵称:飞花弄影」——前缀「昵称:」+ 居中值
  Widget _nameEdit() {
    return Container(
      height: 35,
      margin: const EdgeInsets.fromLTRB(50, 20, 50, 0),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070), width: 0.4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('昵称:',
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          Flexible(
            child: TextField(
              controller: _nameCtrl,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// tv_*(14sp #000000, height dp_50, marginStart 20) + sb_*(SwitchButton)
  Widget _switchRow(String text, bool value, ValueChanged<bool> onChanged) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(text,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: C.wxGreen,
              activeColor: Colors.white,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: dc(0xFFE5E5E5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }

  Widget _arrowRow(String text, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Text(text,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(right: 13),
              child: SecureImage.asset(RImg.iconArrawRight,
                  width: 6, height: 12, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }
}

/// 原 NormalDialog 骨架：白底圆角 + 取消 / 确定
class _NormalConfirmDialog extends StatelessWidget {
  const _NormalConfirmDialog({
    required this.message,
    required this.confirmText,
    required this.onConfirm,
  });

  final String message;
  final String confirmText;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Text(message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(height: 0.5, color: dc(0xFFE5E5E5)),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(width: 0.5, height: 48, color: dc(0xFFE5E5E5)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.maybePop(context);
                        onConfirm();
                      },
                      child: Center(
                        child: Text(confirmText,
                            style: const TextStyle(
                                fontSize: 17,
                                color: Color(0xFF3FB838),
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
}
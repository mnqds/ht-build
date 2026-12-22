import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/app_persist.dart';
import '../../data/zfb_data.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../wechat/wx_create_dialogs.dart';
import 'tabs/zfb_black_messages_page.dart';
import 'zfb_scale.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 支付宝「聊天详情」页（对标 zfb_act_chat_setting.xml +
/// ZfbChatSettingActivity）：
/// - initData：昵称空取 USER_NAME；头像 CenterCrop + RoundedCorners(10)；
///   vipGrade=TAG（空/非法按 "1" 大众）；三开关读 zfb_chatlist
/// - img_net（自动获取）→ getRandomUsers(1)：head + name 一起回填
/// - img_local（从相册）→ 相册选图，「完成」时才落库（updateInfo head 参数）
/// - tv_sure（完成）→ 昵称空 failToast「请输入昵称」；否则 update
///   zfb_member_info（HEAD_IMAGE/USER_NAME/REAL_NAME/PHONE/TAG）+
///   zfb_chatlist（GROUP_PIC/GROUP_NAME）→ toast「信息保存成功」+ finish
/// - 三开关 → 即时 update zfb_chatlist IS_TOP/IS_MESSAGE_IMMUNITY/IS_EARPIECE_PLAY
/// - 设置聊天背景 → 相册选图 → updateBackground(path) → toast「设置背景成功」
/// - 清除聊天背景 → NormalDialog「是否清空聊天背景」→ toast「清空背景成功」
/// - 清空聊天内容 → NormalDialog「是否清空聊天内容」→ toast「清空聊天内容成功」
/// - 会员等级 4 档：选中 #FF1978FA + bg_ali_bill_search（蓝描边），
///   未选 #FFb8b8b8 + bg_gray_circle_vip（灰描边），均白底 r10
class ZfbChatSettingPage extends StatefulWidget {
  const ZfbChatSettingPage({
    super.key,
    required this.sessionId,
    required this.contactId,
  });

  final String sessionId;
  final String contactId;

  @override
  State<ZfbChatSettingPage> createState() => _ZfbChatSettingPageState();
}

class _ZfbChatSettingPageState extends State<ZfbChatSettingPage> {
  final _nameCtrl = TextEditingController(); // edt_name（USER_NAME）
  final _realCtrl = TextEditingController(); // edt_real_name（REAL_NAME）
  final _phoneCtrl = TextEditingController(); // edt_group_account（PHONE）

  /// 本次进入后临时保留的头像，「完成」时才落库（原 updateInfo 的 head 参数）
  String? _pendingAvatar;

  /// 会员等级（原 TAG：1大众 2黄金 3铂金 4钻石）
  String _vipGrade = '1';

  late Contact _contact;

  @override
  void initState() {
    super.initState();
    _contact = _findContact();
    // 原 initData：nickName 空取 userName，否则 nickName
    _nameCtrl.text = _contact.displayName;
    _realCtrl.text = _contact.realName ?? '';
    _phoneCtrl.text = _contact.phone ?? '';
    final tag = _contact.tag;
    _vipGrade =
        (tag == '2' || tag == '3' || tag == '4') ? tag! : '1';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _realCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Contact _findContact() {
    for (final c in ZfbData.runtimeContacts) {
      if (c.id == widget.contactId) return c;
    }
    for (final c in ZfbBlackMsgStore.instance.friends) {
      if (c.id == widget.contactId) return c;
    }
    return Contact(id: widget.contactId, name: '');
  }

  ZfbBlackSession? get _session {
    for (final s in ZfbBlackMsgStore.instance.sessions) {
      if (s.id == widget.sessionId) return s;
    }
    return null;
  }

  String get _avatar => _pendingAvatar ?? _contact.avatar;

  /// tv_sure：昵称非空才落库（原 l 类 + h 类 run）
  void _onSure() {
    final nick = _nameCtrl.text;
    if (nick.isEmpty) {
      showAppToast(context, '请输入昵称');
      return;
    }
    final updated = _contact.copyWith(
      name: nick,
      avatar: _pendingAvatar,
      realName: _realCtrl.text,
      phone: _phoneCtrl.text,
      tag: _vipGrade,
    );
    // zfb_member_info 行
    final rc = ZfbData.runtimeContacts;
    for (var i = 0; i < rc.length; i++) {
      if (rc[i].id == updated.id) rc[i] = updated;
    }
    final friends = ZfbBlackMsgStore.instance.friends;
    for (var i = 0; i < friends.length; i++) {
      if (friends[i].id == updated.id) friends[i] = updated;
    }
    // zfb_chatlist GROUP_PIC / GROUP_NAME（会话内嵌联系人快照）
    for (final s in ZfbBlackMsgStore.instance.sessions) {
      if (s.contact.id == updated.id) s.contact = updated;
    }
    showAppToast(context, '信息保存成功');
    Navigator.maybePop(context);
  }

  /// img_net：getRandomUsers(1)，头像 + 昵称一起回填（原 observer f）
  void _randomFromNet() {
    final u = buildRandomUsers(1, idPrefix: 'zfb_black_cs').first;
    setState(() {
      _pendingAvatar = u.avatar;
      if (u.name.isNotEmpty) _nameCtrl.text = u.name;
    });
  }

  /// img_local：相册选图，仅暂存，「完成」落库
  Future<void> _pickFromGallery() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
      );
      if (picked == null || !mounted) return;
      setState(() => _pendingAvatar = picked.path);
    } catch (_) {
      if (mounted) showAppToast(context, '读写存储权限被拒绝~');
    }
  }

  /// tv_set_background：相册选图 → CHAT_BACKGROUND → toast「设置背景成功」
  Future<void> _setChatBackground() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1920,
      );
      if (picked == null || !mounted) return;
      ZfbData.runtimeChatBg[widget.sessionId] = picked.path;
      AppPersist.instance.saveZfbDataSoon();
      showAppToast(context, '设置背景成功');
    } catch (_) {
      if (mounted) showAppToast(context, '读写存储权限被拒绝~');
    }
  }

  /// tv_clear_background：NormalDialog「是否清空聊天背景」清空/取消
  void _clearChatBackground() {
    showAppDialog(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => _NormalConfirmDialog(
        message: '是否清空聊天背景',
        confirmText: '清空',
        onConfirm: () {
          ZfbData.runtimeChatBg.remove(widget.sessionId);
          AppPersist.instance.saveZfbDataSoon();
          showAppToast(context, '清空背景成功');
        },
      ),
    );
  }

  /// tv_clear_chat：NormalDialog「是否清空聊天内容」清空/取消
  /// → delete from zfb_chat_msg where CHAT_ID=?
  void _clearChat() {
    showAppDialog(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => _NormalConfirmDialog(
        message: '是否清空聊天内容',
        confirmText: '清空',
        onConfirm: () {
          ZfbData.runtimeMessages[widget.sessionId] = [];
          AppPersist.instance.saveZfbDataSoon();
          showAppToast(context, '清空聊天内容成功');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            child: Column(
              children: [
                const StatusBarSpacer(color: Colors.white),
                _titleBar(),
                _avatarBlock(),
                _fieldRow(50, 20, '昵称', _nameCtrl),
                _fieldRow(25, 10, '真实姓名', _realCtrl),
                _fieldRow(40, 10, '手机号', _phoneCtrl,
                    keyboardType: TextInputType.number),
                Container(
                  height: 5,
                  margin: const EdgeInsets.only(top: 10),
                  color: const Color(0xFFF6F6F6),
                ),
                _switchRow('置顶聊天', _session?.isTop ?? false, (v) {
                  final s = _session;
                  if (s == null) return;
                  setState(() => s.isTop = v);
                  ZfbBlackMsgStore.instance.sortSessions();
                  AppPersist.instance.saveZfbBlackMsgSoon();
                }),
                _switchRow('消息免打扰', _session?.isMessageImmunity ?? false,
                    (v) {
                  final s = _session;
                  if (s == null) return;
                  setState(() => s.isMessageImmunity = v);
                  AppPersist.instance.saveZfbBlackMsgSoon();
                }),
                _switchRow('使用听筒播放', _session?.isEarpiecePlay ?? false,
                    (v) {
                  final s = _session;
                  if (s == null) return;
                  setState(() => s.isEarpiecePlay = v);
                  AppPersist.instance.saveZfbBlackMsgSoon();
                }),
                Container(height: 5, color: const Color(0xFFF6F6F6)),
                _arrowRow('设置聊天背景', _setChatBackground),
                _arrowRow('清除聊天背景', _clearChatBackground),
                _arrowRow('清空聊天内容', _clearChat),
                const Padding(
                  padding: EdgeInsets.only(left: 20, top: 15),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('会员等级',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.black,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 20),
                      _gradeChip('1', '大众会员'),
                      const SizedBox(width: 8),
                      _gradeChip('2', '黄金会员'),
                      const SizedBox(width: 8),
                      _gradeChip('3', '铂金会员'),
                      const SizedBox(width: 8),
                      _gradeChip('4', '钻石会员'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// cl_title_bar 50dp：iv_back 30×30 padding5 ml10；tv_center 18sp bold #333；
  /// tv_sure 60×30 mr20 bg icon_button_bg_yellow 白字「完成」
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
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.all(5),
                child: SecureImage.asset(RImg.icBack, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('聊天详情',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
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

  /// img_net 40×40 mt30 padding8（自动获取 9sp）
  /// img_icon 80×80 mt15 居中（原 RoundedCorners(10)）
  /// img_local 40×40 mt30 padding5（从相册选择 10sp）
  Widget _avatarBlock() {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: _avatarAction(
              icon: RImg.iconWechatCreateSingleNetImage,
              label: '自动获取',
              fontSize: 9,
              iconPadding: 8,
              onTap: _randomFromNet,
            ),
          ),
          const SizedBox(width: 68),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: avatarImage(_avatar, width: 80, height: 80),
          ),
          const SizedBox(width: 68),
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: _avatarAction(
              icon: RImg.iconWechatCreateSingleLocalImage,
              label: '从相册选择',
              fontSize: 10,
              iconPadding: 5,
              onTap: _pickFromGallery,
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarAction({
    required String icon,
    required String label,
    required double fontSize,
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
            decoration: const BoxDecoration(
              color: Color(0xFFF1F1F1),
              shape: BoxShape.circle,
            ),
            child: SecureImage.asset(icon, fit: BoxFit.contain),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: fontSize,
                  color: const Color(0xFF666666),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  /// ll_name / ll_real_name / ll_account：33dp 高，label + mr5 +
  /// edt（bg_wechat_chat_stroke_rect_4_707070，11sp #333，mr7）
  Widget _fieldRow(double leftMargin, double topMargin, String label,
      TextEditingController ctrl,
      {TextInputType? keyboardType}) {
    return Container(
      height: 33,
      margin:
          EdgeInsets.only(left: leftMargin, right: 50, top: topMargin),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          Expanded(
            child: Container(
              height: 33,
              margin: const EdgeInsets.only(right: 7),
              decoration: BoxDecoration(
                border:
                    Border.all(color: const Color(0xFF707070), width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: ctrl,
                keyboardType: keyboardType,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans'),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// tv_* 50dp pl20 14sp + sb_*（SwitchButton 40×23 mr15，即时落库）
  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 20),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: const Color(0xFF283149),
              inactiveTrackColor: const Color(0xFFDDDDDD),
              activeColor: Colors.white,
              inactiveThumbColor: Colors.white,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  /// tv_* 50dp pl20 14sp + icon_arraw_right 15×15 mr13
  Widget _arrowRow(String label, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 20),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black,
                      fontFamily: 'SourceHanSans')),
            ),
            SecureImage.asset(RImg.iconArrawRight,
                width: 15, height: 15, fit: BoxFit.contain),
            const SizedBox(width: 13),
          ],
        ),
      ),
    );
  }

  /// tv_grade_*：80×30 r10；选中 #FF1978FA + 蓝描边（bg_ali_bill_search），
  /// 未选 #FFb8b8b8 + 灰描边（bg_gray_circle_vip），均白底
  Widget _gradeChip(String grade, String text) {
    final selected = _vipGrade == grade;
    final color =
        selected ? const Color(0xFF1978FA) : const Color(0xFFB8B8B8);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _vipGrade = grade),
      child: Container(
        width: 80,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 1),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 15, color: color, fontFamily: 'SourceHanSans')),
      ),
    );
  }
}

/// 原 NormalDialog 骨架：白底圆角 + 取消 / 清空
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(height: 0.5, color: const Color(0xFFE5E5E5)),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: const Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(
                      width: 0.5,
                      height: 48,
                      color: const Color(0xFFE5E5E5)),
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

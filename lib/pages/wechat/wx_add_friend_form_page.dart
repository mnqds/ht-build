import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/app_transitions.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_new_edit_dialog.dart';
import 'wx_create_dialogs.dart';
import 'wx_friend_profile_page.dart';
import '../../res/secure_assets.dart';

/// 添加朋友（原版星图 MuMu 实测 2026-12-19）：
/// 白底；导航「添加朋友」18sp Medium 居中，右「批量添加」17sp，返回箭头同 wxNavBack；
/// 红色提示「点头部可设置固定来源和验证文字」15sp；表单左内边距 37dp，标签 17sp Medium
/// 起于 48.3dp（星号红色），值列起于 134.7dp，行间分割线 #EEEEEE（左右 37dp）；
/// 头像行 69.3dp（头像 48dp），其余行 46.8dp；绿按钮 185.3×39.3dp #07C160 圆角 4；
/// 按钮下方「随机填充信息」16sp #576B95。
class WxAddFriendFormPage extends StatefulWidget {
  const WxAddFriendFormPage({super.key});

  @override
  State<WxAddFriendFormPage> createState() => _WxAddFriendFormPageState();
}

class _WxAddFriendFormPageState extends State<WxAddFriendFormPage> {
  final _nick = TextEditingController();
  final _wxid = TextEditingController();
  final _remark = TextEditingController();
  final _realname = TextEditingController();
  final _phone = TextEditingController();
  final _region = TextEditingController();

  String _avatar = randomAvatars.isNotEmpty ? randomAvatars.first : '';
  String? _gender;
  String _verify = '随机';
  String _fixedSource = '';
  String _fixedNote = '';
  String _error = '';

  static const _verifyOptions = [
    '随机',
    '来自手机号搜索',
    '来自微信号搜索',
    '来自QQ号搜索',
    '来自群聊',
    '来自手机通讯录',
    '来自名片',
  ];

  @override
  void dispose() {
    _nick.dispose();
    _wxid.dispose();
    _remark.dispose();
    _realname.dispose();
    _phone.dispose();
    _region.dispose();
    super.dispose();
  }

  TextStyle get _labelStyle => TextStyle(
      fontSize: 17,
      height: 1.0,
      fontWeight: FontWeight.w500,
      color: dc(0xFF191919),
      fontFamily: 'SourceHanSans');

  Future<void> _pickGender() async {
    HapticFeedback.selectionClick();
    final v = await showAppDialog<String>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 12),
                  child: Text('选择性别',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                for (final o in ['男', '女'])
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(ctx).pop(o),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      color: o == _gender ? dc(0xFFF7F7F7) : dcCard,
                      child: Text(o,
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                Container(height: 0.5, color: dc(0xFFEEEEEE)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: SizedBox(
                    height: 50,
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (v != null) setState(() => _gender = v);
  }

  Future<void> _pickVerify() async {
    HapticFeedback.selectionClick();
    final cur = _verify;
    final picked = await showAppDialog<String>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 12),
                  child: Text('验证方式',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                for (final o in _verifyOptions)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(ctx).pop(o),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      color: o == cur ? dc(0xFFF7F7F7) : dcCard,
                      child: Text(o,
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                Container(height: 0.5, color: dc(0xFFEEEEEE)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: SizedBox(
                    height: 50,
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _verify = picked);
  }

  Future<void> _pickAvatar() async {
    HapticFeedback.selectionClick();
    const cols = 6;
    final picked = await showAppDialog<String>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 12),
                  child: Text('选择头像',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: 60,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10),
                    itemBuilder: (context, i) {
                      final path = randomAvatars[i % randomAvatars.length];
                      return GestureDetector(
                        onTap: () => Navigator.of(ctx).pop(path),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: avatarImage(path,
                              width: 40, height: 40, fit: BoxFit.cover),
                        ),
                      );
                    },
                  ),
                ),
                Container(height: 0.5, color: dc(0xFFEEEEEE)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: SizedBox(
                    height: 50,
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _avatar = picked);
  }

  void _randomFill() {
    HapticFeedback.selectionClick();
    final rnd = Random();
    final nicks = nicknames.isNotEmpty ? nicknames : null;
    final reals = realNames.isNotEmpty ? realNames : null;
    final adds = addresses.isNotEmpty ? addresses : null;
    final rms = remarks.isNotEmpty ? remarks : null;
    if (nicks == null || reals == null || adds == null || rms == null) {
      ensureNicknamesLoaded();
    }
    final nick = nicks != null && nicks.isNotEmpty
        ? nicks[rnd.nextInt(nicks.length)]
        : '微信用户${rnd.nextInt(90000) + 10000}';
    final real = reals != null && reals.isNotEmpty
        ? reals[rnd.nextInt(reals.length)]
        : '张三';
    final addr =
        adds != null && adds.isNotEmpty ? adds[rnd.nextInt(adds.length)] : '广东 深圳';
    final rm = rms != null && rms.isNotEmpty ? rms[rnd.nextInt(rms.length)] : '';
    const wxChars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final wxid = 'x${List.generate(12, (_) => wxChars[rnd.nextInt(wxChars.length)]).join()}';
    setState(() {
      _error = '';
      _avatar = randomAvatars[rnd.nextInt(randomAvatars.length)];
      _nick.text = nick;
      _gender = rnd.nextBool() ? '男' : '女';
      _wxid.text = wxid;
      _remark.text = rm;
      _realname.text = real;
      _phone.text = '1${[3, 5, 7, 8, 9][rnd.nextInt(5)]}${(rnd.nextInt(900000000) + 100000000)}';
      _region.text = addr;
      _verify = _verifyOptions[rnd.nextInt(_verifyOptions.length)];
    });
  }

  Future<void> _editHeaderConfig() async {
    HapticFeedback.selectionClick();
    final src = await showWxSimpleEditDialog(
      context,
      title: '设置固定来源',
      initial: _fixedSource,
      maxLength: 20,
      hint: '随机',
    );
    if (src == null || !mounted) return;
    final note = await showWxSimpleEditDialog(
      context,
      title: '设置验证文字',
      initial: _fixedNote,
      maxLength: 30,
      hint: '我是${_nick.text.isEmpty ? '某某' : _nick.text}',
    );
    if (note == null) return;
    setState(() {
      _fixedSource = src.trim();
      _fixedNote = note.trim();
      if (_fixedSource.isNotEmpty) _verify = _fixedSource;
    });
  }

  Future<void> _confirm() async {
    HapticFeedback.selectionClick();
    if (_avatar.isEmpty) {
      setState(() => _error = '请选择头像');
      return;
    }
    final nick = _nick.text.trim();
    if (nick.isEmpty) {
      setState(() => _error = '请输入昵称');
      return;
    }
    if (_gender == null) {
      setState(() => _error = '请选择性别');
      return;
    }
    final wxid = _wxid.text.trim();
    if (wxid.isEmpty) {
      setState(() => _error = '请输入微信号');
      return;
    }
    setState(() => _error = '');
    final ts = DateTime.now().millisecondsSinceEpoch;
    final src = _fixedSource.isNotEmpty
        ? _fixedSource
        : (_verify == '随机' ? '来自手机号搜索' : _verify);
    final note = _fixedNote.isNotEmpty ? _fixedNote : '我是$nick';
    final remark = _remark.text.trim();
    final c = Contact(
      id: 'gen_add_$ts',
      name: nick,
      avatar: _avatar,
      wxId: wxid,
      nickName: remark.isEmpty ? null : remark,
      realName: _realname.text.trim().isEmpty ? null : _realname.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      region: _region.text.trim().isEmpty ? null : _region.text.trim(),
      sign: 'To be or not to be,that is the question',
      applyNote: note,
      source: src,
      addTime: '2026年12月',
      isAdded: true,
      inThreeDay: true,
    );
    WxChatStore.instance.addNewFriend(c);
    // 原版：确认后弹出「添加好友“备注名”成功」对话框
    final act = await showAppDialog<String>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 30),
                  child: Text('添加好友“${c.displayName}”成功',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                Container(height: 0.5, color: dc(0xFFE5E5E5)),
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop('back'),
                          child: Center(
                            child: Text('返回',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                    color: dc(0xFF111111),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      Container(width: 0.5, color: dc(0xFFE5E5E5)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop('view'),
                          child: Center(
                            child: Text('查看好友信息',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                    color: dc(0xFF576B95),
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
        ),
      ),
    );
    if (!mounted) return;
    if (act == 'view') {
      Navigator.of(context).pushReplacement(
        AppPageRoute(builder: (_) => WxFriendProfilePage(contact: c)),
      );
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StatusBarSpacer(color: dcCard),
            SizedBox(
              height: 47.7,
              child: Stack(
                children: [
                  Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editHeaderConfig,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 6),
                        child: Text('添加朋友',
                            style: TextStyle(
                                fontSize: 18,
                                height: 1.0,
                                fontWeight: FontWeight.w500,
                                color: dc(0xFF111111),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 52,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        child: SecureImage.asset(RImg.wxNavBack,
                            width: 17, height: 17, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        showBatchFriendDialog(context, inThreeDay: true);
                      },
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.only(left: 14, right: 14.7),
                        child: Text('批量添加',
                            style: TextStyle(
                                fontSize: 17,
                                height: 1.0,
                                fontWeight: FontWeight.w500,
                                color: dc(0xFF111111),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Center(
                child: Text('点头部可设置固定来源和验证文字',
                    style: TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        color: dc(0xFFFF4B4B),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            const SizedBox(height: 21.6),
            _avatarRow(),
            _fieldRow(
              label: '昵称',
              star: true,
              controller: _nick,
              hint: '小微昵称',
            ),
            _genderRow(),
            _fieldRow(
              label: '微信号',
              star: true,
              controller: _wxid,
              hint: '微信号',
            ),
            _fieldRow(
              label: '备注',
              controller: _remark,
              hint: '备注',
            ),
            _fieldRow(
              label: '真名',
              controller: _realname,
              hint: '用于转账时显示',
            ),
            _fieldRow(
              label: '手机号',
              controller: _phone,
              hint: '手机号',
              keyboardType: TextInputType.phone,
            ),
            _fieldRow(
              label: '地区',
              controller: _region,
              hint: '如：广东 深圳',
            ),
            _valueRow(
              label: '验证方式',
              value: _verify,
              onTap: _pickVerify,
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 16),
              Center(
                child: Text(_error,
                    style: TextStyle(
                        fontSize: 15,
                        height: 1.2,
                        color: dc(0xFFFF4B4B),
                        fontFamily: 'SourceHanSans')),
              ),
              const SizedBox(height: 12),
            ] else
              const SizedBox(height: 38.3),
            Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _confirm,
                child: Container(
                  width: 185.3,
                  height: 39.3,
                  decoration: BoxDecoration(
                    color: dc(0xFF07C160),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.center,
                  child: const Text('确认',
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
            const SizedBox(height: 11.3),
            Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _randomFill,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('随机填充信息',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF576B95),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(height: 1, color: dc(0xFFEEEEEE));

  Widget _star(bool on) => SizedBox(
        width: 11.3,
        child: Text(on ? '*' : '',
            style: TextStyle(
                fontSize: 17,
                height: 1.0,
                color: dc(0xFFFF4B4B),
                fontFamily: 'SourceHanSans')),
      );

  Widget _avatarRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickAvatar,
      child: Container(
        height: 69.3,
        margin: const EdgeInsets.only(left: 37, right: 37.3),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: dc(0xFFEEEEEE), width: 1))),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Row(
                children: [
                  _star(true),
                  Text('头像', style: _labelStyle),
                ],
              ),
            ),
            Positioned(
              left: 97.7,
              top: 0,
              bottom: 0,
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: avatarImage(_avatar,
                      width: 48, height: 48, fit: BoxFit.cover),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickGender,
      child: _valueRow(
        label: '性别',
        star: true,
        value: _gender ?? '',
        hint: '选择性别',
      ),
    );
  }

  Widget _valueRow(
      {required String label,
      required String value,
      String? hint,
      bool star = false,
      VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 46.8,
        margin: const EdgeInsets.only(left: 37, right: 37.3),
        decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: dc(0xFFEEEEEE), width: 1))),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Row(
                children: [
                  _star(star),
                  Text(label, style: _labelStyle),
                ],
              ),
            ),
            Positioned(
              left: 97.7,
              right: 0,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(value.isEmpty ? (hint ?? '') : value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 17,
                        height: 1.0,
                        color: value.isEmpty
                            ? dc(0xFFB2B2B2)
                            : dc(0xFF191919),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldRow(
      {required String label,
      required TextEditingController controller,
      required String hint,
      bool star = false,
      TextInputType? keyboardType}) {
    return Container(
      height: 46.8,
      margin: const EdgeInsets.only(left: 37, right: 37.3),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: dc(0xFFEEEEEE), width: 1))),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Row(
              children: [
                _star(star),
                Text(label, style: _labelStyle),
              ],
            ),
          ),
          Positioned(
            left: 97.7,
            right: 0,
            top: 0,
            bottom: 0,
            child: Center(
              child: TextField(
                controller: controller,
                keyboardType: keyboardType,
                maxLines: 1,
                style: TextStyle(
                    fontSize: 17,
                    height: 1.0,
                    color: dc(0xFF191919),
                    fontFamily: 'SourceHanSans'),
                cursorColor: dc(0xFF07C160),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: TextStyle(
                      fontSize: 17,
                      height: 1.0,
                      color: dc(0xFFB2B2B2),
                      fontFamily: 'SourceHanSans'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

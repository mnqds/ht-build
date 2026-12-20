import 'dart:io';
import '../../data/ios_preview_flag.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/zfb_data.dart';
import '../../data/zfb_transfer_personalize_store.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../res/app_transitions.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/pay_verify_sheet.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 发红包（zfb_act_chat_red_packet_create.xml + ZfbChatRedPacketCreateActivity）
/// 页面展示的是【接收者】：默认显示对方，点头像切给自己，发送时镜像。
class ZfbChatRedPacketCreatePage extends StatefulWidget {
  final Contact otherUser;
  const ZfbChatRedPacketCreatePage({super.key, required this.otherUser});

  @override
  State<ZfbChatRedPacketCreatePage> createState() =>
      _ZfbChatRedPacketCreatePageState();
}

class _ZfbChatRedPacketCreatePageState
    extends State<ZfbChatRedPacketCreatePage> {
  bool _isMine = false;
  String _amount = ''; // 输入原文
  final TextEditingController _desc = TextEditingController();

  /// 红包封面：默认素材 / 内置封面 / 相册本地文件
  static const String _defaultCover = RImg.iconAlipayRedPackageCreateTipBg;
  String _cover = _defaultCover;
  bool get _isDefaultCover => _cover == _defaultCover;

  final _personalize = ZfbTransferPersonalizeStore.instance;

  @override
  void initState() {
    super.initState();
    _personalize.addListener(_refreshCfg);
    _personalize.ensureLoaded();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showKeyboard();
    });
  }

  @override
  void dispose() {
    _personalize.removeListener(_refreshCfg);
    super.dispose();
  }

  void _refreshCfg() {
    if (mounted) setState(() {});
  }

  /// 接收者（当前展示的用户）
  Contact get _display => _isMine ? ZfbData.self : widget.otherUser;

  /// 真实姓名脱敏：除最后一个字外全部为 *（原版：TestBZ(**思)）
  static String _maskRealName(String real) {
    if (real.isEmpty) return '';
    if (real.length == 1) return real;
    return '${'*' * (real.length - 1)}${real.substring(real.length - 1)}';
  }

  /// 展示名：备注优先 + 半角括号脱敏真实姓名（原版：TestBZ(**思)）
  /// 真实姓名优先取「转账个性化配置」里的好友真名
  String get _displayName {
    final n = _display.displayName;
    final cfgReal = _isMine ? '' : _personalize.realName.trim();
    final real = cfgReal.isNotEmpty ? cfgReal : (_display.realName ?? '').trim();
    return real.isEmpty ? '$n($n)' : '$n(${_maskRealName(real)})';
  }

  /// 手机掩码：非空且≥5位 → 前3******后2，否则 188******88
  String get _maskPhone {
    final p = _display.phone ?? '';
    if (p.length >= 5) {
      return '${p.substring(0, 3)}******${p.substring(p.length - 2)}';
    }
    return '188******88';
  }

  String get _fmt2 {
    final v = double.tryParse(_amount);
    return v == null ? '' : v.toStringAsFixed(2);
  }

  void _onKey(String k) {
    setState(() {
      if (k == '.') {
        if (!_amount.contains('.')) _amount += '.';
      } else {
        final idx = _amount.indexOf('.');
        if (idx < 0 || _amount.length - idx < 3) {
          if (_amount.isEmpty) {
            _amount += k;
          } else {
            final v = double.tryParse(_amount + k);
            if (v != null && v <= 10000.0) _amount += k;
          }
        }
      }
    });
  }

  /// 返回删除后是否为空（键盘据此复位提现键颜色）
  bool _onDelete() {
    if (_amount.isEmpty) return false;
    setState(() => _amount = _amount.substring(0, _amount.length - 1));
    return _amount.isEmpty;
  }

  void _showKeyboard() {
    showAliKeyboard(context,
        hasContent: _amount.isNotEmpty,
        onKey: _onKey,
        onDelete: _onDelete,
        doneText: '确定',
        doneColor: const Color(0xFF1678FF),
        onSure: _send,
        onDone: () {});
  }

  Future<void> _send() async {
    final v = double.tryParse(_amount);
    if (_amount.isEmpty || (v ?? 0).toStringAsFixed(2) == '0.00') {
      showAppToast(context, '请输入红包金额~');
      return;
    }
    // 面容支付验证：开关开启时先弹系统 FaceID/指纹；
    // 成功→直接支付成功；取消→中止；选「使用密码」→走原流程
    final face =
        await showPayFaceVerifySheet(context, money: _fmt2, title: '发普通红包');
    if (!mounted) return;
    if (face == PayVerifyResult.cancelled) return;
    if (face == PayVerifyResult.success) {
      _onPaid();
      return;
    }
    // 原 Android：金额确认后直接进入支付方式 + 六位密码一体弹窗
    showZfbPayPasswordSheet(context,
        subtitle: '发普通红包',
        money: _fmt2,
        android: !(Platform.isIOS || kIosPreview),
        onSure: _onPaid);
  }

  void _onPaid() {
    showZfbLoading(context, duration: const Duration(milliseconds: 1500),
        onDone: () {
      Navigator.of(context).pop({
        'senderIsMe': !_isMine,
        'amount': _amount,
        'desc': _desc.text.trim().isEmpty ? '恭喜发财，大吉大利' : _desc.text.trim(),
        'cover': _isDefaultCover ? '' : _cover,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final amount = _amount;
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StatusBarSpacer(color: Color(0xFFF5F5F5)),
              _titleBar(context),
              // 头像 46×46 r10 mt10 ml11；名字/电话纵向排列在头像右侧
              Padding(
                padding: const EdgeInsets.only(left: 11, top: 10),
                child: Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      // 原版红包页点击头像/名字不切换用户
                      onTap: () {},
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: avatarImage(_display.avatar,
                            width: 46, height: 46, fit: BoxFit.cover),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 名字 15sp #333
                          Text(_displayName,
                              style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                          const SizedBox(height: 3),
                          // 手机 13sp #666
                          Text(_maskPhone,
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF666666),
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _moneyRow(),
              _descRow(),
              _coverRow(),
              // ¥ + 金额 mt43 水平居中（¥34sp，金额 50sp）
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 43),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text('¥',
                            style: TextStyle(
                                fontSize: 34,
                                color: Color(0xFF222222),
                                fontFamily: 'AlipayNumber')),
                      ),
                      Text(
                          amount.isEmpty
                              ? '0.00'
                              : (double.tryParse(amount)?.toStringAsFixed(2) ??
                                  '0.00'),
                          style: const TextStyle(
                              fontSize: 50,
                              color: Color(0xFF222222),
                              fontFamily: 'AlipayNumber')),
                    ],
                  ),
                ),
              ),
              Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _send,
                  child: Container(
                    width: 223.3,
                    height: 48.7,
                    margin: const EdgeInsets.only(top: 22.3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF2A4B),
                      borderRadius: BorderRadius.circular(24.35),
                    ),
                    child: const Text('发红包',
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('24小时内未被领取，红包金额将退回',
                      style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFB2B2B2),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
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
              onTap: () => Navigator.maybePop(context),
              child: SizedBox(
                width: 30,
                height: 35,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(RImg.icAlipayLeftArrow,
                      width: 10, height: 15, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 40),
              child: Text('发红包',
                  style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  /// 金额行 45dp 白 r10 mx11 mt14
  Widget _moneyRow() {
    final has = _amount.isNotEmpty;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showKeyboard,
      child: Container(
        height: 45,
        margin: const EdgeInsets.fromLTRB(11, 14, 11, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12),
              child: Text('金额',
                  style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            const Spacer(),
            // 空态：右对齐灰字「最高10000.00 元」；有值时金额深色右对齐
            Text(has ? _amount : '最高10000.00',
                style: TextStyle(
                    fontSize: 15,
                    color: has
                        ? const Color(0xFF333333)
                        : const Color(0xFF999999),
                    fontFamily: has ? 'AlipayNumber' : 'SourceHanSans')),
            const SizedBox(width: 6),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Text('元',
                  style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  /// 留言行 45dp 白 r10 mx11 mt9
  Widget _descRow() {
    return Container(
      height: 45,
      margin: const EdgeInsets.fromLTRB(11, 9, 11, 0),
      padding: const EdgeInsets.only(left: 12, right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _desc,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: '恭喜发财',
                hintStyle: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans'),
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Image.asset(RImg.iconAlipayRedPackageCreateEditBg,
              width: 20, height: 20, fit: BoxFit.contain),
        ],
      ),
    );
  }

  /// 封面行 81dp 白 r10 mx11 mt9（点击更换封面）
  Widget _coverRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showCoverSheet,
      child: Container(
        height: 81,
        margin: const EdgeInsets.fromLTRB(11, 9, 11, 0),
        padding: const EdgeInsets.only(left: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Text('红包封面',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(_cover,
                  width: 36, height: 55, fit: BoxFit.cover),
            ),
            const SizedBox(width: 6),
            Image.asset(RImg.iconAlipayRedPackageCreateRightBg,
                width: 9, height: 9, fit: BoxFit.contain),
            const SizedBox(width: 17),
          ],
        ),
      ),
    );
  }

  Widget _coverAction(BuildContext ctx, String label, {bool divider = true}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(ctx, label),
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: divider
            ? const BoxDecoration(
                border: Border(
                    bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
              )
            : null,
        child: Text(label,
            style: const TextStyle(
                fontSize: 17,
                color: Color(0xFF222222),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Future<void> _showCoverSheet() async {
    final act = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _coverAction(ctx, '更换封面'),
                  _coverAction(ctx, '恢复默认'),
                  _coverAction(ctx, '从相册选择', divider: false),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: _coverAction(ctx, '取消', divider: false),
            ),
          ],
        ),
      ),
    );
    if (!mounted || act == null) return;
    switch (act) {
      case '恢复默认':
        setState(() => _cover = _defaultCover);
        showAppToast(context, '已恢复默认封面');
        break;
      case '从相册选择':
        try {
          final picked = await ImagePicker().pickImage(
              source: ImageSource.gallery, maxWidth: 1024);
          if (picked == null || !mounted) return;
          setState(() => _cover = picked.path);
        } catch (_) {}
        break;
      case '更换封面':
        final chosen = await Navigator.of(context).push<String>(AppPageRoute(
            builder: (_) => _RedPacketCoverPickerPage(current: _cover)));
        if (chosen != null && mounted) setState(() => _cover = chosen);
        break;
    }
  }
}

/// 更换封面：内置封面网格选择页
class _RedPacketCoverPickerPage extends StatelessWidget {
  final String current;
  const _RedPacketCoverPickerPage({required this.current});

  static const covers = <(String, String)>[
    ('默认封面', RImg.iconAlipayRedPackageCreateTipBg),
    ('锦鲤贺岁', RImg.aliRpCoverClassic),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          StatusBarSpacer(color: const Color(0xFFF5F5F5)),
          SizedBox(
            height: 50,
            child: Stack(
              children: [
                Positioned(
                  left: 5,
                  top: 0,
                  bottom: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: SizedBox(
                      width: 30,
                      height: 50,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Image.asset(RImg.icBack, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
                const Center(
                  child: Text('选择红包封面',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.62,
              ),
              itemCount: covers.length,
              itemBuilder: (_, i) {
                final item = covers[i];
                final selected = item.$2 == current;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(context, item.$2),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF1677FF)
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: avatarImage(item.$2,
                                width: double.infinity, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(item.$1,
                          style: TextStyle(
                              fontSize: 14,
                              color: selected
                                  ? const Color(0xFF1677FF)
                                  : const Color(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

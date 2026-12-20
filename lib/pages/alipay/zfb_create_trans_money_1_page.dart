import 'dart:io';
import '../../data/ios_preview_flag.dart';

import 'package:flutter/material.dart';
import '../../data/zfb_data.dart';
import '../../data/zfb_theme_store.dart';
import '../../data/zfb_transfer_personalize_store.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/pay_verify_sheet.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import 'zfb_trans_money_success_page.dart';
import 'zfb_transfer_personalize_page.dart';
import '../../res/app_transitions.dart';

/// 转账（zfb_act_create_trans_money_1.xml + ZfbCreateTransMoney1Activity）
/// 页面展示的是【接收者】：默认显示对方，点头像切给自己，转账时镜像。
class ZfbCreateTransMoney1Page extends StatefulWidget {
  final Contact peer;
  const ZfbCreateTransMoney1Page({super.key, required this.peer});

  @override
  State<ZfbCreateTransMoney1Page> createState() =>
      _ZfbCreateTransMoney1PageState();
}

/// 对标原 SP（no1.d.O + userId，默认 true → 首次 ≥5000 弹身份确认，之后不再弹）
final Set<String> _identityConfirmed = {};

class _ZfbCreateTransMoney1PageState extends State<ZfbCreateTransMoney1Page> {
  bool _isMine = false;
  String _amount = '';
  final TextEditingController _remark = TextEditingController();
  bool _keyboardDismissed = false; // 键盘关闭后显示档位行+按钮
  bool _keyboardVisible = false;

  final _personalize = ZfbTransferPersonalizeStore.instance;

  @override
  void initState() {
    super.initState();
    _personalize.addListener(_refreshSelf);
    _personalize.ensureLoaded();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showKeyboard();
    });
  }

  @override
  void dispose() {
    _personalize.removeListener(_refreshSelf);
    super.dispose();
  }

  void _refreshSelf() {
    if (mounted) setState(() {});
  }

  Contact get _display => _isMine ? ZfbData.self : widget.peer;

  /// 黑金版「我」的身份（对标聊天页 _meContact：成功页收款方=自己时用）
  Contact get _selfContact => Contact(
        id: ZfbData.self.id,
        name: ZfbThemeStore.instance.blackMineName,
        avatar: ZfbThemeStore.instance.blackMineHead.isEmpty
            ? RImg.iconWechatDefaultHeadImage
            : ZfbThemeStore.instance.blackMineHead,
        phone: ZfbThemeStore.instance.blackMinePhone,
      );

  /// 展示名：备注优先 + 半角括号脱敏真实姓名（原版：TestBZ(**思)）
  /// 真实姓名优先取「转账个性化配置」里的好友真名
  String get _displayName {
    final n = _display.displayName;
    final cfgReal = _isMine ? '' : _personalize.realName.trim();
    final real = cfgReal.isNotEmpty ? cfgReal : (_display.realName ?? '').trim();
    if (real.isEmpty) return '$n($n)';
    return '$n(${zfbMaskRealName(real)})';
  }

  /// 电话非空原样显示，空 → 188******88
  String get _phoneText {
    final p = _display.phone ?? '';
    return p.isEmpty ? '188******88' : p;
  }

  /// 档位标签：≥1e9十亿 / 1e8亿 / 1e7千万 / 1e6百万 / 1e5十万 / 1e4万 / 1e3千 / 1e2百
  String get _tier {
    final v = double.tryParse(_amount) ?? 0;
    if (v >= 1.0E9) return '十亿';
    if (v >= 1.0E8) return '亿';
    if (v >= 1.0E7) return '千万';
    if (v >= 1.0E6) return '百万';
    if (v >= 1.0E5) return '十万';
    if (v >= 1.0E4) return '万';
    if (v >= 1.0E3) return '千';
    if (v >= 1.0E2) return '百';
    return '';
  }

  String get _bigText {
    final v = double.tryParse(_amount);
    return v == null ? '0.00' : fmtTransMoney(v);
  }

  void _onKey(String k) {
    setState(() {
      if (k == '.') {
        if (!_amount.contains('.')) _amount += '.';
      } else {
        final idx = _amount.indexOf('.');
        if (idx < 0 || _amount.length - idx < 3) _amount += k;
      }
    });
  }

  bool _onDelete() {
    if (_amount.isEmpty) return false;
    setState(() => _amount = _amount.substring(0, _amount.length - 1));
    return _amount.isEmpty;
  }

  void _showKeyboard() {
    setState(() => _keyboardVisible = true);
    showAliKeyboard(context,
            hasContent: _amount.isNotEmpty,
            onKey: _onKey,
            onDelete: _onDelete,
            doneText: '转账',
            doneColor: const Color(0xFF1678FF),
            transferTip: true,
            requireContent: true,
            passThrough: true,
            // 原版键盘常驻时头部仍可点击：头像/名字 → 个性化配置；返回键 → 关闭页面
            onTopTap: (p) {
              if (p.dy < 70 && p.dx < 60) {
                Future.microtask(() {
                  if (mounted) Navigator.of(context).maybePop();
                });
                return true;
              }
              if (p.dy >= 60 && p.dy < 130 && p.dx < 300) {
                Future.microtask(() {
                  if (mounted) {
                    Navigator.of(context).push(
                      AppPageRoute(
                          builder: (_) => const ZfbTransferPersonalizePage()),
                    );
                  }
                });
                return true;
              }
              return false;
            },
            onSure: _trans,
            onDone: () => setState(() => _keyboardDismissed = true))
        .whenComplete(() {
      if (mounted) setState(() => _keyboardVisible = false);
    });
  }

  Future<void> _goPay() async {
    // 面容支付验证：开关开启时先弹系统 FaceID/指纹；
    // 成功→直接支付成功；取消→中止；选「使用密码」→走原流程
    final face = await showPayFaceVerifySheet(context,
        money: _bigText, title: '向$_displayName转账');
    if (!mounted) return;
    if (face == PayVerifyResult.cancelled) return;
    if (face == PayVerifyResult.success) {
      _onPaid();
      return;
    }
    // 原 Android：金额键盘完成后直接进入支付方式 + 六位密码一体弹窗
    showZfbPayPasswordSheet(context,
        subtitle: '向$_displayName转账',
        money: _bigText,
        android: !(Platform.isIOS || kIosPreview),
        onSure: _onPaid);
  }

  void _onPaid() {
    showZfbLoading(context, duration: const Duration(milliseconds: 900),
        onDone: () {
      // 对标原版：支付成功 setResult 回填 + 打开转账成功页 + finish()
      // → pushReplacement：成功页以进入动画直接顶替本页，
      // result 同时送达聊天页 await
      Navigator.of(context).pushReplacement(
        AppPageRoute(
          builder: (_) => ZfbTransMoneySuccessPage(
            receive: !_isMine ? widget.peer : _selfContact,
            amount: _amount,
          ),
        ),
        result: {
          'senderIsMe': !_isMine,
          'amount': _amount,
          'content': _remark.text.trim(),
        },
      );
    });
  }

  void _trans() {
    if (_amount.isEmpty) {
      showAppToast(context, '请输入金额后再转账~');
      return;
    }
    final v = double.tryParse(_amount) ?? 0;
    if (v == 0) {
      showAppToast(context, '请输入转账金额~');
      return;
    }
    if (v < 5000.0) {
      _goPay();
      return;
    }
    // ≥5000：首次弹「确认收款人身份」（每用户一次）
    final key = _display.id;
    if (_identityConfirmed.contains(key)) {
      _goPay();
      return;
    }
    _showIdentityDialog(() {
      _identityConfirmed.add(key);
      _goPay();
    });
  }

  /// bp2（dialog_zfb_trans_money_user_tip.xml）：220dp 白 r12 mx40
  void _showIdentityDialog(VoidCallback onSure) {
    final real = _display.realName;
    final name = (real == null || real.isEmpty) ? _display.name : real;
    final last = name.substring(name.length - 1);
    final ctrl = TextEditingController();
    var sureOk = false;
    showAppDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dctx) => StatefulBuilder(
        builder: (dctx, setD) => Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 40),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: SizedBox(
            height: 220,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text('确认收款人身份',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Text('请填写收款人姓名首字，以确认对方身份信息',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 41,
                        height: 41,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: const Color(0xFF1678FD), width: 1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: ctrl,
                          maxLength: 1,
                          textAlign: TextAlign.center,
                          onChanged: (t) => setD(() => sureOk = t.isNotEmpty),
                          style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF333333),
                              fontFamily: 'SourceHanSans'),
                          decoration: const InputDecoration(
                            isDense: true,
                            counterText: '',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20),
                        child: Text(name.length >= 3 ? '*$last' : last,
                            style: const TextStyle(
                                fontSize: 17,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  height: 1,
                  margin: const EdgeInsets.only(bottom: 0),
                  color: const Color(0xFFF5F5F5),
                ),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(dctx),
                          child: const Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 17,
                                    color: Color(0xFF1678FD),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      Container(width: 1, color: const Color(0xFFF5F5F5)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (ctrl.text.isEmpty) return;
                            Navigator.pop(dctx);
                            onSure();
                          },
                          child: Center(
                            child: Text('确定',
                                style: TextStyle(
                                    fontSize: 17,
                                    color: sureOk
                                        ? const Color(0xFF1678FD)
                                        : const Color(0xFFBED8FB),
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
  }

  @override
  Widget build(BuildContext context) {
    final store = ZfbThemeStore.instance;
    // 原 e（AliKeyboardDialog OnDismissListener）：按钮+底部提示图仅在键盘弹层关闭后显示
    final showButton = _keyboardDismissed;
    final valid = _amount.isNotEmpty;
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StatusBarSpacer(color: Color(0xFFF5F5F5)),
                  _titleBar(context),
                  _userBlock(store),
                  _moneyCard(),
                  _descCard(),
                  if (showButton)
                    Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _trans,
                        child: Container(
                          width: double.infinity,
                          height: 45,
                          margin: const EdgeInsets.fromLTRB(12, 7, 12, 0),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: valid
                                ? const Color(0xFF1678FF)
                                : const Color(0xFF9BC2F9),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Text('转账',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                ],
              ),
              // iv_tip：50dp 贴底 mb50，与按钮同时显示（原 T）
              if (showButton)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 50,
                  child: Image.asset(RImg.iconAlipayChatTransBottomTipBg,
                      width: double.infinity, height: 50, fit: BoxFit.fill),
                ),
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
                height: 50,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(RImg.icBack, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const Center(
            child: Text('转账',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          const Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: 15),
              child: Text('转账记录',
                  style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  /// 用户区：头像50×50 r12(Glide RoundedCorners(dp2px(12))) + 会员角标25×25(右下) + 名字16sp粗 + 手机14sp#666
  /// 原 initData：对方 grade 1/2/3 显示角标、0/其他隐藏（L683-692）
  Widget _userBlock(ZfbThemeStore store) {
    String? gradeImg;
    if (_isMine) {
      final j = store.blackGrade;
      gradeImg = j <= 1
          ? RImg.iconAlipayGrade1
          : j == 2
              ? RImg.iconAlipayGrade2
              : j == 3
                  ? RImg.iconAlipayGrade3
                  : RImg.iconAlipayGrade4;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // 原版：点击页面头部（头像/名字）进入「转账个性化配置」
      onTap: () => Navigator.of(context).push(
        AppPageRoute(builder: (_) => const ZfbTransferPersonalizePage()),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(width: 12),
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: avatarImage(_display.avatar,
                      width: 47, height: 47, fit: BoxFit.cover),
                ),
                if (gradeImg != null)
                  Positioned(
                    left: 32,
                    top: 28,
                    child: Image.asset(gradeImg,
                        width: 24, height: 24, fit: BoxFit.contain),
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(_displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            showAppToast(context, '仅本地模拟，不校验真实姓名'),
                        child: const Text('验证姓名',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1677FF),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(_phoneText,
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
    );
  }

  /// 金额卡 136dp 白 r12 mx12 mt20
  Widget _moneyCard() {
    final tier = _tier;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!_keyboardVisible) _showKeyboard();
      },
      child: Container(
        height: 136,
        margin: const EdgeInsets.fromLTRB(12, 20, 12, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12, top: 14),
              child: Text('转账金额',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            // 档位行：仅由金额决定显隐（原 TextWatcher：≥100 显示档位，与键盘无关）
            if (tier.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 38, top: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 1,
                      height: 12,
                      color: const Color(0xFF9B9B9B),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Text(tier,
                          style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF9B9B9B),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ),
              ),
            const Spacer(),
            // ¥ + 输入（底对齐 mb15）
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 0, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text('¥',
                        style: TextStyle(
                            fontSize: 25,
                            color: Colors.black,
                            fontFamily: 'SourceHanSans',
                            height: 1.0)),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // 原版空金额时输入光标在占位文案左侧
                        if (_keyboardVisible && _amount.isEmpty)
                          Container(
                            width: 2,
                            height: 57.6,
                            margin: const EdgeInsets.only(right: 3),
                            color: const Color(0xFF1677FF),
                          ),
                        Flexible(
                          child: Text(
                            _amount.isEmpty ? '请输入金额' : _amount,
                            maxLines: 1,
                            style: TextStyle(
                                fontSize: _amount.isEmpty ? 27 : 50,
                                color: _amount.isEmpty
                                    ? const Color(0xFFCCCCCC)
                                    : Colors.black,
                                fontFamily: _amount.isEmpty
                                    ? 'SourceHanSans'
                                    : 'AlipayNumber',
                                height: 1.0),
                          ),
                        ),
                        if (_keyboardVisible && _amount.isNotEmpty)
                          Container(
                            width: 2,
                            height: 57.6,
                            margin: const EdgeInsets.only(left: 2),
                            color: const Color(0xFF1677FF),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 60),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 备注卡：高 120dp，标签 + 输入 + 分割线（距顶 87）+ 快捷标签
  Widget _descCard() {
    return Container(
      height: 120,
      margin: const EdgeInsets.fromLTRB(12, 15, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 12, top: 13),
            child: Text('转账留言',
                style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 30,
              child: TextField(
                controller: _remark,
                maxLength: 50,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF323334),
                    fontFamily: 'SourceHanSans'),
                decoration: const InputDecoration(
                  isDense: true,
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: '添加备注(50字以内）',
                  hintStyle: TextStyle(
                      fontSize: 15,
                      color: Color(0xFFCCCCCC),
                      fontFamily: 'SourceHanSans'),
                ),
              ),
            ),
          ),
          const Spacer(),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: const Color(0xFFF1F1F1),
          ),
          SizedBox(
            height: 32,
            child: Row(
              children: [
                const SizedBox(width: 7),
                for (final t in const ['出借', '谢谢', '生活费', '房租', '代买', '还款'])
                  _QuickTag(t, () {
                    setState(() => _remark.text = t);
                    _remark.selection = TextSelection.fromPosition(
                        TextPosition(offset: _remark.text.length));
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTag extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _QuickTag(this.text, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 22,
        margin: const EdgeInsets.only(left: 5),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: const Color(0xFFDDDDDD), width: 1),
        ),
        alignment: Alignment.center,
        child: Text(text,
            style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF333333),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }
}

import 'dart:io' show Platform;
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/ios_preview_flag.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import '../../widgets/pay_verify_sheet.dart';
import 'wx_trans_money_success_page.dart';
import '../../res/app_transitions.dart';

/// 原 CreateTransMoneyActivity.realName 预设脱敏名数组（40 个）。
/// realName 为空时进入页面随机取一个直接显示（不入库、不持久）。
const List<String> kRealNamePresets = [
  '**俊', '*明', '**鸿', '**斌', '**彬', '*琳', '**丁', '*琴', '*墨', '*童',
  '*栋', '*东', '**农', '*琪', '**璐', '**旺', '**诞', '**航', '*岚', '**国',
  '*丽', '**黎', '**俪', '**康', '**萌', '**刚', '**仁', '**恒', '*毅', '*季',
  '*慧', '*贵', '**桂', '**梅', '**雷', '**磊', '*蕾', '**强', '**莹', '**宇',
];

/// 原 g/l 类脱敏规则：除最后一个字外全部替换为 *
String _maskRealName(String raw) {
  if (raw.length <= 1) return raw;
  return '${'*' * (raw.length - 1)}${raw.substring(raw.length - 1)}';
}

/// 微信转账创建页（对标 wei_act_create_trans_money.xml）
/// 点金额区弹图片键盘弹层（dialog_wechat_keyboard_part_fg_three.xml），
/// "完成"→≥5000 弹收款方身份确认 → 密码弹层（dialog_wechat_trans_money_pay.xml）
/// 返回值：金额字符串，如 "520.00"
class WxMoneyInputPage extends StatefulWidget {
  final Contact peer;

  /// 欺诈风险禁止支付：true 时输完支付密码即弹欺诈风险拦截弹窗
  final bool fraudRisk;

  const WxMoneyInputPage({super.key, required this.peer, this.fraudRisk = false});

  @override
  State<WxMoneyInputPage> createState() => _WxMoneyInputPageState();
}

class _WxMoneyInputPageState extends State<WxMoneyInputPage> {
  String _amount = '';
  String _note = '';

  /// 括号内脱敏姓名（不含括号）。对标原版：realName 为空时进入页面随机取预设；
  /// 非空时按「除最后一个字外全部 *」脱敏。页面生命周期内固定。
  late String _maskedRealName;

  /// 自己的脱敏姓名（realName 空 → 随机预设）
  late String _selfMasked;

  /// 对标原 g 类点击头像切换 isMine：false=转账给好友（默认），
  /// true=转账给自己（支付成功后聊天插入好友发来的转账消息）
  bool _isMine = false;

  /// iOS 平台（含 Windows 预览开关）：名字/微信号/金额字号字重按原IPA分支
  static final bool _isIos = Platform.isIOS || kIosPreview;

  /// 当前展示对象（_isMine 展示自己，对标 g 类 currUser 分支）
  String get _displayName =>
      _isMine ? WxProfileStore.instance.name : widget.peer.displayName;
  String get _maskedName => _isMine ? _selfMasked : _maskedRealName;
  String get _wxIdText =>
      _isMine ? WxProfileStore.instance.wxId : (widget.peer.wxId ?? '');
  String get _avatar =>
      _isMine ? WxProfileStore.instance.avatar : widget.peer.avatar;

  @override
  void initState() {
    super.initState();
    final raw = widget.peer.realName;
    _maskedRealName = (raw == null || raw.isEmpty)
        ? kRealNamePresets[Random().nextInt(kRealNamePresets.length)]
        : _maskRealName(raw);
    _refreshSelfMasked();
  }

  void _refreshSelfMasked() {
    final raw = WxProfileStore.instance.realName;
    _selfMasked = raw.isEmpty
        ? kRealNamePresets[Random().nextInt(kRealNamePresets.length)]
        : _maskRealName(raw);
  }

  void _onKey(String k) {
    setState(() {
      if (k == 'del') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }
      if (k == '.') {
        if (_amount.isEmpty) {
          _amount = '0.';
        } else if (!_amount.contains('.')) {
          _amount = '$_amount.';
        }
        return;
      }
      // 对标原 onKeyInput：整数位达 7 位（或小数点后整数部分超 7 位）→ toast「单笔上限百万」
      final idx = _amount.indexOf('.');
      if (idx == -1) {
        if (_amount.length >= 7) {
          showAppToast(context, '单笔上限百万');
          return;
        }
      } else if (idx > 7) {
        showAppToast(context, '单笔上限百万');
        return;
      }
      // 小数最多 2 位
      if (idx < 0 || _amount.length - idx < 3) {
        _amount += k;
      }
    });
  }

  String get _moneyText {
    if (_amount.isEmpty) return '';
    final v = double.tryParse(_amount);
    return v == null ? _amount : fmtTransMoney(v);
  }

  /// 点"转账"：金额空/0 → toast（弹层不关，对标原版）；有效 → 先关键盘弹层，
  /// ≥5000 → 先弹收款方身份确认；否则直接密码弹层
  Future<void> _onKeyDone() async {
    final v = double.tryParse(_amount);
    if (_amount.isEmpty || v == null || v <= 0) {
      showAppToast(context, '请输入转账金额~');
      return;
    }
    // 对标原版 onKeyDoneClicked：金额有效先 transMoneyDialog.dismiss()，再走后续弹窗
    Navigator.of(context).pop();
    if (v >= 5000) {
      final ok = await _showIdentityConfirm();
      if (ok != true) return;
    }
    if (!mounted) return;
    // 面容支付验证：开关开启时先弹系统 FaceID/指纹；
    // 成功→跳过密码层直接支付成功；取消→中止；选「使用密码」→走原密码弹层
    final face = await showPayFaceVerifySheet(context,
        money: fmtTransMoney(v), title: '转账给${widget.peer.displayName}');
    if (!mounted) return;
    if (face == PayVerifyResult.cancelled) return;
    final paid =
        face == PayVerifyResult.success ? true : await _showPaySheet(v);
    if (paid == true && mounted) {
      // 欺诈风险禁止支付：输完密码不扣款，弹拦截弹窗后直接返回
      if (widget.fraudRisk) {
        await showFraudRiskDialog(context);
        if (mounted) Navigator.of(context).pop();
        return;
      }
      // 密码验证通过 → 微信支付加载动画 1.5s → 返回金额
      showAppDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: const Color(0x66000000),
        builder: (_) => const WechatPayLoading(),
      );
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        Navigator.of(context).pop(); // 关闭加载动画
        // 对标原版 CreateTransMoneyActivity：支付成功 setResult 回填
        // + ARouter 打开转账成功页(D) + finish() → pushReplacement：
        // 成功页以进入动画直接顶替本页，result 同时送达聊天页 await
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) => WxTransMoneySuccessPage(
              amount: fmtTransMoney(v),
              peerName: _isMine
                  ? WxProfileStore.instance.name
                  : widget.peer.displayName,
            ),
          ),
          result: (amount: fmtTransMoney(v), mine: _isMine),
        );
      }
    }
  }

  Future<void> _editNote() async {
    final r = await showWxEditTextDialog(
      context,
      title: '转账说明',
      initial: _note,
      hint: '请输入转账说明',
    );
    if (r != null) setState(() => _note = r);
  }

  /// 点击姓名行弹「姓名：」编辑窗（原 EditNameDialog：setType(0)）。
  /// 对标原 l 类：isMine 时编辑 currUser（自己）的 REAL_NAME，否则编辑 otherUser。
  /// 空串 → toast「姓名不能为空」且不关弹窗；非空 → 更新并立即脱敏刷新。
  Future<void> _editRealName() async {
    final isSelf = _isMine;
    final r = await showWxEditTextDialog(
      context,
      title: '姓名：',
      initial: isSelf
          ? WxProfileStore.instance.realName
          : (widget.peer.realName != null && widget.peer.realName!.isNotEmpty)
              ? widget.peer.realName!
              : '',
      hint: '请输入姓名',
      emptyToast: '姓名不能为空',
      appendColon: false,
    );
    if (r == null) return;
    if (isSelf) {
      WxProfileStore.instance.setRealName(r);
      setState(() => _refreshSelfMasked());
    } else {
      WxChatStore.instance
          .updateFriend(widget.peer.id, widget.peer.copyWith(realName: r));
      setState(() => _maskedRealName = _maskRealName(r));
    }
  }

  /// ≥5000 大额转账：收款方身份确认（dialog_wechat_trans_money_user_tip.xml）
  Future<bool?> _showIdentityConfirm() {
    final ctrl = TextEditingController();
    return showAppDialog<bool>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 36),
          child: Container(
            decoration: BoxDecoration(
              color: dcCard,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 28),
                Text('收款方身份确认',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF181818),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 16),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('与对方首次发生大额转账交易，请补全收款方姓名首字，以防转错',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF181818),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(height: 23),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: dc(0xFFEFEFEF),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        controller: ctrl,
                        maxLength: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 22,
                            color: dc(0xFF181818),
                            fontFamily: 'SourceHanSans'),
                        decoration: const InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          counterText: '',
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Text('*',
                          style: TextStyle(
                              fontSize: 22,
                              color: dc(0xFF181818),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Text('',
                        style: TextStyle(
                            fontSize: 22,
                            color: dc(0xFF181818),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
                const SizedBox(height: 28),
                Container(height: 0.5, color: dc(0xFFE5E5E5)),
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx, false),
                          child: Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: dc(0xFF181818),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      Container(width: 0.5, color: dc(0xFFE5E5E5)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx, true),
                          child: Center(
                            child: Text('确定',
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: dc(0xFFAFB8C9),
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
      },
    );
  }

  /// 支付密码弹层：先播「微信支付」加载 GIF（对标 CreateTransMoneyActivity.loadingJump
  /// 密码弹层（输入6位密码后 → 微信支付加载动画 1.5s → 成功页）
  Future<bool?> _showPaySheet(double amount) {
    return showAppDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0x66000000),
      // iOS：弹层贴屏幕底（键盘灰色延伸到底部手势区）
      useSafeArea: !(Platform.isIOS || kIosPreview),
      builder: (_) => Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            const Spacer(),
            _TransMoneyPaySheet(
              // 原 payTypeDialog：isMine → currUser，否则 otherUser；
            // nickName(空则userName) + Y.getText()（含括号脱敏串）
            peerName: '$_displayName($_maskedName)',
            amount: fmtTransMoney(amount),
            ),
          ],
        ),
      ),
    );
  }

  /// 键盘弹层（对标原版 WechatTransMoneyDialog：贴底弹出、无遮罩变暗、点外取消，
  /// 绿色「转账」操作键）
  void _showMoneyKeyboard() {
    HapticFeedback.selectionClick();
    showAppSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (_) => WxMoneyKeyboard(
        onKey: _onKey,
        onDone: _onKeyDone,
        actionAsset: RImg.iconWechatKeyboardDrawThreeUnclick,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF), // we_chat_top
        body: Column(
          children: [
            // 标题栏 50dp：仅返回键（ic_back 30x35 marginLeft5 padding10）
            Container(
              color: dc(0xFFEFEFEF),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEFEFEF)),
                  SizedBox(
                    height: 50,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.maybePop(context),
                        child: Container(
                          width: 30,
                          height: 35,
                          margin: const EdgeInsets.only(left: 5),
                          padding: const EdgeInsets.all(10),
                          child: Image.asset(da(RImg.icBack), fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 顶部区 cl_top
            SizedBox(
              height: 58,
              child: Stack(
                children: [
                  Positioned(
                    left: 30,
                    top: 10,
                    child: SizedBox(
                      height: 42,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _editRealName,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 140),
                                  child: Text('转账给 $_displayName',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: _isIos ? 15 : 16,
                                          fontWeight: _isIos
                                              ? FontWeight.w500
                                              : FontWeight.bold,
                                          color: _isIos
                                              ? dc(0xFF333333)
                                              : dc(0xFF181818),
                                          fontFamily: 'SourceHanSans')),
                                ),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                      minWidth: 40, maxWidth: 90),
                                  child: Text('($_maskedName)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: _isIos ? 15 : 16,
                                          fontWeight: _isIos
                                              ? FontWeight.w500
                                              : FontWeight.bold,
                                          color: _isIos
                                              ? dc(0xFF333333)
                                              : dc(0xFF181818),
                                          fontFamily: 'SourceHanSans')),
                                ),
                              ],
                            ),
                          ),
                          if (_wxIdText.isNotEmpty)
                            Text(
                              '微信号：$_wxIdText',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: _isIos ? 12 : 10,
                                  color: dc(0xFF6A6A6A),
                                  fontFamily: 'SourceHanSans'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 30,
                    top: 8,
                    child: GestureDetector(
                      // 对标原 g 类：P(头像) 点击切换 isMine（转账给 好友/自己）
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _isMine = !_isMine),
                      child: avatarImage(_avatar, width: 42, height: 42),
                    ),
                  ),
                ],
              ),
            ),
            // 白色圆角顶卡片 bg_wechat_chat_change_draw_top_2
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: dcCard,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 30, top: 30),
                      child: Text('转账金额',
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFF181818),
                              fontFamily: 'SourceHanSans')),
                    ),
                    // ll_money：¥ 文字 + 金额基线对齐
                    // 点击金额区弹出键盘弹层（对标原版 WechatTransMoneyDialog：
                    // 点 edt_input 金额区弹出、无遮罩变暗、点外取消）
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _showMoneyKeyboard,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 30, top: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('¥',
                                style: TextStyle(
                                    fontSize: _isIos ? 36 : 34,
                                    fontWeight: FontWeight.w500,
                                    color: dc(0xFF000000),
                                    fontFamily: 'WeChatSans',
                                    fontFamilyFallback: const [
                                      'SourceHanSans'
                                    ])),
                            const SizedBox(width: 6),
                            Expanded(
                              // 数字视觉下移一点（¥ 不动）：Transform 只改绘制位置
                              // 不影响 baseline 对齐与布局高度
                              child: Transform.translate(
                                offset: const Offset(0, 3),
                                child: Text(
                                  _moneyText,
                                  style: TextStyle(
                                    fontSize: _isIos ? 50 : 46,
                                    height: 1.05,
                                    fontWeight: FontWeight.w500,
                                    color: dc(0xFF000000),
                                    fontFamily: 'WeChatSans',
                                    fontFamilyFallback: const ['SourceHanSans'],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // v_line 1px #E6E6E6 marginH30 marginTop4+5(线图为gone)
                    Container(
                      margin:
                          const EdgeInsets.only(left: 30, right: 30, top: 9),
                      height: 1,
                      color: dc(0xFFE6E6E6),
                    ),
                    // tv_trans_hine "添加转账说明" 14sp bold #4D638F marginStart30 marginTop5+9(单位行invisible)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editNote,
                      child: Container(
                        margin: const EdgeInsets.only(left: 30, top: 14),
                        constraints: const BoxConstraints(
                            minWidth: 100, minHeight: 25),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _note.isEmpty ? '添加转账说明' : _note,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: dc(0xFF4D638F),
                              fontFamily: 'SourceHanSans'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 「微信支付」加载弹层（严格对标 WechatLoadingDialog + gif_wechat_loading_pay：
/// 整张 GIF 122dp 居中，灰底/白图标/白字全部在 GIF 内；
/// 原版 Runnable sleep 1500ms 后关闭——由调用方统一延时关闭，
/// 本组件不自带定时器，避免与调用方的 pop 形成双重 pop 竞态）
class WechatPayLoading extends StatelessWidget {
  const WechatPayLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(RImg.gifWechatLoadingPay, width: 122, height: 122),
    );
  }
}

/// 金额输入键盘（双平台分支）：
/// Android：严格对标 dialog_wechat_keyboard_part_fg_three.xml——底色 key_board #F7F7F7、
///   顶部 1dp 分隔线 #DEDEDE、高 210dp；3列数字图键(1-9/0/小数点/删除delete_two) +
///   右列 删除(1行)/操作键图(3行 draw_three_unclick=转账 / draw_red=确定)，文字烙印图内。
/// iOS（用户截图）：4×4 白卡灰缝网格——行1: 1/2/3/删除，右列「转账」绿底(#07C160) 19 bold 白字跨3行
///   （红包页传 actionAsset 则沿用红包图键跨3行）；行4: 0跨2列 + 小数点；键 26 黑 #191919。
class WxMoneyKeyboard extends StatelessWidget {
  final ValueChanged<String> onKey;
  final VoidCallback onDone;

  /// Android 操作键原图（转账=iconWechatKeyboardDrawThreeUnclick / 确定=iconWechatKeyboardDrawRed）
  final String actionAsset;

  const WxMoneyKeyboard({
    super.key,
    required this.onKey,
    required this.onDone,
    required this.actionAsset,
  });

  Widget _imgKey(String tag, String asset, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onKey(tag);
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Image.asset(asset, fit: BoxFit.fill),
        ),
      ),
    );
  }

  // ---------- Android 原版（XML 图键） ----------

  Widget _android() {
    return Container(
      height: 210,
      color: dc(0xFFF7F7F7),
      child: Column(
        children: [
          Container(height: 1, color: dc(0xFFDEDEDE)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 左 3 列数字区
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(children: [
                            _imgKey('1', RImg.iconWechatKeyboard1),
                            _imgKey('2', RImg.iconWechatKeyboard2),
                            _imgKey('3', RImg.iconWechatKeyboard3),
                          ]),
                        ),
                        Expanded(
                          child: Row(children: [
                            _imgKey('4', RImg.iconWechatKeyboard4),
                            _imgKey('5', RImg.iconWechatKeyboard5),
                            _imgKey('6', RImg.iconWechatKeyboard6),
                          ]),
                        ),
                        Expanded(
                          child: Row(children: [
                            _imgKey('7', RImg.iconWechatKeyboard7),
                            _imgKey('8', RImg.iconWechatKeyboard8),
                            _imgKey('9', RImg.iconWechatKeyboard9),
                          ]),
                        ),
                        Expanded(
                          child: Row(children: [
                            _imgKey('0', RImg.iconWechatKeyboard0, flex: 2),
                            _imgKey('.', RImg.iconWechatKeyboardDian),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  // 右列：删除(1行) + 操作键(3行)
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              onKey('del');
                            },
                            child: Container(
                              margin: const EdgeInsets.all(3),
                              child: Image.asset(
                                  RImg.iconWechatKeyboardDeleteTwo,
                                  fit: BoxFit.fill),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onDone,
                            child: Container(
                              margin: const EdgeInsets.all(3),
                              child: Image.asset(actionAsset, fit: BoxFit.fill),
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
          SafeArea(top: false, child: const SizedBox.shrink()),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(top: false, child: _android());
  }
}

/// 22.apk 支付密码键盘：3列×4行 图片键（1-9Pass/0Pass/DeletePass，白底细线 #EAEBEC，高205）。
class WxPwdLetterKeyboard extends StatelessWidget {
  final ValueChanged<String> onKey;

  const WxPwdLetterKeyboard({super.key, required this.onKey});

  static Color get _aLineColor => dc(0xFFEAEBEC);
  static Color get _aBgColor => dc(0xFFF7F7F7);

  /// iOS 实测（原IPA截图 1206×2622 @3x ÷1.117 换算）：
  /// 底/分隔线 #ECEDEE、行高 49.3（4行共197）、左下空格为灰色
  static Color get _iLineColor => dc(0xFFECEDEE);
  static Color get _iBgColor => dc(0xFFECEDEE);

  Widget _aKey(String tag, String asset) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onKey(tag);
        },
        child: SizedBox.expand(
          child: Image.asset(asset, fit: BoxFit.fill),
        ),
      ),
    );
  }

  Widget _row(List<Widget> cells, Color lineColor) {
    final children = <Widget>[];
    for (var i = 0; i < cells.length; i++) {
      children.add(cells[i]);
      if (i < cells.length - 1) {
        children.add(Container(width: 1, color: lineColor));
      }
    }
    return Expanded(child: Row(children: children));
  }

  Widget _android() {
    return SizedBox(
      width: double.infinity,
      height: 205,
      child: Container(
        color: _aBgColor,
        child: Column(
          children: [
            _row([
              _aKey('1', RImg.iconWechatKeyboard1Pass),
              _aKey('2', RImg.iconWechatKeyboard2Pass),
              _aKey('3', RImg.iconWechatKeyboard3Pass),
            ], _aLineColor),
            Container(height: 1, color: _aLineColor),
            _row([
              _aKey('4', RImg.iconWechatKeyboard4Pass),
              _aKey('5', RImg.iconWechatKeyboard5Pass),
              _aKey('6', RImg.iconWechatKeyboard6Pass),
            ], _aLineColor),
            Container(height: 1, color: _aLineColor),
            _row([
              _aKey('7', RImg.iconWechatKeyboard7Pass),
              _aKey('8', RImg.iconWechatKeyboard8Pass),
              _aKey('9', RImg.iconWechatKeyboard9Pass),
            ], _aLineColor),
            Container(height: 1, color: _aLineColor),
            _row([
              // 左下空白（white_pass，无点击）
              Expanded(
                child: SizedBox.expand(
                  child: Image.asset(RImg.iconWechatKeyboardWhitePass,
                      fit: BoxFit.fill),
                ),
              ),
              _aKey('0', RImg.iconWechatKeyboard0Pass),
              _aKey('del', RImg.iconWechatKeyboardDeletePass),
            ], _aLineColor),
          ],
        ),
      ),
    );
  }

  Widget _ios() {
    return SizedBox(
      width: double.infinity,
      height: 197,
      child: Container(
        color: _iBgColor,
        child: Column(
          children: [
            // 键盘顶部分割线（123 行上方）
            Container(height: 1, color: _iLineColor),
            _row([
              _aKey('1', RImg.iconWechatKeyboard1Pass),
              _aKey('2', RImg.iconWechatKeyboard2Pass),
              _aKey('3', RImg.iconWechatKeyboard3Pass),
            ], _iLineColor),
            Container(height: 1, color: _iLineColor),
            _row([
              _aKey('4', RImg.iconWechatKeyboard4Pass),
              _aKey('5', RImg.iconWechatKeyboard5Pass),
              _aKey('6', RImg.iconWechatKeyboard6Pass),
            ], _iLineColor),
            Container(height: 1, color: _iLineColor),
            _row([
              _aKey('7', RImg.iconWechatKeyboard7Pass),
              _aKey('8', RImg.iconWechatKeyboard8Pass),
              _aKey('9', RImg.iconWechatKeyboard9Pass),
            ], _iLineColor),
            Container(height: 1, color: _iLineColor),
            _row([
              // iOS 左下为灰色空格（与键盘底色一致，无点击）
              Expanded(
                child: Container(color: _iBgColor),
              ),
              _aKey('0', RImg.iconWechatKeyboard0Pass),
              _aKey('del', RImg.iconWechatKeyboardDeletePass),
            ], _iLineColor),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return (Platform.isIOS || kIosPreview) ? _ios() : _android();
  }
}

/// 支付密码弹层（dialog_wechat_trans_money_pay.xml）
class _TransMoneyPaySheet extends StatefulWidget {
  final String peerName;
  final String amount;
  const _TransMoneyPaySheet({required this.peerName, required this.amount});

  @override
  State<_TransMoneyPaySheet> createState() => _TransMoneyPaySheetState();
}

class _TransMoneyPaySheetState extends State<_TransMoneyPaySheet> {
  String _pwd = '';

  void _onKey(String k) {
    setState(() {
      if (k == 'del') {
        if (_pwd.isNotEmpty) _pwd = _pwd.substring(0, _pwd.length - 1);
      } else if (k != '.' && k != 'done' && _pwd.length < 6) {
        _pwd += k;
      }
    });
    if (_pwd.length == 6) {
      // 输完6位密码 → 关闭密码弹层返回 true，由调用方播加载动画并跳转
      Navigator.of(context).pop(true);
    }
  }

  /// 更改付款方式（dialog_wechat_trans_money_card.xml）
  void _showPayTypeSheet() {
    HapticFeedback.selectionClick();
    showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 标题行：关闭 icon_wechat_pay_down_bg + "选择付款方式" 14sp
                SizedBox(
                  height: 30,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 20,
                        top: 0,
                        bottom: 0,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(RImg.iconWechatPayDownBg,
                                width: 16, height: 16, fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      Center(
                        child: Text('选择付款方式',
                            style: TextStyle(
                                fontSize: 15,
                                color: dc(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                ),
                _line(marginTop: 15),
                // 零钱
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 22),
                      Image.asset(RImg.iconWechatLooseChange,
                          width: 20, height: 20, fit: BoxFit.contain),
                      const SizedBox(width: 16),
                      Text('零钱',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Image.asset(RImg.iconSelectChange,
                            width: 18, height: 13, fit: BoxFit.contain),
                      ),
                    ],
                  ),
                ),
                _line(),
                // 理财分组
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 22, top: 22),
                    child: Text('理财',
                        style: TextStyle(
                            fontSize: 15,
                            color: dc(0xFF707070),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 22, top: 14),
                      child: SizedBox(width: 20, height: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('零钱通',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                            Padding(
                              padding: EdgeInsets.only(bottom: 14),
                              child: Text('由腾安公司提供货币基金销售服务',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: dc(0xFF707070),
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                _line(),
                // 银行卡分组
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 22, top: 22),
                    child: Text('银行卡',
                        style: TextStyle(
                            fontSize: 15,
                            color: dc(0xFF707070),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
                const SizedBox(height: 10),
                // 使用新卡支付
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 22),
                      Image.asset(RImg.iconWechatTransMoneyCard,
                          width: 18, height: 15, fit: BoxFit.contain),
                      const SizedBox(width: 16),
                      Text('使用新卡支付',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(right: 22),
                        child: Image.asset(RImg.iconArrawRight,
                            width: 6, height: 12, fit: BoxFit.contain),
                      ),
                    ],
                  ),
                ),
                _line(),
                SizedBox(
                  height: 58,
                  child: Center(
                    child: Text('本服务由深圳市腾讯计算机系统有限公司提供',
                        style: TextStyle(
                            fontSize: 10,
                            color: dc(0xFF707070),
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

  Widget _line({double marginTop = 0}) {
    return Container(
      margin: EdgeInsets.only(left: 22, right: 20, top: marginTop),
      height: 0.5,
      color: dc(0xFFE2E2E2), // wx_tip_line
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dcCard, // radius_white_12_top
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 关闭 icon_dialog_trans_money_close 25x25 marginTop24 marginStart15 padding5 tint#333
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context, false),
              child: Container(
                width: 25,
                height: 25,
                margin: const EdgeInsets.only(left: 15, top: 24),
                padding: const EdgeInsets.all(5),
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                      dc(0xFF333333), BlendMode.srcIn),
                  child: Image.asset(RImg.iconDialogTransMoneyClose,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          // "向 xx 转账" 16sp #333 marginTop60（相对顶部，close占24+25=49，故净距≈11）
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('向',
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 230),
                child: Text(widget.peerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 17,
                        color: dc(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ),
              Text('转账',
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
          // 金额：¥ 文字 + 35sp bold #333（基线对齐），整体再往下一点
          const SizedBox(height: 6),
          SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('¥',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF333333),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: ['SourceHanSans'])),
                const SizedBox(width: 4),
                Text(widget.amount,
                    style: TextStyle(
                        fontSize: 35,
                        height: 1.15,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF333333),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: ['SourceHanSans'])),
              ],
            ),
          ),
          // 线 marginTop20 marginH20
          Container(
            margin: const EdgeInsets.only(left: 20, right: 20, top: 20),
            height: 0.5,
            color: dc(0xFFE2E2E2),
          ),
          // 支付方式行 marginTop13
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 13),
            child: Row(
              children: [
                Text('支付方式',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF707070),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showPayTypeSheet,
                  child: Row(
                    children: [
                      Text('更改',
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFF707070),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(width: 7),
                      Transform.rotate(
                        angle: 3.1415926 / 2, // rotation 90°
                        child: Image.asset(RImg.iconArrawRight,
                            width: 6, height: 12, fit: BoxFit.contain),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 零钱卡片 #FFF9E5 4圆角 marginH20 marginTop8 paddingV16
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showPayTypeSheet,
            child: Container(
              margin: const EdgeInsets.only(left: 20, right: 20, top: 8),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: dc(0xFFFFF9E5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Image.asset(RImg.iconWechatLooseChange,
                      width: 17, height: 17, fit: BoxFit.contain),
                  const SizedBox(width: 5),
                  Text('零钱',
                      style: TextStyle(
                          fontSize: 13,
                          color: dc(0xFF707070),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: Image.asset(RImg.iconWechatPayTypeSelectTipBg,
                        width: 20, height: 20, fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
          ),
          // 6 格密码 45dp marginH50 marginTop18（bg_gray_trans_money #EDEDED 3圆角，每格margin3.5，●10sp）
          Container(
            height: 45,
            margin: const EdgeInsets.only(left: 50, right: 50, top: 18),
            child: Row(
              children: List.generate(6, (i) {
                final filled = i < _pwd.length;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      color: dc(0xFFEDEDED),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    alignment: Alignment.center,
                    child: filled
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: dc(0xFF000000),
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
                );
              }),
            ),
          ),
          // KeyboardNumberView（密码键盘：数字+字母，左下空白、0、⊗删除）
          // iOS：键盘灰色 #ECEDEE 延伸到底部手势区（与删除键同灰）
          (Platform.isIOS || kIosPreview)
              ? Container(
                  color: dc(0xFFECEDEE),
                  child: SafeArea(
                    top: false,
                    child: WxPwdLetterKeyboard(onKey: _onKey),
                  ),
                )
              : WxPwdLetterKeyboard(onKey: _onKey),
        ],
      ),
    );
  }
}

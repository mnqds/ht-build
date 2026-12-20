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
  bool _showTransferTip = true;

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
    // 原版键盘常驻页面底部，不再有关闭键盘弹层的 pop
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
    // 原版实测：点绿色「转账」后先播 1.5s 微信支付加载动画，再弹出密码输入层
    bool paid = false;
    if (face == PayVerifyResult.success) {
      paid = true;
    } else {
      showAppDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: const Color(0x66000000),
        builder: (_) => const WechatPayLoading(),
      );
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      Navigator.of(context).pop();
      paid = (await _showPaySheet(v)) == true;
    }
    if (paid && mounted) {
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
        Navigator.of(context).pushReplacement<void, ({String amount, bool mine})>(
          wxSuccessSlideRoute<void>(WxTransMoneySuccessPage(
            amount: fmtTransMoney(v),
            peerName: _isMine
                ? WxProfileStore.instance.name
                : widget.peer.displayName,
          )),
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
        actionAsset: RImg.iconWechatKeyboardDrawThree,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            // 状态栏 #EAEAEA + 标题栏 40dp：仅返回键（原版实测）
            Container(
              color: dc(0xFFEDEDED),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEAEAEA)),
                  SizedBox(
                    height: 40,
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
            // 顶部区（原版星图实测 2026-12-19 二次校准：高 89.7dp，
            // 标题左 23 上 27.3：16sp Medium #181818；副标题 13sp Medium #888888 间距 8.8）
            SizedBox(
              height: 89.7,
              child: Stack(
                children: [
                  Positioned(
                    left: 23,
                    top: 27.3,
                    right: 68,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _editRealName,
                            child: Text('转账给 $_displayName($_maskedName)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.2,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF181818),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          const SizedBox(height: 8.8),
                          if (_wxIdText.isNotEmpty)
                            Text(
                              '微信号：$_wxIdText',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.2,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF888888),
                                  fontFamily: 'SourceHanSans'),
                            ),
                        ],
                      ),
                  ),
                  Positioned(
                    right: 22.5,
                    top: 22.7,
                    child: GestureDetector(
                      // 对标原 g 类：P(头像) 点击切换 isMine（转账给 好友/自己）
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _isMine = !_isMine),
                      child: avatarImage(_avatar, width: 35, height: 35),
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
                      padding: const EdgeInsets.only(left: 26.7, top: 26),
                      child: Text('转账金额',
                          style: TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: dc(0xFF181818),
                              fontFamily: 'SourceHanSans')),
                    ),
                    // ll_money：¥ 文字 + 金额基线对齐
                    // 点击金额区弹出键盘弹层（对标原版 WechatTransMoneyDialog：
                    // 点 edt_input 金额区弹出、无遮罩变暗、点外取消）
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.only(left: 26.7, top: 19),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            // 原版实测：¥ 28sp bold（字形高约 23.7dp，左 26.7dp）
                            Text('¥',
                                style: TextStyle(
                                    fontSize: 28,
                                    height: 1.0,
                                    fontWeight: FontWeight.bold,
                                    color: dc(0xFF000000),
                                    fontFamily: 'WeChatSans',
                                    fontFamilyFallback: const [
                                      'SourceHanSans'
                                    ])),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _moneyText,
                                style: TextStyle(
                                  fontSize: 40,
                                  height: 1.0,
                                  fontWeight: FontWeight.bold,
                                  color: dc(0xFF000000),
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: const ['SourceHanSans'],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // 分隔线 1px #E6E6E6（原版实测：金额行下方约 10dp，左右 27dp）
                    Container(
                      margin:
                          const EdgeInsets.only(left: 27, right: 27, top: 12),
                      height: 1,
                      color: dc(0xFFE6E6E6),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editNote,
                      child: Container(
                        margin: const EdgeInsets.only(left: 26.7, top: 24),
                        constraints: const BoxConstraints(
                            minWidth: 100, minHeight: 25),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _note.isEmpty ? '添加转账说明' : _note,
                          style: TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans'),
                        ),
                      ),
                    ),
                    if (_showTransferTip)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, right: 12, top: 27),
                        child: Container(
                          height: 34.5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD7F6E6),
                            borderRadius: BorderRadius.circular(17.25),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Text('点击页面头部可自定义转账提示哦~',
                                    maxLines: 1,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF07C160),
                                        fontFamily: 'SourceHanSans')),
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    setState(() => _showTransferTip = false),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Icon(Icons.close,
                                      size: 16, color: Color(0xFF8FD3B0)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // 原版：数字键盘常驻页面底部（195dp）
            WxMoneyKeyboard(
              onKey: _onKey,
              onDone: _onKeyDone,
              actionAsset: RImg.iconWechatKeyboardDrawThree,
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

  // ---------- 原版星图实测（2026-12-19 二次校准，逐像素量取 cr.png）----------
  // 总高 193.3dp；底色 #F7F7F7；左右边距 7.33/7.67，上 6.33，下 7.67；
  // 4 列等宽 80.7dp，4 行等高 39.3dp，行列缝隙均 7.67dp；
  // 键为纯白圆角 5.5、无描边无阴影；数字 22sp Medium #111；
  // 绿色「转账」跨第 2~4 行（高 132.7dp），文字 17sp Medium 白；删除图标 19.5×14。
  Widget _key(String tag, Widget child, {bool isDone = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        if (isDone) {
          onDone();
        } else {
          onKey(tag);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDone ? const Color(0xFF07C160) : dcCard,
          borderRadius: BorderRadius.circular(5.5),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  Widget _digitKey(String d) => Text(d,
      style: const TextStyle(
          fontSize: 22,
          height: 1.0,
          fontWeight: FontWeight.w500,
          color: Color(0xFF111111),
          fontFamily: 'WeChatSans',
          fontFamilyFallback: ['SourceHanSans']));

  Widget _android() {
    const gap = 7.67;
    return Container(
      height: 193.3,
      color: dc(0xFFF7F7F7),
      padding: const EdgeInsets.fromLTRB(7.33, 6.33, 7.67, 7.67),
      child: LayoutBuilder(builder: (_, c) {
        final w = c.maxWidth, h = c.maxHeight;
        final kw = (w - gap * 3) / 4;
        final kh = (h - gap * 3) / 4;
        double lx(int col) => col * (kw + gap);
        double ty(int row) => row * (kh + gap);
        return Stack(
          children: [
            for (var i = 0; i < 3; i++)
              Positioned(
                left: lx(i),
                top: ty(0),
                width: kw,
                height: kh,
                child: _key('${i + 1}', _digitKey('${i + 1}')),
              ),
            Positioned(
              left: lx(3),
              top: ty(0),
              width: kw,
              height: kh,
              child: _key(
                  'del',
                  Image.asset(RImg.wxKeypadDelete,
                      width: 19.5, height: 14, fit: BoxFit.contain)),
            ),
            for (var i = 0; i < 3; i++)
              Positioned(
                left: lx(i),
                top: ty(1),
                width: kw,
                height: kh,
                child: _key('${i + 4}', _digitKey('${i + 4}')),
              ),
            for (var i = 0; i < 3; i++)
              Positioned(
                left: lx(i),
                top: ty(2),
                width: kw,
                height: kh,
                child: _key('${i + 7}', _digitKey('${i + 7}')),
              ),
            Positioned(
              left: 0,
              top: ty(3),
              width: kw * 2 + gap,
              height: kh,
              child: _key('0', _digitKey('0')),
            ),
            Positioned(
              left: lx(2),
              top: ty(3),
              width: kw,
              height: kh,
              child: _key('.', _digitKey('.')),
            ),
            Positioned(
              left: lx(3),
              top: ty(1),
              width: kw,
              height: kh * 3 + gap * 2,
              child: _key(
                  'done',
                  const Text('转账',
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                  isDone: true),
            ),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(top: false, child: _android());
  }
}

/// 原版星图支付密码键盘（2026-12-19 实测）：
/// 白底 3 列 × 4 行，行高 48.7dp；细线 #E5E5E5；数字 24sp w500 #111；
/// 左下空格 #EFEFEF，右下黑色删除图标（原包 wechat-keypad-delete）；总高 194.3dp。
class WxPwdLetterKeyboard extends StatelessWidget {
  final ValueChanged<String> onKey;

  const WxPwdLetterKeyboard({super.key, required this.onKey});

  static Color get _line => dc(0xFFE5E5E5);

  Widget _cell({
    required String tag,
    Widget? child,
    Color? bg,
    bool tap = true,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tap
            ? () {
                HapticFeedback.selectionClick();
                onKey(tag);
              }
            : null,
        child: Container(
          color: bg ?? dcCard,
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }

  Widget _digit(String d) => Text(d,
      style: const TextStyle(
          fontSize: 24,
          height: 1.0,
          fontWeight: FontWeight.w500,
          color: Color(0xFF111111),
          fontFamily: 'SourceHanSans'));

  Widget _row(List<Widget> cells) {
    final children = <Widget>[];
    for (var i = 0; i < cells.length; i++) {
      children.add(cells[i]);
      if (i < cells.length - 1) {
        children.add(Container(width: 0.7, color: _line));
      }
    }
    return Expanded(child: Row(children: children));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 194.3,
      child: ColoredBox(
        color: dcCard,
        child: Column(
          children: [
            _row([
              _cell(tag: '1', child: _digit('1')),
              _cell(tag: '2', child: _digit('2')),
              _cell(tag: '3', child: _digit('3')),
            ]),
            Container(height: 0.7, color: _line),
            _row([
              _cell(tag: '4', child: _digit('4')),
              _cell(tag: '5', child: _digit('5')),
              _cell(tag: '6', child: _digit('6')),
            ]),
            Container(height: 0.7, color: _line),
            _row([
              _cell(tag: '7', child: _digit('7')),
              _cell(tag: '8', child: _digit('8')),
              _cell(tag: '9', child: _digit('9')),
            ]),
            Container(height: 0.7, color: _line),
            _row([
              // 左下灰色空格（无点击）
              _cell(tag: '', bg: dc(0xFFEFEFEF), tap: false),
              _cell(tag: '0', child: _digit('0')),
              _cell(
                tag: 'del',
                child: Image.asset(RImg.wxKeypadDelete,
                    width: 24, height: 24, fit: BoxFit.contain),
              ),
            ]),
          ],
        ),
      ),
    );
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
        color: dcCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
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
                margin: const EdgeInsets.only(left: 15, top: 18),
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
          const SizedBox(height: 15),
          // 原版：17sp Medium #111111 单行居中
          Text('向${widget.peerName}转账',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 17,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: dc(0xFF111111),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 2),
          // 金额：¥ 30sp + 42sp bold（原版实测 ¥ 字形高约 25dp，数字约 28dp）
          SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('¥',
                    style: TextStyle(
                        fontSize: 30,
                        height: 1.0,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF111111),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: const ['SourceHanSans'])),
                const SizedBox(width: 4),
                Text(widget.amount,
                    style: TextStyle(
                        fontSize: 42,
                        height: 1.0,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF111111),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: const ['SourceHanSans'])),
              ],
            ),
          ),
          // 分隔线（原版：距面板顶 141dp，左右 18dp，#EBEBEB）
          Container(
            margin: const EdgeInsets.only(left: 18, right: 18, top: 12),
            height: 0.7,
            color: dc(0xFFEBEBEB),
          ),
          // 付款方式行：15sp #888888
          Padding(
            padding: const EdgeInsets.only(left: 18, right: 18, top: 9),
            child: Row(
              children: [
                Text('付款方式',
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF888888),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showPayTypeSheet,
                  child: Row(
                    children: [
                      Text('更改',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF888888),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(width: 3),
                      Icon(Icons.expand_more,
                          size: 18, color: dc(0xFF888888)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 零钱卡片：原版实测 #FBF6E7，左右 18dp，高约 46dp
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showPayTypeSheet,
            child: Container(
              margin: const EdgeInsets.only(left: 18, right: 18, top: 8.5),
              padding: const EdgeInsets.symmetric(vertical: 13.5),
              decoration: BoxDecoration(
                color: dc(0xFFFBF6E7),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Image.asset(RImg.wxPayBalanceCoin,
                      width: 20, height: 20, fit: BoxFit.contain),
                  const SizedBox(width: 8),
                  Text('零钱',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.15,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Image.asset(RImg.wxPayCheck,
                        width: 20, height: 20, fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
          ),
          // 6 格密码：原版实测 每格 37.7×38dp、间距 7.7dp、#EFEFEF、圆角 3
          Container(
            height: 38,
            margin: const EdgeInsets.only(left: 48.6, right: 48.6, top: 21),
            child: Row(
              children: List.generate(6, (i) {
                final filled = i < _pwd.length;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3.85),
                    decoration: BoxDecoration(
                      color: dc(0xFFEFEFEF),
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
          // 原版密码键盘：白色 3×4 细线网格，高 194.3dp，顶部间距 21dp
          const SizedBox(height: 21),
          WxPwdLetterKeyboard(onKey: _onKey),
        ],
      ),
    );
  }
}

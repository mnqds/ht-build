import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/wx_bank_list.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart' show avatarImage, AppPageRoute;
import '../../widgets/common/wx_dialogs.dart' show showWxBottomMenu;
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_bank_edit_page.dart';
import '../../res/app_transitions.dart';

/// 支付宝模块通用弹窗（严格对标原 APK dialog XML 规格）

/// AliKeyboardDialog（dialog_alipay_keyboard.xml）：
/// 260dp 白底贴底、无遮罩；38dp 返回头 + 4×4 数字键盘 + 右侧大「提现」按钮占 3 行。
/// 回调：onKey(数字/.) / onDelete() 返回删除后是否为空 / onDone()。
Future<void> showAliKeyboard(
  BuildContext context, {
  required void Function(String key) onKey,
  required bool Function() onDelete,
  required VoidCallback onDone,
  VoidCallback? onSure,
  bool hasContent = false,
  String doneText = '提现',
  Color doneColor = const Color(0xFF1678FF),
  bool transferTip = false,
  bool requireContent = false,
  // 原版转账键盘常驻底部，点页面头部/其它区域仍可交互；true 时不拦截上方点击
  bool passThrough = false,
  // passThrough 模式下键盘上方区域的点击回调；返回 true 时关闭键盘浮层
  bool Function(Offset local)? onTopTap,
}) async {
  var doneCalled = false;
  Widget buildBody(BuildContext ctx) => _AliKeyboardBody(
        onKey: onKey,
        onDelete: onDelete,
        onDone: () {
          doneCalled = true;
          onDone();
        },
        onSure: onSure,
        hasContent: hasContent,
        doneText: doneText,
        doneColor: doneColor,
        transferTip: transferTip,
        requireContent: requireContent,
      );
  if (passThrough) {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 160),
      transitionBuilder: (c, a, s, child) =>
          FadeTransition(opacity: a, child: child),
      pageBuilder: (ctx, _, __) => Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapUp: (d) {
                  if (onTopTap != null && onTopTap!(d.localPosition)) {
                    Navigator.of(ctx).pop();
                  }
                },
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
                child: buildBody(ctx),
              ),
            ),
          ],
        ),
      ),
    );
    if (!doneCalled) onDone();
    return;
  }
  await showAppSheet(
    context: context,
    backgroundColor: transferTip ? Colors.transparent : Colors.white,
    barrierColor: Colors.transparent,
    isDismissible: true,
    enableDrag: false,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(),
    builder: (_) => buildBody(context),
  );
  if (!doneCalled) onDone();
}

class _AliKeyboardBody extends StatefulWidget {
  final void Function(String key) onKey;
  final bool Function() onDelete;
  final VoidCallback onDone;
  final VoidCallback? onSure;
  final bool hasContent;
  final String doneText;
  final Color doneColor;
  final bool transferTip;
  final bool requireContent;
  const _AliKeyboardBody({
    required this.onKey,
    required this.onDelete,
    required this.onDone,
    this.onSure,
    required this.hasContent,
    this.doneText = '提现',
    this.doneColor = const Color(0xFF1678FF),
    this.transferTip = false,
    this.requireContent = false,
  });

  @override
  State<_AliKeyboardBody> createState() => _AliKeyboardBodyState();
}

class _AliKeyboardBodyState extends State<_AliKeyboardBody> {
  /// 有内容时右侧跨行按钮为蓝底白字；无内容且 requireContent 时为 #F4F4F4 无文字
  static const _disabled = Color(0xFFF4F4F4);
  late bool _hasContent;
  bool _tipVisible = true;

  @override
  void initState() {
    super.initState();
    _hasContent = widget.hasContent;
  }

  bool get _sureEnabled => !widget.requireContent || _hasContent;

  static const _font =
      TextStyle(fontSize: 27, color: Colors.black, fontFamily: 'AlipayNumber');

  Widget _vLine(double top, double bottom) => Container(
      width: 1,
      margin: EdgeInsets.only(top: top, bottom: bottom),
      color: const Color(0xFFEEEEEE));

  Widget _key(String label, {String? tag, int flex = 1}) {
    final k = tag ?? label;
    return Expanded(
      flex: flex,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          if (k == 'del') {
            final empty = widget.onDelete();
            setState(() => _hasContent = !empty);
            return;
          }
          setState(() => _hasContent = true);
          widget.onKey(k);
        },
        child: Center(
          child: k == 'del'
              ? Image.asset(RImg.iconAliPayDelete,
                  width: 23, fit: BoxFit.contain)
              : Text(label, style: _font),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _sureEnabled;
    final sure = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!enabled) return;
        Navigator.of(context).pop();
        (widget.onSure ?? widget.onDone)();
      },
      child: Container(
        color: enabled ? widget.doneColor : _disabled,
        alignment: Alignment.center,
        child: enabled
            ? Text(widget.doneText,
                style: const TextStyle(
                    fontSize: 17,
                    color: Colors.white,
                    fontFamily: 'AlipayNumber'))
            : null,
      ),
    );
    final keyboard = Container(
      color: Colors.white,
      child: SizedBox(
        // 原版同机实测：红包键盘首行从 1772px 开始，四行各 143px
        height: widget.transferTip
            ? 287
            : 231.7 +
                (MediaQuery.of(context).padding.bottom > 30
                    ? MediaQuery.of(context).padding.bottom
                    : 0),
        child: Column(
          children: [
            if (widget.transferTip)
              const SizedBox(
                height: 12,
                child: Center(
                  child: Text('转账保障中',
                      style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFFCCCCCC),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            // 40dp 返回头：点击关闭 + 下箭头
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Navigator.of(context).pop();
                widget.onDone();
              },
              child: SizedBox(
                height: 40,
                child: Center(
                  child: Transform.rotate(
                    angle: 3.14159 / 2,
                    child: Image.asset(RImg.iconArrawRight,
                        width: 7,
                        height: 12,
                        fit: BoxFit.contain,
                        color: const Color(0xFF9B9B9B),
                        colorBlendMode: BlendMode.srcIn),
                  ),
                ),
              ),
            ),
            const SizedBox(
                height: 1, child: ColoredBox(color: Color(0xFFEEEEEE))),
            // 键盘区：左 3 列 4 行（123/456/789/.0⌫）列对齐；
            // 右列上为空白格、下为大按钮跨 3 行（对标 dialog_alipay_keyboard.xml 4×4）
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        Expanded(
                            child: Row(children: [
                          _key('1'),
                          _vLine(0, 0),
                          _key('2'),
                          _vLine(0, 0),
                          _key('3'),
                        ])),
                        const SizedBox(
                            height: 1,
                            child: ColoredBox(color: Color(0xFFEEEEEE))),
                        Expanded(
                            child: Row(children: [
                          _key('4'),
                          _vLine(0, 0),
                          _key('5'),
                          _vLine(0, 0),
                          _key('6'),
                        ])),
                        const SizedBox(
                            height: 1,
                            child: ColoredBox(color: Color(0xFFEEEEEE))),
                        Expanded(
                            child: Row(children: [
                          _key('7'),
                          _vLine(0, 0),
                          _key('8'),
                          _vLine(0, 0),
                          _key('9'),
                        ])),
                        const SizedBox(
                            height: 1,
                            child: ColoredBox(color: Color(0xFFEEEEEE))),
                        Expanded(
                            child: Row(children: [
                          _key('0', flex: 2),
                          _vLine(0, 0),
                          _key('.'),
                        ])),
                      ],
                    ),
                  ),
                  Container(width: 1, color: const Color(0xFFEEEEEE)),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _key('', tag: 'del'),
                        const SizedBox(
                            height: 1,
                            child: ColoredBox(color: Color(0xFFEEEEEE))),
                        Expanded(flex: 3, child: sure),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!widget.transferTip &&
                MediaQuery.of(context).padding.bottom > 30)
              SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
    if (!widget.transferTip) return keyboard;
    return SizedBox(
      height: _tipVisible ? 332.33 : 287,
      child: Column(
        children: [
          if (_tipVisible) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.67),
              child: Container(
                height: 34.33,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8F1FF), Color(0xFFEEF5FF)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('点击页面头部可自定义转账提示哦~',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _tipVisible = false),
                      child: SizedBox(
                        width: 30,
                        height: 34.33,
                        child: Center(
                          child: Image.asset(RImg.iconAliClose,
                              width: 12,
                              height: 12,
                              color: const Color(0xFF8AA7C0),
                              colorBlendMode: BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 11),
          ],
          keyboard,
        ],
      ),
    );
  }
}

/// 支付方式弹窗（dialog_zfb_trans_money_pay.xml）：贴底白 12 圆角。
Future<void> showZfbPaySheet(
  BuildContext context, {
  required String title,
  required String money,
  required VoidCallback onPaySuccess,
  VoidCallback? onUsePassword,
}) {
  return showAppSheet(
    context: context,
    backgroundColor: Colors.white,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: SizedBox(
                width: 35,
                height: 35,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(RImg.iconAliClose, fit: BoxFit.contain),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(top: 15, right: 15),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onUsePassword == null
                    ? null
                    : () {
                        Navigator.pop(context);
                        onUsePassword();
                      },
                child: const Text('使用密码',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF546A8F),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 11),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text('¥',
                    style: TextStyle(
                        fontSize: 30,
                        color: Color(0xFF333333),
                        fontFamily: 'AlipayNumber')),
              ),
              Text(money,
                  style: const TextStyle(
                      fontSize: 45,
                      color: Color(0xFF333333),
                      fontFamily: 'AlipayNumber')),
            ],
          ),
        ),
        Container(
          height: 41 + 9 + 5 + 13 + 10 + 1,
          margin: const EdgeInsets.fromLTRB(11, 41, 11, 0),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Image.asset(RImg.iconAlipayMine4,
                        width: 18, height: 18, fit: BoxFit.contain),
                    const SizedBox(width: 8),
                    const Text('余额宝',
                        style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Image.asset(RImg.iconAliPayDialogSelect,
                          width: 14, height: 10, fit: BoxFit.contain),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 0.5,
                margin: const EdgeInsets.only(left: 38),
                color: const Color(0x66E4E5E7),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Transform.rotate(
                  angle: 3.14159 / 2,
                  child: Image.asset(RImg.iconAlipayLeftTotalAssets,
                      width: 6, height: 10, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
            onPaySuccess();
          },
          child: Container(
            width: double.infinity,
            height: 42,
            margin: const EdgeInsets.fromLTRB(14, 72, 14, 36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF1677FE),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Text('立即付款',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 20),
          child: Text('本服务由支付宝(杭州)信息技术有限公司提供',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFFCCCCCC),
                  fontFamily: 'SourceHanSans')),
        ),
      ],
    ),
  );
}

/// 指纹验证弹窗（dialog_zfb_pay_verify.xml）：315dp 底部白 12 顶圆角。
Future<void> showZfbPayVerifySheet(
  BuildContext context, {
  required VoidCallback onSure,
  VoidCallback? onUsePassword,
}) {
  return showAppSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (_) => SizedBox(
      height: 282,
      child: Stack(
        children: [
          Positioned(
            left: 15,
            top: 15,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: SizedBox(
                width: 25,
                height: 25,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Image.asset(RImg.iconDialogTransMoneyClose,
                      fit: BoxFit.contain, color: const Color(0xFF888888)),
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            top: 21,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onUsePassword == null
                  ? null
                  : () {
                      Navigator.pop(context);
                      onUsePassword();
                    },
              child: const Text('使用密码',
                  style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF1678FF),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 115,
            child: Center(
              child: Text('请验证指纹',
                  style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 60,
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  onSure();
                },
                child: Image.asset(RImg.iconAlipayFingerprintTipBg,
                    width: 58, height: 52, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 原IPA支付密码弹窗（仅iOS端使用）：贴底白 12 顶圆角。
/// 「请输入支付密码」+ 副标题 + 金额 + 支付方式单选卡（账户余额/余额宝/
/// 中国银行储蓄卡(9999)，可折叠）+ 6 格密码框 + 数字键盘。
/// 输入满 6 位自动关闭并回调 onSure（模拟器任意密码均可）。
/// 像素参数实测自原IPA截图（1206×2622 @3x）。
Future<void> showZfbPayPasswordSheet(
  BuildContext context, {
  required String subtitle,
  required String money,
  required VoidCallback onSure,
  bool android = false,
}) {
  return showAppSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    showDragHandle: false,
    builder: (_) => _ZfbPayPasswordSheet(
        subtitle: subtitle, money: money, android: android, onSure: onSure),
  );
}

class _ZfbPayPasswordSheet extends StatefulWidget {
  final String subtitle;
  final String money;
  final bool android;
  final VoidCallback onSure;
  const _ZfbPayPasswordSheet(
      {required this.subtitle,
      required this.money,
      required this.android,
      required this.onSure});

  @override
  State<_ZfbPayPasswordSheet> createState() => _ZfbPayPasswordSheetState();
}

class _ZfbPayPasswordSheetState extends State<_ZfbPayPasswordSheet> {
  static const _blue = Color(0xFF3775F6); // 勾选/焦点框蓝（原版实测 #3775F6）
  static const _cardBg = Color(0xFFFBFBFE); // 支付方式卡底（实测）
  static const _rowSel = Color(0xFFEBF2FD); // 选中行浅蓝底（实测）
  static const _kbGray = Color(0xFFEFEFEF); // 键盘灰（实测）
  static const _sep = Color(0xFFEDF0F6); // 卡内分割线（实测）

  final List<int> _pwd = [];
  int _method = 0;
  bool _expanded = true;

  /// android：false = 支付方式面板（底部蓝色「付款」）；true = 六位密码页
  bool _pwdStage = false;

  /// 支付方式（原IPA）：账户余额 / 余额宝 / 银行卡（读 store 回显，含卡号后四位）；
  /// 未绑卡时第三行为「添加银行卡付款」入口
  List<(String, String, bool)> _methods() {
    final store = ZfbThemeStore.instance;
    final bank = store.blackBankName;
    final last4 = store.blackBankLast4;
    var logo = RImg.iconBankLogoBoc6;
    for (final e in kWxBankList) {
      if (e.$1 == bank) {
        logo = e.$2;
        break;
      }
    }
    if (widget.android) {
      final bankName = bank.isEmpty ? '交通银行' : bank;
      final tail = last4.isEmpty ? '6666' : last4;
      return [
        ('账户余额', '', false),
        ('$bankName储蓄卡($tail)', logo, false),
        ('添加银行卡付款', '', true),
      ];
    }
    return [
      ('账户余额', RImg.iconAliPay, false),
      ('余额宝', RImg.iconAlipayMine4, false),
      if (last4.isNotEmpty)
        ('$bank储蓄卡 ($last4)', logo, false)
      else
        ('添加银行卡付款', RImg.iconBankLogoBoc6, true),
    ];
  }

  void _input(int d) {
    if (_pwd.length >= 6) return;
    HapticFeedback.selectionClick();
    setState(() => _pwd.add(d));
    if (_pwd.length == 6) {
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        Navigator.pop(context);
        widget.onSure();
      });
    }
  }

  void _delete() {
    if (_pwd.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pwd.removeLast());
  }

  Widget _methodRow(int i) {
    final m = _methods()[i];
    final isLink = m.$3;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isLink
          ? () => Navigator.of(context)
                  .push(AppPageRoute(builder: (_) => const ZfbBankEditPage()))
                  .then((_) {
                if (mounted) setState(() {});
              })
          : () => setState(() => _method = i),
      child: SizedBox(
        height: widget.android ? 57 : 33,
        child: Row(
          children: [
            SizedBox(width: widget.android ? 12 : 17),
            Image.asset(m.$2,
                width: widget.android ? 17 : 18,
                height: widget.android ? 17 : 18,
                fit: BoxFit.contain),
            const SizedBox(width: 12),
            if (widget.android)
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.$1,
                      style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1A1A1A),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 2),
                  Text(isLink ? '银行卡' : (i == 0 ? '支付工具' : '银行卡'),
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ],
              )
            else
              Text(m.$1,
                  style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF1A1A1A),
                      fontFamily: 'SourceHanSans')),
            const Spacer(),
            Padding(
              padding: EdgeInsets.only(right: widget.android ? 14 : 19),
              child: isLink && widget.android
                  ? Image.asset(RImg.iconArrawRight,
                      width: 6, height: 10, fit: BoxFit.contain)
                  : i == _method
                      ? Image.asset(RImg.iconAliPayDialogSelect,
                          width: widget.android ? 15 : 14.3,
                          height: widget.android ? 11 : 10.3,
                          fit: BoxFit.contain)
                      : const SizedBox(width: 14.3, height: 10.3),
            ),
          ],
        ),
      ),
    );
  }

  /// Android 支付方式行图标：账户余额=蓝底白¥圆标 / 银行=银行 Logo / 添加卡=蓝色卡片
  Widget _androidMethodIcon(int i, String asset) {
    if (i == 0) {
      return Container(
        width: 17,
        height: 17,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            color: Color(0xFF1677FF), shape: BoxShape.circle),
        child: const Text('¥',
            style: TextStyle(
                fontSize: 11,
                height: 1.0,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontFamily: 'AlipayNumber')),
      );
    }
    if (i == 2 || asset.isEmpty) {
      return SizedBox(
        width: 17,
        height: 17,
        child: Center(
          child: Container(
            width: 17,
            height: 13,
            decoration: BoxDecoration(
                color: const Color(0xFF1677FF),
                borderRadius: BorderRadius.circular(2.5)),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                  margin: const EdgeInsets.only(top: 2.4),
                  height: 2.4,
                  color: Colors.white),
            ),
          ),
        ),
      );
    }
    return Image.asset(asset, width: 17, height: 17, fit: BoxFit.contain);
  }

  /// Android 支付方式行（原版实测：行高 55.3dp，选中行浅蓝 #E7EEFD r8，
  /// 名称 16.5sp w600，副标题 12.5sp #999，右侧蓝色勾选/箭头）
  Widget _androidMethodRow(int i, List<(String, String, bool)> methods) {
    final m = methods[i];
    final isLink = m.$3;
    final selected = i == _method;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isLink
          ? () => Navigator.of(context)
                  .push(AppPageRoute(builder: (_) => const ZfbBankEditPage()))
                  .then((_) {
                if (mounted) setState(() {});
              })
          : () => setState(() => _method = i),
      child: Container(
        height: 55.3,
        margin: const EdgeInsets.symmetric(horizontal: 5.3),
        padding: const EdgeInsets.only(left: 8, right: 4),
        decoration: BoxDecoration(
          color: selected ? _rowSel : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            _androidMethodIcon(i, m.$2),
            const SizedBox(width: 8.7),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111111),
                          fontFamily: 'SourceHanSans',
                          height: 1.15)),
                  const SizedBox(height: 2.5),
                  Text(i == 0 ? '支付工具' : '银行卡',
                      style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans',
                          height: 1.1)),
                ],
              ),
            ),
            if (isLink)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Image.asset(RImg.iconArrawRight,
                    width: 7,
                    height: 12,
                    fit: BoxFit.contain,
                    color: const Color(0xFFB5B5B5),
                    colorBlendMode: BlendMode.srcIn),
              )
            else if (selected)
              Padding(
                padding: const EdgeInsets.only(right: 1),
                child: Image.asset(RImg.iconAliPayDialogSelect,
                    width: 21, height: 15, fit: BoxFit.contain),
              )
            else
              const SizedBox(width: 21),
          ],
        ),
      ),
    );
  }

  /// Android 支付密码面板（原版实测 1080×2344：贴底 605.3dp 渐变面板，
  /// 顶部 ×、居中「向XX转账」、大金额、支付方式卡 + 折叠箭头、
  /// 6 个独立密码框、3×4 网格数字键盘 + 浅灰删除键）
  Widget _buildAndroid(BuildContext context) {
    final methods = _methods();
    final visibleRows = _expanded ? methods.length : 1;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final padB = bottomPad > 0 ? bottomPad : 18.0;
    const lineCol = Color(0xFFE8ECF3);

    Widget cell({
      required Widget child,
      bool rightLine = true,
      bool bottomLine = true,
      Color bg = const Color(0xFFF8FAFE),
      VoidCallback? onTap,
    }) {
      final w = Container(
        height: 45.25,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            right: rightLine
                ? const BorderSide(color: lineCol, width: 1)
                : BorderSide.none,
            bottom: bottomLine
                ? const BorderSide(color: lineCol, width: 1)
                : BorderSide.none,
          ),
        ),
        child: child,
      );
      return onTap == null
          ? w
          : GestureDetector(
              behavior: HitTestBehavior.opaque, onTap: onTap, child: w);
    }

    Widget digit(String d, {bool rightLine = true, bool bottomLine = true}) =>
        cell(
          rightLine: rightLine,
          bottomLine: bottomLine,
          onTap: () => _input(int.parse(d)),
          child: Text(d,
              style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111111),
                  height: 1.0,
                  fontFamily: 'AlipayNumber')),
        );

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE6EEFC), Color(0xFFF0F2FD), Color(0xFFF6F3FA)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // × 关闭（中心距顶 23.7dp）
          SizedBox(
            height: 47.4,
            child: Stack(
              children: [
                Positioned(
                  left: 12.7,
                  top: 12.7,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: Center(
                        child: Image.asset(RImg.iconAliClose,
                            width: 10,
                            height: 10,
                            fit: BoxFit.contain,
                            color: const Color(0xFF444444),
                            colorBlendMode: BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 20,
            child: Center(
              child: Text(widget.subtitle,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                      fontFamily: 'SourceHanSans',
                      height: 1.0)),
            ),
          ),
          SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text('¥',
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111111),
                          height: 1.0,
                          fontFamily: 'AlipayNumber')),
                ),
                const SizedBox(width: 2),
                Text(widget.money,
                    style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        height: 1.0,
                        fontFamily: 'AlipayNumber')),
              ],
            ),
          ),
          const SizedBox(height: 16.6),
          // 支付方式卡：白底 r11，高 204.7dp
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 13),
            padding: const EdgeInsets.only(top: 5.3),
            decoration: BoxDecoration(
              color: const Color(0xFFFBFCFE),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Column(
              children: [
                for (var r = 0; r < visibleRows; r++)
                  _androidMethodRow(_expanded ? r : _method, methods),
                Container(
                  height: 33.3,
                  alignment: Alignment.center,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: SizedBox(
                      width: 44,
                      height: 33.3,
                      child: Center(
                        child: Transform.rotate(
                          angle: 3.14159 / 2,
                          child: Image.asset(RImg.iconArrawRight,
                              width: 11,
                              height: 18,
                              fit: BoxFit.contain,
                              color: const Color(0xFF333333),
                              colorBlendMode: BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.3),
          // 6 个独立密码框：45.3dp 高、9.3dp 间距、r9、当前格深蓝描边
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Row(
              children: [
                for (var i = 0; i < 6; i++) ...[
                  if (i > 0) const SizedBox(width: 9.3),
                  Expanded(
                    child: Container(
                      height: 45.3,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFD),
                        borderRadius: BorderRadius.circular(9),
                        border: i == _pwd.length
                            ? Border.all(
                                color: const Color(0xFF4D5486), width: 1.4)
                            : null,
                      ),
                      child: i < _pwd.length
                          ? Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF111111),
                                  shape: BoxShape.circle),
                            )
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 数字键盘：3 列 × 4 行，行高 45.25dp，底部右格浅灰
          Row(children: [
            Expanded(child: digit('1')),
            Expanded(child: digit('2')),
            Expanded(child: digit('3', rightLine: false)),
          ]),
          Row(children: [
            Expanded(child: digit('4')),
            Expanded(child: digit('5')),
            Expanded(child: digit('6', rightLine: false)),
          ]),
          Row(children: [
            Expanded(child: digit('7')),
            Expanded(child: digit('8')),
            Expanded(child: digit('9', rightLine: false)),
          ]),
          Row(children: [
            Expanded(child: cell(bottomLine: false, child: const SizedBox())),
            Expanded(
                child: cell(
                    bottomLine: false,
                    onTap: () => _input(0),
                    child: const Text('0',
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111111),
                            height: 1.0,
                            fontFamily: 'AlipayNumber')))),
            Expanded(
                child: cell(
              rightLine: false,
              bottomLine: false,
              bg: const Color(0xFFE3E6F0),
              onTap: _delete,
              child: Image.asset(RImg.iconAliKeyboardDelete,
                  width: 25, height: 25, fit: BoxFit.contain),
            )),
          ]),
          SizedBox(height: padB),
        ],
      ),
    );
  }

  static const double _kbRowH = 51.3; // 原版实测 172px ÷ 3.35

  Widget _kbKey(String label) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _input(int.parse(label)),
      child: Container(
        height: widget.android ? _kbRowH : 52,
        color: Colors.white,
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                fontSize: widget.android ? 21 : 25,
                color: Colors.black,
                fontFamily: 'AlipayNumber')),
      ),
    );
  }

  Widget _kbRow(String a, String b, String c) {
    return Row(children: [
      Expanded(child: _kbKey(a)),
      Container(
          width: 1, height: widget.android ? _kbRowH : 52, color: _kbGray),
      Expanded(child: _kbKey(b)),
      Container(
          width: 1, height: widget.android ? _kbRowH : 52, color: _kbGray),
      Expanded(child: _kbKey(c)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.android) return _buildAndroid(context);
    final visibleRows = _expanded ? _methods().length : 1;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final showPwd = !widget.android || _pwdStage;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: widget.android
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE9F2FD),
                  Color(0xFFF4F9FF),
                  Color(0xFFF7F9FF),
                ],
                stops: [0, 0.5, 1],
              )
            : null,
        color: widget.android ? null : Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题行：原IPA 弹窗顶→标题中心 31pt
          SizedBox(height: widget.android ? 7 : 19),
          SizedBox(
            height: 20,
            child: Stack(
              children: [
                Center(
                  child: widget.android
                      ? null
                      : const Text('请输入支付密码',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                ),
                Positioned(
                  left: widget.android ? 6 : 10,
                  top: -10,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      width: 35,
                      height: 35,
                      child: Center(
                        child: Image.asset(RImg.iconAliClose,
                            width: widget.android ? 12 : 18,
                            height: widget.android ? 12 : 18,
                            fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
                // 右上「使用密码」：原版仅在支付方式面板出现，点击进入六位密码
                if (widget.android && !_pwdStage)
                  Positioned(
                    right: 15,
                    top: -9,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _pwdStage = true),
                      child: const SizedBox(
                        height: 35,
                        child: Center(
                          child: Text('使用密码',
                              style: TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFF3775F6),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // 原IPA：标题底→副标题中心 24pt
          SizedBox(height: widget.android ? 18 : 14),
          Text(widget.subtitle,
              style: TextStyle(
                  fontSize: widget.android ? 17 : 15,
                  color: const Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          SizedBox(height: widget.android ? 4 : 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: widget.android ? 9 : 6),
                child: Text('¥',
                    style: TextStyle(
                        fontSize: widget.android ? 28 : 22,
                        color: Colors.black,
                        height: 1.0,
                        fontFamily: 'AlipayNumber')),
              ),
              Text(widget.money,
                  style: TextStyle(
                      fontSize: widget.android ? 41 : 40,
                      color: Colors.black,
                      height: 1.0,
                      fontFamily: 'AlipayNumber')),
            ],
          ),
          // 原IPA：金额底→卡区顶 22pt（卡区顶落在 136dp）
          SizedBox(height: widget.android ? 22 : 44),
          // 支付方式卡：左右11边距 #FBFBFE r9；行57；选中行 #EBF2FD r8
          Container(
            margin: EdgeInsets.symmetric(horizontal: widget.android ? 11 : 12),
            padding: widget.android ? const EdgeInsets.all(2) : EdgeInsets.zero,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(widget.android ? 9 : 6),
            ),
            child: Column(
              children: [
                for (var i = 0; i < visibleRows; i++) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: widget.android && i == _method
                          ? _rowSel
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _methodRow(_expanded ? i : _method),
                  ),
                  if (i < visibleRows - 1)
                    Container(
                        height: 1,
                        margin: EdgeInsets.only(left: widget.android ? 12 : 42),
                        color: _sep),
                ],
                // 最后一格与箭头之间全宽分割线（原IPA实测）
                Container(height: 1, color: _sep),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: SizedBox(
                    height: widget.android ? 29 : 30,
                    child: Center(
                      child: Transform.rotate(
                        angle: 3.14159 / 2,
                        child: Image.asset(RImg.iconArrawRight,
                            width: 8, height: 12, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!showPwd) ...[
            // 支付方式面板：底部蓝色「付款」按钮（原版实测 202×41，距卡 40，距底 69）
            const SizedBox(height: 40),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _pwdStage = true),
              child: Container(
                width: widget.android ? 202 : 220,
                height: 41,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF3775F6),
                  borderRadius: BorderRadius.circular(21),
                ),
                child: const Text('付款',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            SizedBox(height: 69 + bottomInset),
          ] else ...[
            // 原IPA：卡区底→密码框顶 58pt
            SizedBox(height: widget.android ? 19 : 58),
            // 6 格密码框：原版样式紧贴无间距，整行圆角 8；按屏宽自适应避免窄屏溢出
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    for (var i = 0; i < 6; i++)
                      Expanded(
                        child: Container(
                          height: 50,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border(
                              right: i == 5
                                  ? BorderSide.none
                                  : const BorderSide(
                                      color: Color(0xFFEDEDED), width: 0.5),
                            ),
                          ),
                          foregroundDecoration: i == _pwd.length
                              ? BoxDecoration(
                                  border: Border.all(color: _blue, width: 1),
                                  borderRadius: BorderRadius.circular(4),
                                )
                              : null,
                          child: i < _pwd.length
                              ? Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                      color: Colors.black,
                                      shape: BoxShape.circle),
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: widget.android ? 16 : 30),
            // 数字键盘：4×3，行高51.3，1px 淡线；第4行左灰空/中0白/右删除灰
            Container(
              color: widget.android ? Colors.white : _kbGray,
              child: Column(
                children: [
                  _kbRow('1', '2', '3'),
                  Container(height: 1, color: const Color(0xFFF2F2F2)),
                  _kbRow('4', '5', '6'),
                  Container(height: 1, color: const Color(0xFFF2F2F2)),
                  _kbRow('7', '8', '9'),
                  if (!widget.android) Container(height: 8, color: _kbGray),
                  Row(children: [
                    Expanded(
                      child: Container(
                          height: widget.android ? _kbRowH : 52,
                          color: widget.android ? _kbGray : Colors.transparent,
                          child: widget.android
                              ? null
                              : Center(
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFECEDEE),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )),
                    ),
                    Expanded(child: _kbKey('0')),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _delete,
                        child: Container(
                          height: widget.android ? _kbRowH : 52,
                          color: widget.android ? _kbGray : null,
                          alignment: Alignment.center,
                          child: widget.android
                              ? Image.asset(RImg.iconAliPayDelete,
                                  width: 23, fit: BoxFit.contain)
                              : Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFECEDEE),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Image.asset(RImg.iconAliKeyboardDelete,
                                      width: 22, fit: BoxFit.contain),
                                ),
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            if (widget.android) const SizedBox(height: 30),
          ],
        ],
      ),
    );
  }
}

/// 加载中弹窗（dialog_zfb_loading.xml）：74×68 #7F000000 r6，进度条+「加载中…」。
/// duration 后自动关闭并执行 onDone（对标原 1.5s/900ms 线程）。
void showZfbLoading(
  BuildContext context, {
  required Duration duration,
  VoidCallback? onDone,
}) {
  final nav = Navigator.of(context);
  showAppDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (dctx) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: UnconstrainedBox(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(RImg.gifAliLoadingPay2,
                width: 128, height: 128, fit: BoxFit.contain),
          ),
        ),
      ),
    ),
  );
  Future.delayed(duration, () {
    if (nav.canPop()) nav.pop();
    onDone?.call();
  });
}

/// 红包开启弹窗（zo2 + dialog_zfb_red_package.xml）：
/// cl_root = 屏宽5/7 × 1.64 倍高，setCanceledOnTouchOutside(false)；
/// 点击红包图 → onOpen（领取）→ 隐藏红包图播放 hongbao 动画 → 1 秒后 dismiss 并回调 onGoDetail。
Future<void> showZfbRedPacketOpenDialog(
  BuildContext context, {
  required String avatar,
  required String name,
  required String message,
  required VoidCallback onOpen,
  VoidCallback? onGoDetail,
}) {
  return showAppDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x66000000),
    builder: (_) => _ZfbRedPacketOpenDialog(
        avatar: avatar,
        name: name,
        message: message,
        onOpen: onOpen,
        onGoDetail: onGoDetail),
  );
}

class _ZfbRedPacketOpenDialog extends StatefulWidget {
  final String avatar;
  final String name;
  final String message;
  final VoidCallback onOpen;
  final VoidCallback? onGoDetail;
  const _ZfbRedPacketOpenDialog({
    required this.avatar,
    required this.name,
    required this.message,
    required this.onOpen,
    this.onGoDetail,
  });

  @override
  State<_ZfbRedPacketOpenDialog> createState() =>
      _ZfbRedPacketOpenDialogState();
}

class _ZfbRedPacketOpenDialogState extends State<_ZfbRedPacketOpenDialog> {
  bool _opening = false;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final rootW = screenW / 7 * 5;
    final rootH = rootW * 1.64;
    final imgSize = screenW / 4;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Container(
        width: rootW,
        height: rootH,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(RImg.iconAliRedPackageBg),
            fit: BoxFit.fill,
          ),
        ),
        child: Stack(
          children: [
            // iv_close：32×30 padding10 mt8 mr7
            Positioned(
              top: 8,
              right: 7,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: 32,
                  height: 30,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image.asset(RImg.iconCloseAliRedPack,
                        fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
            // 头部链：iv_head(53圆形,mt5) → tv_name(18sp白,mt16) → tv_massage(20sp白,mt10)
            Positioned(
              top: 8 + 30 + 5,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  ClipOval(
                    child: avatarImage(widget.avatar,
                        width: 53, height: 53, fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(widget.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(widget.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            // view_height：屏宽1/4 × 1/5，贴底
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SizedBox(width: imgSize, height: imgSize / 5),
            ),
            // img_wechat_red_package / img_anim：屏宽1/4 方形，bottom = view_height 高
            Positioned(
              bottom: imgSize / 5,
              left: 0,
              right: 0,
              child: Center(
                child: _opening
                    ? Image.asset(RImg.alipayHongbaoAnimationNew,
                        width: imgSize, height: imgSize, fit: BoxFit.contain)
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          widget.onOpen();
                          setState(() => _opening = true);
                          Future.delayed(const Duration(milliseconds: 1000),
                              () {
                            if (!mounted) return;
                            Navigator.pop(context);
                            widget.onGoDetail?.call();
                          });
                        },
                        child: Image.asset(RImg.iconBko,
                            width: imgSize,
                            height: imgSize,
                            fit: BoxFit.contain),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 系统消息编辑弹窗（dialog_zfb_chat_system_message.xml）：
/// 「文本内容:」/「蓝色内容:」两行描边输入 + 取消/确定（0.33dp 竖线分隔）。
Future<(String, String)?> showZfbSystemMessageDialog(BuildContext context,
    {String initialText = '', String initialBlue = ''}) {
  final textCtrl = TextEditingController(text: initialText);
  final blueCtrl = TextEditingController(text: initialBlue);
  return showAppDialog<(String, String)>(
    context: context,
    builder: (dctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sysRow('文本内容:', textCtrl),
          const SizedBox(height: 20),
          _sysRow('蓝色内容:', blueCtrl),
          Container(
            height: 35,
            margin: const EdgeInsets.only(top: 15),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(dctx),
                    child: const Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF888888),
                                fontFamily: 'SourceHanSans'))),
                  ),
                ),
                Container(width: 0.33, color: const Color(0xFFEEEEEE)),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        Navigator.pop(dctx, (textCtrl.text, blueCtrl.text)),
                    child: const Center(
                        child: Text('确定',
                            style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans'))),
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

Widget _sysRow(String label, TextEditingController ctrl) {
  return Container(
    constraints: const BoxConstraints(minHeight: 33),
    margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFF707070), width: 1),
      borderRadius: BorderRadius.circular(4),
    ),
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF333333),
                fontFamily: 'SourceHanSans')),
        const SizedBox(width: 4),
        Expanded(
          child: TextField(
            controller: ctrl,
            style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF333333),
                fontFamily: 'SourceHanSans'),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    ),
  );
}

/// 语音时长编辑弹窗（dialog_wechat_chattings_edit_voice.xml）：
/// 「时间长度:」数字输入 + 取消/确定。
Future<int?> showZfbVoiceDialog(BuildContext context, {String initial = ''}) {
  final ctrl = TextEditingController(text: initial);
  return showAppDialog<int>(
    context: context,
    builder: (dctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 40),
            margin: const EdgeInsets.fromLTRB(20, 40, 20, 20),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF707070), width: 1),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                const Text('时间长度:',
                    style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans'),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(dctx),
                    child: const Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                                fontFamily: 'SourceHanSans'))),
                  ),
                ),
                Container(width: 0.33, color: const Color(0xFFEEEEEE)),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        Navigator.pop(dctx, int.tryParse(ctrl.text) ?? 0),
                    child: const Center(
                        child: Text('确定',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans'))),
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

/// 通用确认弹窗（NormalDialog「确认删除该消息吗？」取消/删除）。
Future<void> showZfbConfirmDialog(
  BuildContext context, {
  required String content,
  required VoidCallback onSure,
  String sureText = '删除',
}) {
  return showAppDialog(
    context: context,
    builder: (dctx) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('提示',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Text(content,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          const Divider(height: 0.5, thickness: 0.5, color: Color(0xFFEEEEEE)),
          SizedBox(
            height: 42,
            child: Row(children: [
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.pop(dctx),
                  child: const Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'SourceHanSans',
                              color: Color(0xFF888888)))),
                ),
              ),
              Container(width: 0.5, color: const Color(0xFFEEEEEE)),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.pop(dctx);
                    onSure();
                  },
                  child: Center(
                      child: Text(sureText,
                          style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'SourceHanSans',
                              color: Color(0xFF333333)))),
                ),
              ),
            ]),
          ),
        ],
      ),
    ),
  );
}

/// 长按菜单（原 onAdapterLongClick 的固定菜单样式复用微信 BottomMenuDialog 规格）。
void showZfbLongPressMenu(
  BuildContext context, {
  required List<String> items,
  required ValueChanged<int> onSelected,
}) {
  showWxBottomMenu(context, items: items, onSelected: onSelected);
}

/// EditNameDialog type2（金额）：BigDecimal(str)*100 存分（longValue 向零取整），
/// 解析失败不关闭弹窗、不提示（对标原弹窗行为）。
Future<void> showZfbMoneyEdit(
  BuildContext context, {
  required String title,
  required String hint,
  required ValueChanged<int> onSure, // 分
}) async {
  final r = await showZfbEditDialog(
    context,
    title: title,
    hint: hint,
    appendColon: false,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    confirmValidator: (t) {
      final d = double.tryParse(t);
      return d != null && d.isFinite;
    },
  );
  if (r == null) return;
  // 按字符串截断到分（对齐原 BigDecimal(str)*100 longValue，避免 double 精度丢分）
  final t = r.trim();
  final neg = t.startsWith('-');
  final s = neg ? t.substring(1) : t;
  final dot = s.indexOf('.');
  final intRaw = dot < 0 ? s : s.substring(0, dot);
  final intPart = intRaw.isEmpty ? '0' : intRaw;
  var dec = dot < 0 ? '' : s.substring(dot + 1);
  dec = dec.length >= 2 ? dec.substring(0, 2) : dec.padRight(2, '0');
  final fen = int.parse(intPart) * 100 + int.parse(dec);
  onSure(neg ? -fen : fen);
}

/// EditNameDialog type1（整数）：Integer.parseInt，解析失败不关闭弹窗、不提示。
Future<void> showZfbIntEdit(
  BuildContext context, {
  required String title,
  required String hint,
  required ValueChanged<int> onSure,
}) async {
  final r = await showZfbEditDialog(
    context,
    title: title,
    hint: hint,
    appendColon: false,
    keyboardType: TextInputType.number,
    confirmValidator: (t) => int.tryParse(t) != null,
  );
  if (r == null) return;
  onSure(int.parse(r));
}

/// BillTypeCreateDialog（dialog_bill_type_create.xml）：贴底弹层，
/// 标题 50dp 16sp bold + 2px #E6E6E6 线 + 2列网格(#E9E9E9 底，白项 50dp r2 边距5) +
/// 「取消选择」13sp。账单类型/流水类型选择均用它。
Future<void> showZfbBillTypeDialog(
  BuildContext context, {
  required String title,
  required List<String> items,
  required ValueChanged<int> onSelected,
}) {
  return showAppSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      color: const Color(0xFFFAFAFA),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 50,
            child: Center(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Container(height: 2, color: const Color(0xFFE6E6E6)),
          Container(
            color: const Color(0xFFE9E9E9),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i += 2)
                  Row(
                    children: [
                      Expanded(
                          child: _billTypeItem(context, items[i], i,
                              onSelected: onSelected)),
                      if (i + 1 < items.length)
                        Expanded(
                            child: _billTypeItem(context, items[i + 1], i + 1,
                                onSelected: onSelected))
                      else
                        const Expanded(child: SizedBox()),
                    ],
                  ),
              ],
            ),
          ),
          Container(height: 2, color: const Color(0xFFE6E6E6)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 50,
              alignment: Alignment.center,
              child: const Text('取消选择',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _billTypeItem(
  BuildContext context,
  String text,
  int index, {
  required ValueChanged<int> onSelected,
}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {
      Navigator.pop(context);
      onSelected(index);
    },
    child: Container(
      height: 50,
      margin: const EdgeInsets.all(5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(text,
          style: const TextStyle(
              color: Colors.black, fontFamily: 'SourceHanSans')),
    ),
  );
}

/// 商家服务橙色「¥」圆圈（原版为圆头细线¥，非黑体方头字）。
/// [diameter] 圆圈直径；¥ 宽≈0.52d、高≈0.62d。
class ZfbYuanCircle extends StatelessWidget {
  final double diameter;
  const ZfbYuanCircle({super.key, required this.diameter});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFFF3B33C),
        shape: BoxShape.circle,
      ),
      child: CustomPaint(
        size: Size(diameter * 0.52, diameter * 0.62),
        painter: _YuanCirclePainter(diameter * 0.073),
      ),
    );
  }
}

class _YuanCirclePainter extends CustomPainter {
  final double stroke;
  const _YuanCirclePainter(this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final p = Path()
      ..moveTo(w * 0.12, h * 0.02)
      ..lineTo(w * 0.5, h * 0.34)
      ..moveTo(w * 0.88, h * 0.02)
      ..lineTo(w * 0.5, h * 0.34)
      ..moveTo(w * 0.06, h * 0.50)
      ..lineTo(w * 0.94, h * 0.50)
      ..moveTo(w * 0.16, h * 0.70)
      ..lineTo(w * 0.84, h * 0.70)
      ..moveTo(w * 0.5, h * 0.34)
      ..lineTo(w * 0.5, h * 0.98);
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant _YuanCirclePainter oldDelegate) =>
      oldDelegate.stroke != stroke;
}

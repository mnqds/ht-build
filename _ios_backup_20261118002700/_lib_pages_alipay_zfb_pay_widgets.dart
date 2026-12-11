import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/wx_bank_list.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart' show avatarImage, AppPageRoute;
import '../../widgets/common/wx_dialogs.dart' show showWxBottomMenu;
import '../../widgets/common/wx_edit_dialog.dart' show showWxEditTextDialog;
import 'zfb_bank_edit_page.dart';

/// 支付宝模块通用弹窗（严格对标原 APK dialog XML 规格）

/// AliKeyboardDialog（dialog_alipay_keyboard.xml）：
/// 260dp 白底贴底、无遮罩；38dp 返回头 + 4×4 数字键盘 + 右侧大「提现」按钮占 3 行。
/// 回调：onKey(数字/.) / onDelete() 返回删除后是否为空 / onDone()。
Future<void> showAliKeyboard(
  BuildContext context, {
  required void Function(String key) onKey,
  required bool Function() onDelete,
  required VoidCallback onDone,
  bool hasContent = false,
  String doneText = '提现',
  Color doneColor = const Color(0xFF1678FF),
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    barrierColor: Colors.transparent,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(),
    builder: (_) => _AliKeyboardBody(
      onKey: onKey,
      onDelete: onDelete,
      onDone: onDone,
      hasContent: hasContent,
      doneText: doneText,
      doneColor: doneColor,
    ),
  );
}

class _AliKeyboardBody extends StatefulWidget {
  final void Function(String key) onKey;
  final bool Function() onDelete;
  final VoidCallback onDone;
  final bool hasContent;
  final String doneText;
  final Color doneColor;
  const _AliKeyboardBody({
    required this.onKey,
    required this.onDelete,
    required this.onDone,
    required this.hasContent,
    this.doneText = '提现',
    this.doneColor = const Color(0xFF1678FF),
  });

  @override
  State<_AliKeyboardBody> createState() => _AliKeyboardBodyState();
}

class _AliKeyboardBodyState extends State<_AliKeyboardBody> {
  static const _gray = Color(0xFFA9CBF9);
  late Color _sureColor;

  @override
  void initState() {
    super.initState();
    _sureColor = widget.hasContent ? widget.doneColor : _gray;
  }

  static const _font = TextStyle(
      fontSize: 16, color: Colors.black, fontFamily: 'AlipayNumber');

  Widget _vLine(double top, double bottom) => Container(
      width: 1, margin: EdgeInsets.only(top: top, bottom: bottom), color: const Color(0xFFF7F7F7));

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
            setState(() => _sureColor = empty ? _gray : widget.doneColor);
            return;
          }
          setState(() => _sureColor = widget.doneColor);
          widget.onKey(k);
        },
        child: Center(
          child: k == 'del'
              ? Image.asset(RImg.iconAliKeyboardDelete, width: 22, fit: BoxFit.contain)
              : Text(label, style: _font),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sure = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context).pop();
        widget.onDone();
      },
      child: Container(
        color: _sureColor,
        alignment: Alignment.center,
        child: Text(widget.doneText,
            style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontFamily: 'AlipayNumber')),
      ),
    );
    return SizedBox(
      height: 260,
      child: Column(
        children: [
          // 38dp 返回头：点击关闭 + 下箭头
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.of(context).pop();
              widget.onDone();
            },
            child: SizedBox(
              height: 34,
              child: Center(
                child: Transform.rotate(
                  angle: 3.14159 / 2,
                  child:
                      Image.asset(RImg.iconArrawRight, width: 7, height: 10, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const SizedBox(height: 1, child: ColoredBox(color: Color(0xFFE5E5E5))),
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
                      Expanded(child: Row(children: [
                        _key('1'), _vLine(0, 0), _key('2'), _vLine(0, 0), _key('3'),
                      ])),
                      const SizedBox(height: 1, child: ColoredBox(color: Color(0xFFF7F7F7))),
                      Expanded(child: Row(children: [
                        _key('4'), _vLine(0, 0), _key('5'), _vLine(0, 0), _key('6'),
                      ])),
                      const SizedBox(height: 1, child: ColoredBox(color: Color(0xFFF7F7F7))),
                      Expanded(child: Row(children: [
                        _key('7'), _vLine(0, 0), _key('8'), _vLine(0, 0), _key('9'),
                      ])),
                      const SizedBox(height: 1, child: ColoredBox(color: Color(0xFFF7F7F7))),
                      Expanded(child: Row(children: [
                        _key('.'), _vLine(0, 0), _key('0'), _vLine(0, 0), _key('', tag: 'del'),
                      ])),
                    ],
                  ),
                ),
                Container(width: 1, color: const Color(0xFFF7F7F7)),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Expanded(child: ColoredBox(color: Colors.white)),
                      const SizedBox(
                          height: 1, child: ColoredBox(color: Color(0xFFF7F7F7))),
                      Expanded(flex: 3, child: sure),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
}) {
  return showModalBottomSheet(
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
                  child:
                      Image.asset(RImg.iconAliClose, fit: BoxFit.contain),
                ),
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.only(top: 15, right: 15),
              child: Text('使用密码',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF546A8F),
                      fontFamily: 'SourceHanSans')),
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
                    Image.asset(RImg.iconAlipayMine4, width: 18, height: 18,
                        fit: BoxFit.contain),
                    const SizedBox(width: 8),
                    const Text('余额宝',
                        style: TextStyle(
                            fontSize: 14,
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
}) {
  return showModalBottomSheet(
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
          const Positioned(
            right: 18,
            top: 21,
            child: Text('使用密码',
                style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF1678FF),
                    fontFamily: 'SourceHanSans')),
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
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (_) => _ZfbPayPasswordSheet(
        subtitle: subtitle, money: money, onSure: onSure),
  );
}

class _ZfbPayPasswordSheet extends StatefulWidget {
  final String subtitle;
  final String money;
  final VoidCallback onSure;
  const _ZfbPayPasswordSheet(
      {required this.subtitle, required this.money, required this.onSure});

  @override
  State<_ZfbPayPasswordSheet> createState() => _ZfbPayPasswordSheetState();
}

class _ZfbPayPasswordSheetState extends State<_ZfbPayPasswordSheet> {
  static const _blue = Color(0xFF3876F6); // 勾选/焦点框蓝（实测 #3876F6）
  static const _cardBg = Color(0xFFF6F8F9); // 支付方式卡底（实测）
  static const _kbGray = Color(0xFFECEDEE); // 键盘灰（实测）
  static const _sep = Color(0xFFE5E5E5); // 卡内分割线（实测 #E5E5E5）

  final List<int> _pwd = [];
  int _method = 0;
  bool _expanded = true;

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
        // 原IPA卡区总高132pt：3行×33 + 箭头区21
        height: 33,
        child: Row(
          children: [
            const SizedBox(width: 17),
            Image.asset(m.$2, width: 18, height: 18, fit: BoxFit.contain),
            const SizedBox(width: 12),
            Text(m.$1,
                style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(right: 19),
              child: i == _method
                  ? Image.asset(RImg.iconAliPayDialogSelect,
                      width: 14.3, height: 10.3, fit: BoxFit.contain)
                  : const SizedBox(width: 14.3, height: 10.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kbKey(String label) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _input(int.parse(label)),
      child: Container(
        height: 52,
        color: Colors.white,
        alignment: Alignment.center,
        child: Text(label,
            style: const TextStyle(
                fontSize: 25,
                color: Colors.black,
                fontFamily: 'AlipayNumber')),
      ),
    );
  }

  Widget _kbRow(String a, String b, String c) {
    return Row(children: [
      Expanded(child: _kbKey(a)),
      Container(width: 1, height: 52, color: _kbGray),
      Expanded(child: _kbKey(b)),
      Container(width: 1, height: 52, color: _kbGray),
      Expanded(child: _kbKey(c)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final visibleRows = _expanded ? _methods().length : 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 标题行：原IPA 弹窗顶→标题中心 31pt
        const SizedBox(height: 19),
        SizedBox(
          height: 20,
          child: Stack(
            children: [
              const Center(
                child: Text('请输入支付密码',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF111111),
                        fontFamily: 'SourceHanSans')),
              ),
              Positioned(
                left: 10,
                top: -10,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.pop(context),
                  child: const SizedBox(
                    width: 35,
                    height: 35,
                    child: Center(
                      child: Icon(Icons.close,
                          size: 18, color: Color(0xFF9A9A9A)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // 原IPA：标题底→副标题中心 24pt
        const SizedBox(height: 14),
        Text(widget.subtitle,
            style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF333333),
                fontFamily: 'SourceHanSans')),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text('¥',
                  style: TextStyle(
                      fontSize: 22,
                      color: Colors.black,
                      fontFamily: 'AlipayNumber')),
            ),
            Text(widget.money,
                style: const TextStyle(
                    fontSize: 40,
                    color: Colors.black,
                    fontFamily: 'AlipayNumber')),
          ],
        ),
        // 原IPA：金额底→卡区顶 44pt
        const SizedBox(height: 44),
        // 支付方式卡：左右12边距 #F6F8F9 r6；行37pt；分割线左缩进42；底部箭头21
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            children: [
              for (var i = 0; i < visibleRows; i++) ...[
                _methodRow(_expanded ? i : _method),
                if (i < visibleRows - 1)
                  Container(
                      height: 0.5,
                      margin: const EdgeInsets.only(left: 42),
                      color: _sep),
              ],
              // 最后一格与箭头之间全宽灰色分割线（原IPA实测）
              Container(height: 0.5, color: _sep),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: SizedBox(
                  // 原IPA箭头区34.7pt：15pt 宽下箭头，居中
                  height: 30,
                  child: Center(
                    child: Icon(Icons.keyboard_arrow_down,
                        size: 20, color: const Color(0xFF9B9B9B)),
                  ),
                ),
              ),
            ],
          ),
        ),
        // 原IPA：卡区底→密码框顶 58pt
        const SizedBox(height: 58),
        // 6 格密码框：实测原IPA 47×45pt、间距10pt、灰底 #F5F5F5、圆角8pt，
        // 待输入框仅叠加 1pt 蓝边（框内仍是灰底）；换算设计单位 42×40 / 间距9
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 6; i++) ...[
              if (i > 0) const SizedBox(width: 9),
              Container(
                width: 42,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                  border: i == _pwd.length
                      ? Border.all(color: _blue, width: 1)
                      : null,
                ),
                child: i < _pwd.length
                    ? Center(
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                              color: Colors.black, shape: BoxShape.circle),
                        ),
                      )
                    : null,
              ),
            ],
          ],
        ),
        const SizedBox(height: 30),
        // 数字键盘：行高58，1px #ECEDEE 分隔；第4行左灰空/中0白/右删除灰
        Container(
          color: _kbGray,
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: Column(
            children: [
              Container(height: 1, color: _kbGray),
              _kbRow('1', '2', '3'),
              Container(height: 1, color: _kbGray),
              _kbRow('4', '5', '6'),
              Container(height: 1, color: _kbGray),
              _kbRow('7', '8', '9'),
              // 789 与 0 行之间灰色空隙（对标 iOS 原键盘）
              Container(height: 8, color: _kbGray),
              Row(children: [
                // 左侧灰圆占位
                Expanded(child: Center(child: Container(
                  width: 36, height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0xFFECEDEE), shape: BoxShape.circle,
                  ),
                ))),
                Expanded(child: _kbKey('0')),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _delete,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      child: Container(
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
      ],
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
  showDialog(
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
  return showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0x66000000),
    builder: (_) => _ZfbRedPacketOpenDialog(
        avatar: avatar, name: name, message: message, onOpen: onOpen, onGoDetail: onGoDetail),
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
                          Future.delayed(const Duration(milliseconds: 1000), () {
                            if (!mounted) return;
                            Navigator.pop(context);
                            widget.onGoDetail?.call();
                          });
                        },
                        child: Image.asset(RImg.iconBko,
                            width: imgSize, height: imgSize, fit: BoxFit.contain),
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
  return showDialog<(String, String)>(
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
Future<int?> showZfbVoiceDialog(BuildContext context,
    {String initial = ''}) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<int>(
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
  return showDialog(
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
                    fontSize: 14,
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
  final r = await showWxEditTextDialog(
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
  onSure((double.parse(r) * 100).truncate());
}

/// EditNameDialog type1（整数）：Integer.parseInt，解析失败不关闭弹窗、不提示。
Future<void> showZfbIntEdit(
  BuildContext context, {
  required String title,
  required String hint,
  required ValueChanged<int> onSure,
}) async {
  final r = await showWxEditTextDialog(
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
  return showModalBottomSheet(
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
                      fontSize: 16,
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
                      Expanded(child: _billTypeItem(context, items[i], i,
                          onSelected: onSelected)),
                      if (i + 1 < items.length)
                        Expanded(child: _billTypeItem(context, items[i + 1],
                            i + 1, onSelected: onSelected))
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

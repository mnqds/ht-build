import 'dart:async';
import 'dart:ui' show FontVariation;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_wallet_store.dart';
import '../../res/app_transitions.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_bank_cards_page.dart';

const int _kGreen = 0xFF07C160;
const int _kGreenActive = 0xFF07B957;
const int _kGreenDisabled = 0xFFADE2C4;
const int _kText = 0xFF191919;
const int _kPageBg = 0xFFEAEAEA;
const int _kKeypadBg = 0xFFF7F7F7;

TextStyle _cn(double size,
    {int color = _kText,
    double height = 1.2,
    FontWeight? weight,
    double? wght}) {
  // 原版中文走系统默认字体（MuMu 为思源黑体 Noto Sans CJK），普通文案为常规字重。
  final fw = weight ?? FontWeight.w400;
  final wv = wght ?? fw.value.toDouble();
  return TextStyle(
    fontSize: size,
    height: height,
    fontWeight: fw,
    fontVariations: [FontVariation('wght', wv)],
    color: dc(color),
  );
}

/// 充值/提现可选交易方式（原版「选择交易方式」底部弹层实测）
class _RwBank {
  const _RwBank({
    required this.bank,
    required this.kind,
    required this.tail,
    required this.logo,
    this.isDefault = false,
  });
  final String bank;
  final String kind;
  final String tail;
  final String logo;
  final bool isDefault;

  /// 胶囊显示：交通银行 (6666)
  String get pillLabel => '$bank ($tail)';

  /// 弹层选项：交通银行储蓄卡(6666)
  String get rowLabel => '$bank$kind($tail)';
}

const List<_RwBank> _kRwBanks = [
  _RwBank(
    bank: '交通银行',
    kind: '储蓄卡',
    tail: '6666',
    logo: RImg.iconBankLogoCom2,
    isDefault: true,
  ),
  _RwBank(
    bank: '工商银行',
    kind: '信用卡',
    tail: '8218',
    logo: RImg.iconBankLogoIcbc4,
  ),
];

TextStyle _num(double size,
    {int color = _kText,
    double height = 1.0,
    FontWeight weight = FontWeight.w400}) {
  return TextStyle(
    fontSize: size,
    height: height,
    fontWeight: weight,
    color: dc(color),
    fontFamily: 'WeChatSans',
  );
}

/// 原版星图「充值」页（MuMu 实测）：
/// 顶部 #EAEAEA（到 190.3dp），白色圆角卡片；✕ + 标题「充值」；
/// 充值方式 + 交通银行 (6666) 胶囊；充值金额、¥ + 金额 + 绿色光标；
/// 可前往充值到零钱通（黄色钻石图标）；底部 4 列数字键盘 + 绿色「确定」。
class WxRechargePage extends StatelessWidget {
  const WxRechargePage({super.key});

  @override
  Widget build(BuildContext context) => const _WxRwPage(isRecharge: true);
}

/// 原版星图「零钱提现」页（MuMu 实测）：
/// 顶部 #EAEAEA（到 218.7dp）；✕ + 标题「零钱提现」+ 右上「…」；
/// 到账银行卡 + 交通银行 (6666) 胶囊 + 2小时内到账；
/// 提现金额、当前零钱余额522.24元，全部提现、提现券（提现服务费减免）。
class WxWithdrawPage extends StatelessWidget {
  const WxWithdrawPage({super.key});

  @override
  Widget build(BuildContext context) => const _WxRwPage(isRecharge: false);
}

class _WxRwPage extends StatefulWidget {
  const _WxRwPage({required this.isRecharge});
  final bool isRecharge;

  @override
  State<_WxRwPage> createState() => _WxRwPageState();
}

class _WxRwPageState extends State<_WxRwPage>
    with TickerProviderStateMixin {
  String _input = '';
  int _bankIndex = 0;
  _RwBank get _bank => _kRwBanks[_bankIndex];

  // 支付密码弹层（页面内浮层，自下而上滑入）
  bool _sheetOpen = false;
  int _sheetCents = 0;
  late final AnimationController _sheetCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 240),
  );

  // 输入 6 位密码后：面板上移展开为「微信支付」处理中，再进入成功页
  bool _loading = false;
  Timer? _loadingTimer;

  // 「选择交易方式」底部弹层
  bool _methodOpen = false;
  late final AnimationController _methodCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 240),
  );
  static const double _kMethodSheetH = 295.3;

  bool get _isRc => widget.isRecharge;

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _sheetCtrl.dispose();
    _methodCtrl.dispose();
    super.dispose();
  }

  int? get _cents {
    if (_input.isEmpty) return null;
    final v = double.tryParse(_input);
    if (v == null || v <= 0) return null;
    return (v * 100).round();
  }

  void _tapKey(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      if (k == 'del') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
        return;
      }
      if (k == '.') {
        if (_input.contains('.')) return;
        _input = _input.isEmpty ? '0.' : '$_input.';
        return;
      }
      if (_input == '0') {
        _input = k;
        return;
      }
      final dot = _input.indexOf('.');
      if (dot >= 0) {
        if (_input.length - dot > 2) return;
      } else if (_input.length >= 9) {
        return;
      }
      _input += k;
    });
  }

  void _pickBank() {
    HapticFeedback.selectionClick();
    setState(() => _methodOpen = true);
    _methodCtrl.forward(from: 0);
  }

  void _closeMethod() {
    if (!_methodOpen) return;
    _methodCtrl.reverse().then((_) {
      if (mounted) setState(() => _methodOpen = false);
    });
  }

  void _selectBank(int i) {
    HapticFeedback.selectionClick();
    setState(() => _bankIndex = i);
    _closeMethod();
  }

  void _openManageCards() {
    _closeMethod();
    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      Navigator.of(context).push(
        AppPageRoute(builder: (_) => const WxBankCardsPage()),
      );
    });
  }

  void _confirm() {
    final cents = _cents;
    if (cents == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _sheetCents = cents;
      _sheetOpen = true;
      _loading = false;
    });
    _sheetCtrl.forward(from: 0);
  }

  void _closeSheet() {
    if (!_sheetOpen || _loading) return;
    _sheetCtrl.reverse().then((_) {
      if (mounted) setState(() => _sheetOpen = false);
    });
  }

  // 6 位密码输完：面板展开为「微信支付」处理中
  void _onPasswordDone() {
    if (!mounted) return;
    HapticFeedback.selectionClick();
    setState(() => _loading = true);
    _loadingTimer?.cancel();
    _loadingTimer = Timer(const Duration(milliseconds: 2100), _finishPay);
  }

  void _finishPay() {
    if (!mounted) return;
    final cents = _sheetCents;
    final bank = _bank.pillLabel;
    if (_isRc) {
      WxWalletStore.instance.rechargeChange(cents, bankCard: bank);
    } else {
      WxWalletStore.instance.withdrawChange(cents, bankCard: bank);
    }
    Navigator.of(context).pushReplacement(
      _PaySuccessRoute(
        builder: (_) => _PaySuccessPage(isRecharge: _isRc, cents: cents),
      ),
    );
  }

  void _showSheetMessage(String msg) {
    showAppToast(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final rc = _isRc;
    const double cardTop = 190.3; // 充值卡片顶
    final cardTopV = rc ? cardTop : 218.7;
    final panelTop = rc ? 712.6 : 752.8;
    final panelH = rc ? 312.8 : 272.6;
    final active = _cents != null;
    final balCents = WxWalletStore.instance.changeBalance;
    final balStr = (balCents / 100).toStringAsFixed(2);

    return PopScope(
      canPop: !_sheetOpen && !_methodOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_methodOpen) {
          _closeMethod();
          return;
        }
        if (_sheetOpen) _closeSheet();
      },
      child: Scaffold(
        backgroundColor: dc(_kPageBg),
        resizeToAvoidBottomInset: false,
        body: FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 472.4,
            height: 1025.4,
            child: Stack(
              children: [
                // 白色圆角卡片
                Positioned(
                  left: 0,
                  right: 0,
                  top: cardTopV,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: dcCard,
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(10)),
                    ),
                  ),
                ),
                // 顶部导航区
                Column(
                  children: [
                    SizedBox(
                        height: 31.5,
                        child: ColoredBox(color: dc(_kPageBg))),
                    SizedBox(
                      height: 64.2,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                Navigator.maybePop(context);
                              },
                              child: Container(
                                width: 60,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.only(left: 13.5),
                                child: Image.asset(RImg.wxPayClose,
                                    width: 33, height: 33, fit: BoxFit.contain),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            bottom: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.only(top: rc ? 3.4 : 2.7),
                                  child: Text(rc ? '充值' : '零钱提现',
                                      style: _cn(rc ? 20.4 : 21.2,
                                          weight: FontWeight.w500)),
                                ),
                              ),
                            ),
                          ),
                          if (!rc)
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _showSheetMessage('零钱提现说明（模拟）');
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.only(right: 25.4),
                                  child: const _ThreeDots(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                // 上方 充值方式 / 到账银行卡 行
                Positioned(
                  left: 0,
                  right: 0,
                  top: rc ? 110.5 : 108,
                  height: rc ? 70 : 104,
                  child: _buildMethodRow(rc),
                ),
                // 卡片内容
                if (rc)
                  ..._buildRechargeCard()
                else
                  ..._buildWithdrawCard(balStr),
                // 底部数字键盘
                Positioned(
                  left: 0,
                  right: 0,
                  top: panelTop,
                  height: panelH,
                  child: _buildKeypad(active),
                ),
                // 支付密码 / 微信支付处理中 弹层
                if (_sheetOpen || _sheetCtrl.isAnimating)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _sheetCtrl,
                      builder: (context, _) {
                        final eased = CurvedAnimation(
                          parent: _sheetCtrl,
                          curve: Curves.easeOutCubic,
                          reverseCurve: Curves.easeInCubic,
                        ).value;
                        final panelHgt = _loading
                            ? 1025.4 - 318.0
                            : 1025.4 - (rc ? 346.9 : 251.6);
                        return Stack(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _loading ? null : _closeSheet,
                              child: Container(
                                color: Color.fromRGBO(
                                    0, 0, 0, 0.55 * _sheetCtrl.value),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              bottom: 0,
                              child: Transform.translate(
                                offset: Offset(0, (1 - eased) * panelHgt),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeOutCubic,
                                    width: 472.4,
                                    height: panelHgt,
                                    clipBehavior: Clip.hardEdge,
                                    decoration: BoxDecoration(
                                      color: dcCard,
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(16)),
                                    ),
                                    child: _loading
                                        ? _PayLoadingPanel(
                                            isRecharge: rc,
                                            cents: _sheetCents,
                                          )
                                        : _PayPasswordPanel(
                                            isRecharge: rc,
                                            cents: _sheetCents,
                                            onClose: _closeSheet,
                                            onCompleted: _onPasswordDone,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                // 选择交易方式 底部弹层
                if (_methodOpen || _methodCtrl.isAnimating)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _methodCtrl,
                      builder: (context, _) {
                        final eased = CurvedAnimation(
                          parent: _methodCtrl,
                          curve: Curves.easeOutCubic,
                          reverseCurve: Curves.easeInCubic,
                        ).value;
                        return Stack(
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _closeMethod,
                              child: Container(
                                color: Color.fromRGBO(
                                    0, 0, 0, 0.55 * _methodCtrl.value),
                              ),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: _kMethodSheetH,
                              child: Transform.translate(
                                offset: Offset(0, (1 - eased) * _kMethodSheetH),
                                child: _TransactionMethodSheet(
                                  selectedIndex: _bankIndex,
                                  onSelect: _selectBank,
                                  onManage: _openManageCards,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 充值方式 / 到账银行卡 + 胶囊 + 2小时内到账
  Widget _buildMethodRow(bool rc) {
    final pill = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickBank,
      child: Container(
        width: rc ? 322 : 301,
        height: 34,
        padding: const EdgeInsets.only(left: 7, right: 14),
        decoration: BoxDecoration(
          // 原版胶囊为明显浅色，与 #EAEAEA 背景拉开色差（原版实测接近纯白）
          color: dc(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(_bank.logo,
                width: 21, height: 21, fit: BoxFit.contain),
            const SizedBox(width: 7.5),
            Text(_bank.pillLabel,
                style: _cn(17.6, weight: FontWeight.w500)),
            const Spacer(),
            _ThinChevron(
                width: 4.0,
                height: 7.0,
                color: dc(0xFF999999),
                strokeWidth: 1.15),
          ],
        ),
      ),
    );
    if (rc) {
      return Stack(
        children: [
          Positioned(
            left: 35.2,
            top: 23.8,
            child: Text('充值方式', style: _cn(16.8, color: 0xFF333333)),
          ),
          Positioned(right: 27, top: 16, child: pill),
        ],
      );
    }
    return Stack(
      children: [
        Positioned(
          left: 35.4,
          top: 20.1,
          child: Text('到账银行卡', style: _cn(19, weight: FontWeight.w500)),
        ),
        Positioned(right: 27, top: 13.5, child: pill),
        Positioned(
          left: 178.6,
          top: 55.9,
          child: Text('2小时内到账', style: _cn(18.8, color: 0xFF777777)),
        ),
      ],
    );
  }

  List<Widget> _buildRechargeCard() {
    return [
      Positioned(
        left: 38,
        top: 229.8,
        child: Text('充值金额', style: _cn(16.5)),
      ),
      Positioned(
        left: 37.65,
        top: 256.8,
        height: 100,
        child: _amountRow(yenSize: 42.4, digitSize: 75),
      ),
      Positioned(
        left: 26,
        right: 26,
        top: 348.2,
        child: Container(height: 0.6, color: dc(0xFFEEEEEE)),
      ),
      // 可前往充值到零钱通
      Positioned(
        left: 32.4,
        top: 416.4,
        child: Container(
          width: 70,
          height: 70,
          alignment: Alignment.center,
          child: Image.asset(RImg.wxPaymethodLqt,
              width: 62, height: 62, fit: BoxFit.contain),
        ),
      ),
      Positioned(
        left: 110.5,
        top: 427.3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('可前往充值到零钱通',
                style: _cn(18.8, height: 1.3, weight: FontWeight.w500)),
            const SizedBox(height: 7.4),
            Text('零钱通资金可以直接花，还能赚收益',
                style: _cn(16.5, height: 1.3)),
          ],
        ),
      ),
      Positioned(
        left: 425,
        top: 446.5,
        child: _ThinChevron(width: 5.2, height: 7.6, color: dc(0xFFB2B2B2)),
      ),
      Positioned(
        left: 26,
        right: 26,
        top: 524,
        child: Container(height: 0.6, color: dc(0xFFEEEEEE)),
      ),
    ];
  }

  List<Widget> _buildWithdrawCard(String balStr) {
    return [
      Positioned(
        left: 38.1,
        top: 256.75,
        child: Text('提现金额', style: _cn(19)),
      ),
      Positioned(
        left: 39.4,
        top: 289.2,
        height: 100,
        child: _amountRow(yenSize: 57, digitSize: 75),
      ),
      Positioned(
        left: 26,
        right: 26,
        top: 388.4,
        child: Container(height: 0.6, color: dc(0xFFEEEEEE)),
      ),
      // 当前零钱余额522.24元，全部提现
      Positioned(
        left: 38.0,
        top: 403.2,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _input = balStr);
          },
          child: RichText(
            text: TextSpan(
              style: _cn(18.7,
                  color: 0xFF888888, weight: FontWeight.w600),
              children: [
                TextSpan(text: '当前零钱余额$balStr元，'),
                TextSpan(
                    text: '全部提现',
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 18.7,
                        color: dc(0xFF576B95))),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: 26,
        right: 26,
        top: 450.6,
        child: Container(height: 0.6, color: dc(0xFFEEEEEE)),
      ),
      // 提现券
      Positioned(
        left: 37.6,
        top: 506.9,
        child: Container(
          width: 44,
          height: 32,
          decoration: BoxDecoration(
            color: dc(_kGreen),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: Text('提现券',
              style: _cn(12, color: 0xFFFFFFFF, height: 1.0)),
        ),
      ),
      Positioned(
        left: 96.2,
        top: 498,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            _showSheetMessage('提现券（模拟）');
          },
          child: Text('提现服务费减免', style: _cn(19)),
        ),
      ),
      Positioned(
        left: 96.0,
        top: 531,
        child: Text('前往获取提现免费额度',
            style: _cn(18.8, color: 0xFF808080)),
      ),
      Positioned(
        left: 425,
        top: 519.2,
        child: _ThinChevron(width: 5.2, height: 7.6, color: dc(0xFFB2B2B2)),
      ),
      Positioned(
        left: 26,
        right: 26,
        top: 590.5,
        child: Container(height: 0.6, color: dc(0xFFEEEEEE)),
      ),
    ];
  }

  Widget _amountRow({required double yenSize, required double digitSize}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('¥', style: _num(yenSize)),
        const SizedBox(width: 2),
        if (_input.isNotEmpty) Text(_input, style: _num(digitSize)),
        const SizedBox(width: 3),
        Container(width: 1.5, height: 70.9, color: dc(_kGreen)),
      ],
    );
  }

  // 底部 4 列数字键盘（充值/提现共用，仅面板高度/起始位置不同）
  Widget _buildKeypad(bool active) {
    const double keyW = 106.3;
    const double colGap = 9.6;
    const double rowH = 56.9;
    const double rowGap = 9.6;
    const double padL = 9.2;
    const double padT = 9.2;
    double cx(int c) => padL + c * (keyW + colGap);
    double ry(int r) => padT + r * (rowH + rowGap);
    final digitSize = _isRc ? 29.2 : 32.0;

    Widget key(String label, double x, double y, double w, double h) {
      return Positioned(
        left: x,
        top: y,
        width: w,
        height: h,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tapKey(label),
          child: Container(
            decoration: BoxDecoration(
              color: dcCard,
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: label == 'del'
                ? Image.asset('assets/img/keypad_delete_outline.png',
                    width: 22, height: 16.5, fit: BoxFit.contain)
                : Transform.translate(
                    offset: _isRc ? const Offset(0, 1.3) : Offset.zero,
                    child:
                        Text(label, style: _num(digitSize, weight: FontWeight.w500)),
                  ),
          ),
        ),
      );
    }

    return Container(
      color: dc(_kKeypadBg),
      child: Stack(
        children: [
          key('1', cx(0), ry(0), keyW, rowH),
          key('2', cx(1), ry(0), keyW, rowH),
          key('3', cx(2), ry(0), keyW, rowH),
          key('del', cx(3), ry(0), keyW, rowH),
          key('4', cx(0), ry(1), keyW, rowH),
          key('5', cx(1), ry(1), keyW, rowH),
          key('6', cx(2), ry(1), keyW, rowH),
          key('7', cx(0), ry(2), keyW, rowH),
          key('8', cx(1), ry(2), keyW, rowH),
          key('9', cx(2), ry(2), keyW, rowH),
          key('0', cx(0), ry(3), keyW * 2 + colGap, rowH),
          key('.', cx(2), ry(3), keyW, rowH),
          // 绿色确定键：跨第 2~4 行
          Positioned(
            left: cx(3),
            top: ry(1),
            width: keyW,
            height: rowH * 3 + rowGap * 2,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _confirm,
              child: Container(
                decoration: BoxDecoration(
                  color: dc(active ? _kGreenActive : _kGreenDisabled),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.center,
                child: Transform.translate(
                  offset: const Offset(0, 2.0),
                  child: Text('确定',
                      style: _cn(22.5, color: 0xFFFFFFFF, height: 1.0)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 支付密码面板（页面内浮层内容）：
/// 提现：顶部 251.6dp，标题「提现」，金额，服务费/费率行；
/// 充值：顶部 346.9dp，标题「零钱」，金额；分割线、请输入支付密码、
/// 6 个密码框（54.2×43.7dp #F2F2F2）、3×4 白色大键盘。
class _PayPasswordPanel extends StatefulWidget {
  const _PayPasswordPanel({
    required this.isRecharge,
    required this.cents,
    required this.onClose,
    required this.onCompleted,
  });

  final bool isRecharge;
  final int cents;
  final VoidCallback onClose;
  final VoidCallback onCompleted;

  @override
  State<_PayPasswordPanel> createState() => _PayPasswordPanelState();
}

class _PayPasswordPanelState extends State<_PayPasswordPanel> {
  String _pwd = '';
  bool _done = false;

  String get _amt => (widget.cents / 100).toStringAsFixed(2);

  int get _feeCents {
    // 费率 0.10%（最低 ¥0.10）
    final v = (widget.cents * 0.001).round();
    return v < 10 ? 10 : v;
  }

  void _tap(String k) {
    if (_done) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (k == 'del') {
        if (_pwd.isNotEmpty) _pwd = _pwd.substring(0, _pwd.length - 1);
        return;
      }
      if (_pwd.length >= 6) return;
      _pwd += k;
    });
    if (_pwd.length == 6) {
      _done = true;
      Future.delayed(const Duration(milliseconds: 160), () {
        if (mounted) widget.onCompleted();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rc = widget.isRecharge;
    final titleOffset = rc ? 109.6 : 109.4;
    final amtOffset = rc ? 172.4 : 172.6;
    final dividerOffset = 233.3;
    final tipOffset = rc ? 270.5 : 365.8;
    final boxesOffset = rc ? 307.5 : 402.8;
    final keypadOffset = rc ? 382.7 : 478.0;

    return Stack(
            children: [
              // 关闭
              Positioned(
                left: 14.1,
                top: 20.4,
                width: 44,
                height: 44,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onClose();
                  },
                  child: Center(
                    child: Image.asset(RImg.wxPayClose,
                        width: 33, height: 33, fit: BoxFit.contain),
                  ),
                ),
              ),
              // 标题
              Positioned(
                left: 0,
                right: 0,
                top: titleOffset - 11.2,
                child: Center(
                  child: Text(rc ? '零钱' : '提现',
                      style: _cn(21.2, weight: FontWeight.w500)),
                ),
              ),
              // 金额
              Positioned(
                left: 0,
                right: 0,
                top: amtOffset - 45,
                height: 90,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, 4.5),
                      child: Transform(
                        alignment: Alignment.centerRight,
                        transform: Matrix4.diagonal3Values(0.86, 1, 1),
                        child: Text('¥',
                            style: _cn(55.8,
                                height: 1.0,
                                weight: FontWeight.w400)),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(-2.2, 0),
                      child: Text(_amt, style: _num(58.5)),
                    ),
                  ],
                ),
              ),
              // 分割线
              Positioned(
                left: 26,
                right: 26,
                top: dividerOffset,
                child: Container(height: 0.6, color: dc(0xFFF0F0F0)),
              ),
              // 提现服务费 / 费率
              if (!rc) ...[
                Positioned(
                  left: 24.1,
                  top: dividerOffset + 33.7,
                  child: Text('服务费',
                      style: _cn(20,
                          color: 0xFF888888, weight: FontWeight.w400)),
                ),
                Positioned(
                  right: 24.9,
                  top: dividerOffset + 33.7,
                  child: Text('¥${(_feeCents / 100).toStringAsFixed(2)}',
                      style: _cn(20, weight: FontWeight.w500)),
                ),
                Positioned(
                  left: 24.1,
                  top: dividerOffset + 69.6,
                  child: Text('费率',
                      style: _cn(20,
                          color: 0xFF888888, weight: FontWeight.w400)),
                ),
                Positioned(
                  right: 24.9,
                  top: dividerOffset + 69.6,
                  child: Text('0.10%(最低¥0.10)',
                      style: _cn(20, weight: FontWeight.w500)),
                ),
              ],
              // 请输入支付密码
              Positioned(
                left: 0,
                right: 0,
                top: tipOffset - 10.2,
                child: Center(
                  child: Text('请输入支付密码',
                      style: _cn(18.7, color: 0xFF666666)),
                ),
              ),
              // 6 个密码框
              Positioned(
                left: 46.8,
                top: boxesOffset,
                height: 43.7,
                child: Row(
                  children: List.generate(6, (i) {
                    return Padding(
                      padding: EdgeInsets.only(right: i == 5 ? 0 : 10.9),
                      child: Container(
                        width: 54.2,
                        height: 43.7,
                        decoration: BoxDecoration(
                          color: dc(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        alignment: Alignment.center,
                        child: i < _pwd.length
                            ? Text('●',
                                style: TextStyle(
                                    fontSize: 10, color: dc(_kText)))
                            : null,
                      ),
                    );
                  }),
                ),
              ),
              // 底部大键盘
              Positioned(
                left: 0,
                right: 0,
                top: keypadOffset,
                bottom: 0,
                child: _buildKeypad(),
              ),
            ],
    );
  }

  Widget _buildKeypad() {
    Widget digitKey(String label) {
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tap(label),
          child: Container(
            color: dcCard,
            alignment: Alignment.center,
            child: Text(label, style: _num(42.5)),
          ),
        ),
      );
    }

    Widget row(List<Widget> cells) {
      return Expanded(
        child: Row(
          children: [
            Expanded(child: cells[0]),
            const SizedBox(width: 1.3),
            Expanded(child: cells[1]),
            const SizedBox(width: 1.3),
            Expanded(child: cells[2]),
          ],
        ),
      );
    }

    Widget emptyGap() => Container(color: dc(0xFFF0F0F0));

    return Container(
      color: dc(0xFFF0F0F0),
      padding: const EdgeInsets.only(top: 1.3),
      child: Column(
        children: [
          row([digitKey('1'), digitKey('2'), digitKey('3')]),
          const SizedBox(height: 1.3),
          row([digitKey('4'), digitKey('5'), digitKey('6')]),
          const SizedBox(height: 1.3),
          row([digitKey('7'), digitKey('8'), digitKey('9')]),
          const SizedBox(height: 1.3),
          row([
            emptyGap(),
            digitKey('0'),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _tap('del'),
              child: Container(
                color: dc(0xFFF0F0F0),
                alignment: Alignment.center,
                child: Image.asset('assets/img/keypad_delete_outline.png',
                    width: 22, height: 16.5, fit: BoxFit.contain),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

/// 「选择交易方式」底部弹层（原版实测：sheetTop 730.1、高 295.3）
class _TransactionMethodSheet extends StatelessWidget {
  const _TransactionMethodSheet({
    required this.selectedIndex,
    required this.onSelect,
    required this.onManage,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Stack(
        children: [
          // 左上向下箭头
          Positioned(
            left: 18.6,
            top: 21.6,
            child: _DownChevron(
                width: 24.0,
                height: 14.2,
                color: dc(0xFF242424),
                strokeWidth: 2.5),
          ),
          // 标题
          Positioned(
            left: 0,
            right: 0,
            top: 23.4,
            child: Center(
              child: Text('选择交易方式',
                  style: _cn(25.0,
                      color: 0xFF171717,
                      height: 1.0,
                      weight: FontWeight.w400)),
            ),
          ),
          // 分组标题
          Positioned(
            left: 15.3,
            top: 93.8,
            child: Text('银行卡',
                style: _cn(19.8,
                    color: 0xFF999999,
                    height: 1.0,
                    weight: FontWeight.w400)),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 117.9,
            child: Container(height: 0.5, color: dc(0xFFEEEEEE)),
          ),
          // 第 1 行
          Positioned(
            left: 0,
            right: 0,
            top: 118.1,
            height: 59.3,
            child: _bankRow(0),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 177.4,
            child: Container(height: 0.5, color: dc(0xFFEEEEEE)),
          ),
          // 第 2 行
          Positioned(
            left: 0,
            right: 0,
            top: 177.5,
            height: 59.2,
            child: _bankRow(1),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 236.3,
            child: Container(height: 0.5, color: dc(0xFFEEEEEE)),
          ),
          // 管理银行卡
          Positioned(
            left: 0,
            right: 0,
            top: 236.4,
            height: 58.9,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onManage,
              child: Stack(
                children: [
                  Positioned(
                    left: 14.0,
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: const Offset(0, 3.7),
                        child: Text('管理银行卡',
                            style: _cn(23.6,
                                color: 0xFF2876FF,
                                height: 1.0,
                                weight: FontWeight.w400)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bankRow(int i) {
    final b = _kRwBanks[i];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelect(i),
      child: Stack(
        children: [
          Positioned(
            left: 14.0,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Transform.translate(
                offset: const Offset(0, 4.6),
                child: Text(b.rowLabel,
                    style: _cn(23.8,
                        color: 0xFF111111,
                        height: 1.0,
                        weight: FontWeight.w400)),
              ),
            ),
          ),
          if (b.isDefault)
            Positioned(
              right: 14.4,
              top: 11.5,
              width: 94.5,
              height: 36.3,
              child: Container(
                decoration: BoxDecoration(
                  color: dc(0xFFEAF7FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Transform.translate(
                  offset: const Offset(0, 4.1),
                  child: Text('当前默认',
                      style: _cn(20.0,
                          color: 0xFF00AAFF,
                          height: 1.0,
                          weight: FontWeight.w400)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 面板向下箭头（原版「选择交易方式」左上 50×29px 粗折线）
class _DownChevron extends StatelessWidget {
  const _DownChevron({
    required this.width,
    required this.height,
    required this.color,
    required this.strokeWidth,
  });
  final double width;
  final double height;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _DownChevronPainter(color, strokeWidth),
      ),
    );
  }
}

class _DownChevronPainter extends CustomPainter {
  _DownChevronPainter(this.color, this.strokeWidth);
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.10)
      ..lineTo(size.width * 0.5, size.height * 0.86)
      ..lineTo(size.width * 0.92, size.height * 0.10);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DownChevronPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// 输入密码后的「微信支付」处理中面板（原版实测：panelTop 318、高 707.4）
class _PayLoadingPanel extends StatelessWidget {
  const _PayLoadingPanel({required this.isRecharge, required this.cents});
  final bool isRecharge;
  final int cents;

  @override
  Widget build(BuildContext context) {
    final amt = (cents / 100).toStringAsFixed(2);
    return Stack(
      children: [
        // 标题：充值 / 提现
        Positioned(
          left: 0,
          right: 0,
          top: 44.0,
          child: Center(
            child: Text(isRecharge ? '充值' : '提现',
                style: _cn(21.4, height: 1.0, weight: FontWeight.w400)),
          ),
        ),
        // 金额
        Positioned(
          left: 0,
          right: 0,
          top: 68.9,
          height: 90,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('¥$amt', style: _cn(53.4)),
            ],
          ),
        ),
        // 微信支付灰色气泡 Logo
        Positioned(
          left: 210.4,
          top: 268.6,
          width: 52.5,
          height: 49.9,
          child: CustomPaint(painter: _WxPayBubblePainter()),
        ),
        // 微信支付
        Positioned(
          left: 0,
          right: 0,
          top: 354.1,
          child: Center(
            child: Text('微信支付',
                style: _cn(26.0,
                    color: 0xFF999999,
                    height: 1.0,
                    weight: FontWeight.w400)),
          ),
        ),
        // 三个跳动的圆点
        Positioned(
          left: 0,
          right: 0,
          top: 398.7,
          height: 7.0,
          child: const Center(child: _LoadingDots()),
        ),
      ],
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final active = (_ctrl.value * 3).floor() % 3;
        Widget dot(int i) => Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dc(i == active ? 0xFF999999 : 0xFFDCDCDC),
              ),
            );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot(0),
            const SizedBox(width: 4.8),
            dot(1),
            const SizedBox(width: 4.8),
            dot(2),
          ],
        );
      },
    );
  }
}

/// 微信支付灰色气泡 + 白色对勾（原版 120×114px）
class _WxPayBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gray = Paint()
      ..color = const Color(0xFF999999)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    // 气泡主体
    canvas.drawOval(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.93),
      gray,
    );
    // 左下小尾巴
    final tail = Path()
      ..moveTo(13.0, size.height * 0.80)
      ..lineTo(8.3, size.height)
      ..lineTo(24.5, size.height * 0.86)
      ..close();
    canvas.drawPath(tail, gray);
    // 白色对勾
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final check = Path()
      ..moveTo(size.width * 0.242, size.height * 0.342)
      ..lineTo(size.width * 0.368, size.height * 0.678)
      ..lineTo(size.width * 0.936, size.height * 0.224);
    canvas.drawPath(check, white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 成功页转场路由：进入自下而上滑入，点「完成」向右滑出露出零钱页
class _PaySuccessRoute<T> extends PageRouteBuilder<T> {
  _PaySuccessRoute({required WidgetBuilder builder})
      : super(
          transitionDuration: const Duration(milliseconds: 360),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
        );

  bool exiting = false;

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, ch) {
        final v = animation.value;
        if (exiting) {
          final p = Curves.easeInCubic.transform(1 - v);
          return FractionalTranslation(
            translation: Offset(p, 0),
            child: ch,
          );
        }
        // 进入：白底立即铺满，内容自下方 30% 处上滑归位
        final t = 1 - Curves.easeOutCubic.transform(v);
        return ColoredBox(
          color: dcCard,
          child: ClipRect(
            child: FractionalTranslation(
              translation: Offset(0, t * 0.30),
              child: ch,
            ),
          ),
        );
      },
    );
  }
}

/// 充值成功 / 提现成功页（原版实测）：
/// 白底；绿色圆形对勾 70.9dp（top 119dp）；标题；金额；
/// 底部 #F0F0F0 圆角「完成」按钮 243.2×64.7dp（top 869.6dp）。
class _PaySuccessPage extends StatelessWidget {
  const _PaySuccessPage({required this.isRecharge, required this.cents});
  final bool isRecharge;
  final int cents;

  void _leave(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route is _PaySuccessRoute) route.exiting = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final amt = (cents / 100).toStringAsFixed(2);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context);
      },
      child: Scaffold(
        backgroundColor: dcCard,
        body: FittedBox(
          fit: BoxFit.fill,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 472.4,
            height: 1025.4,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 119.0,
                  child: Center(
                    child: Container(
                      width: 70.9,
                      height: 70.9,
                      decoration: const BoxDecoration(
                        color: Color(_kGreen),
                        shape: BoxShape.circle,
                      ),
                      child: const CustomPaint(painter: _SuccessCheckPainter()),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 252.9,
                  child: Center(
                    child: Text(isRecharge ? '充值成功' : '提现成功',
                        style: _cn(23.5)),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 295.8,
                  height: 90,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, 4.4),
                        child: Transform(
                          alignment: Alignment.centerRight,
                          transform: Matrix4.diagonal3Values(0.89, 1, 1),
                          child: Text('¥',
                              style: _cn(57.0,
                                  height: 1.0,
                                  weight: FontWeight.w700)),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(-1.5, 0),
                        child: Text(amt, style: _num(59.2)),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 114.6,
                  top: 869.6,
                  width: 243.2,
                  height: 64.7,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _leave(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: dc(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Transform.translate(
                        offset: const Offset(0, 2.9),
                        child: Text('完成', style: _cn(24.5, height: 1.0)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 成功页白色对勾（按原版 162px 圆内 80×78px 粗勾绘制）
class _SuccessCheckPainter extends CustomPainter {
  const _SuccessCheckPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(c.dx - 14.3, c.dy + 0.5)
      ..lineTo(c.dx - 2.8, c.dy + 12.9)
      ..lineTo(c.dx + 13.0, c.dy - 12.3);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 细线右箭头（原版 11×17px 细灰箭头）
class _ThinChevron extends StatelessWidget {
  const _ThinChevron({
    required this.width,
    required this.height,
    required this.color,
    this.strokeWidth = 1.5,
  });
  final double width;
  final double height;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _ThinChevronPainter(color, strokeWidth),
      ),
    );
  }
}

class _ThinChevronPainter extends CustomPainter {
  _ThinChevronPainter(this.color, this.strokeWidth);
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.06)
      ..lineTo(size.width * 0.88, size.height * 0.5)
      ..lineTo(size.width * 0.12, size.height * 0.94);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ThinChevronPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// 右上「…」（原版 37×9px 三个小圆点）
class _ThreeDots extends StatelessWidget {
  const _ThreeDots();

  @override
  Widget build(BuildContext context) {
    Widget dot() => Container(
          width: 2.4,
          height: 2.4,
          decoration: BoxDecoration(
            color: dc(_kText),
            shape: BoxShape.circle,
          ),
        );
    return SizedBox(
      width: 16,
      height: 4,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [dot(), dot(), dot()],
      ),
    );
  }
}

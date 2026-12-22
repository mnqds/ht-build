import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 黑金支付宝首页 → 借呗（原版标题「信用贷」）
class ZfbCreditLoanPage extends StatefulWidget {
  const ZfbCreditLoanPage({super.key});

  @override
  State<ZfbCreditLoanPage> createState() => _ZfbCreditLoanPageState();
}

class _ZfbCreditLoanPageState extends State<ZfbCreditLoanPage> {
  static const Color _bg = Color(0xFFEEF4F5);
  static const Color _text = Color(0xFF333333);
  static const Color _strong = Color(0xFF1A1A1A);
  static const Color _hint = Color(0xFF999999);
  static const Color _blue = Color(0xFF1476FC);
  static const String _font = 'PingFangSC';

  String _amount = '12,345,678';
  String _rate = '23.652';
  String _loanLabel = '你可以借(元)';
  String _btnLabel = '去借钱';
  String _growthAction = '查看成长任务';
  String _carName = '星选车贷';
  String _carAmount = '******';
  String _carRate = '3.85%起';
  String _status = 'normal';

  Future<String?> _editText(String title, String value) {
    final ctrl = TextEditingController(text: value);
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 26),
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: SizedBox(
            width: 308,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(title,
                    style: const TextStyle(
                        fontSize: 19,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        fontFamily: 'PingFangSC')),
                const SizedBox(height: 20),
                Container(
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.only(left: 10, right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          style: const TextStyle(
                              fontSize: 16.5,
                              height: 1.0,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans'),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setSt(() {}),
                        ),
                      ),
                      if (ctrl.text.isNotEmpty)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            ctrl.clear();
                            setSt(() {});
                          },
                          child: Container(
                            width: 17,
                            height: 17,
                            decoration: const BoxDecoration(
                              color: Color(0xFFBDBDBD),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                size: 12, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(height: 0.6, color: const Color(0xFFE8E8E8)),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: const Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF111111),
                                    fontFamily: 'PingFangSC')),
                          ),
                        ),
                      ),
                      Container(
                          width: 0.6,
                          height: 52,
                          color: const Color(0xFFE8E8E8)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx, ctrl.text.trim()),
                          child: const Center(
                            child: Text('确认',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2196F3),
                                    fontFamily: 'PingFangSC')),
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
      }),
    );
  }

  Future<void> _editField(String title, String cur, ValueChanged<String> onOk) async {
    final v = await _editText(title, cur);
    if (v != null && v.isNotEmpty && mounted) setState(() => onOk(v));
  }

  void _applyStatus(String status) {
    setState(() {
      _status = status;
      if (status == 'normal') {
        _loanLabel = '你可以借(元)';
        _btnLabel = '去借钱';
        if (_amount == '0') _amount = '12,345,678';
      } else if (status == 'overdue') {
        _loanLabel = '已逾期待还(元)';
        _btnLabel = '去还款';
      } else if (status == 'exhausted') {
        _amount = '0';
        _loanLabel = '你可以借(元)';
        _btnLabel = '额度已用完';
      }
    });
  }

  Future<void> _showAmountSheet() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        Widget row(String label, String value, {String? sub}) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(ctx, value),
              child: Container(
                height: 58,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  border: Border(
                      bottom: BorderSide(color: Color(0xFFEEEEEE), width: 0.6)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF111111),
                            fontFamily: _font)),
                    if (sub != null) ...[
                      const SizedBox(height: 3),
                      Text(sub,
                          style: const TextStyle(
                              fontSize: 12.5, color: Color(0xFF999999))),
                    ],
                  ],
                ),
              ),
            );
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
          ),
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 14),
              row('自定义额度文字', 'amount'),
              row('设置为正常状态', 'normal'),
              row('设置为已逾期', 'overdue'),
              row('设置为额度已用完', 'exhausted'),
              row('更改借呗状态', 'status',
                  sub: '比如未开通、正常使用、逾期被关闭等'),
              Container(height: 8, color: const Color(0xFFF5F5F5)),
              row('取消', 'cancel'),
            ],
          ),
        );
      },
    );
    if (!mounted || picked == null || picked == 'cancel') return;
    if (picked == 'amount') {
      await _editField('自定义额度文字', _amount, (v) => _amount = v);
    } else if (picked == 'status') {
      final v = await _editText('更改借呗状态', '未开通、正常使用、逾期被关闭等');
      if (v != null && v.isNotEmpty && mounted) {
        setState(() {
          _status = 'custom';
          _btnLabel = v;
        });
      }
    } else {
      _applyStatus(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 360;
    final c = MediaQuery.sizeOf(context).width / 560;
    final extraTop = iosTopExtra(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF157EFE),
                      Color(0xFF1493FA),
                      Color(0xFF23B4F8),
                      Color(0xFF5DDAF8),
                      Color(0xFFA8F1FA),
                      Color(0xFFD3F9FB),
                      Color(0xFFEFF9F8),
                      Color(0xFFEEF4F5),
                      Color(0xFFEEF4F5),
                    ],
                    stops: [0.0, 0.10, 0.17, 0.215, 0.27, 0.32, 0.375, 0.40, 1.0],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              top: extraTop,
              child: Stack(
                children: [
                  Positioned(
                    top: 23 * u,
                    left: 0,
                    right: 0,
                    height: 44 * u,
                    child: _header(context, u),
                  ),
                  Transform.translate(
                    offset: Offset(0, 25 * u),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 76.3 * c,
                          left: 12 * c,
                          right: 12 * c,
                          height: 401.3 * c,
                          child: _mainCard(context, c),
                        ),
                        Positioned(
                          top: 486.7 * c,
                          left: 12 * c,
                          right: 12 * c,
                          height: 102.3 * c,
                          child: _rowCard(context, c),
                        ),
                        Positioned(
                          top: 597.7 * c,
                          left: 12 * c,
                          right: 12 * c,
                          height: 142.7 * c,
                          child: _recommendCard(context, c),
                        ),
                        Positioned(
                          top: 760 * c,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                  width: 9.7 * c,
                                  height: 4.7 * c,
                                  child: const CustomPaint(
                                      painter: _Sparkle(Color(0xFFC5C9CC)))),
                              SizedBox(width: 7.3 * c),
                              Text(
                                '健康借 更从容',
                                style: TextStyle(
                                    color: const Color(0xFF9FA3A6),
                                    fontSize: 13.3 * c,
                                    fontFamily: _font),
                              ),
                              SizedBox(width: 8 * c),
                              SizedBox(
                                  width: 10.7 * c,
                                  height: 4.7 * c,
                                  child: const CustomPaint(
                                      painter: _Sparkle(Color(0xFFC5C9CC)))),
                            ],
                          ),
                        ),
                      ],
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

  Widget _header(BuildContext context, double u) {
    return Stack(
      children: [
        Positioned(
          left: 2 * u,
          top: 0,
          bottom: 0,
          width: 47 * u,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: Center(
              child: SecureImage.asset(
                RImg.aliJiebeiBackDark,
                width: 17 * u,
                height: 17 * u,
                fit: BoxFit.contain,
                color: Colors.white,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
          ),
        ),
        Center(
          child: Text(
            '信用贷',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.5 * u,
              fontWeight: FontWeight.w600,
              fontFamily: _font,
            ),
          ),
        ),
        Positioned(
          right: 15.25 * u,
          top: 0,
          bottom: 0,
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: SecureImage.asset(RImg.aliJiebeiKefu,
                    width: 27.5 * u, height: 27.5 * u, fit: BoxFit.contain),
              ),
              SizedBox(width: 8.5 * u),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: SecureImage.asset(RImg.aliJiebeiYonghu,
                    width: 27.5 * u, height: 27.5 * u, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mainCard(BuildContext context, double u) {
    final overdue = _status == 'overdue';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 112 * u,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                _loanLabel,
                style: TextStyle(
                  color: overdue ? const Color(0xFFE8402A) : _text,
                  fontSize: 16.3 * u,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
          ),
          Positioned(
            top: 172 * u,
            left: 0,
            right: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showAmountSheet,
              child: Center(
                child: Text(
                  _amount,
                  style: TextStyle(
                    color: _text,
                    fontSize: 54.5 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'AlipayNumber',
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 238 * u,
            left: 0,
            right: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editField(
                  '修改年利率(单利)', _rate, (v) => _rate = v),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '年利率(单利) ',
                    style: TextStyle(
                        color: _text,
                        fontSize: 11.8 * u,
                        fontWeight: FontWeight.w600,
                        fontFamily: _font),
                  ),
                  Text(
                    '$_rate%',
                    style: TextStyle(
                        color: _text,
                        fontSize: 11.8 * u,
                        fontWeight: FontWeight.w600,
                        fontFamily: _font),
                  ),
                  SizedBox(width: 2.6 * u),
                  SvgPicture.asset(RImg.aliJiebeiInfoSvg,
                      bundle: SecureAssets.bundle,
                      width: 10.8 * u, height: 10.8 * u),
                ],
              ),
            ),
          ),
          Positioned(
            top: 304 * u,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, _btnLabel),
                child: Container(
                  width: 244.7 * u,
                  height: 50 * u,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _status == 'exhausted'
                        ? const Color(0xFFB8C4D0)
                        : _blue,
                    borderRadius: BorderRadius.circular(25 * u),
                  ),
                  child: Text(
                    _btnLabel,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18 * u,
                      fontWeight: FontWeight.w600,
                      fontFamily: _font,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowCard(BuildContext context, double u) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 53 * u,
            child: _row(context, u, '成长中心', _growthAction,
                onTap: () => _editField('自定义文字', _growthAction,
                    (v) => _growthAction = v),
                onTapTitle: () =>
                    _editField('自定义文字', '成长中心', (v) {}),
                onTapAction: () => _editField(
                    '自定义文字', _growthAction, (v) => _growthAction = v)),
          ),
          Positioned(
            top: 51.3 * u,
            left: 0,
            right: 0,
            height: 53 * u,
            child: _row(context, u, '查账还款', '',
                onTap: () => showAppToast(context, '模拟页面'),
                onTapTitle: () => _editField('自定义文字', '查账还款', (v) {}),
                onTapAction: () => showAppToast(context, '模拟页面')),
          ),
        ],
      ),
    );
  }

  Widget _recommendCard(BuildContext context, double u) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 17.7 * u,
            left: 17 * u,
            child: Text(
              '为你推荐',
              style: TextStyle(
                  color: _hint, fontSize: 14 * u, fontFamily: _font),
            ),
          ),
          Positioned(
            top: 21 * u,
            right: 31 * u,
            child: Text(
              '···',
              style: TextStyle(
                  color: const Color(0xFFBFBFBF),
                  fontSize: 14 * u,
                  height: 1.0,
                  fontFamily: _font),
            ),
          ),
          Positioned(
            top: 50.3 * u,
            left: 17 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editField('自定义文字', _carName, (v) => _carName = v),
              child: Text(
                _carName,
                style: TextStyle(
                  color: _text,
                  fontSize: 16 * u,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
          ),
          Positioned(
            top: 85 * u,
            left: 17 * u,
            child: Text(
              '最高可借',
              style: TextStyle(
                  color: _hint, fontSize: 13 * u, fontFamily: _font),
            ),
          ),
          Positioned(
            top: 106.6 * u,
            left: 16 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editField(
                  '改最高可借', _carAmount, (v) => _carAmount = v),
              child: Text(
                _carAmount,
                style: TextStyle(
                  color: _text,
                  fontSize: 15 * u,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'AlipayNumber',
                ),
              ),
            ),
          ),
          Positioned(
            top: 85 * u,
            left: 127.3 * u,
            child: Text(
              '年利率',
              style: TextStyle(
                  color: _hint, fontSize: 12 * u, fontFamily: _font),
            ),
          ),
          Positioned(
            top: 104 * u,
            left: 127.3 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  _editField('修改年利率', _carRate, (v) => _carRate = v),
              child: Text(
                _carRate,
                style: TextStyle(
                  color: _text,
                  fontSize: 15 * u,
                  fontWeight: FontWeight.w500,
                  fontFamily: _font,
                ),
              ),
            ),
          ),
          Positioned(
            top: 91.3 * u,
            right: 17 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '查额度'),
              child: Container(
                width: 73.3 * u,
                height: 28 * u,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(14 * u),
                ),
                child: Text(
                  '查额度',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 13 * u,
                      fontFamily: _font),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, double u, String title, String action,
      {required VoidCallback onTap,
      required VoidCallback onTapTitle,
      required VoidCallback onTapAction}) {
    return Padding(
      padding: EdgeInsets.only(left: 17 * u, right: 18 * u),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapTitle,
            child: Text(
              title,
              style: TextStyle(
                color: _strong,
                fontSize: 14 * u,
                fontWeight: FontWeight.w700,
                fontFamily: _font,
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (action.isNotEmpty)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onTapAction,
                        child: Text(
                          action,
                          style: TextStyle(
                              color: _hint,
                              fontSize: 14 * u,
                              fontFamily: _font),
                        ),
                      ),
                    SizedBox(width: 5.3 * u),
                    SizedBox(
                      width: 4.1 * u,
                      height: 7.7 * u,
                      child: CustomPaint(
                          painter: _Chevron(const Color(0xFF9C9C9C), 1.6 * u)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chevron extends CustomPainter {
  final Color color;
  final double stroke;
  _Chevron(this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _Chevron old) =>
      old.color != color || old.stroke != stroke;
}

class _Sparkle extends CustomPainter {
  final Color color;
  const _Sparkle(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final w = size.width, h = size.height, cx = w / 2, cy = h / 2;
    final path = Path()
      ..moveTo(0, cy)
      ..lineTo(cx, cy - h * 0.22)
      ..lineTo(w, cy)
      ..lineTo(cx, cy + h * 0.22)
      ..close();
    canvas.drawPath(path, p);
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset(cx, cy), width: w * 0.07, height: h * 1.0),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _Sparkle old) => old.color != color;
}

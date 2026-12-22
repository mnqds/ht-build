import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/fake_code.dart';
import '../../widgets/common/ui.dart';
import 'wx_qr_receive_page.dart';
import 'wx_pay_sub_pages.dart';
import '../../res/secure_assets.dart';

/// 微信「收付款」页（实测对标原版 1080×2344 @3x 截图）
/// 绿底 #2AAE67 + 白色卡片（付款码标题行/轻触提示/条形码/二维码/优先付款方式）
/// + 绿色分组卡（分期付款 / 二维码收款 / 面对面红包 / 向银行或手机号转账）。
class WxPayQrcodePage extends StatefulWidget {
  const WxPayQrcodePage({super.key});

  @override
  State<WxPayQrcodePage> createState() => _WxPayQrcodePageState();
}

class _WxPayQrcodePageState extends State<WxPayQrcodePage> {
  static const Color _bg = Color(0xFF2AAE67);
  static const Color _card = Color(0xFF39B371);
  static const Color _cream = Color(0xFFFFF9E8);
  static const Color _green = Color(0xFF07C160);
  static const Color _ink = Color(0xFF1A1A1A);
  static const Color _hint = Color(0xFFA6A6A6);

  /// 是否展示付款码数字（默认展示条码+二维码）
  bool _showDigits = false;

  /// 当前优先付款方式
  int _method = 0;
  static const _methods = [
    ('零钱', Color(0xFFFFC933)),
    ('零钱通', Color(0xFFFFA620)),
    ('交通银行(6666)', Color(0xFF1D6FE0)),
  ];

  Future<void> _chooseMethod() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
        ),
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).padding.bottom + 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            const Text('选择优先付款方式',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 8),
            for (var i = 0; i < _methods.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(ctx, i),
                child: SizedBox(
                  height: 54,
                  child: Row(
                    children: [
                      const SizedBox(width: 20),
                      _Coin(color: _methods[i].$2, size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_methods[i].$1,
                            style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF1A1A1A),
                                fontFamily: 'SourceHanSans')),
                      ),
                      if (_method == i)
                        const Padding(
                          padding: EdgeInsets.only(right: 20),
                          child: Icon(Icons.check,
                              size: 20, color: _green),
                        ),
                    ],
                  ),
                ),
              ),
            Container(
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              color: const Color(0xFFF5F5F5),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(ctx),
              child: const SizedBox(
                height: 52,
                child: Center(
                  child: Text('取消',
                      style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF666666),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _method = picked);
  }

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: Column(
          children: [
            StatusBarSpacer(color: _bg),
            SizedBox(height: 40 * k, child: _navBar(context, k)),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    SizedBox(height: 6.7 * k),
                    _mainCard(k),
                    SizedBox(height: 7.7 * k),
                    _installmentCard(k),
                    SizedBox(height: 7.7 * k),
                    _serviceCard(k),
                    _footerLinks(k),
                    SizedBox(height: 24 * k),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navBar(BuildContext context, double k) {
    return Stack(
      children: [
        Positioned(
          left: 6.7 * k,
          top: 0,
          bottom: 0,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 30 * k,
                height: 35 * k,
                padding: EdgeInsets.symmetric(horizontal: 9.5 * k, vertical: 7 * k),
                child: SecureImage.asset(RImg.icBack,
                    fit: BoxFit.contain,
                    color: Colors.white,
                    colorBlendMode: BlendMode.srcIn),
              ),
            ),
          ),
        ),
        Center(
          child: Text('收付款',
              style: TextStyle(
                  fontSize: 17.5 * k,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  fontFamily: 'WeChatSans',
                  fontFamilyFallback: const ['SourceHanSans'])),
        ),
      ],
    );
  }

  // ================= 白色主卡片 =================
  Widget _mainCard(double k) {
    final m = _methods[_method];
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * k),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7.3 * k),
      ),
      child: Column(
        children: [
          // 付款码标题行（高 61.7dp）
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _showDigits = !_showDigits),
            child: SizedBox(
              height: 61.7 * k,
              child: Row(
                children: [
                  SizedBox(width: 16 * k),
                  SizedBox(
                    width: 19.7 * k,
                    height: 15.3 * k,
                    child: const CustomPaint(painter: _ScanIconPainter()),
                  ),
                  SizedBox(width: 10.3 * k),
                  Text('付款码',
                      style: TextStyle(
                          fontSize: 16 * k,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: _ink,
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  Transform.rotate(
                    angle: _showDigits ? math.pi : 0,
                    child: SizedBox(
                      width: 9.7 * k,
                      height: 5.3 * k,
                      child: const CustomPaint(
                          painter: _ChevronPainter(
                              color: Color(0xFF999999),
                              up: true,
                              stroke: 1.5)),
                    ),
                  ),
                  SizedBox(width: 16 * k),
                ],
              ),
            ),
          ),
          Container(
            height: 0.5,
            margin: EdgeInsets.symmetric(horizontal: 16 * k),
            color: const Color(0xFFE0E0E0),
          ),
          // 轻触提示 / 付款码数字
          SizedBox(
            height: 32 * k,
            child: Center(
              child: Text(_showDigits ? '1345 6789 0123 4567 8901' : '轻触可查看付款码数字',
                  style: TextStyle(
                      fontSize: (_showDigits ? 18 : 11) * k,
                      height: 1.2,
                      fontWeight: _showDigits ? FontWeight.w500 : FontWeight.w400,
                      letterSpacing: _showDigits ? 1.2 * k : 0,
                      color: _showDigits ? _ink : _hint,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          if (!_showDigits) ...[
            // 条形码 304.3 × 95dp
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.3 * k),
              child: FakeBarcode(width: 304.3 * k, height: 95 * k + 14),
            ),
            SizedBox(height: 22 * k),
            // 二维码 133.3 × 133.3dp
            FakeQrCode(size: 133.3 * k, cells: 29),
            SizedBox(height: 13 * k),
          ] else
            SizedBox(height: 20 * k),
          Container(
              height: 0.5, margin: EdgeInsets.symmetric(horizontal: 14.5 * k),
              color: const Color(0xFFE0E0E0)),
          // 优先付款方式
          Padding(
            padding: EdgeInsets.fromLTRB(15 * k, 11 * k, 14.7 * k, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text('优先付款方式',
                      style: TextStyle(
                          fontSize: 12.5 * k,
                          height: 1.2,
                          color: const Color(0xFF8C8C8C),
                          fontFamily: 'SourceHanSans')),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _chooseMethod,
                  child: Row(
                    children: [
                      Text('更改',
                          style: TextStyle(
                              fontSize: 12.5 * k,
                              height: 1.2,
                              color: const Color(0xFF8C8C8C),
                              fontFamily: 'SourceHanSans')),
                      SizedBox(width: 3 * k),
                      SizedBox(width: 3 * k),
                      SizedBox(
                        width: 9.3 * k,
                        height: 5.3 * k,
                        child: const CustomPaint(
                            painter: _ChevronPainter(
                                color: Color(0xFF999999),
                                up: false,
                                stroke: 1.4)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10 * k),
          // 已选付款方式奶油底行
          Container(
            height: 48 * k,
            margin: EdgeInsets.symmetric(horizontal: 14.7 * k),
            decoration: BoxDecoration(
              color: _cream,
              borderRadius: BorderRadius.circular(3 * k),
            ),
            child: Row(
              children: [
                SizedBox(width: 10.7 * k),
                _Coin(color: m.$2, size: 18 * k),
                SizedBox(width: 8 * k),
                Text(m.$1,
                    style: TextStyle(
                        fontSize: 14 * k,
                        height: 1.2,
                        color: const Color(0xFF111111),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                SizedBox(
                  width: 14.3 * k,
                  height: 11 * k,
                  child: const CustomPaint(
                      painter: _CheckPainter(
                          color: Color(0xFF14B673), stroke: 1.9)),
                ),
                SizedBox(width: 13.3 * k),
              ],
            ),
          ),
          SizedBox(height: 15.3 * k),
        ],
      ),
    );
  }

  // ================= 分期付款 =================
  Widget _installmentCard(double k) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * k),
      height: 60.7 * k,
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(7.3 * k),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '暂无可分期账单'),
        child: Row(
          children: [
            SizedBox(width: 13.3 * k),
            SizedBox(
              width: 14 * k,
              height: 14 * k,
              child: const CustomPaint(
                  painter: _PieIconPainter(color: Colors.white)),
            ),
            SizedBox(width: 14.7 * k),
            Expanded(
              child: Text('分期付款',
                  style: TextStyle(
                      fontSize: 16.5 * k,
                      height: 1.2,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
            SizedBox(
              width: 9.7 * k,
              height: 5.3 * k,
              child: const CustomPaint(
                  painter: _ChevronPainter(
                      color: Colors.white, up: false, stroke: 1.5)),
            ),
            SizedBox(width: 24 * k),
          ],
        ),
      ),
    );
  }

  // ================= 二维码收款 / 面对面红包 / 向银行或手机号转账 =================
  Widget _serviceCard(double k) {
    Widget row(int kind, String title, VoidCallback onTap) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 63.4 * k,
          child: Row(
            children: [
              SizedBox(width: 13.3 * k),
              SizedBox(
                width: 16 * k,
                height: 16 * k,
                child: CustomPaint(painter: _ServiceIconPainter(kind)),
              ),
              SizedBox(width: 14.4 * k),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 16.5 * k,
                        height: 1.2,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
              SizedBox(
                width: 5.3 * k,
                height: 9.3 * k,
                child: const CustomPaint(
                    painter: _ArrowRightPainter(
                        color: Colors.white, stroke: 1.5)),
              ),
              SizedBox(width: 24 * k),
            ],
          ),
        ),
      );
    }

    Widget divider(double k) => Container(
          height: 0.5,
          margin: EdgeInsets.symmetric(horizontal: 14.7 * k),
          color: const Color(0x26FFFFFF),
        );

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * k),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(7.3 * k),
      ),
      child: Column(
        children: [
          row(0, '二维码收款', () {
            Navigator.of(context).push(
                AppPageRoute(builder: (_) => const WxQrReceivePage()));
          }),
          divider(k),
          row(1, '面对面红包', () {
            Navigator.of(context).push(
                AppPageRoute(builder: (_) => const WxFaceToFacePacketPage()));
          }),
          divider(k),
          row(2, '向银行或手机号转账', () {
            Navigator.of(context).push(
                AppPageRoute(builder: (_) => const WxBankTransferPage()));
          }),
          divider(k),
          row(3, '赞赏码', () {
            Navigator.of(context).push(
                AppPageRoute(builder: (_) => const WxRewardCodePage()));
          }),
          divider(k),
          row(4, '群收款', () {
            Navigator.of(context).push(
                AppPageRoute(builder: (_) => const WxGroupCollectPage()));
          }),
        ],
      ),
    );
  }

  /// 底部「收付款页管理 / 添加到桌面」
  Widget _footerLinks(double k) {
    Widget link(String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          Text(text,
              style: TextStyle(
                  fontSize: 12.5 * k,
                  height: 1.2,
                  color: const Color(0xE6FFFFFF),
                  fontFamily: 'SourceHanSans')),
          SizedBox(width: 2 * k),
          Icon(Icons.chevron_right,
              size: 14 * k, color: const Color(0xB3FFFFFF)),
        ]);
    return Padding(
      padding: EdgeInsets.only(top: 18 * k, bottom: 4 * k),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '收付款页管理'),
              child: link('收付款页管理')),
          SizedBox(width: 22 * k),
          GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '添加到桌面'),
              child: link('添加到桌面')),
        ],
      ),
    );
  }
}

/// 零钱金币：黄色圆 + 白色 ¥
class _Coin extends StatelessWidget {
  final Color color;
  final double size;
  const _Coin({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text('¥',
          style: TextStyle(
              fontSize: size * 0.62,
              height: 1.0,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              fontFamily: 'AlipayNumber')),
    );
  }
}

/// 付款码扫一扫图标：四角括号 + 中间对勾（绿 #07C160）
class _ScanIconPainter extends CustomPainter {
  const _ScanIconPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0xFF07C160)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = s.width, h = s.height;
    final r = w * 0.2;
    // 左上
    canvas.drawPath(
        Path()
          ..moveTo(0, r * 2.2)
          ..lineTo(0, r)
          ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
          ..lineTo(r * 2.2, 0),
        p);
    // 右上
    canvas.drawPath(
        Path()
          ..moveTo(w - r * 2.2, 0)
          ..lineTo(w - r, 0)
          ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
          ..lineTo(w, r * 2.2),
        p);
    // 左下
    canvas.drawPath(
        Path()
          ..moveTo(0, h - r * 2.2)
          ..lineTo(0, h - r)
          ..arcToPoint(Offset(r, h), radius: Radius.circular(r))
          ..lineTo(r * 2.2, h),
        p);
    // 右下
    canvas.drawPath(
        Path()
          ..moveTo(w - r * 2.2, h)
          ..lineTo(w - r, h)
          ..arcToPoint(Offset(w, h - r), radius: Radius.circular(r))
          ..lineTo(w, h - r * 2.2),
        p);
    // 对勾
    canvas.drawPath(
        Path()
          ..moveTo(w * 0.3, h * 0.52)
          ..lineTo(w * 0.45, h * 0.67)
          ..lineTo(w * 0.72, h * 0.36),
        p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 折叠/展开小箭头（up=true 为 ∧，否则 ∨）
class _ChevronPainter extends CustomPainter {
  final Color color;
  final bool up;
  final double stroke;
  const _ChevronPainter(
      {required this.color, required this.up, required this.stroke});

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (up) {
      path.moveTo(0, s.height);
      path.lineTo(s.width / 2, 0);
      path.lineTo(s.width, s.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(s.width / 2, s.height);
      path.lineTo(s.width, 0);
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _ChevronPainter old) =>
      old.color != color || old.up != up || old.stroke != stroke;
}

/// 右箭头 ›
class _ArrowRightPainter extends CustomPainter {
  final Color color;
  final double stroke;
  const _ArrowRightPainter({required this.color, required this.stroke});

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..lineTo(s.width, s.height / 2)
          ..lineTo(0, s.height),
        p);
  }

  @override
  bool shouldRepaint(covariant _ArrowRightPainter old) =>
      old.color != color || old.stroke != stroke;
}

/// 绿色对勾
class _CheckPainter extends CustomPainter {
  final Color color;
  final double stroke;
  const _CheckPainter({required this.color, required this.stroke});

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
        Path()
          ..moveTo(0, s.height * 0.55)
          ..lineTo(s.width * 0.36, s.height * 0.9)
          ..lineTo(s.width, 0),
        p);
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) =>
      old.color != color || old.stroke != stroke;
}

/// 分期付款图标：圆形饼图（白色描边）
class _PieIconPainter extends CustomPainter {
  final Color color;
  const _PieIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.09
      ..strokeJoin = StrokeJoin.round;
    final c = Offset(s.width / 2, s.height / 2);
    final r = s.width * 0.44;
    // 外圆去掉右上 1/4
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), math.pi * 0.0,
        math.pi * 1.5, false, p);
    // 圆心竖线与横线
    canvas.drawLine(c, c + Offset(r, 0), p);
    canvas.drawLine(c, c + Offset(0, -r), p);
    // 右上扇形小边
    canvas.drawLine(c + Offset(0, -r * 0.55),
        c + Offset(r * 0.55, -r * 0.55), p);
    canvas.drawLine(c + Offset(r * 0.55, -r * 0.55),
        c + Offset(r * 0.55, 0), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 底部服务行白色图标：0 二维码收款（钱袋）1 面对面红包（红包袋）2 转账（双向箭头）
class _ServiceIconPainter extends CustomPainter {
  final int kind;
  const _ServiceIconPainter(this.kind);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = s.width, h = s.height;
    if (kind == 0) {
      // 钱袋：上方提手弧 + 袋身
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.3, h * 0.3)
            ..quadraticBezierTo(w * 0.5, h * 0.02, w * 0.7, h * 0.3),
          p);
      final body = Path()
        ..moveTo(w * 0.16, h * 0.36)
        ..quadraticBezierTo(w * 0.06, h * 0.72, w * 0.22, h * 0.9)
        ..lineTo(w * 0.78, h * 0.9)
        ..quadraticBezierTo(w * 0.94, h * 0.72, w * 0.84, h * 0.36)
        ..close();
      canvas.drawPath(body, p);
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.42, h * 0.52)
            ..lineTo(w * 0.5, h * 0.66)
            ..lineTo(w * 0.58, h * 0.52),
          p);
      canvas.drawLine(Offset(w * 0.5, h * 0.54), Offset(w * 0.5, h * 0.8), p);
    } else if (kind == 1) {
      // 红包袋：圆角方袋 + 顶部蝴蝶结
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.8, h * 0.62),
              Radius.circular(w * 0.12)),
          p);
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.24, h * 0.3)
            ..lineTo(w * 0.36, h * 0.08)
            ..lineTo(w * 0.5, h * 0.3)
            ..lineTo(w * 0.64, h * 0.08)
            ..lineTo(w * 0.76, h * 0.3),
          p);
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.1, h * 0.46)
            ..quadraticBezierTo(w * 0.5, h * 0.66, w * 0.9, h * 0.46),
          p);
    } else if (kind == 3) {
      // 赞赏码：圆角框 + 大拇指
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.84, h * 0.84),
              Radius.circular(w * 0.16)),
          p..style = PaintingStyle.stroke);
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.36, h * 0.72)
            ..lineTo(w * 0.36, h * 0.48)
            ..lineTo(w * 0.46, h * 0.3)
            ..quadraticBezierTo(w * 0.56, h * 0.28, w * 0.54, h * 0.44)
            ..lineTo(w * 0.66, h * 0.44)
            ..quadraticBezierTo(w * 0.74, h * 0.44, w * 0.72, h * 0.52)
            ..lineTo(w * 0.68, h * 0.7)
            ..quadraticBezierTo(w * 0.66, h * 0.74, w * 0.58, h * 0.74)
            ..close(),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.fill);
    } else if (kind == 4) {
      // 群收款：票据 + ¥
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.16, h * 0.08, w * 0.68, h * 0.84),
              Radius.circular(w * 0.1)),
          p);
      canvas.drawLine(Offset(w * 0.32, h * 0.3),
          Offset(w * 0.5, h * 0.44), p);
      canvas.drawLine(Offset(w * 0.68, h * 0.3),
          Offset(w * 0.5, h * 0.44), p);
      canvas.drawLine(Offset(w * 0.5, h * 0.44), Offset(w * 0.5, h * 0.7), p);
      canvas.drawLine(Offset(w * 0.36, h * 0.5), Offset(w * 0.64, h * 0.5), p);
      canvas.drawLine(Offset(w * 0.36, h * 0.62), Offset(w * 0.64, h * 0.62), p);
    } else {
      // 双向箭头（向左 / 向右）
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.42, h * 0.3)
            ..lineTo(w * 0.08, h * 0.3)
            ..moveTo(w * 0.2, h * 0.15)
            ..lineTo(w * 0.06, h * 0.3)
            ..lineTo(w * 0.2, h * 0.45),
          p);
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.58, h * 0.7)
            ..lineTo(w * 0.92, h * 0.7)
            ..moveTo(w * 0.8, h * 0.55)
            ..lineTo(w * 0.94, h * 0.7)
            ..lineTo(w * 0.8, h * 0.85),
          p);
      canvas.drawPath(
          Path()
            ..moveTo(w * 0.1, h * 0.7)
            ..lineTo(w * 0.1, h * 0.88)
            ..lineTo(w * 0.9, h * 0.88)
            ..lineTo(w * 0.9, h * 0.7),
          p);
    }
  }

  @override
  bool shouldRepaint(covariant _ServiceIconPainter old) => old.kind != kind;
}

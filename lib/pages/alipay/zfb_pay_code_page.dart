import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import 'zfb_wealth_parts.dart';

/// 小支首页 → 收付款（新版星图实测：黑金卡 + 付款码已隐藏）
///
/// 全部位置为原版 1206×2622 截图实测坐标 × u。
class ZfbPayCodePage extends StatelessWidget {
  const ZfbPayCodePage({super.key});

  static const double _designHeight = 2622;
  static const Color _ink = Color(0xFF1A1A1A);
  static const Color _band = Color(0xFF151011);

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A2C),
        body: Stack(
          children: [
            Positioned.fill(child: ZfbWealthBg(u: u)),
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: double.infinity,
                height: _designHeight * u,
                child: Stack(
                  children: [
                    _navBar(context, u),
                    _cover(u),
                    _hiddenBand(context, u),
                    _actionRows(u),
                    _footer(u),
                    Positioned.fill(child: ZfbWatermarks(u: u)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 顶栏 ====================

  Widget _navBar(BuildContext context, double u) {
    return Positioned(
      left: 0,
      top: 0,
      right: 0,
      height: 208 * u,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 72 * u,
            width: 130 * u,
            height: 136 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Center(
                child: SizedBox(
                  width: 45 * u,
                  height: 65 * u,
                  child: Image.asset(RImg.AliPayCodeBack, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Positioned(
            left: 386 * u,
            top: 96 * u,
            width: 213 * u,
            height: 88 * u,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(44 * u),
              ),
              child: Text(
                '收付款',
                style: TextStyle(
                  fontSize: 42 * u,
                  height: 1.0,
                  color: _ink,
                  fontFamily: 'SourceHanSans',
                ),
              ),
              padding: EdgeInsets.only(top: 8 * u),
            ),
          ),
          Positioned(
            left: 630 * u,
            top: 96 * u,
            height: 88 * u,
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(top: 8 * u),
                child: Text(
                  '支付有礼',
                  style: TextStyle(
                    fontSize: 42 * u,
                    height: 1.0,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 1078 * u,
            top: 140 * u,
            child: Row(
              children: List.generate(
                3,
                (i) => Container(
                  margin: EdgeInsets.only(right: i == 2 ? 0 : 7.5 * u),
                  width: 14 * u,
                  height: 14 * u,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 黑金卡封面 ====================

  Widget _cover(double u) {
    return Positioned(
      left: 39 * u,
      top: 258 * u,
      width: 1128 * u,
      height: 1039 * u,
      child: Image.asset(RImg.AliPayCodeCover, fit: BoxFit.fill),
    );
  }

  // ==================== 付款码已隐藏 ====================

  Widget _hiddenBand(BuildContext context, double u) {
    return Positioned(
      left: 39 * u,
      top: 1297 * u,
      width: 1128 * u,
      height: 315 * u,
      child: Container(
        color: _band,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 12 * u,
              height: 62 * u,
              child: Padding(
                padding: EdgeInsets.only(left: 16 * u),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomPaint(
                      size: Size(56 * u, 26 * u),
                      painter: _ClosedEyePainter(u),
                    ),
                    SizedBox(width: 26 * u),
                    Text(
                      '付款码已隐藏',
                      style: TextStyle(
                        fontSize: 50 * u,
                        height: 1.0,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 151 * u,
              top: 123 * u,
              width: 826 * u,
              height: 146 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: null,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(73 * u),
                  ),
                  child: Text(
                    '展示付款码',
                    style: TextStyle(
                      fontSize: 50 * u,
                      height: 1.0,
                      color: const Color(0xFF2B2B2B),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  padding: EdgeInsets.only(top: 22 * u),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 四行功能 ====================

  Widget _actionRows(double u) {
    return Positioned(
      left: 0,
      top: 1611 * u,
      right: 0,
      height: 604 * u,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 78 * u,
            top: 0,
            height: 2 * u,
            child: Container(color: const Color(0xFF312D36)),
          ),
          for (var i = 0; i < 4; i++) _row(u, i),
        ],
      ),
    );
  }

  Widget _row(double u, int index) {
    const icons = [
      [RImg.AliPayCodeReceive, 72.0, 68.0, '收钱'],
      [RImg.AliPayCodeTouch, 80.0, 51.0, '碰一下'],
      [RImg.AliPayCodeInstalment, 78.0, 60.0, '分期付款码'],
      [RImg.AliPayCodeTransfer, 72.0, 71.0, '转账'],
    ];
    final item = icons[index];
    final top = 23 * u + index * 145.25 * u;

    return Positioned(
      left: 0,
      right: 0,
      top: top,
      height: 145.25 * u,
      child: Stack(
        children: [
          if (index < 3)
            Positioned(
              left: 67 * u,
              right: 75 * u,
              bottom: 0,
              height: 1 * u,
              child: Container(color: const Color(0xFF2B2937)),
            ),
          Positioned(
            left: 72 * u,
            top: 0,
            bottom: 0,
            width: 72 * u,
            child: Center(
              child: Image.asset(
                item[0] as String,
                width: (item[1] as double) * u,
                height: (item[2] as double) * u,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            left: 181 * u,
            top: 0,
            bottom: 0,
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(top: 18 * u),
                child: Text(
                  item[3] as String,
                  style: TextStyle(
                    fontSize: 50 * u,
                    height: 1.0,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 90 * u,
            top: 0,
            bottom: 0,
            width: 24 * u,
            child: Center(
              child: CustomPaint(
                size: Size(24 * u, 43 * u),
                painter: _ChevronPainter(u),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 底部财富黑卡 ====================

  Widget _footer(double u) {
    return Positioned(
      left: 0,
      top: 2215 * u,
      width: 1206 * u,
      height: 309 * u,
      child: Image.asset(RImg.AliPayCodeHiddenFooter, fit: BoxFit.fill),
    );
  }
}

/// 闭眼（付款码已隐藏）图标
class _ClosedEyePainter extends CustomPainter {
  const _ClosedEyePainter(this.u);

  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * u
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height * 0.42;
    final path = Path()
      ..moveTo(4 * u, cy - 6 * u)
      ..quadraticBezierTo(cx, cy + 16 * u, size.width - 4 * u, cy - 6 * u);
    canvas.drawPath(path, paint);

    void lash(double x, double y, double dx, double dy) {
      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), paint);
    }

    lash(6 * u, cy - 5 * u, -4 * u, -7 * u);
    lash(cx - 14 * u, cy + 5 * u, -5 * u, 8 * u);
    lash(cx + 14 * u, cy + 5 * u, 5 * u, 8 * u);
    lash(size.width - 6 * u, cy - 5 * u, 4 * u, -7 * u);
  }

  @override
  bool shouldRepaint(_ClosedEyePainter oldDelegate) => oldDelegate.u != u;
}

/// 行尾右尖括号
class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.u);

  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * u
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(2 * u, 2 * u)
      ..lineTo(size.width - 2 * u, size.height / 2)
      ..lineTo(2 * u, size.height - 2 * u);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => oldDelegate.u != u;
}

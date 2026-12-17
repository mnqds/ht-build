import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../res/r_img.dart';

/// 黑金支付宝首页 → 借呗（原版标题「信用贷」）
/// 全部尺寸取自 MuMu 实跑原版 1080×2344 截图像素实测，1u = 屏宽/360（3x 下 1u = 3px）。
class ZfbCreditLoanPage extends StatelessWidget {
  const ZfbCreditLoanPage({super.key});

  static const Color _bg = Color(0xFFEEF4F5);
  static const Color _text = Color(0xFF333333);
  static const Color _strong = Color(0xFF1A1A1A);
  static const Color _hint = Color(0xFF999999);
  static const Color _blue = Color(0xFF1476FC);
  static const String _font = 'PingFangSC';

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 360;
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
            // ===== 顶部蓝色渐变（0..24dp 纯色，24..76.3dp 渐变到 #1593FB）=====
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 76.3 * u,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF157EFE), Color(0xFF157EFE), Color(0xFF1593FB)],
                    stops: [0.0, 0.31, 1.0],
                  ),
                ),
              ),
            ),

            // ===== 标题栏 =====
            Positioned(
              top: 23 * u,
              left: 0,
              right: 0,
              height: 44 * u,
              child: _header(context, u),
            ),

            // ===== 主卡片 =====
            Positioned(
              top: 76.3 * u,
              left: 8.3 * u,
              right: 8.3 * u,
              height: 401.3 * u,
              child: _mainCard(context, u),
            ),

            // ===== 成长中心 / 查账还款 =====
            Positioned(
              top: 486.7 * u,
              left: 8.3 * u,
              right: 8.3 * u,
              height: 102.3 * u,
              child: _rowCard(context, u),
            ),

            // ===== 为你推荐 =====
            Positioned(
              top: 597.7 * u,
              left: 8.3 * u,
              right: 8.3 * u,
              height: 142.7 * u,
              child: _recommendCard(context, u),
            ),

            // ===== 底部文案 =====
            Positioned(
              top: 768 * u,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                      width: 9.7 * u,
                      height: 4.7 * u,
                      child: const CustomPaint(
                          painter: _Sparkle(Color(0xFFC5C9CC)))),
                  SizedBox(width: 7.3 * u),
                  Text(
                    '健康借 更从容',
                    style: TextStyle(
                        color: const Color(0xFF9FA3A6),
                        fontSize: 13.3 * u,
                        fontFamily: _font),
                  ),
                  SizedBox(width: 8 * u),
                  SizedBox(
                      width: 10.7 * u,
                      height: 4.7 * u,
                      child: const CustomPaint(
                          painter: _Sparkle(Color(0xFFC5C9CC)))),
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
              child: Image.asset(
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
              Image.asset(RImg.aliJiebeiKefu,
                  width: 27.5 * u, height: 27.5 * u, fit: BoxFit.contain),
              SizedBox(width: 8.5 * u),
              Image.asset(RImg.aliJiebeiYonghu,
                  width: 27.5 * u, height: 27.5 * u, fit: BoxFit.contain),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mainCard(BuildContext context, double u) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12 * u),
      ),
      child: Stack(
        children: [
          // 你可以借(元)
          Positioned(
            top: 82.6 * u,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '你可以借(元)',
                style: TextStyle(
                  color: _text,
                  fontSize: 16.3 * u,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
          ),
          // 金额
          Positioned(
            top: 125.7 * u,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                '12,345,678',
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
          // 年利率
          Positioned(
            top: 191 * u,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '年利率(单利) ',
                  style: TextStyle(
                      color: _text, fontSize: 12.4 * u, fontFamily: _font),
                ),
                Text(
                  '23.652%',
                  style: TextStyle(
                      color: _text, fontSize: 12.4 * u, fontFamily: _font),
                ),
                SizedBox(width: 3 * u),
                SvgPicture.asset(RImg.aliJiebeiInfoSvg,
                    width: 12 * u, height: 12 * u),
              ],
            ),
          ),
          // 去借钱
          Positioned(
            top: 270 * u,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _toast(context, '去借钱'),
                child: Container(
                  width: 244.7 * u,
                  height: 50 * u,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _blue,
                    borderRadius: BorderRadius.circular(25 * u),
                  ),
                  child: Text(
                    '去借钱',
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
            child: _row(context, u, '成长中心', '查看成长任务',
                onTap: () => _toast(context, '成长中心')),
          ),
          Positioned(
            top: 51.3 * u,
            left: 0,
            right: 0,
            height: 53 * u,
            child: _row(context, u, '查账还款', '',
                onTap: () => _toast(context, '查账还款')),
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
            child: Text(
              '星选车贷',
              style: TextStyle(
                color: _text,
                fontSize: 16 * u,
                fontWeight: FontWeight.w600,
                fontFamily: _font,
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
            child: Text(
              '******',
              style: TextStyle(
                color: _text,
                fontSize: 15 * u,
                fontWeight: FontWeight.w500,
                fontFamily: 'AlipayNumber',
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
            child: Text(
              '3.85%起',
              style: TextStyle(
                color: _text,
                fontSize: 15 * u,
                fontWeight: FontWeight.w500,
                fontFamily: _font,
              ),
            ),
          ),
          // 查额度
          Positioned(
            top: 91.3 * u,
            right: 17 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _toast(context, '查额度'),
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
      {required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(left: 17 * u, right: 18 * u),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                color: _strong,
                fontSize: 14 * u,
                fontWeight: FontWeight.w600,
                fontFamily: _font,
              ),
            ),
            const Spacer(),
            if (action.isNotEmpty)
              Text(
                action,
                style: TextStyle(
                    color: _hint, fontSize: 14 * u, fontFamily: _font),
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
    );
  }

  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text,
            style: const TextStyle(fontFamily: _font, fontSize: 14)),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
        width: 160,
      ));
  }
}

/// 右向 chevron（与原版箭头笔画一致：5.7 × 9.3 dp，笔画 1.5dp）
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

/// 底部装饰：四角星（水平拉长 + 中轴细竖线）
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

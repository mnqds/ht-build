import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../res/r_img.dart';
import '../../res/secure_assets.dart';

/// 星图黑金页通用底纹：斜纹布料贴图 + 纵向压暗。
///
/// 设计坐标固定 1206px 宽，[u] 为 MediaQuery 宽度 / 1206。
class ZfbWealthBg extends StatelessWidget {
  const ZfbWealthBg({
    super.key,
    required this.u,
    this.darken = const [
      Color(0x00000000),
      Color(0x00000008),
      Color(0x66000010),
      Color(0xA6000010),
      Color(0x8C000010),
    ],
    this.darkenStops = const [0, 0.45, 0.62, 0.86, 1],
    this.planes = true,
  });

  final double u;
  final List<Color> darken;
  final List<double> darkenStops;
  final bool planes;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: SecureAssetImage(RImg.AliPayCodeWeave),
                scale: 3,
                repeat: ImageRepeat.repeat,
                fit: BoxFit.none,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: darken,
                stops: darkenStops,
              ),
            ),
          ),
        ),
        if (planes)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300 * u,
            child: CustomPaint(painter: _NavyPlanesPainter()),
          ),
      ],
    );
  }
}

/// 星图「模拟页面」水印层，中心点为原版 1080 截图 UI dump 实测值。
class ZfbWatermarks extends StatelessWidget {
  const ZfbWatermarks({super.key, required this.u, this.rotateDeg = -20});

  final double u;
  final double rotateDeg;

  static const List<List<double>> _centers = [
    [237.5, 363.5],
    [777.5, 363.5],
    [367.5, 902.5],
    [907.5, 902.5],
    [237.5, 1441.5],
    [777.5, 1441.5],
    [367.5, 1980.5],
    [907.5, 1980.5],
  ];

  @override
  Widget build(BuildContext context) {
    double P(double v) => v * u * 1206 / 1080;
    return Stack(
      children: [
        for (final center in _centers)
          Positioned(
            left: P(center[0] - 225),
            top: P(center[1] - 50),
            width: P(450),
            height: P(100),
            child: Transform.rotate(
              angle: rotateDeg * math.pi / 180,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0x5EC9D6EE),
                  borderRadius: BorderRadius.circular(P(50)),
                ),
                child: Text(
                  '幻图模拟页面',
                  style: TextStyle(
                    fontSize: P(48),
                    height: 1.0,
                    color: const Color(0xAA2E4E86),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _NavyPlanesPainter extends CustomPainter {
  const _NavyPlanesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 1206;
    canvas.save();
    canvas.scale(u);

    void polygon(List<Offset> points, Color color) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    polygon(const [
      Offset(60, -10),
      Offset(150, -10),
      Offset(300, 300),
      Offset(205, 300)
    ], const Color(0x55101B44));
    polygon(const [
      Offset(300, -10),
      Offset(420, -10),
      Offset(500, 300),
      Offset(430, 300)
    ], const Color(0x330C1638));
    polygon(const [
      Offset(720, -10),
      Offset(900, -10),
      Offset(800, 300),
      Offset(675, 300)
    ], const Color(0x4412224E));
    polygon(const [
      Offset(900, -10),
      Offset(1010, -10),
      Offset(1160, 300),
      Offset(1060, 300)
    ], const Color(0x3313284F));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NavyPlanesPainter oldDelegate) => false;
}

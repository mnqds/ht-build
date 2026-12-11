import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 静态假条形码（无任何真实信息，仅界面展示）
class FakeBarcode extends StatelessWidget {
  final double width;
  final double height;
  const FakeBarcode({super.key, this.width = 270, this.height = 68});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _BarcodePainter()),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1A1A1A);
    final rnd = math.Random(20240521);
    double x = 0;
    while (x < size.width) {
      final w = rnd.nextDouble() < 0.25 ? 2.5 : 1.0;
      if (rnd.nextBool()) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height - 14), paint);
      }
      x += w + (rnd.nextDouble() * 1.6 + 0.6);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 静态假二维码（无任何真实信息，仅界面展示）
class FakeQrCode extends StatelessWidget {
  final double size;
  final int cells;
  const FakeQrCode({super.key, this.size = 150, this.cells = 25});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _QrPainter(cells)),
    );
  }
}

class _QrPainter extends CustomPainter {
  final int n;
  _QrPainter(this.n);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / n;
    final paint = Paint()..color = const Color(0xFF1A1A1A);
    final rnd = math.Random(90123);

    bool isFinder(int x, int y) {
      bool inBox(int bx, int by) =>
          x >= bx && x < bx + 7 && y >= by && y < by + 7;
      return inBox(0, 0) || inBox(n - 7, 0) || inBox(0, n - 7);
    }

    for (var x = 0; x < n; x++) {
      for (var y = 0; y < n; y++) {
        if (isFinder(x, y)) continue;
        if (rnd.nextDouble() < 0.42) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell * 0.96, cell * 0.96),
            paint,
          );
        }
      }
    }

    // 三个定位角
    void finder(double ox, double oy) {
      final bg = Paint()..color = const Color(0xFF1A1A1A);
      canvas.drawRect(
          Rect.fromLTWH(ox, oy, cell * 7, cell * 7), bg);
      final white = Paint()..color = Colors.white;
      canvas.drawRect(
          Rect.fromLTWH(ox + cell, oy + cell, cell * 5, cell * 5), white);
      final inner = Paint()..color = const Color(0xFF1A1A1A);
      canvas.drawRect(
          Rect.fromLTWH(ox + cell * 2, oy + cell * 2, cell * 3, cell * 3),
          inner);
    }

    finder(0, 0);
    finder((n - 7) * cell, 0);
    finder(0, (n - 7) * cell);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

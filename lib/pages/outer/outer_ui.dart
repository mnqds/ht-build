import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../res/r_img.dart';
import '../../res/secure_assets.dart';

/// 外层三页（首页 / 工具 / 我的）统一视觉规范（v2 渐变品牌风）。
const Color kOuterBg = Color(0xFFF4F6FB);
const Color kOuterInk = Color(0xFF182036);
const Color kOuterSub = Color(0xFF8B92A4);
const Color kOuterBlue = Color(0xFF1A5CFF);
const Color kOuterLine = Color(0xFFE6EBF4);
const Color kOuterDivider = Color(0xFFF1F3F7);
const Color kOuterCellText = Color(0xFF1B2130);

/// 首页 / 工具头图渐变（品牌深蓝 → 亮蓝）。
const LinearGradient kOuterBrandGradient = LinearGradient(
  begin: Alignment(-0.85, -0.5),
  end: Alignment(0.85, 0.5),
  colors: [
    Color(0xFF091338),
    Color(0xFF0F2A80),
    Color(0xFF1C54E8),
    Color(0xFF2E7BFF),
  ],
  stops: [0.0, 0.46, 0.82, 1.0],
);

/// 工具 / 我的头图竖向渐变。
const LinearGradient kOuterHeaderGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF1B50DE), Color(0xFF2368F5)],
);

/// 双色渐变图标底色。
class OuterGrad {
  final Color a;
  final Color b;
  const OuterGrad(this.a, this.b);
}

const OuterGrad kOuterGradGreen = OuterGrad(Color(0xFF33DB86), Color(0xFF0BA55B));
const OuterGrad kOuterGradBlue = OuterGrad(Color(0xFF5597FF), Color(0xFF1A5CFF));
const OuterGrad kOuterGradOrange = OuterGrad(Color(0xFFFFA654), Color(0xFFFF6B2C));
const OuterGrad kOuterGradViolet = OuterGrad(Color(0xFFA184FF), Color(0xFF6C4BFF));
const OuterGrad kOuterGradCyan = OuterGrad(Color(0xFF45D8FF), Color(0xFF149CE4));
const OuterGrad kOuterGradTeal = OuterGrad(Color(0xFF2ED3C6), Color(0xFF0E9E96));
const OuterGrad kOuterGradIndigo = OuterGrad(Color(0xFF748BFF), Color(0xFF3D55E8));
const OuterGrad kOuterGradAmber = OuterGrad(Color(0xFFFFC04D), Color(0xFFF78B1E));
const OuterGrad kOuterGradPink = OuterGrad(Color(0xFFFF6CB5), Color(0xFFE8329A));

/// 列表右侧小箭头。
Widget outerChevron({double k = 1, Color color = const Color(0xFFB9C0CD)}) {
  return SecureImage.asset(
    RImg.saiPfChevron,
    width: 7 * k,
    height: 12 * k,
    fit: BoxFit.contain,
    color: color,
  );
}

/// 小圆形底上的箭头（工具/我的列表右侧）。
Widget outerChevCircle(
  double k, {
  Color bg = const Color(0xFFF2F5FB),
  Color color = const Color(0xFF9AA3B5),
}) {
  return Container(
    width: 22 * k,
    height: 22 * k,
    decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: outerChevron(k: k * 0.8, color: color),
  );
}

/// 顶部渐变头图上的半透明图标按钮。
Widget outerHeaderIconButton({
  required double k,
  required IconData icon,
  VoidCallback? onTap,
}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      width: 32 * k,
      height: 32 * k,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10 * k),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20), width: 1),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 18 * k, color: Colors.white),
    ),
  );
}

/// 资源图标：SVG 可着色；PNG 默认原色，`tintPng` 为 true 时按单色剪影着色。
Widget outerAssetIcon(String path, double size,
    {Color? tint, bool tintPng = false}) {
  if (path.endsWith('.svg')) {
    return SvgPicture.asset(
      path,
      bundle: SecureAssets.bundle,
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: tint == null ? null : ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
  final img = SecureImage.asset(path, width: size, height: size, fit: BoxFit.contain);
  if (tint == null || !tintPng) return img;
  return ColorFiltered(
    colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    child: img,
  );
}

/// 彩色渐变圆角图标块（带高光与柔和投影）。
class OuterGradientTile extends StatelessWidget {
  final double size;
  final double radius;
  final OuterGrad grad;
  final Widget child;

  const OuterGradientTile({
    super.key,
    required this.size,
    required this.radius,
    required this.grad,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: grad.b.withValues(alpha: 0.28),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.11),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [grad.a, grad.b],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55],
                ),
              ),
            ),
            Center(child: child),
          ],
        ),
      ),
    );
  }
}

/// 浅色描边白卡（15pt 圆角 + 柔和投影）。
class OuterPanel extends StatelessWidget {
  final double k;
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? margin;

  const OuterPanel({
    super.key,
    required this.k,
    required this.child,
    this.radius = 15,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius * k),
        border: Border.all(color: kOuterLine, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x10172B63),
            blurRadius: 14 * k,
            offset: Offset(0, 4 * k),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// 渐变头图装饰：光晕、网格、圆环、大字底纹。
class OuterHeaderDecor extends StatelessWidget {
  final double k;
  final String mark;
  final double markSize;
  final double markRight;
  final double markBottom;
  final double ringSize;
  final double ringRight;
  final double ringTop;

  const OuterHeaderDecor({
    super.key,
    required this.k,
    required this.mark,
    required this.markSize,
    required this.markRight,
    required this.markBottom,
    required this.ringSize,
    required this.ringRight,
    required this.ringTop,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          right: -70 * k,
          top: -110 * k,
          child: Container(
            width: 240 * k,
            height: 240 * k,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF48CDFF).withValues(alpha: 0.42),
                  const Color(0xFF48CDFF).withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.65],
              ),
            ),
          ),
        ),
        Positioned(
          left: -120 * k,
          bottom: -160 * k,
          child: Container(
            width: 280 * k,
            height: 280 * k,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF588CFF).withValues(alpha: 0.55),
                  const Color(0xFF588CFF).withValues(alpha: 0.0),
                ],
                stops: const [0.0, 0.65],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _OuterGridPainter(step: 26 * k),
          ),
        ),
        Positioned(
          right: ringRight * k,
          top: ringTop * k,
          child: Container(
            width: ringSize * k,
            height: ringSize * k,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1,
              ),
            ),
          ),
        ),
        Positioned(
          right: (ringRight + 30) * k,
          top: (ringTop + 30) * k,
          child: Container(
            width: (ringSize - 60) * k,
            height: (ringSize - 60) * k,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.10),
                width: 1,
              ),
            ),
          ),
        ),
        Positioned(
          right: markRight * k,
          bottom: markBottom * k,
          child: Text(
            mark,
            style: TextStyle(
              fontSize: markSize * k,
              height: 1.0,
              fontWeight: FontWeight.w900,
              color: Colors.white.withValues(alpha: 0.07),
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
      ],
    );
  }
}

class _OuterGridPainter extends CustomPainter {
  final double step;
  _OuterGridPainter({required this.step});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.055)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OuterGridPainter oldDelegate) =>
      oldDelegate.step != step;
}

/// 微信式列表 cell：渐变图标 + 标题 + 可选右文案 + 箭头。
class OuterCell extends StatelessWidget {
  final double k;
  final Widget icon;
  final String title;
  final String? rightText;
  final VoidCallback? onTap;
  final bool showDivider;

  const OuterCell({
    super.key,
    required this.k,
    required this.icon,
    required this.title,
    this.rightText,
    this.onTap,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 47 * k,
        padding: EdgeInsets.symmetric(horizontal: 12 * k),
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(top: BorderSide(color: kOuterDivider, width: 1)),
              )
            : null,
        child: Row(
          children: [
            icon,
            SizedBox(width: 11 * k),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5 * k,
                  fontWeight: FontWeight.w600,
                  color: kOuterCellText,
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            if (rightText != null) ...[
              Text(
                rightText!,
                style: TextStyle(
                  fontSize: 11.5 * k,
                  color: kOuterSub,
                  fontFamily: 'SourceHanSans',
                ),
              ),
              SizedBox(width: 2 * k),
            ],
            outerChevron(k: k),
          ],
        ),
      ),
    );
  }
}

/// 渐变图标单元（用于我的列表 30pt）。
Widget outerCellIcon({
  required double k,
  required OuterGrad grad,
  required IconData icon,
}) {
  return OuterGradientTile(
    size: 30 * k,
    radius: 8 * k,
    grad: grad,
    child: Icon(icon, size: 16 * k, color: Colors.white),
  );
}

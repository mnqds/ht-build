import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 小支首页 → 出行（新版星图）
///
/// 全部尺寸/坐标均为原版 1206×2622 截图 + uiautomator dump 实测值 × u。
class ZfbChuxingPage extends StatelessWidget {
  const ZfbChuxingPage({super.key});

  static const Color _inkDark = Color(0xFF333333);
  static const Color _blue = Color(0xFF1577FD);
  static const Color _navy = Color(0xFF26354B);
  static const Color _labelGrey = Color(0xFF6E8BA9);

  /// 文字墨迹中心相对 Text 盒顶部的比例（SourceHanSans + height:1.0）
  static const double _inkY = 0.36;

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final extraTop = iosTopExtra(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFE0F2FE),
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.zero,
          child: SizedBox(
            width: double.infinity,
            height: 2622 * u + extraTop,
            child: Stack(
              children: [
                Positioned.fill(child: _background()),
                Positioned.fill(
                  top: extraTop,
                  child: Stack(
                    children: [
                      _topBar(context, u),
                      _serviceCard(u),
                      _emptyState(u),
                      _navBar(u),
                      Positioned.fill(
                          child: IgnorePointer(child: _Watermarks(u: u))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 背景 ====================

  Widget _background() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFC2E1FD), // y0
            Color(0xFFC8E4FD), // y100
            Color(0xFFCDE8FE), // y200
            Color(0xFFD3EBFE), // y300
            Color(0xFFD8EEFF), // y400
            Color(0xFFDDF1FF), // y500
            Color(0xFFE0F2FE), // y700 起到底
          ],
          stops: [0, 0.0382, 0.0763, 0.1144, 0.1526, 0.1907, 0.267],
        ),
      ),
    );
  }

  // ==================== 顶栏 ====================

  Widget _topBar(BuildContext context, double u) {
    return Positioned(
      left: 0,
      top: 0,
      right: 0,
      height: 330 * u,
      child: Stack(
        children: [
          // 返回
          Positioned(
            left: 0,
            top: 72 * u,
            width: 80 * u,
            height: 88 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Center(
                child: SizedBox(
                  width: 32 * u,
                  height: 42.5 * u,
                  child: SecureImage.asset(RImg.AliTravelBack, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          // 搜索胶囊
          Positioned(
            left: 80 * u,
            top: 82 * u,
            width: 580 * u,
            height: 69 * u,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(34.5 * u),
              ),
            ),
          ),
          _t('东京', u, 107, 117.5, 26, _inkDark),
          Positioned(
            left: 168 * u,
            top: 112 * u,
            width: 13 * u,
            height: 12 * u,
            child: SecureImage.asset(RImg.AliTravelCaret, fit: BoxFit.contain),
          ),
          Positioned(
            left: 201 * u,
            top: 101 * u,
            width: 2 * u,
            height: 31 * u,
            child: const ColoredBox(color: Color(0xFFDADEE0)),
          ),
          Positioned(
            left: 222 * u,
            top: 104 * u,
            width: 23 * u,
            height: 24 * u,
            child: SecureImage.asset(RImg.AliTravelSearch, fit: BoxFit.contain),
          ),
          _t('两轮充电服务', u, 262, 117.5, 26, _inkDark),
          Positioned(
            left: 564 * u,
            top: 101 * u,
            width: 2 * u,
            height: 31 * u,
            child: const ColoredBox(color: Color(0xFFDADEE0)),
          ),
          _t('搜索', u, 588, 117.5, 26, _blue, weight: FontWeight.w500),
          // 里程币
          Positioned(
            left: 909 * u,
            top: 82 * u,
            width: 49 * u,
            height: 46 * u,
            child: SecureImage.asset(RImg.AliTravelMileage, fit: BoxFit.contain),
          ),
          _tc('里程币', u, 933.5, 138.5, 18, const Color(0xFF273F73), width: 120),
          // 四个服务入口
          _tile(u, 114, RImg.AliTravelTileTaxi, '打车', _blue, 157),
          _tile(u, 411, RImg.AliTravelTileFuel, '加油', _labelGrey, 454.5),
          _tile(u, 709, RImg.AliTravelTileRailway, '12306', _labelGrey, 752),
          _tile(u, 1006, RImg.AliTravelTileFlight, '机票', _labelGrey, 1049),
        ],
      ),
    );
  }

  Widget _tile(
      double u, double left, String icon, String label, Color color, double cx) {
    return Positioned(
      left: left * u,
      top: 175 * u,
      width: 86 * u,
      height: 85 * u,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: SecureImage.asset(icon, fit: BoxFit.contain)),
          Positioned(
            left: (cx - left - 150) * u,
            top: 107 * u,
            width: 300 * u,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26.5 * u,
                height: 1.0,
                color: color,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 中间大卡片 ====================

  /// 卡片内文字：传原版绝对坐标（1206 设计稿），内部换算成卡片内相对坐标
  Widget _ct(String s, double u, double inkLeft, double cy, double size,
      Color color,
      {FontWeight weight = FontWeight.w400}) {
    return _t(s, u, inkLeft - 16, cy - 345, size, color, weight: weight);
  }

  Widget _serviceCard(double u) {
    return Positioned(
      left: 16 * u,
      top: 345 * u,
      width: 1173 * u,
      height: 747 * u,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28 * u),
        child: Stack(
          children: [
            // 半透明头部（切换品牌）
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: 69 * u,
              child: const ColoredBox(color: Color(0xFFEDF5FA)),
            ),
            // 地图占位块
            Positioned(
              left: 0,
              top: 69 * u,
              right: 0,
              height: 307 * u,
              child: const ColoredBox(color: Color(0xFFF0F2EF)),
            ),
            // 领券横条
            Positioned(
              left: 0,
              top: 377 * u,
              right: 0,
              height: 80 * u,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(26 * u)),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFDF9F6), Color(0xFFFAF3EF)],
                  ),
                ),
              ),
            ),
            // 白色主体
            Positioned(
              left: 0,
              top: 457 * u,
              right: 0,
              height: 290 * u,
              child: const ColoredBox(color: Colors.white),
            ),
            _switchBrand(u),
            _bubble(u),
            // 图钉
            Positioned(
              left: 540 * u,
              top: 249 * u,
              width: 94 * u,
              height: 95 * u,
              child: SecureImage.asset(RImg.AliTravelPin, fit: BoxFit.contain),
            ),
            // 地图右侧定位按钮
            Positioned(
              left: 1074 * u,
              top: 279 * u,
              width: 82 * u,
              height: 83 * u,
              child: SecureImage.asset(RImg.AliTravelLocate, fit: BoxFit.contain),
            ),
            // 领券行
            Positioned(
              left: 25 * u,
              top: 401 * u,
              width: 35 * u,
              height: 33 * u,
              child: SecureImage.asset(RImg.AliTravelCouponIcon, fit: BoxFit.contain),
            ),
            _ct('领券打车，立减5元', u, 90, 763, 24.5, const Color(0xFFA0461C)),
            _ct('一键领', u, 1069, 763, 24.5, const Color(0xFFF5361C)),
            Positioned(
              left: 1129 * u,
              top: 403 * u,
              width: 18 * u,
              height: 28 * u,
              child: SecureImage.asset(RImg.AliTravelCouponArrow, fit: BoxFit.contain),
            ),
            // 定位行
            Positioned(
              left: 50.25 * u,
              top: 501.75 * u,
              width: 13.5 * u,
              height: 13.5 * u,
              child: const DecoratedBox(
                decoration: BoxDecoration(color: _blue, shape: BoxShape.circle),
              ),
            ),
            _ct('暂未获取定位，请输入上车位置', u, 106, 855, 28,
                const Color(0xFF111111)),
            Positioned(
              left: 489 * u,
              top: 500 * u,
              width: 19 * u,
              height: 25 * u,
              child: SecureImage.asset(RImg.AliTravelRowArrow, fit: BoxFit.contain),
            ),
            // 你要去哪儿
            Positioned(
              left: 26 * u,
              top: 561 * u,
              width: 1122 * u,
              height: 94 * u,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2F3),
                  borderRadius: BorderRadius.circular(22 * u),
                ),
              ),
            ),
            Positioned(
              left: 49.25 * u,
              top: 601.75 * u,
              width: 13.5 * u,
              height: 13.5 * u,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                    color: Color(0xFFF75050), shape: BoxShape.circle),
              ),
            ),
            _ct('你要去哪儿', u, 105, 958, 37, _inkDark,
                weight: FontWeight.w600),
            // 更多服务
            Positioned(
              left: 520 * u,
              top: 686 * u,
              width: 26 * u,
              height: 26 * u,
              child: SecureImage.asset(RImg.AliTravelMore, fit: BoxFit.contain),
            ),
            _ct('更多服务', u, 573, 1045, 25, const Color(0xFF2E2E2E)),
          ],
        ),
      ),
    );
  }

  Widget _switchBrand(double u) {
    return Positioned.fill(
      child: Stack(
        children: [
          _ct('切换品牌', u, 1033, 372, 25, const Color(0xFF2C2C2C)),
          Positioned(
            left: 1122 * u,
            top: 14 * u,
            width: 27 * u,
            height: 26 * u,
            child: SecureImage.asset(RImg.AliTravelSwitch, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _bubble(double u) {
    return Positioned(
      left: 472 * u,
      top: 160 * u,
      width: 230 * u,
      height: 87 * u,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26 * u),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x14000000),
                    blurRadius: 16 * u,
                    offset: Offset(0, 4 * u),
                  ),
                ],
              ),
            ),
          ),
          // 气泡小尾巴
          Positioned(
            left: 95 * u,
            top: 80 * u,
            width: 40 * u,
            height: 20 * u,
            child: CustomPaint(painter: _TailPainter(u)),
          ),
          _t('请选择上车点', u, 18, 45, 24.5, _inkDark),
          Positioned(
            left: 183 * u,
            top: 31 * u,
            width: 32 * u,
            height: 32 * u,
            child: CustomPaint(painter: _CircleArrowPainter(u)),
          ),
        ],
      ),
    );
  }

  // ==================== 空状态 ====================

  Widget _emptyState(double u) {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: 457 * u,
            top: 1185 * u,
            width: 292 * u,
            height: 236 * u,
            child: SecureImage.asset(RImg.AliTravelEmpty, fit: BoxFit.contain),
          ),
          _tc('网络不太顺畅', u, 603, 1501, 30, const Color(0xFF979A99), width: 400),
          _tc('请刷新页面或检查网络设置', u, 603, 1543.5, 28, const Color(0xFF979A99),
              width: 500),
          Positioned(
            left: 529 * u,
            top: 1583 * u,
            width: 147 * u,
            height: 46 * u,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(23 * u),
                border: Border.all(color: _blue, width: 1.6 * u),
              ),
            ),
          ),
          _tc('刷新', u, 602.5, 1606, 28, _blue, width: 147),
        ],
      ),
    );
  }

  // ==================== 底部导航 ====================

  /// 导航栏内文字：传原版绝对 y，内部减去导航栏顶 2516
  Widget _nt(String s, double u, double cx, double cy, double size, Color color) {
    return _tc(s, u, cx, cy - 2516, size, color, width: 200);
  }

  Widget _navBar(double u) {
    return Positioned(
      left: 0,
      right: 0,
      top: 2516 * u,
      height: 106 * u,
      child: ClipRect(
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Colors.white)),
            // AI 头像（上半部分被导航栏顶边裁掉）
            Positioned(
              left: 555 * u,
              top: -32 * u,
              width: 95 * u,
              height: 95 * u,
              child: ClipOval(
                child: SecureImage.asset(RImg.AliTravelAvatar, fit: BoxFit.cover),
              ),
            ),
            _navIcon(u, 96, RImg.AliTravelNavHome),
            _navIcon(u, 337, RImg.AliTravelNavCar),
            _navIcon(u, 820, RImg.AliTravelNavPlay),
            _navIcon(u, 1061, RImg.AliTravelNavMe),
            _nt('首页', u, 120.5, 2597.5, 18.5, _blue),
            _nt('车生活', u, 362, 2597.5, 18.5, _navy),
            _nt('AI出行助手', u, 603, 2597.5, 19, _navy),
            _nt('出去玩', u, 844, 2597.5, 18.5, _navy),
            _nt('我的', u, 1085.5, 2597.5, 18.5, _navy),
          ],
        ),
      ),
    );
  }

  Widget _navIcon(double u, double left, String icon) {
    return Positioned(
      left: left * u,
      top: 13 * u,
      width: 49 * u,
      height: 46 * u,
      child: SecureImage.asset(icon, fit: BoxFit.contain),
    );
  }

  // ==================== 文本工具 ====================

  /// 以「墨迹左边界 + 墨迹竖向中心」定位的文字
  Widget _t(
    String s,
    double u,
    double inkLeft,
    double inkCenterY,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
  }) {
    return Positioned(
      left: (inkLeft - size * 0.06) * u,
      top: (inkCenterY - size * _inkY) * u,
      child: Text(
        s,
        style: TextStyle(
          fontSize: size * u,
          height: 1.0,
          color: color,
          fontWeight: weight,
          fontFamily: 'SourceHanSans',
        ),
      ),
    );
  }

  /// 以中心点定位的文字
  Widget _tc(
    String s,
    double u,
    double cx,
    double cy,
    double size,
    Color color, {
    required double width,
    FontWeight weight = FontWeight.w400,
  }) {
    return Positioned(
      left: (cx - width / 2) * u,
      top: (cy - size * _inkY) * u,
      width: width * u,
      child: Text(
        s,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size * u,
          height: 1.0,
          color: color,
          fontWeight: weight,
          fontFamily: 'SourceHanSans',
        ),
      ),
    );
  }
}

/// 气泡下方的白色小尖角
class _TailPainter extends CustomPainter {
  const _TailPainter(this.u);

  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final path = Path()
      ..moveTo(cx - 17 * u, 0)
      ..quadraticBezierTo(cx - 9 * u, 9 * u, cx, 14 * u)
      ..quadraticBezierTo(cx + 9 * u, 9 * u, cx + 17 * u, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) => oldDelegate.u != u;
}

/// 气泡右侧「>」圆圈
class _CircleArrowPainter extends CustomPainter {  const _CircleArrowPainter(this.u);

  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..color = const Color(0xFF4D4D4D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * u;
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, size.width / 2 - 1 * u, ring);

    final arrow = Paint()
      ..color = const Color(0xFF4D4D4D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * u
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(c.dx - 3.5 * u, c.dy - 6 * u)
      ..lineTo(c.dx + 3.5 * u, c.dy)
      ..lineTo(c.dx - 3.5 * u, c.dy + 6 * u);
    canvas.drawPath(path, arrow);
  }

  @override
  bool shouldRepaint(_CircleArrowPainter oldDelegate) => oldDelegate.u != u;
}

/// 星图「模拟页面」水印（本页为白底浅字）
class _Watermarks extends StatelessWidget {
  const _Watermarks({required this.u});

  final double u;

  static const List<List<double>> _spots = [
    [163, 355],
    [766, 355],
    [308, 958],
    [911, 958],
    [163, 1561],
    [766, 1561],
    [308, 2164],
    [911, 2164],
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        for (final spot in _spots)
          Positioned(
            left: spot[0] * u,
            top: spot[1] * u,
            width: 204 * u,
            height: 103 * u,
            child: Center(
              child: Transform.rotate(
                angle: -15 * math.pi / 180,
                child: Container(
                  width: 200 * u,
                  height: 56 * u,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0x4DFFFFFF),
                    borderRadius: BorderRadius.circular(28 * u),
                  ),
                  child: Text(
                    '幻图模拟页面',
                    style: TextStyle(
                      fontSize: 24 * u,
                      height: 1.0,
                      color: const Color(0xFFA9BCCF),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

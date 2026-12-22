import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 黑金支付宝首页 → 转账
/// 全部尺寸取自 MuMu 实跑原版 1080×2344 截图像素实测；P(v) 把 1080 基准像素换算到当前屏。
class ZfbTransferPage extends StatelessWidget {
  const ZfbTransferPage({super.key});

  static const Color _ink = Color(0xFF111111);
  static const Color _dark = Color(0xFF303030);
  static const Color _gray = Color(0xFF999999);
  static const Color _blue = Color(0xFF1477FF);
  static const Color _cardBlue = Color(0xFF1471FF);
  static const Color _cardOrange = Color(0xFFFF8C15);
  static const Color _cardGreen = Color(0xFF20B45D);
  static const Color _capsule = Color(0xFFEBF4FE);
  static const Color _pilLite = Color(0xFFEDF4FD);
  static const String _font = 'PingFangSC';
  static const String _numFont = 'AlipayNumber';

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 360;
    double P(double v) => v * u / 3;
    final extraTop = iosTopExtra(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF3F6),
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: double.infinity,
            height: P(2344) + extraTop,
            child: Stack(
              children: [
                Positioned.fill(child: _bg()),
                Positioned.fill(
                  top: extraTop,
                  child: Stack(
                    children: [
                      Positioned.fill(child: _header(context, P)),
                      Positioned.fill(child: _guardRow(P)),
                      Positioned.fill(child: _searchBar(P)),
                      Positioned.fill(child: _cards(P)),
                      Positioned.fill(child: _toolsCard(P)),
                      Positioned.fill(child: _successCard(P)),
                      Positioned.fill(child: _tabs(P)),
                      Positioned.fill(child: _listCard(P)),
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

  // ================= 背景 =================
  Widget _bg() {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFC7DFFB),
            Color(0xFFD6E5FA),
            Color(0xFFDEE9F8),
            Color(0xFFE9EFF6),
            Color(0xFFEFF3F6),
            Color(0xFFEFF3F6),
            Color(0xFFF0F4F7),
          ],
          stops: [0.0, 0.128, 0.20, 0.30, 0.55, 0.81, 1.0],
        ),
      ),
    );
  }

  Widget _t(
    double Function(double) P,
    String s,
    double f,
    Color c, {
    double left = 0,
    double top = 0,
    FontWeight w = FontWeight.w500,
    String? family,
  }) {
    return Positioned(
      left: P(left),
      top: P(top),
      child: Text(
        s,
        style: TextStyle(
          color: c,
          fontSize: P(f),
          height: 1.0,
          fontWeight: w,
          fontFamily: family ?? _font,
        ),
      ),
    );
  }

  // ================= 顶部标题栏 =================
  Widget _header(BuildContext context, double Function(double) P) {
    return Stack(
      children: [
        // 返回
        Positioned(
          left: P(42),
          top: P(96),
          width: P(76),
          height: P(88),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: CustomPaint(painter: _ChevronBackPainter(P)),
          ),
        ),
        // 标题
        _t(P, '转账', 53.5, _ink, left: 119, top: 119, w: FontWeight.w600),
        // 右上胶囊
        Positioned(
          left: P(810),
          top: P(96),
          width: P(232),
          height: P(87),
          child: Container(
            decoration: BoxDecoration(
              color: _capsule,
              borderRadius: BorderRadius.circular(P(43.5)),
            ),
            child: Stack(
              children: [
                // 三个点
                Positioned(
                  left: P(35),
                  top: P(39),
                  child: Row(
                    children: [
                      _dot(P(9), _ink),
                      SizedBox(width: P(9.5)),
                      _dot(P(9), _ink),
                      SizedBox(width: P(9.5)),
                      _dot(P(9), _ink),
                    ],
                  ),
                ),
                // 分隔线
                Positioned(
                  left: P(105),
                  top: P(24),
                  child: Container(
                      width: P(2),
                      height: P(39),
                      color: const Color(0xFFDCE7F7)),
                ),
                // ⊙
                Positioned(
                  left: P(152),
                  top: P(22),
                  width: P(43),
                  height: P(43),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _ink, width: P(4.5)),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: P(13),
                      height: P(13),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot(double d, Color c) {
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(shape: BoxShape.circle, color: c),
    );
  }

  // ================= 转账保障中 / 转账记录 =================
  Widget _guardRow(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(41),
          top: P(237),
          width: P(43),
          height: P(48),
          child: SecureImage.asset(RImg.aliTrShield, fit: BoxFit.fill),
        ),
        _t(P, '转账保障中', 41, _dark, left: 99, top: 248),
        Positioned(
          left: P(326),
          top: P(250),
          width: P(20),
          height: P(20),
          child: Container(
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFFF84018)),
          ),
        ),
        Positioned(
          left: P(356),
          top: P(250),
          width: P(18),
          height: P(24),
          child: CustomPaint(painter: _ChevronMiniPainter(P)),
        ),
        // 转账记录胶囊
        Positioned(
          left: P(750),
          top: P(225),
          width: P(291),
          height: P(84),
          child: Container(
            decoration: BoxDecoration(
              color: _pilLite,
              borderRadius: BorderRadius.circular(P(42)),
            ),
          ),
        ),
        Positioned(
          left: P(789),
          top: P(241),
          width: P(39),
          height: P(39),
          child: SecureImage.asset(RImg.aliTrRecord, fit: BoxFit.fill),
        ),
        _t(P, '转账记录', 43, _dark, left: 842, top: 247, w: FontWeight.w600),
      ],
    );
  }

  // ================= 搜索框 =================
  Widget _searchBar(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(36),
          top: P(342),
          width: P(1005),
          height: P(89),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(P(44.5)),
            ),
          ),
        ),
        Positioned(
          left: P(75),
          top: P(365),
          width: P(43),
          height: P(43),
          child: CustomPaint(painter: _MagnifierPainter(P)),
        ),
        _t(P, '输入手机号、银行卡号、联系人姓名转账', 35.5, const Color(0xFFA3A3A3),
            left: 140, top: 372),
      ],
    );
  }

  // ================= 三个彩色卡片 =================
  Widget _cards(double Function(double) P) {
    return Stack(
      children: [
        _colorCard(P, 38, 334, _cardBlue),
        _colorCard(P, 397, 310, _cardOrange),
        _colorCard(P, 732, 310, _cardGreen),
        // 蓝色卡：支
        Positioned(
          left: P(66),
          top: P(525),
          width: P(58),
          height: P(58),
          child: SecureImage.asset(RImg.aliTrToAccount, fit: BoxFit.fill),
        ),
        _t(P, '转到支付宝', 40, Colors.white, left: 141, top: 540,
            w: FontWeight.w600),
        _t(P, '免收手续费', 32.5, Colors.white, left: 140, top: 607),
        // 橙色卡：银行卡
        Positioned(
          left: P(425),
          top: P(530),
          width: P(60),
          height: P(48),
          child: SecureImage.asset(RImg.aliTrToCard, fit: BoxFit.fill),
        ),
        _t(P, '转到银行卡', 40, Colors.white, left: 502, top: 540,
            w: FontWeight.w600),
        _t(P, '即刻到账', 32.5, Colors.white, left: 500, top: 607),
        // 绿色卡：二维码
        Positioned(
          left: P(759),
          top: P(523),
          width: P(59),
          height: P(59),
          child: SecureImage.asset(RImg.aliTrQrCode, fit: BoxFit.fill),
        ),
        _t(P, '二维码转账', 40, Colors.white, left: 836, top: 540,
            w: FontWeight.w600),
        Positioned(
          left: P(834),
          top: P(597),
          width: P(114),
          height: P(46),
          child: SecureImage.asset(RImg.aliTrChannels, fit: BoxFit.fill),
        ),
      ],
    );
  }

  Widget _colorCard(double Function(double) P, double left, double w, Color c) {
    return Positioned(
      left: P(left),
      top: P(480),
      width: P(w),
      height: P(207),
      child: Container(
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(P(24)),
        ),
      ),
    );
  }

  // ================= 工具宫格 =================
  Widget _toolsCard(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(38),
          top: P(727),
          width: P(1003),
          height: P(364),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(P(24)),
            ),
          ),
        ),
        Positioned(
          left: P(104),
          top: P(773),
          width: P(67),
          height: P(67),
          child: SecureImage.asset(RImg.aliTrToolSchedule, fit: BoxFit.fill),
        ),
        Positioned(
          left: P(306),
          top: P(773),
          width: P(67),
          height: P(67),
          child: SecureImage.asset(RImg.aliTrToolMulti, fit: BoxFit.fill),
        ),
        Positioned(
          left: P(507),
          top: P(774),
          width: P(67),
          height: P(67),
          child: SecureImage.asset(RImg.aliTrToolAa, fit: BoxFit.fill),
        ),
        Positioned(
          left: P(708),
          top: P(773),
          width: P(67),
          height: P(67),
          child: SecureImage.asset(RImg.aliTrQinqingka, fit: BoxFit.fill),
        ),
        Positioned(
          left: P(910),
          top: P(785),
          width: P(62),
          height: P(54),
          child: SecureImage.asset(RImg.aliTrPocket, fit: BoxFit.fill),
        ),
        // 标签行
        Positioned(
          left: P(38),
          top: P(881),
          width: P(1003),
          child: Row(
            children: [
              _toolLabel(P, '预约转账'),
              _toolLabel(P, '向多人转账'),
              _toolLabel(P, 'AA收款'),
              _toolLabel(P, '亲情卡'),
              _toolLabel(P, '小荷包'),
            ],
          ),
        ),
        // 有红包角标
        Positioned(
          left: P(921),
          top: P(750),
          width: P(115),
          height: P(45),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFF411B),
              borderRadius: BorderRadius.circular(P(12)),
            ),
            alignment: Alignment.center,
            child: Text(
              '有红包',
              style: TextStyle(
                color: Colors.white,
                fontSize: P(33),
                height: 1.0,
                fontWeight: FontWeight.w500,
                fontFamily: _font,
              ),
            ),
          ),
        ),
        // 横向滚动指示条
        Positioned(
          left: P(502),
          top: P(949),
          width: P(75),
          height: P(9),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(P(4.5)),
            ),
          ),
        ),
        // 分隔线
        Positioned(
          left: P(38),
          top: P(984),
          width: P(1003),
          height: P(2),
          child: Container(color: const Color(0xFFF2F2F2)),
        ),
        // 收起工具
        _t(P, '收起工具', 38, _gray, left: 443, top: 1024),
        Positioned(
          left: P(600),
          top: P(1024),
          width: P(38),
          height: P(24),
          child: CustomPaint(painter: _ChevronUpPainter(P)),
        ),
      ],
    );
  }

  Widget _toolLabel(double Function(double) P, String s) {
    return Expanded(
      child: Center(
        child: Text(
          s,
          style: TextStyle(
            color: _dark,
            fontSize: P(40),
            height: 1.0,
            fontWeight: FontWeight.w600,
            fontFamily: _font,
          ),
        ),
      ),
    );
  }

  // ================= 转账成功卡片 =================
  Widget _successCard(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(38),
          top: P(1132),
          width: P(1003),
          height: P(217),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(P(24)),
            ),
          ),
        ),
        _t(P, '转账成功', 47, _ink, left: 75, top: 1182, w: FontWeight.w600),
        _t(P, '¥88.00', 53, _ink,
            left: 269, top: 1179, w: FontWeight.w600, family: _numFont),
        _t(P, '12-11', 33, _gray, left: 437, top: 1184),
        _t(P, '收款方：', 40, _gray, left: 76, top: 1262),
        Positioned(
          left: P(254),
          top: P(1261),
          width: P(46),
          height: P(46),
          child: ClipOval(
            child: SecureImage.asset(RImg.aliTrAvatar, fit: BoxFit.cover),
          ),
        ),
        _t(P, 'TestBZ(**思)', 39, _ink, left: 314, top: 1271, w: FontWeight.w600),
        // 给TA备注
        Positioned(
          left: P(757),
          top: P(1205),
          width: P(247),
          height: P(70),
          child: Container(
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(P(35)),
            ),
            alignment: Alignment.center,
            child: Text(
              '给TA备注',
              style: TextStyle(
                color: Colors.white,
                fontSize: P(40),
                height: 1.0,
                fontWeight: FontWeight.w600,
                fontFamily: _font,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= Tab =================
  Widget _tabs(double Function(double) P) {
    return Stack(
      children: [
        _t(P, '最近', 48, _blue, left: 76, top: 1411, w: FontWeight.w600),
        _t(P, '联系人', 48, _ink, left: 216, top: 1411, w: FontWeight.w600),
        _t(P, '我的', 48, _ink, left: 405, top: 1411, w: FontWeight.w600),
        Positioned(
          left: P(79),
          top: P(1480),
          width: P(91),
          height: P(8),
          child: Container(
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(P(4)),
            ),
          ),
        ),
        Positioned(
          left: P(958),
          top: P(1411),
          width: P(60),
          height: P(60),
          child: SecureImage.asset(RImg.aliTrEye, fit: BoxFit.fill),
        ),
      ],
    );
  }

  // ================= 最近联系人列表 =================
  Widget _listCard(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(38),
          top: P(1513),
          width: P(1003),
          height: P(323),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(P(24)),
            ),
          ),
        ),
        Positioned(
          left: P(76),
          top: P(1555),
          width: P(110),
          height: P(110),
          child: ClipOval(
            child: SecureImage.asset(RImg.aliTrAvatar, fit: BoxFit.cover),
          ),
        ),
        _t(P, 'TestBZ(**思)', 46, _ink, left: 220, top: 1561, w: FontWeight.w600),
        _t(P, '2026-12-11 转给TA ¥88.00', 37.5, _gray, left: 221, top: 1633),
        Positioned(
          left: P(38),
          top: P(1702),
          width: P(1003),
          height: P(2),
          child: Container(color: const Color(0xFFEEEEEE)),
        ),
        _t(P, '+ 添加转账记录', 41, _blue, left: 397, top: 1758,
            w: FontWeight.w600),
      ],
    );
  }
}

/// 搜索框放大镜（按原版圆环比例手绘）
class _MagnifierPainter extends CustomPainter {
  _MagnifierPainter(this.P);
  final double Function(double) P;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A4A4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = P(3.5)
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(P(17), P(17)), P(12.25), paint);
    canvas.drawLine(Offset(P(29), P(29)), Offset(P(37), P(37)), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 返回「<」箭头
class _ChevronBackPainter extends CustomPainter {
  _ChevronBackPainter(this.P);
  final double Function(double) P;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = P(5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(P(38), P(17))
      ..lineTo(P(12), P(44))
      ..lineTo(P(38), P(71));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 小「›」
class _ChevronMiniPainter extends CustomPainter {
  _ChevronMiniPainter(this.P);
  final double Function(double) P;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFAFC0D6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = P(4)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(P(4), P(4))
      ..lineTo(P(13), P(12))
      ..lineTo(P(4), P(20));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 收起工具的「⌃」
class _ChevronUpPainter extends CustomPainter {
  _ChevronUpPainter(this.P);
  final double Function(double) P;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9A9A9A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = P(4)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(P(4), P(17))
      ..lineTo(P(19), P(6))
      ..lineTo(P(34), P(17));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

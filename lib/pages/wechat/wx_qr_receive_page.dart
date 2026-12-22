import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_profile_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/fake_code.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「二维码收款」页（对标原版 MuMu 实跑截图：橙底 #EFB600）
/// 个人收款码卡片（账号昵称 + 头像二维码 + 收款设置/保存收款码/更多设置 + 收款小账本）
/// + 经营收款码 + 官方收款码牌横幅。
class WxQrReceivePage extends StatefulWidget {
  const WxQrReceivePage({super.key});

  @override
  State<WxQrReceivePage> createState() => _WxQrReceivePageState();
}

class _WxQrReceivePageState extends State<WxQrReceivePage> {
  static const Color _bg = Color(0xFFEFB600);
  static const Color _ink = Color(0xFF111111);
  static const Color _blue = Color(0xFF576B95);
  bool _personalOpen = true;

  @override
  Widget build(BuildContext context) {
    final k = MediaQuery.sizeOf(context).width / 360;
    final p = WxProfileStore.instance;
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
                    SizedBox(height: 7 * k),
                    _personalCard(k, p),
                    SizedBox(height: 9 * k),
                    _businessCard(k),
                    SizedBox(height: 9 * k),
                    _banner(k),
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
          child: Text('二维码收款',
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

  // ================= 个人收款码卡片 =================
  Widget _personalCard(double k, WxProfileStore p) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * k),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7.3 * k),
      ),
      child: Column(
        children: [
          // 个人收款码标题行
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _personalOpen = !_personalOpen),
            child: SizedBox(
              height: 56 * k,
              child: Row(
                children: [
                  SizedBox(width: 14.7 * k),
                  Container(
                    width: 17 * k,
                    height: 17 * k,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5A623),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.person,
                        size: 13 * k, color: Colors.white),
                  ),
                  SizedBox(width: 10 * k),
                  Text('个人收款码',
                      style: TextStyle(
                          fontSize: 16.5 * k,
                          height: 1.2,
                          color: _ink,
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  Transform.rotate(
                    angle: _personalOpen ? 0 : math.pi,
                    child: SizedBox(
                      width: 9.7 * k,
                      height: 5.3 * k,
                      child: const CustomPaint(
                          painter: _Chev(k: 1, color: Color(0xFF999999))),
                    ),
                  ),
                  SizedBox(width: 16 * k),
                ],
              ),
            ),
          ),
          if (_personalOpen) ...[
            Container(
                height: 0.5,
                margin: EdgeInsets.symmetric(horizontal: 14 * k),
                color: const Color(0xFFEDEDED)),
            SizedBox(height: 13 * k),
            Text(p.name.isEmpty ? '账号1' : p.name,
                style: TextStyle(
                    fontSize: 16 * k,
                    height: 1.2,
                    color: _ink,
                    fontFamily: 'SourceHanSans')),
            SizedBox(height: 20 * k),
            // 二维码 + 中心头像 + 绿色角标
            SizedBox(
              width: 183 * k,
              height: 183 * k,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FakeQrCode(size: 183 * k, cells: 37),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4 * k),
                    child: avatarImage(p.avatar, width: 44 * k, height: 44 * k),
                  ),
                  Positioned(
                    left: 183 * k / 2 + 12 * k,
                    top: 183 * k / 2 + 12 * k,
                    child: Container(
                      width: 17 * k,
                      height: 17 * k,
                      decoration: const BoxDecoration(
                        color: Color(0xFF07C160),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.check,
                          size: 12 * k, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 22 * k),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _link('收款设置', k, () => showAppToast(context, '收款设置')),
                Container(
                    width: 0.7,
                    height: 14 * k,
                    color: const Color(0xFFDDDDDD)),
                _link('保存收款码', k, () => showAppToast(context, '保存收款码')),
                Container(
                    width: 0.7,
                    height: 14 * k,
                    color: const Color(0xFFDDDDDD)),
                _link('更多设置', k, () => showAppToast(context, '更多设置')),
              ],
            ),
            SizedBox(height: 13 * k),
            Container(
                height: 0.5,
                margin: EdgeInsets.symmetric(horizontal: 14 * k),
                color: const Color(0xFFEDEDED)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '收款小账本'),
              child: SizedBox(
                height: 52 * k,
                child: Row(
                  children: [
                    SizedBox(width: 14.7 * k),
                    Text('收款小账本',
                        style: TextStyle(
                            fontSize: 16.5 * k,
                            height: 1.2,
                            color: _ink,
                            fontFamily: 'SourceHanSans')),
                    const Spacer(),
                    SizedBox(
                      width: 5.3 * k,
                      height: 9.3 * k,
                      child: const CustomPaint(
                          painter: _ArrR(k: 1, color: Color(0xFFBBBBBB))),
                    ),
                    SizedBox(width: 16 * k),
                  ],
                ),
              ),
            ),
            SizedBox(height: 4 * k),
          ] else
            SizedBox(height: 8 * k),
        ],
      ),
    );
  }

  Widget _link(String text, double k, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 13 * k, vertical: 4 * k),
        child: Text(text,
            style: TextStyle(
                fontSize: 13 * k,
                height: 1.2,
                color: _blue,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ================= 经营收款码 =================
  Widget _businessCard(double k) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * k),
      height: 56 * k,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7.3 * k),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '经营收款码'),
        child: Row(
          children: [
            SizedBox(width: 14.7 * k),
            Container(
              width: 17 * k,
              height: 17 * k,
              decoration: BoxDecoration(
                color: const Color(0xFFF5A623),
                borderRadius: BorderRadius.circular(2.5 * k),
              ),
              alignment: Alignment.center,
              child: Text('¥',
                  style: TextStyle(
                      fontSize: 12 * k,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
            SizedBox(width: 10 * k),
            Text('经营收款码',
                style: TextStyle(
                    fontSize: 16.5 * k,
                    height: 1.2,
                    color: _ink,
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            SizedBox(
              width: 9.7 * k,
              height: 5.3 * k,
              child: const CustomPaint(
                  painter: _Chev(k: 1, color: Color(0xFF999999), up: false)),
            ),
            SizedBox(width: 16 * k),
          ],
        ),
      ),
    );
  }

  // ================= 官方收款码牌横幅 =================
  Widget _banner(double k) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 7.5 * k),
      height: 88 * k,
      decoration: BoxDecoration(
        color: const Color(0xFFF2C433),
        borderRadius: BorderRadius.circular(7.3 * k),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '官方收款码牌'),
        child: Row(
          children: [
            SizedBox(width: 14.7 * k),
            SizedBox(
              width: 20 * k,
              height: 20 * k,
              child: const CustomPaint(painter: _HandQrPainter()),
            ),
            SizedBox(width: 10 * k),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('官方收款码牌',
                        style: TextStyle(
                            fontSize: 15.5 * k,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                    SizedBox(width: 6 * k),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 4 * k, vertical: 1.5 * k),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8403A),
                        borderRadius: BorderRadius.circular(7 * k),
                      ),
                      child: Text('NEW',
                          style: TextStyle(
                              fontSize: 8.5 * k,
                              height: 1.1,
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ],
                ),
                SizedBox(height: 5 * k),
                Text('1元申请收款牌',
                    style: TextStyle(
                        fontSize: 12 * k,
                        height: 1.2,
                        color: const Color(0xE6FFFFFF),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            const Spacer(),
            // 右侧小码牌
            Container(
              width: 40 * k,
              height: 54 * k,
              margin: EdgeInsets.only(right: 14.7 * k),
              padding: EdgeInsets.all(4 * k),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2.5 * k),
              ),
              child: Column(
                children: [
                  Container(
                      width: 6 * k,
                      height: 2 * k,
                      color: const Color(0xFF07C160)),
                  SizedBox(height: 2 * k),
                  Expanded(
                    child: Center(
                      child: FakeQrCode(size: 28 * k, cells: 11),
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
}

class _Chev extends CustomPainter {
  final double k;
  final Color color;
  final bool up;
  const _Chev({required this.k, required this.color, this.up = true});

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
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
  bool shouldRepaint(covariant _Chev old) => old.color != color || old.up != up;
}

class _ArrR extends CustomPainter {
  final double k;
  final Color color;
  const _ArrR({required this.k, required this.color});

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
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
  bool shouldRepaint(covariant _ArrR old) => old.color != color;
}

/// 横幅左侧「手持码牌」白色图标
class _HandQrPainter extends CustomPainter {
  const _HandQrPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = s.width, h = s.height;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.06, w * 0.68, h * 0.88),
            Radius.circular(w * 0.12)),
        p);
    // 内部三个小方块表示码
    final f = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(w * 0.3, h * 0.22, w * 0.14, h * 0.14), f);
    canvas.drawRect(Rect.fromLTWH(w * 0.58, h * 0.22, w * 0.14, h * 0.14), f);
    canvas.drawRect(Rect.fromLTWH(w * 0.3, h * 0.56, w * 0.14, h * 0.14), f);
    canvas.drawLine(Offset(w * 0.6, h * 0.58), Offset(w * 0.72, h * 0.58), p);
    canvas.drawLine(Offset(w * 0.66, h * 0.58), Offset(w * 0.66, h * 0.74), p);
    // 底部手形弧线
    canvas.drawArc(
        Rect.fromLTWH(w * 0.24, h * 0.6, w * 0.52, h * 0.44), 0.1, math.pi * 0.9, false, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';

/// 黑金支付宝首页 → 手机营业厅
/// 全部尺寸取自 MuMu 实跑原版 1080×2344 截图像素实测，1u = 屏宽/360（3x 下 1u = 3px）。
class ZfbMobileHallPage extends StatelessWidget {
  const ZfbMobileHallPage({super.key});

  static const Color _blue = Color(0xFF1677FF);
  static const Color _red = Color(0xFFFB432F);
  static const Color _ink = Color(0xFF1A1A1A);
  static const Color _text = Color(0xFF333333);
  static const Color _gray = Color(0xFF666666);
  static const Color _hint = Color(0xFF999999);
  static const Color _tileBorder = Color(0xFFD6E6F8);
  static const String _font = 'PingFangSC';

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 360;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF3F5),
        body: Stack(
          children: [
            // ===== 背景：竖向浅蓝 → 浅灰 =====
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [
                      Color(0xFFD8EDFD),
                      Color(0xFFDEEFFB),
                      Color(0xFFEFF3F5),
                    ],
                    stops: const [0.0, 0.42, 1.0],
                  ),
                ),
              ),
            ),
            _header(context, u),
            _card1(u),
            _card2(u),
            _card3(u),
            _nav(u),
            // 左下角充值金浮标
            Positioned(
              left: 9 * u,
              top: 721 * u,
              width: 65 * u,
              height: 65 * u,
              child: Image.asset(RImg.aliMobilehallDuckFloat,
                  fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  // ================= 顶部标题栏 =================
  Widget _header(BuildContext context, double u) {
    return Stack(
      children: [
        // 返回
        Positioned(
          left: 17.5 * u,
          top: 30.5 * u,
          width: 22 * u,
          height: 26 * u,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(RImg.aliMobilehallBack,
                  width: 12.8 * u, height: 19.3 * u, fit: BoxFit.contain),
            ),
          ),
        ),
        // 标题
        Positioned(
          left: 35.3 * u,
          top: 36.3 * u,
          child: Text(
            '手机营业厅',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18 * u,
              height: 1.0,
              fontWeight: FontWeight.w600,
              fontFamily: _font,
            ),
          ),
        ),
        // 芝麻分进度胶囊
        Positioned(
          left: 131.3 * u,
          top: 36 * u,
          height: 15.3 * u,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4 * u),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F1FD),
              borderRadius: BorderRadius.circular(7.7 * u),
            ),
            child: Padding(
              padding: EdgeInsets.only(top: 1.2 * u),
              child: Row(
                children: [
                  Image.asset(RImg.aliMobilehallTagDrop,
                      width: 9.3 * u, height: 9.3 * u, fit: BoxFit.contain),
                  SizedBox(width: 2.7 * u),
                  Text(
                    '每月充值得芝麻分进度',
                    style: TextStyle(
                      color: const Color(0xFF1D6FDC),
                      fontSize: 10.3 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      fontFamily: _font,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 右侧白色胶囊
        Positioned(
          left: 275 * u,
          top: 32 * u,
          width: 68.3 * u,
          height: 22 * u,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFF8FF),
              borderRadius: BorderRadius.circular(11 * u),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 7 * u,
                  top: 6 * u,
                  width: 21.3 * u,
                  height: 10.7 * u,
                  child: Image.asset(RImg.aliMobilehallCapMore,
                      fit: BoxFit.contain),
                ),
                Positioned(
                  left: 33 * u,
                  top: 6 * u,
                  width: 0.7 * u,
                  height: 10 * u,
                  child: const ColoredBox(color: Color(0xFFE2E4E8)),
                ),
                Positioned(
                  left: 42.7 * u,
                  top: 2.7 * u,
                  width: 18.3 * u,
                  height: 18.3 * u,
                  child: Image.asset(RImg.aliMobilehallCapClose,
                      fit: BoxFit.contain),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ================= 卡1 =================
  Widget _card1(double u) {
    return Positioned(
      left: 12 * u,
      top: 71.7 * u,
      width: 336 * u,
      height: 359.3 * u,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8 * u),
        ),
        child: Stack(
          children: [
            // 天津联通（本人）
            Positioned(
              left: 11.3 * u,
              top: 16 * u,
              child: Text(
                '天津联通（本人）',
                style: TextStyle(
                  color: _gray,
                  fontSize: 12.8 * u,
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  fontFamily: _font,
                ),
              ),
            ),
            // 手机号
            Positioned(
              left: 10.3 * u,
              top: 41 * u,
              child: Text(
                '138 0000 0000',
                style: TextStyle(
                  color: _ink,
                  fontSize: 29 * u,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'AlipayNumber',
                ),
              ),
            ),
            // 联通小图标
            Positioned(
              left: 202.7 * u,
              top: 46.5 * u,
              width: 15.6 * u,
              height: 15.6 * u,
              child: Image.asset(RImg.aliMobilehallContact,
                  fit: BoxFit.contain),
            ),
            // 查余额
            Positioned(
              right: 8.3 * u,
              top: 41.7 * u,
              width: 62 * u,
              height: 24.7 * u,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: _blue, width: 0.7 * u),
                  borderRadius: BorderRadius.circular(12.4 * u),
                ),
                child: Text(
                  '查余额',
                  style: TextStyle(
                    color: _blue,
                    fontSize: 15 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
            // 标签：本人 / 宽带续费...
            Positioned(
              left: 8 * u,
              top: 85 * u,
              width: 47 * u,
              height: 20.3 * u,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: _blue, width: 0.7 * u),
                  borderRadius: BorderRadius.circular(10.2 * u),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 1 * u),
                  child: Text(
                    '本人',
                    style: TextStyle(
                      color: _blue,
                      fontSize: 13.3 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      fontFamily: _font,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 59.3 * u,
              top: 85 * u,
              width: 81.3 * u,
              height: 20.3 * u,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F3F5),
                  borderRadius: BorderRadius.circular(10.2 * u),
                ),
                child: Padding(
                  padding: EdgeInsets.only(top: 1 * u),
                  child: Text(
                    '宽带续费...',
                    style: TextStyle(
                      color: _text,
                      fontSize: 13.3 * u,
                      height: 1.0,
                      fontFamily: _font,
                    ),
                  ),
                ),
              ),
            ),
            // 三个 tab
            Positioned(
              left: 18.8 * u,
              top: 126.3 * u,
              width: 69 * u,
              child: Center(
                child: Text(
                  '充话费',
                  style: TextStyle(
                    color: _blue,
                    fontSize: 16 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 133.3 * u,
              top: 126.3 * u,
              width: 69 * u,
              child: Center(
                child: Text(
                  '充流量',
                  style: TextStyle(
                    color: _text,
                    fontSize: 16 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 248.5 * u,
              top: 126.3 * u,
              width: 69 * u,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(RImg.aliMobilehallUnicom,
                      width: 18 * u, height: 18 * u, fit: BoxFit.contain),
                  SizedBox(width: 2.6 * u),
                  Text(
                    '营业厅',
                    style: TextStyle(
                      color: _text,
                      fontSize: 16 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w600,
                      fontFamily: _font,
                    ),
                  ),
                ],
              ),
            ),
            // tab 下划线
            Positioned(
              left: 18.8 * u,
              top: 139.4 * u,
              width: 69 * u,
              height: 4 * u,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(2 * u),
                ),
              ),
            ),
            // 红包行
            Positioned(
              left: 11.7 * u,
              top: 169.5 * u,
              width: 19.5 * u,
              height: 19.5 * u,
              child: Image.asset(RImg.aliMobilehallRedpacket,
                  fit: BoxFit.contain),
            ),
            Positioned(
              left: 34.7 * u,
              top: 174 * u,
              child: RichText(
                text: TextSpan(children: [
                  TextSpan(
                      text: '你有',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 14.3 * u,
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          fontFamily: _font)),
                  TextSpan(
                      text: '1元',
                      style: TextStyle(
                          color: _red,
                          fontSize: 14.3 * u,
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          fontFamily: _font)),
                  TextSpan(
                      text: '话费红包待领取',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 14.3 * u,
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          fontFamily: _font)),
                ]),
              ),
            ),
            Positioned(
              right: 12.3 * u,
              top: 174 * u,
              child: Row(
                children: [
                  Text(
                    '去领取',
                    style: TextStyle(
                      color: _red,
                      fontSize: 14.3 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w600,
                      fontFamily: _font,
                    ),
                  ),
                  SizedBox(width: 3.3 * u),
                  Image.asset(RImg.aliMobilehallRpArrow,
                      width: 9.3 * u, height: 12.7 * u, fit: BoxFit.contain),
                ],
              ),
            ),
            // 磁贴行1
            Positioned(
              left: 8.3 * u,
              top: 202 * u,
              height: 62 * u,
              width: 319.5 * u,
              child: Row(children: [
                _amountTile(u, '50元'),
                SizedBox(width: 8.7 * u),
                _amountTile(u, '100元'),
                SizedBox(width: 8.7 * u),
                _amountTile(u, '200元'),
              ]),
            ),
            // 磁贴行2
            Positioned(
              left: 8.3 * u,
              top: 272.3 * u,
              height: 62 * u,
              width: 319.5 * u,
              child: Row(children: [
                _amountTile(u, '300元'),
                SizedBox(width: 8.7 * u),
                _amountTile(u, '500元'),
                SizedBox(width: 8.7 * u),
                _redPacketTile(u),
              ]),
            ),
            // 话费自动充行
            Positioned(
              left: 12.7 * u,
              top: 345.7 * u,
              width: 19.3 * u,
              height: 19.3 * u,
              child: Image.asset(RImg.aliMobilehallAutoIcon,
                  fit: BoxFit.contain),
            ),
            Positioned(
              left: 35 * u,
              top: 348.7 * u,
              child: Text(
                '话费自动充',
                style: TextStyle(
                  color: _ink,
                  fontSize: 14.6 * u,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
            Positioned(
              left: 117 * u,
              top: 349.7 * u,
              width: 0.7 * u,
              height: 9.3 * u,
              child: const ColoredBox(color: Color(0xFFE0E0E0)),
            ),
            Positioned(
              left: 124 * u,
              top: 349 * u,
              child: Text(
                '可充20元小面额',
                style: TextStyle(
                  color: _gray,
                  fontSize: 14.2 * u,
                  height: 1.0,
                  fontFamily: _font,
                ),
              ),
            ),
            Positioned(
              right: 12.3 * u,
              top: 349.3 * u,
              child: Row(
                children: [
                  Text(
                    '去查看',
                    style: TextStyle(
                      color: _blue,
                      fontSize: 14.3 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w600,
                      fontFamily: _font,
                    ),
                  ),
                  SizedBox(width: 2 * u),
                  Image.asset(RImg.aliMobilehallAutoArrow,
                      width: 9.3 * u, height: 12.7 * u, fit: BoxFit.contain),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountTile(double u, String label) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.3 * u),
          border: Border.all(color: _tileBorder, width: 0.7 * u),
        ),
        child: Transform.translate(
          offset: Offset(3.3 * u, 2.7 * u),
          child: Text(
            label,
            style: TextStyle(
              color: _text,
              fontSize: 21.5 * u,
              height: 1.0,
              fontWeight: FontWeight.w600,
              fontFamily: _font,
            ),
          ),
        ),
      ),
    );
  }

  Widget _redPacketTile(double u) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.3 * u),
          border: Border.all(color: _tileBorder, width: 0.7 * u),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 19.7 * u,
              child: Center(
                child: Text(
                  '4元红包',
                  style: TextStyle(
                    color: _red,
                    fontSize: 20 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 38.7 * u,
              child: Center(
                child: Text(
                  '话费自动充',
                  style: TextStyle(
                    color: _red,
                    fontSize: 15 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
            // 推荐角标
            Positioned(
              right: 0,
              top: 0,
              width: 39.3 * u,
              height: 21.7 * u,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _red,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(5 * u),
                    bottomLeft: Radius.circular(7 * u),
                    bottomRight: Radius.circular(5 * u),
                  ),
                ),
                child: Text(
                  '推荐',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= 卡2（流量包） =================
  Widget _card2(double u) {
    final tiles = <(String, String, String)>[
      ('14GB', '25元', '7天有效'),
      ('3GB', '10元', '3天有效'),
      ('2GB', '8元', '日包'),
      ('1GB', '5元', '按月续订'),
      ('10GB', '25元', '5天有效'),
    ];
    return Positioned(
      left: 12 * u,
      top: 456.7 * u,
      width: 336 * u,
      height: 171.3 * u,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8 * u),
        ),
        child: Stack(
          children: [
            for (var i = 0; i < 5; i++)
              Positioned(
                left: (8.3 + (i % 3) * 109.4) * u,
                top: (11.7 + (i ~/ 3) * 78.3) * u,
                width: 100.7 * u,
                height: 69 * u,
                child: _dataTile(u, tiles[i].$1, tiles[i].$2, tiles[i].$3),
              ),
            Positioned(
              left: (8.3 + 2 * 109.4) * u,
              top: (11.7 + 78.3) * u,
              width: 100.7 * u,
              height: 69 * u,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5.3 * u),
                  border: Border.all(color: _tileBorder, width: 0.7 * u),
                ),
                child: Text(
                  '更多流量',
                  style: TextStyle(
                    color: _text,
                    fontSize: 18 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dataTile(double u, String gb, String price, String note) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEEF7FE),
        borderRadius: BorderRadius.circular(5.3 * u),
        border: Border.all(color: _tileBorder, width: 0.7 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 11.1 * u,
            child: Center(
              child: Transform.translate(
                offset: Offset(3.3 * u, 0),
                child: Text(
                  gb,
                  style: TextStyle(
                    color: _text,
                    fontSize: 16.6 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 32 * u,
            child: Center(
              child: Transform.translate(
                offset: Offset(3.3 * u, 0),
                child: Text(
                  price,
                  style: TextStyle(
                    color: _text,
                    fontSize: 13.4 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 53.3 * u,
            child: Center(
              child: Transform.translate(
                offset: Offset(3.3 * u, 0),
                child: Text(
                  note,
                  style: TextStyle(
                    color: _blue,
                    fontSize: 13.4 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= 卡3（我的充值金） =================
  Widget _card3(double u) {
    return Positioned(
      left: 12 * u,
      top: 637.3 * u,
      width: 336 * u,
      height: 140 * u,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8 * u),
        child: Container(
          color: Colors.white,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 9.7 * u,
                top: 16.5 * u,
                child: Text(
                  '我的充值金',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
              // 金币充值金
              Positioned(
                left: 8.3 * u,
                top: 47.7 * u,
                width: 319.5 * u,
                height: 70 * u,
                child: Row(
                  children: [
                    _coinTile(u),
                    SizedBox(width: 8.7 * u),
                    _signTile(u),
                    SizedBox(width: 8.7 * u),
                    _discountTile(u),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _coinTile(double u) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF4FBFB), Color(0xFFE9F4F5)],
          ),
          borderRadius: BorderRadius.circular(5.3 * u),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 10.3 * u,
              top: 8 * u,
              width: 24.7 * u,
              height: 24.7 * u,
              child:
                  Image.asset(RImg.aliMobilehallCoin, fit: BoxFit.contain),
            ),
            Positioned(
              left: 64 * u,
              top: 8.7 * u,
              child: Text(
                '--',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20 * u,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
            Positioned(
              left: 93 * u,
              top: 5 * u,
              width: 45.3 * u,
              height: 42 * u,
              child:
                  Image.asset(RImg.aliMobilehallDuckSmall, fit: BoxFit.contain),
            ),
            Positioned(
              left: 29.7 * u,
              top: 46 * u,
              child: Text(
                '金币充值金',
                style: TextStyle(
                  color: const Color(0xFF1A4F8B),
                  fontSize: 16 * u,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _signTile(double u) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF4FBFB), Color(0xFFE9F4F5)],
          ),
          borderRadius: BorderRadius.circular(5.3 * u),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -13.3 * u,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(RImg.aliMobilehallSignCoin,
                    width: 36.7 * u, height: 36.7 * u, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 25.3 * u,
              child: Center(
                child: Text(
                  '今日签到',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 17 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _discountTile(double u) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF4FBFB), Color(0xFFE9F4F5)],
          ),
          borderRadius: BorderRadius.circular(5.3 * u),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 0,
              top: -13.3 * u,
              child: Image.asset(RImg.aliMobilehallRedBadge,
                  width: 36.7 * u, height: 37.3 * u, fit: BoxFit.contain),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 25.3 * u,
              child: Center(
                child: Text(
                  '话费立减金',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 17 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= 底部悬浮导航 =================
  Widget _nav(double u) {
    Widget item(String icon, String label, double centerX, double iconW,
        double iconH, double iconTop, Color color) {
      return Stack(
        children: [
          Positioned(
            left: (centerX - iconW / 2) * u,
            top: iconTop * u,
            width: iconW * u,
            height: iconH * u,
            child: Image.asset(icon, fit: BoxFit.contain),
          ),
          Positioned(
            left: (centerX - 45) * u,
            top: 35.3 * u,
            width: 90 * u,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14.4 * u,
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

    return Stack(
      children: [
        Positioned(
          left: 79 * u,
          top: 721 * u,
          width: 272.7 * u,
          height: 80 * u,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20 * u),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12 * u,
                  offset: Offset(0, -2 * u),
                ),
              ],
            ),
          ),
        ),
        // 选中态浅蓝底
        Positioned(
          left: 77 * u,
          top: 722 * u,
          width: 80 * u,
          height: 50 * u,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFF1FAFE),
              borderRadius: BorderRadius.circular(16 * u),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 721 * u,
          width: 360 * u,
          height: 80 * u,
          child: Stack(
            children: [
              item(RImg.aliMobilehallNavCharge, '充值', 126.7, 22, 27.5, 6.4,
                  _blue),
              item(RImg.aliMobilehallNavHall, '服务大厅', 214.8, 26, 25.3, 12,
                  _text),
              item(RImg.aliMobilehallNavMe, '我的', 303.3, 21, 22, 10.5, _text),
            ],
          ),
        ),
      ],
    );
  }
}

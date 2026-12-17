import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';

/// 黑金支付宝首页 → 我的信用卡
/// 全部尺寸取自 MuMu 实跑原版 1080×2344 截图像素实测；P(v) 把 1080 基准像素换算到当前屏。
class ZfbCreditCardPage extends StatelessWidget {
  const ZfbCreditCardPage({super.key});

  static const Color _ink = Color(0xFF111111);
  static const Color _gray = Color(0xFF666666);
  static const Color _hint = Color(0xFF999999);
  static const Color _cardBlue = Color(0xFF75E0FD);
  static const Color _lightPill = Color(0xFFC7F3FE);
  static const Color _stripBg = Color(0xFFDFE6FB);
  static const Color _stripText = Color(0xFF384455);
  static const Color _blue = Color(0xFF1474FC);
  static const Color _purple = Color(0xFF8A4DFE);
  static const Color _orange = Color(0xFFFF6A00);
  static const Color _brandBlue = Color(0xFF5059F0);
  static const String _font = 'PingFangSC';
  static const String _numFont = 'AlipayNumber';

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 360;
    double P(double v) => v * u / 3;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF3F5),
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: double.infinity,
            height: P(2545),
            child: Stack(
              children: [
                Positioned.fill(child: _header(context, P)),
                Positioned.fill(child: _cardRow(P)),
                Positioned.fill(child: _midRow(P)),
                _billCard(
                  P,
                  top: 1366,
                  bank: '中国建设银行(8821)',
                  suffix: ' 宝藏特权',
                  amount: '4441.40',
                  tag: '国家贴息',
                  date: '10月24日还… | 已过还款日1…',
                ),
                _strip(P),
                _billCard(
                  P,
                  top: 2033,
                  bank: '中国建设银行(3305)',
                  amount: '1965.66',
                  tag: null,
                  date: null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= 顶部 =================
  Widget _header(BuildContext context, double Function(double) P) {
    return Stack(
      children: [
        // 返回
        Positioned(
          left: P(52),
          top: P(91),
          width: P(70),
          height: P(76),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(RImg.aliMobilehallBack,
                  width: P(38), height: P(58), fit: BoxFit.contain),
            ),
          ),
        ),
        // 标题
        Positioned(
          left: 0,
          right: 0,
          top: P(114),
          child: Center(
            child: Text(
              '我的信用卡',
              style: TextStyle(
                color: Colors.black,
                fontSize: P(47.3),
                height: 1.0,
                fontWeight: FontWeight.w600,
                fontFamily: _font,
              ),
            ),
          ),
        ),
        // 三个点
        Positioned(
          left: P(894),
          top: P(125),
          child: Row(
            children: [
              _dot(P(12), const Color(0xFF333333)),
              SizedBox(width: P(1)),
              _dot(P(12), const Color(0xFF333333)),
              SizedBox(width: P(1)),
              _dot(P(12), const Color(0xFF333333)),
            ],
          ),
        ),
        // 圆形按钮
        Positioned(
          left: P(983),
          top: P(110),
          width: P(44),
          height: P(44),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF333333), width: P(5)),
            ),
            alignment: Alignment.center,
            child: Container(
              width: P(16),
              height: P(16),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF333333),
              ),
            ),
          ),
        ),
        // 中信银行 6120 | 5天后应还
        Positioned(
          left: 0,
          right: 0,
          top: P(246),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '中信银行6120',
                  style: TextStyle(
                    color: _gray,
                    fontSize: P(42.5),
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: _font,
                  ),
                ),
                SizedBox(width: P(14)),
                Container(width: P(2), height: P(30), color: const Color(0xFFD8D8D8)),
                SizedBox(width: P(14)),
                Text(
                  '5天后应还',
                  style: TextStyle(
                    color: _gray,
                    fontSize: P(42.5),
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: _font,
                  ),
                ),
              ],
            ),
          ),
        ),
        // 大额数字 + 箭头
        Positioned(
          left: P(249),
          top: P(325),
          child: Text(
            '10233.21',
            style: TextStyle(
              color: _ink,
              fontSize: P(128),
              height: 1.0,
              fontWeight: FontWeight.w600,
              fontFamily: _numFont,
            ),
          ),
        ),
        Positioned(
          left: P(804),
          top: P(372),
          width: P(24),
          height: P(36),
          child: Image.asset(RImg.aliCreditChevron,
              fit: BoxFit.contain),
        ),
        // 可减6元
        Positioned(
          left: P(595),
          top: P(464),
          width: P(147),
          height: P(47),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _orange,
              borderRadius: BorderRadius.circular(P(8)),
            ),
            child: Text(
              '可减6元',
              style: TextStyle(
                color: Colors.white,
                fontSize: P(33),
                height: 1.0,
                fontWeight: FontWeight.w600,
                fontFamily: _font,
              ),
            ),
          ),
        ),
        // 去还款
        Positioned(
          left: P(354),
          top: P(515),
          width: P(372),
          height: P(115),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(P(57.5)),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: P(10)),
              child: Text(
                '去还款',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: P(44),
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  fontFamily: _font,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot(double d, Color c) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );

  // ================= 三张白卡 =================
  Widget _cardRow(double Function(double) P) {
    return Stack(
      children: [
        _whiteCard(P, left: 24, top: 725, w: 328, h: 314, child: _card1(P)),
        _whiteCard(P, left: 376, top: 725, w: 328, h: 314, child: _card2(P)),
        _whiteCard(P, left: 728, top: 725, w: 328, h: 314, child: _card3(P)),
      ],
    );
  }

  Widget _whiteCard(double Function(double) P,
      {required double left,
      required double top,
      required double w,
      required double h,
      required Widget child}) {
    return Positioned(
      left: P(left),
      top: P(top),
      width: P(w),
      height: P(h),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(P(27)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: P(12),
              offset: Offset(0, P(2)),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _cardTitle(double Function(double) P, double left, String text) {
    return Positioned(
      left: P(left),
      top: P(48),
      child: Text(
        text,
        style: TextStyle(
          color: _ink,
          fontSize: P(43),
          height: 1.0,
          fontWeight: FontWeight.w600,
          fontFamily: _font,
        ),
      ),
    );
  }

  Widget _cardSub(double Function(double) P, double left, String text) {
    return Positioned(
      left: P(left),
      top: P(142),
      child: Text(
        text,
        style: TextStyle(
          color: _gray,
          fontSize: P(36),
          height: 1.0,
          fontWeight: FontWeight.w400,
          fontFamily: _font,
        ),
      ),
    );
  }

  Widget _cardAct(double Function(double) P, double left, double top, String text,
      {double size = 48}) {
    return Positioned(
      left: P(left),
      top: P(top),
      child: Row(
        children: [
          Text(
            text,
            style: TextStyle(
              color: _ink,
              fontSize: P(size),
              height: 1.0,
              fontWeight: FontWeight.w600,
              fontFamily: _font,
            ),
          ),
          SizedBox(width: P(10)),
          Image.asset(RImg.aliCreditChevron,
              width: P(27), height: P(38), fit: BoxFit.contain),
        ],
      ),
    );
  }

  // 以下 left/top 均为「相对卡片」坐标
  Widget _card1(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(42),
          top: P(39),
          width: P(51),
          height: P(51),
          child: Image.asset(RImg.aliCreditIconConsume, fit: BoxFit.contain),
        ),
        _cardTitle(P, 105, '本月消费'),
        _cardSub(P, 37, '有历史消费'),
        _cardAct(P, 38, 211, '去查看'),
      ],
    );
  }

  Widget _card2(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(41),
          top: P(38),
          width: P(56),
          height: P(56),
          child: Image.asset(RImg.aliCreditIconPrivilege, fit: BoxFit.contain),
        ),
        _cardTitle(P, 92, '宝藏特权'),
        _cardSub(P, 37, '领加油满减券'),
        _cardAct(P, 40, 211, '18元', size: 44),
      ],
    );
  }

  Widget _card3(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(42),
          top: P(41),
          width: P(56),
          height: P(56),
          child: Image.asset(RImg.aliCreditIconLoan, fit: BoxFit.contain),
        ),
        _cardTitle(P, 105, '借款'),
        // 国家贴 标签
        Positioned(
          left: P(200),
          top: P(39),
          width: P(112),
          height: P(48),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(P(24)),
              border: Border.all(color: _purple, width: P(2)),
            ),
            child: Text(
              '国家贴',
              style: TextStyle(
                color: _purple,
                fontSize: P(30),
                height: 1.0,
                fontWeight: FontWeight.w500,
                fontFamily: _font,
              ),
            ),
          ),
        ),
        _cardSub(P, 37, '利息2折起'),
        _cardAct(P, 38, 211, '最高50000', size: 46),
      ],
    );
  }

  // ================= 中间横条 =================
  Widget _midRow(double Function(double) P) {
    return Stack(
      children: [
        Positioned(
          left: P(24),
          top: P(1076),
          width: P(1032),
          height: P(257),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(P(27)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: P(12),
                  offset: Offset(0, P(2)),
                ),
              ],
            ),
          ),
        ),
        // 好运卡
        Positioned(
          left: P(74),
          top: P(1142),
          width: P(104),
          height: P(123),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(P(8)),
            child: Image.asset(RImg.aliCreditLucky, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          left: P(202),
          top: P(1165),
          child: Text(
            '送好运卡',
            style: TextStyle(
              color: _brandBlue,
              fontSize: P(36),
              height: 1.0,
              fontWeight: FontWeight.w600,
              fontFamily: _font,
            ),
          ),
        ),
        Positioned(
          left: P(205),
          top: P(1217),
          child: Text(
            '100%有奖',
            style: TextStyle(
              color: _brandBlue,
              fontSize: P(34.5),
              height: 1.0,
              fontWeight: FontWeight.w600,
              fontFamily: _font,
            ),
          ),
        ),
        // 竖分隔线
        Positioned(
          left: P(430),
          top: P(1119),
          width: P(2),
          height: P(172),
          child: const ColoredBox(color: Color(0xFFECECEC)),
        ),
        // 还款记录
        Positioned(
          left: P(496),
          top: P(1127),
          width: P(79),
          height: P(80),
          child: Image.asset(RImg.aliCreditIconRecords, fit: BoxFit.contain),
        ),
        _midLabel(P, 461, '还款记录'),
        // 信用卡积分
        Positioned(
          left: P(704),
          top: P(1127),
          width: P(81),
          height: P(81),
          child: Image.asset(RImg.aliCreditIconPoints, fit: BoxFit.contain),
        ),
        _midLabel(P, 660, '信用卡积分'),
        Positioned(
          left: P(638),
          top: P(1292),
          width: P(8),
          height: P(8),
          child: const DecoratedBox(
            decoration: BoxDecoration(
                color: Color(0xFFFB432F), shape: BoxShape.circle),
          ),
        ),
        Positioned(
          left: P(655),
          top: P(1286),
          child: Text(
            '积分当钱花',
            style: TextStyle(
              color: _hint,
              fontSize: P(32),
              height: 1.0,
              fontWeight: FontWeight.w400,
              fontFamily: _font,
            ),
          ),
        ),
        // 查看更多
        Positioned(
          left: P(914),
          top: P(1130),
          width: P(76),
          height: P(76),
          child: Image.asset(RImg.aliCreditIconMore, fit: BoxFit.contain),
        ),
        _midLabel(P, 880, '查看更多'),
      ],
    );
  }

  Widget _midLabel(double Function(double) P, double left, String text) {
    return Positioned(
      left: P(left),
      top: P(1242),
      child: Text(
        text,
        style: TextStyle(
          color: const Color(0xFF1A1A1A),
          fontSize: P(36),
          height: 1.0,
          fontWeight: FontWeight.w500,
          fontFamily: _font,
        ),
      ),
    );
  }

  // ================= 账单卡（蓝色） =================
  Widget _billCard(
    double Function(double) P, {
    required double top,
    required String bank,
    String? suffix,
    required String amount,
    String? tag,
    String? date,
  }) {
    return Positioned(
      left: P(24),
      top: P(top),
      width: P(1032),
      height: P(502),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(P(27)),
        child: ColoredBox(
          color: _cardBlue,
          child: Stack(
            children: [
              // 银行水印
              Positioned(
                left: P(446),
                top: P(4),
                width: P(600),
                height: P(484),
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                      Color(0xFF6ED2ED), BlendMode.srcATop),
                  child: Image.asset(RImg.aliCreditWmCcb, fit: BoxFit.fill),
                ),
              ),
              // 银行名
              Positioned(
                left: P(40),
                top: P(41.5),
                child: Text(
                  '$bank${suffix ?? ''}',
                  style: TextStyle(
                    color: _ink,
                    fontSize: P(48),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
              // 更多 ⋮
              Positioned(
                right: P(64),
                top: P(41.5),
                child: Text(
                  '更多：',
                  style: TextStyle(
                    color: _ink,
                    fontSize: P(48),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
              Positioned(
                right: P(36),
                top: P(19),
                width: P(26),
                height: P(44),
                child: Image.asset(RImg.aliCreditCardMenu, fit: BoxFit.contain),
              ),
              // 金额
              Positioned(
                left: P(39),
                top: P(128),
                child: Text(
                  '¥',
                  style: TextStyle(
                    color: _ink,
                    fontSize: P(58),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _numFont,
                  ),
                ),
              ),
              Positioned(
                left: P(69),
                top: P(121),
                child: Text(
                  amount,
                  style: TextStyle(
                    color: _ink,
                    fontSize: P(80),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _numFont,
                  ),
                ),
              ),
              // 查账 ›
              Positioned(
                left: P(390),
                top: P(140),
                child: Row(
                  children: [
                    Text(
                      '查账',
                      style: TextStyle(
                        color: _ink,
                        fontSize: P(43),
                        height: 1.0,
                        fontWeight: FontWeight.w500,
                        fontFamily: _font,
                      ),
                    ),
                    SizedBox(width: P(8)),
                    Image.asset(RImg.aliCreditCardArrow,
                        width: P(20), height: P(27), fit: BoxFit.contain),
                  ],
                ),
              ),
              if (tag != null)
                Positioned(
                  left: P(581),
                  top: P(339),
                  width: P(170),
                  height: P(46),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _purple,
                      borderRadius: BorderRadius.circular(P(23)),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: P(41),
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        fontFamily: _font,
                      ),
                    ),
                  ),
                ),
              if (date != null) ...[
                // 分期
                Positioned(
                  left: P(558),
                  top: P(372),
                  width: P(208),
                  height: P(97),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _lightPill,
                      borderRadius: BorderRadius.circular(P(48.5)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(top: P(2)),
                      child: Text(
                        '分期',
                        style: TextStyle(
                          color: _ink,
                          fontSize: P(43),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          fontFamily: _font,
                        ),
                      ),
                    ),
                  ),
                ),
                // 还款
                Positioned(
                  left: P(788),
                  top: P(372),
                  width: P(206),
                  height: P(97),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(P(48.5)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(top: P(2)),
                      child: Text(
                        '还款',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: P(43),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          fontFamily: _font,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: P(41),
                  top: P(403),
                  child: Text(
                    date,
                    style: TextStyle(
                      color: const Color(0xFF1A1A1A),
                      fontSize: P(36),
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      fontFamily: _font,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ================= 减6元条 =================
  Widget _strip(double Function(double) P) {
    return Positioned(
      left: P(24),
      top: P(1868),
      width: P(1032),
      height: P(132),
      child: Container(
        decoration: BoxDecoration(
          color: _stripBg,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(P(27)),
            bottomRight: Radius.circular(P(27)),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: P(37),
              top: P(46),
              width: P(190),
              height: P(52),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(P(26)),
                ),
                child: Text(
                  '可减6元',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: P(36),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    fontFamily: _font,
                  ),
                ),
              ),
            ),
            Positioned(
              left: P(231),
              top: P(54),
              child: Text(
                '还款满1800.00元减6元',
                style: TextStyle(
                  color: _stripText,
                  fontSize: P(41),
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  fontFamily: _font,
                ),
              ),
            ),
            Positioned(
              right: P(45),
              top: P(52),
              child: Row(
                children: [
                  Text(
                    '去使用',
                    style: TextStyle(
                      color: _stripText,
                      fontSize: P(42),
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      fontFamily: _font,
                    ),
                  ),
                  SizedBox(width: P(14)),
                  Image.asset(RImg.aliCreditStripArrow,
                      width: P(20), height: P(24), fit: BoxFit.contain),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 黑金支付宝首页 → 我的信用卡
/// 全部尺寸取自 MuMu 实跑原版 1080×2344 截图像素实测；P(v) 把 1080 基准像素换算到当前屏。
class ZfbCreditCardPage extends StatefulWidget {
  const ZfbCreditCardPage({super.key});

  @override
  State<ZfbCreditCardPage> createState() => _ZfbCreditCardPageState();
}

class _ZfbCreditCardPageState extends State<ZfbCreditCardPage> {
  String _amount = '10233.21';
  String _bill1 = '4441.40';
  String _bill2 = '1965.66';
  String _reduce = '6';
  String _payBtn = '去还款';

  Future<String?> _editText(String title, String value) {
    final ctrl = TextEditingController(text: value);
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 22),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111111),
                      fontFamily: _font)),
              const SizedBox(height: 18),
              Container(
                height: 44,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: TextField(
                  controller: ctrl,
                  autofocus: true,
                  style: const TextStyle(
                      fontSize: 16, color: Color(0xFF111111), fontFamily: _font),
                  decoration:
                      const InputDecoration(border: InputBorder.none, isCollapsed: true),
                ),
              ),
              const SizedBox(height: 18),
              Container(height: 0.6, color: const Color(0xFFEEEEEE)),
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: const Center(
                          child: Text('取消',
                              style: TextStyle(
                                  fontSize: 17,
                                  color: Color(0xFF111111),
                                  fontFamily: _font)),
                        ),
                      ),
                    ),
                    Container(
                        width: 0.6, height: 52, color: const Color(0xFFEEEEEE)),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx, ctrl.text.trim()),
                        child: const Center(
                          child: Text('确定',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A4FA8),
                                  fontFamily: _font)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editAndSave(String title, String cur, ValueChanged<String> save) async {
    final v = await _editText(title, cur);
    if (v != null && v.isNotEmpty && mounted) setState(() => save(v));
  }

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
    final extraTop = iosTopExtra(context);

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
            height: P(2545) + extraTop,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: const Color(0xFFEFF3F5)),
                ),
                Positioned.fill(
                  top: extraTop,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    // 原版该页各入口点击统一 toast「模拟页面」
                    onTap: () => showAppToast(context, '模拟页面'),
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
                          amount: _bill1,
                          tag: '国家贴息',
                          date: '10月24日还… | 已过还款日1…',
                          onAmountTap: () => _editAndSave('修改应还金额',
                              _bill1, (v) => _bill1 = v),
                        ),
                        _strip(P),
                        _billCard(
                          P,
                          top: 2033,
                          bank: '中国建设银行(3305)',
                          amount: _bill2,
                          tag: null,
                          date: null,
                          onAmountTap: () => _editAndSave('修改应还金额',
                              _bill2, (v) => _bill2 = v),
                        ),
                      ],
                    ),
                  ),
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
              child: SecureImage.asset(RImg.aliMobilehallBack,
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
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () =>
                _editAndSave('修改应还金额', _amount, (v) => _amount = v),
            child: Text(
              _amount,
              style: TextStyle(
                color: _ink,
                fontSize: P(128),
                height: 1.0,
                fontWeight: FontWeight.w600,
                fontFamily: _numFont,
              ),
            ),
          ),
        ),
        Positioned(
          left: P(804),
          top: P(372),
          width: P(24),
          height: P(36),
          child: SecureImage.asset(RImg.aliCreditChevron,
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
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _editAndSave('修改按钮文案', _payBtn, (v) => _payBtn = v),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(P(57.5)),
              ),
              child: Padding(
                padding: EdgeInsets.only(bottom: P(10)),
                child: Text(
                  _payBtn,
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
          SecureImage.asset(RImg.aliCreditChevron,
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
          child: SecureImage.asset(RImg.aliCreditIconConsume, fit: BoxFit.contain),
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
          child: SecureImage.asset(RImg.aliCreditIconPrivilege, fit: BoxFit.contain),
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
          child: SecureImage.asset(RImg.aliCreditIconLoan, fit: BoxFit.contain),
        ),
        _cardTitle(P, 105, '借款'),
        // 国家贴息 标签（原版宽度略窄，末字被裁切只露一半）
        Positioned(
          left: P(202),
          top: P(43),
          width: P(110),
          height: P(38),
          child: Container(
            clipBehavior: Clip.hardEdge,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(P(8)),
              border: Border.all(color: _purple, width: P(2)),
            ),
            child: Text(
              '国家贴息',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: TextStyle(
                color: _purple,
                fontSize: P(28),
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
            child: SecureImage.asset(RImg.aliCreditLucky, fit: BoxFit.cover),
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
          child: SecureImage.asset(RImg.aliCreditIconRecords, fit: BoxFit.contain),
        ),
        _midLabel(P, 461, '还款记录'),
        // 信用卡积分
        Positioned(
          left: P(704),
          top: P(1127),
          width: P(81),
          height: P(81),
          child: SecureImage.asset(RImg.aliCreditIconPoints, fit: BoxFit.contain),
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
          child: SecureImage.asset(RImg.aliCreditIconMore, fit: BoxFit.contain),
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
    VoidCallback? onAmountTap,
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
                  child: SecureImage.asset(RImg.aliCreditWmCcb, fit: BoxFit.fill),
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
                child: SecureImage.asset(RImg.aliCreditCardMenu, fit: BoxFit.contain),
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
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAmountTap,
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
                    SecureImage.asset(RImg.aliCreditCardArrow,
                        width: P(20), height: P(27), fit: BoxFit.contain),
                  ],
                ),
              ),
              if (tag != null)
                Positioned(
                  left: P(580),
                  top: P(335),
                  width: P(143),
                  height: P(44),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _purple,
                      borderRadius: BorderRadius.circular(P(22)),
                      border: Border.all(color: Colors.white, width: P(2.5)),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: P(31),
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
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _editAndSave('修改减免金额', _reduce, (v) => _reduce = v),
                child: Text(
                  '还款满1800.00元减$_reduce元',
                  style: TextStyle(
                    color: _stripText,
                    fontSize: P(41),
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: _font,
                  ),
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
                  SecureImage.asset(RImg.aliCreditStripArrow,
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

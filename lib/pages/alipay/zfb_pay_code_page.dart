import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_merchant_service_page.dart';
import 'zfb_merchant_transfer_page.dart';
import 'zfb_wealth_parts.dart';
import '../../res/secure_assets.dart';

/// 小支首页 → 收付款。
/// 所有坐标均取自 MuMu 原版 1080×2344 截图与 UI dump。
class ZfbPayCodePage extends StatefulWidget {
  const ZfbPayCodePage({super.key});

  @override
  State<ZfbPayCodePage> createState() => _ZfbPayCodePageState();
}

class _ZfbPayCodePageState extends State<ZfbPayCodePage> {
  static const Color _ink = Color(0xFF1A1A1A);
  static const Color _blue = Color(0xFF1677FF);
  static const String _font = 'SourceHanSans';

  static const List<_PayMethod> _methods = [
    _PayMethod('余额宝', RImg.AliPayCodeMethodYuebao),
    _PayMethod('花呗', RImg.AliPayCodeMethodHuabei),
    _PayMethod('账户余额', RImg.AliPayCodeMethodBalance),
    _PayMethod('花呗分期', RImg.AliPayCodeMethodHuabeiFq),
    _PayMethod('交通银行储蓄卡(6666)', RImg.AliPayCodeMethodComm),
    _PayMethod('工商银行信用卡(8888)', RImg.AliPayCodeMethodIcbc),
  ];

  bool _showCode = false;
  int _methodIndex = 0;
  String _barcodeText = '点击可查看付款码数字';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final u = width / 360;
    final wealthU = width / 1206;
    double P(double v) => v * u / 3;
    // 异形屏安全区高于模拟器状态栏(24dp)时，顶部内容整体下移差额
    final extraTop =
        (MediaQuery.paddingOf(context).top - 24.0).clamp(0.0, 999.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A2C),
        body: Stack(
          children: [
            Positioned.fill(child: ZfbWealthBg(u: wealthU)),
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: double.infinity,
                height: P(2344) + extraTop,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.only(top: extraTop),
                        child: Stack(
                          children: [
                            _navBar(context, P),
                            if (_showCode)
                              ..._shownContent(context, P)
                            else
                              ..._hiddenContent(context, P, wealthU),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Positioned _text(
    double Function(double) P,
    String value,
    double fontSize,
    Color color, {
    required double left,
    required double top,
    FontWeight weight = FontWeight.w400,
    double height = 1.0,
  }) {
    return Positioned(
      left: P(left),
      top: P(top),
      child: Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: P(fontSize),
          height: height,
          fontWeight: weight,
          fontFamily: _font,
        ),
      ),
    );
  }

  // ==================== 顶栏 ====================

  Widget _navBar(BuildContext context, double Function(double) P) {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: P(72),
            width: P(222),
            height: P(122),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Stack(
                children: [
                  Positioned(
                    left: P(39),
                    top: P(28),
                    width: P(45),
                    height: P(65),
                    child: SecureImage.asset(RImg.AliPayCodeBack, fit: BoxFit.fill),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: P(345),
            top: P(94),
            width: P(191),
            height: P(76),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(P(38)),
              ),
            ),
          ),
          _text(P, '收付款', 38, _ink,
              left: 384, top: 111, weight: FontWeight.w500, height: 1.3),
          _text(P, '支付有礼', 38, Colors.white,
              left: 564, top: 117, weight: FontWeight.w500),
          Positioned(
            left: P(536),
            top: P(89),
            width: P(206),
            height: P(88),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
            ),
          ),
          Positioned(
            left: P(966),
            top: P(132),
            child: Row(
              children: List.generate(
                3,
                (i) => Container(
                  margin: EdgeInsets.only(right: i == 2 ? 0 : P(7)),
                  width: P(12),
                  height: P(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: P(925),
            top: P(72),
            width: P(133),
            height: P(122),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showOptions(context, P),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showOptions(
      BuildContext context, double Function(double) P) async {
    final size = MediaQuery.sizeOf(context);
    final selected = await showMenu<bool>(
      context: context,
      useRootNavigator: true,
      elevation: 8,
      color: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      position: RelativeRect.fromLTRB(
        P(453),
        P(94),
        size.width - P(1059),
        size.height - P(439),
      ),
      items: [
        _optionItem(true, '展示付款码', _showCode, P),
        _optionItem(false, '隐藏付款码', !_showCode, P),
      ],
    );
    if (selected != null && mounted) {
      setState(() => _showCode = selected);
    }
  }

  PopupMenuItem<bool> _optionItem(
    bool value,
    String label,
    bool checked,
    double Function(double) P,
  ) {
    return PopupMenuItem<bool>(
      value: value,
      height: P(151),
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: P(537),
        height: P(151),
        child: Stack(
          children: [
            if (checked)
              Positioned(
                left: P(48),
                top: 0,
                bottom: 0,
                width: P(48),
                child: Center(
                  child: Icon(Icons.check,
                      size: P(48), color: const Color(0xFF777777)),
                ),
              ),
            Positioned(
              left: P(194),
              top: 0,
              bottom: 0,
              child: Padding(
                padding: EdgeInsets.only(top: P(9)),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: _ink,
                      fontSize: P(46),
                      height: 1.0,
                      fontFamily: _font,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 隐藏态 ====================

  List<Widget> _hiddenContent(
    BuildContext context,
    double Function(double) P,
    double wealthU,
  ) {
    return [
      Positioned(
        left: P(35),
        top: P(238),
        width: P(1010),
        height: P(931),
        child: SecureImage.asset(RImg.AliPayCodeCover, fit: BoxFit.fill),
      ),
      Positioned(
        left: P(35),
        top: P(1163),
        width: P(1010),
        height: P(288),
        child: Container(color: const Color(0xFF151011)),
      ),
      Positioned(
        left: P(365),
        top: P(1192),
        width: P(56),
        height: P(26),
        child: CustomPaint(painter: _ClosedEyePainter(wealthU)),
      ),
      _text(P, '付款码已隐藏', 45.5, Colors.white,
          left: 442, top: 1185, weight: FontWeight.w500),
      Positioned(
        left: P(170),
        top: P(1279),
        width: P(740),
        height: P(131),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _showCode = true),
          child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.only(top: P(20)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(P(65.5)),
            ),
            child: Text(
              '展示付款码',
              style: TextStyle(
                fontSize: P(44),
                height: 1.0,
                color: const Color(0xFF2B2B2B),
                fontWeight: FontWeight.w500,
                fontFamily: _font,
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: P(70),
        top: P(1451),
        height: P(2),
        child: Container(color: const Color(0xFF312D36)),
      ),
      _hiddenRow(context, P, 0),
      _hiddenRow(context, P, 1),
      _hiddenRow(context, P, 2),
      _hiddenRow(context, P, 3),
      Positioned(
        left: 0,
        top: P(1991),
        width: P(1080),
        height: P(280),
        child: SecureImage.asset(RImg.AliPayCodeHiddenFooter, fit: BoxFit.fill),
      ),
    ];
  }

  Widget _hiddenRow(
      BuildContext context, double Function(double) P, int index) {
    const rows = [
      ['收钱', RImg.AliPayCodeReceive, 1470.0, 65.0, 1505.0, 64.0, 61.0],
      ['碰一下', RImg.AliPayCodeTouch, 1601.0, 61.0, 1643.0, 72.0, 45.0],
      [
        '分期付款码',
        RImg.AliPayCodeInstalment,
        1731.0,
        62.0,
        1769.0,
        70.0,
        54.0
      ],
      ['转账', RImg.AliPayCodeTransfer, 1861.0, 65.0, 1893.0, 63.0, 66.0],
    ];
    final row = rows[index];
    final top = row[2] as double;
    return Positioned(
      left: P(35),
      top: P(top),
      width: P(1010),
      height: P(index == 0 ? 131 : 130),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openAction(context, row[0] as String),
        child: Stack(
          children: [
            if (index < 3)
              Positioned(
                left: P(30),
                right: P(35),
                bottom: 0,
                height: P(1),
                child: Container(color: const Color(0xFF2B2937)),
              ),
            Positioned(
              left: P((row[3] as double) - 35),
              top: P((row[4] as double) - top),
              width: P(row[5] as double),
              height: P(row[6] as double),
              child: SecureImage.asset(row[1] as String, fit: BoxFit.fill),
            ),
            Positioned(
              left: P(128),
              top: P(52),
              child: Text(
                row[0] as String,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: P(45),
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  fontFamily: _font,
                ),
              ),
            ),
            Positioned(
              left: P(938),
              top: P(41),
              width: P(33),
              height: P(49),
              child: SecureImage.asset(RImg.AliPayCodeArrow, fit: BoxFit.fill),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 展示态 ====================

  List<Widget> _shownContent(
      BuildContext context, double Function(double) P) {
    final method = _methods[_methodIndex];
    return [
      Positioned(
        left: P(22),
        top: P(216),
        width: P(1036),
        height: P(1307),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(P(28)),
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: P(1036),
                  height: P(108),
                  child: SecureImage.asset(RImg.AliPayCodeHeader, fit: BoxFit.fill),
                ),
                Positioned(
                  left: P(36),
                  top: P(114),
                  width: P(44),
                  height: P(44),
                  child: SecureImage.asset(RImg.AliPayCodeMerchant, fit: BoxFit.fill),
                ),
                _text(P, '向商家付款', 45, const Color(0xFF616161),
                    left: 124, top: 116, weight: FontWeight.w500),
                Positioned(
                  left: P(67),
                  top: P(216),
                  width: P(902),
                  height: P(213),
                  child: SecureImage.asset(RImg.AliPayCodeBarcode, fit: BoxFit.fill),
                ),
                Positioned(
                  left: P(60),
                  right: P(60),
                  top: P(429),
                  height: P(125),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _editBarcodeText(context, P),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: P(29),
                          child: Text(
                            _barcodeText,
                            maxLines: 1,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFF999999),
                              fontSize: P(34.7),
                              height: 1.0,
                              fontFamily: _font,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: P(313),
                  top: P(554),
                  width: P(410),
                  height: P(410),
                  child: SecureImage.asset(RImg.AliPayCodeQrcode, fit: BoxFit.fill),
                ),
                Positioned(
                  left: P(481),
                  top: P(721),
                  width: P(74),
                  height: P(75),
                  child: SecureImage.asset(RImg.AliPayCodeQrLogo, fit: BoxFit.fill),
                ),
                Positioned(
                  left: 0,
                  top: P(1036),
                  width: P(1036),
                  height: P(144),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _chooseMethod(context, P),
                    child: const SizedBox.expand(),
                  ),
                ),
                Positioned(
                  left: P(33),
                  top: P(1079),
                  width: P(59),
                  height: P(58),
                  child: SecureImage.asset(method.icon, fit: BoxFit.fill),
                ),
                _text(P, method.name, 42, const Color(0xFF333333),
                    left: 124, top: 1068, weight: FontWeight.w500),
                _text(P, '优先使用此付款方式', 31, const Color(0xFF999999),
                    left: 124, top: 1125),
                Positioned(
                  left: P(967),
                  top: P(1084),
                  width: P(36),
                  height: P(47),
                  child: SecureImage.asset(RImg.AliPayCodeMethodArrow,
                      fit: BoxFit.fill),
                ),
                Positioned(
                  left: 0,
                  top: P(1180),
                  width: P(1036),
                  height: P(127),
                  child: Container(color: const Color(0xFFEAF2FA)),
                ),
                Positioned(
                  left: P(28),
                  top: P(1212),
                  width: P(60),
                  height: P(60),
                  child: SecureImage.asset(RImg.AliPayCodePromo, fit: BoxFit.fill),
                ),
                _text(P, '碰一下支付 2元无门槛红包', 35,
                    const Color(0xFF3881AA),
                    left: 118, top: 1232, weight: FontWeight.w500),
                Positioned(
                  left: P(804),
                  top: P(1206),
                  width: P(198),
                  height: P(76),
                  child: Container(
                    alignment: Alignment.center,
                    padding: EdgeInsets.only(top: P(10)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(P(38)),
                    ),
                    child: Text(
                      '立即领取',
                      style: TextStyle(
                        color: const Color(0xFF3881AA),
                        fontSize: P(34),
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
        ),
      ),
      Positioned(
        left: P(22),
        top: P(1542),
        width: P(1036),
        height: P(374),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(P(28)),
          child: Container(
            color: const Color(0xFF404755),
            child: Stack(
              children: [
                _shownRow(context, P, 0),
                _shownRow(context, P, 1),
                _shownRow(context, P, 2),
              ],
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        top: P(1916),
        width: P(1080),
        height: P(322),
        child: SecureImage.asset(RImg.AliPayCodeFooter, fit: BoxFit.fill),
      ),
    ];
  }

  Widget _shownRow(
      BuildContext context, double Function(double) P, int index) {
    const names = ['收钱', '碰一下', '转账'];
    const icons = [
      RImg.AliPayCodeReceive,
      RImg.AliPayCodeTouch,
      RImg.AliPayCodeTransfer,
    ];
    final top = index * 125.0;
    final height = index == 2 ? 124.0 : 125.0;
    return Positioned(
      left: 0,
      top: P(top),
      width: P(1036),
      height: P(height),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openAction(context, names[index]),
        child: Stack(
          children: [
            if (index < 2)
              Positioned(
                left: P(30),
                right: P(30),
                bottom: 0,
                height: P(1),
                child: Container(color: const Color(0xFF555D6C)),
              ),
            Positioned(
              left: P(index == 1 ? 27 : 30),
              top: P(index == 0
                  ? 32
                  : index == 1
                      ? 40
                      : 29),
              width: P(index == 1 ? 71 : index == 0 ? 65 : 63),
              height: P(index == 1 ? 45 : index == 0 ? 61 : 66),
              child: SecureImage.asset(icons[index], fit: BoxFit.fill),
            ),
            Positioned(
              left: P(127),
              top: P(index == 2 ? 48 : 50),
              child: Text(
                names[index],
                style: TextStyle(
                  color: Colors.white,
                  fontSize: P(45),
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  fontFamily: _font,
                ),
              ),
            ),
            if (index == 1) ...[
              Positioned(
                left: P(719),
                top: P(48),
                child: Text(
                  '笔笔有优惠',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: P(39),
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    fontFamily: _font,
                  ),
                ),
              ),
              Positioned(
                left: P(925),
                top: P(55),
                width: P(16),
                height: P(16),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFFF5038),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
            Positioned(
              left: P(963),
              top: P(index == 0
                  ? 38
                  : index == 1
                      ? 38
                      : 37),
              width: P(33),
              height: P(49),
              child: SecureImage.asset(RImg.AliPayCodeArrow, fit: BoxFit.fill),
            ),
          ],
        ),
      ),
    );
  }

  void _openAction(BuildContext context, String label) {
    if (label == '收钱') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbMerchantServicePage()));
    } else if (label == '转账') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbMerchantTransferPage()));
    }
  }

  // ==================== 付款方式 ====================

  Future<void> _chooseMethod(
      BuildContext context, double Function(double) P) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      elevation: 0,
      builder: (sheetContext) {
        final width = MediaQuery.sizeOf(sheetContext).width;
        const rowHeights = [151.0, 151.0, 151.0, 151.0, 152.0, 151.0];
        return ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(P(28))),
          child: Container(
            width: width,
            height: P(1202),
            color: Colors.white,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Column(
                    children: [
                      SizedBox(
                        height: P(163),
                        child: Padding(
                          padding: EdgeInsets.only(top: P(18)),
                          child: Center(
                            child: Text(
                              '选择付款方式',
                              style: TextStyle(
                                color: _ink,
                                fontSize: P(49),
                                height: 1.0,
                                fontWeight: FontWeight.w500,
                                fontFamily: _font,
                              ),
                            ),
                          ),
                        ),
                      ),
                      for (var i = 0; i < _methods.length; i++)
                        SizedBox(
                          height: P(rowHeights[i]),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.pop(sheetContext, i),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: P(47),
                                  top: 0,
                                  bottom: 0,
                                  width: P(66),
                                  child: Center(
                                    child: SecureImage.asset(
                                      _methods[i].icon,
                                      width: P(66),
                                      height: P(66),
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: P(194.5),
                                  top: 0,
                                  bottom: 0,
                                  child: Padding(
                                    padding: EdgeInsets.only(top: P(14)),
                                    child: Center(
                                      child: Text(
                                        _methods[i].name,
                                        style: TextStyle(
                                          color: i == _methodIndex
                                              ? _blue
                                              : _ink,
                                          fontSize: P(46),
                                          height: 1.0,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: _font,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (i == _methodIndex)
                                  Positioned(
                                    right: P(48),
                                    top: 0,
                                    bottom: 0,
                                    width: P(54),
                                    child: Center(
                                      child: Icon(Icons.check,
                                          size: P(54), color: _blue),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      Container(height: P(2), color: const Color(0xFFF0F0F0)),
                      SizedBox(
                        height: P(130),
                        width: double.infinity,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(sheetContext),
                          child: Padding(
                            padding: EdgeInsets.only(top: P(8)),
                            child: Center(
                              child: Text(
                                '取消',
                                style: TextStyle(
                                  color: _blue,
                                  fontSize: P(40),
                                  height: 1.0,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: _font,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selected != null && mounted) {
      setState(() => _methodIndex = selected);
    }
  }

  // ==================== 条码下方文字 ====================

  Future<void> _editBarcodeText(
      BuildContext context, double Function(double) P) async {
    final controller = TextEditingController(text: _barcodeText);
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      useSafeArea: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 8,
          insetPadding: EdgeInsets.symmetric(horizontal: P(153)),
          constraints: BoxConstraints.tightFor(width: P(774), height: P(567)),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(P(28)),
          ),
          child: SizedBox(
            width: P(774),
            height: P(567),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: P(111),
                  child: Text(
                    '修改条码下方文字',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _ink,
                      fontSize: P(54),
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      fontFamily: _font,
                    ),
                  ),
                ),
                Positioned(
                  left: P(95),
                  top: P(231),
                  width: P(584),
                  height: P(126),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F7F7),
                      borderRadius: BorderRadius.circular(P(8)),
                    ),
                  ),
                ),
                Positioned(
                  left: P(137),
                  top: P(262),
                  width: P(425),
                  height: P(68),
                  child: TextField(
                    controller: controller,
                    autofocus: false,
                    maxLines: 1,
                    style: TextStyle(
                      color: _ink,
                      fontSize: P(44),
                      height: 1.2,
                      fontFamily: _font,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Positioned(
                  left: P(569),
                  top: P(269),
                  width: P(68),
                  height: P(54),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: controller.clear,
                    child: Center(
                      child: Icon(Icons.cancel,
                          size: P(54), color: const Color(0xFFB8B8B8)),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: P(431),
                  height: P(1),
                  child: Container(color: const Color(0xFFEAEAEA)),
                ),
                Positioned(
                  left: P(387),
                  top: P(431),
                  bottom: 0,
                  width: P(1),
                  child: Container(color: const Color(0xFFEAEAEA)),
                ),
                _dialogButton(dialogContext, P, '取消', 0, null),
                _dialogButton(dialogContext, P, '确认', 387,
                    () => controller.text),
              ],
            ),
          ),
        );
      },
    );
    if (result != null && mounted) {
      setState(() => _barcodeText = result);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.dispose();
      }
    });
  }

  Widget _dialogButton(
    BuildContext context,
    double Function(double) P,
    String label,
    double left,
    String Function()? result,
  ) {
    return Positioned(
      left: P(left),
      top: P(431),
      width: P(387),
      height: P(136),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context, result?.call()),
        child: Padding(
          padding: EdgeInsets.only(top: P(14)),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: _blue,
                fontSize: P(54),
                height: 1.0,
                fontWeight: FontWeight.w500,
                fontFamily: _font,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PayMethod {
  const _PayMethod(this.name, this.icon);

  final String name;
  final String icon;
}

/// 闭眼（付款码已隐藏）图标。
class _ClosedEyePainter extends CustomPainter {
  const _ClosedEyePainter(this.u);

  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * u
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height * 0.42;
    final path = Path()
      ..moveTo(4 * u, cy - 6 * u)
      ..quadraticBezierTo(cx, cy + 16 * u, size.width - 4 * u, cy - 6 * u);
    canvas.drawPath(path, paint);

    void lash(double x, double y, double dx, double dy) {
      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), paint);
    }

    lash(6 * u, cy - 5 * u, -4 * u, -7 * u);
    lash(cx - 14 * u, cy + 5 * u, -5 * u, 8 * u);
    lash(cx + 14 * u, cy + 5 * u, 5 * u, 8 * u);
    lash(size.width - 6 * u, cy - 5 * u, 4 * u, -7 * u);
  }

  @override
  bool shouldRepaint(_ClosedEyePainter oldDelegate) => oldDelegate.u != u;
}

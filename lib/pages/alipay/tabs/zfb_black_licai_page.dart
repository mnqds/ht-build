import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/app_transitions.dart';
import '../../../widgets/common/wx_edit_dialog.dart';
import '../../../res/motion.dart';
import '../../../widgets/common/ui.dart';
import '../zfb_advisor_edit.dart';
import '../zfb_fund_main_page.dart';
import '../zfb_fund_sub_pages.dart';
import '../zfb_gold_page.dart';
import '../zfb_wealth_service_page.dart';
import '../zfb_yuebao_page.dart';
import '../../../res/secure_assets.dart';

const String _wealthAssetRoot = 'assets/img/xingtu_ali_wealth_';
String _wa(String name) => '$_wealthAssetRoot$name';

/// 千分位金额，存储单位为分。
String fenComma(int fen) {
  final neg = fen < 0;
  final s = (fen.abs() / 100).toStringAsFixed(2);
  final dot = s.indexOf('.');
  final intPart = s.substring(0, dot);
  final buf = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
    buf.write(intPart[i]);
  }
  return '${neg ? '-' : ''}$buf${s.substring(dot)}';
}

String fenTz0(int fen) {
  final a = (fen / 100).truncate();
  final b = fen.remainder(100);
  final digits = b.abs().toString().padLeft(2, '0');
  return '$a.$digits';
}

int? parseFen(String s) {
  final d = double.tryParse(s.replaceAll(',', ''));
  if (d == null || !d.isFinite) return null;
  return (d * 100).truncate();
}

int? parseTz0(String s) => parseFen(s);

/// 理财页财富卡底缘剪辑：顶部圆角 + 底边「左平 → 曲线 → 右平」，
/// 坐标取自原版星图 1080px 截图（卡区宽 1000 / 高 254 物理像素），
/// 全部按占宽/占高比换算，任意分辨率下比例一致。
class _CurvedCardClipper extends CustomClipper<Path> {
  /// 左平直段结束处（占卡宽比），原版 480/1000。
  final double flatLeftFrac;

  /// 曲线结束、右平直段开始处（占卡宽比），原版 660/1000。
  final double curveEndFrac;

  /// 左平直段底边 y（占卡高比），原版 152/254。
  final double bottomLeftFrac;

  /// 顶部圆角半径（占卡宽比），原版 13/1000。
  final double topRadiusFrac;

  const _CurvedCardClipper({
    this.flatLeftFrac = 0.47,
    this.curveEndFrac = 0.585,
    this.bottomLeftFrac = 152 / 254,
    this.topRadiusFrac = 13 / 1000,
  });

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * topRadiusFrac;
    final blX = w * flatLeftFrac;
    final blY = h * bottomLeftFrac;
    final ceX = w * curveEndFrac;
    return Path()
      ..moveTo(r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h)
      ..lineTo(ceX, h)
      // 右底 → 左底的平滑曲线（右低左高，左侧露出白色 tab 条）
      ..cubicTo(
        ceX,
        (h + blY) / 2,
        blX + w * 0.05,
        blY,
        blX,
        blY,
      )
      ..lineTo(0, blY)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();
  }

  @override
  bool shouldReclip(_CurvedCardClipper old) =>
      old.flatLeftFrac != flatLeftFrac ||
      old.curveEndFrac != curveEndFrac ||
      old.bottomLeftFrac != bottomLeftFrac ||
      old.topRadiusFrac != topRadiusFrac;
}

/// 新版星图理财页，所有坐标以原版 1206px 截图为基准。
class ZfbBlackLicaiPage extends StatefulWidget {
  const ZfbBlackLicaiPage({super.key});

  @override
  State<ZfbBlackLicaiPage> createState() => _ZfbBlackLicaiPageState();
}

class _ZfbBlackLicaiPageState extends State<ZfbBlackLicaiPage> {
  static const _hints = ['重仓星图科技的基金', '猪肉产业基金', 'CPO 基金'];
  final _s = ZfbThemeStore.instance;

  bool _expanded = false;
  bool _hidden = false;
  bool _rewardVisible = true;
  bool _chargeEnabled = false;
  bool _advisorVisible = true;
  bool _memberVisible = true;
  double _fontScale = 1.0;
  int _expiryDays = 0;
  String? _editedHint;
  File? _communityImage;

  // 理财页底部各处可编辑文案/数据
  String _hotReview = '突破2900点！或迎反转好时机';
  String? _bigFundName;
  String? _bigFundPct;
  String? _bigFundSub;
  String _watchName = '示例沪深300ETF联接...';
  String _watchPct = '-0.81%';
  String _watchTag = '稳健优选';
  String _watchPeriod = '近6月';
  String? _rankTitle;
  String _rankSubText = '行业均衡TOP';
  String _rank1Text = '1. 精选基金...+89.07%';
  String _rank2Text = '2. 精选基金...+88.69%';
  String? _tipTitle;
  String? _tipSub;
  final List<String> _strategyTitles = ['配底仓', '抓机会', '诊持仓', '盘友圈'];
  final List<String> _strategySubs = ['追求稳健', '看行情机会', '看理财建议', '小理蚁聊聊'];

  Future<void> _editText(
      String title, String cur, ValueChanged<String> save) async {
    final v = await zfbEditTextDialog(context, title, cur);
    if (v != null && v.isNotEmpty && mounted) setState(() => save(v));
  }

  String get _hintText {
    final edited = _editedHint;
    if (edited != null) return edited;
    return switch (_s.blackLevel) {
      1 || 6 => _hints[2],
      0 || 3 || 5 => _hints[1],
      _ => _hints[0],
    };
  }

  bool get _isDark => _s.blackLevel >= 5;

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final statusTop = MediaQuery.paddingOf(context).top;
    return MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(_fontScale)),
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamily: 'SourceHanSans',
          decoration: TextDecoration.none,
        ),
        child: AnnotatedRegion(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                _isDark ? Brightness.light : Brightness.dark,
            statusBarBrightness: _isDark ? Brightness.dark : Brightness.light,
          ),
          child: ListenableBuilder(
            listenable: _s,
            builder: (context, _) {
              final lv = _s.blackLevel;
              final headerColors = switch (lv) {
                4 => const [
                    Color(0xFF0B6BFE),
                    Color(0xFF0E70FC),
                    Color(0xFF157BFB),
                    Color(0xFF157BFB),
                  ],
                2 => const [
                    Color(0xFFCEE8FC),
                    Color(0xFFD0E9FD),
                    Color(0xFFD3EAFC),
                    Color(0xFFD3EAFC),
                  ],
                5 => const [
                    Color(0xFF13285D),
                    Color(0xFF13285B),
                    Color(0xFF122656),
                    Color(0xFF122656),
                  ],
                6 => const [
                    Color(0xFF09092A),
                    Color(0xFF09092A),
                    Color(0xFF090929),
                    Color(0xFF090929),
                  ],
                _ => const [
                    Color(0xFFF7DEC1),
                    Color(0xFFF8DFC3),
                    Color(0xFFF7E0C5),
                    Color(0xFFF8E0C5),
                  ],
              };
              return Container(
                color: lv >= 5
                    ? const Color(0xFFFBFBFD)
                    : (lv == 4
                        ? const Color(0xFFEFF1F6)
                        : const Color(0xFFF0F3F8)),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: headerColors,
                            stops: const [0, 0.42, 0.82, 1],
                          ),
                        ),
                        child: Column(
                          children: [
                            SizedBox(height: statusTop),
                            _searchBar(u),
                            _assetSummary(u),
                            _expandableAssets(u),
                            if (_memberVisible && lv != 4) _memberCard(u),
                          ],
                        ),
                      ),
                      _lowerContent(u),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _searchBar(double u) {
    final lv = _s.blackLevel;
    if (lv == 6) return _s2SearchBar(u);
    if (lv == 4) return _blueSearchBar(u);
    final showHot = lv == 0 || lv == 1 || lv == 3 || lv == 5;
    // 本方法坐标直接取自原版 1080px 截图（d 换算为 1206 基准设计单位）。
    double d(double px) => px * (1206 / 1080) * u;
    return SizedBox(
      height: d(127),
      child: Stack(
        children: [
          Positioned(
            left: d(35),
            top: d(32),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: SecureImage.asset(_wa('assistant2.png'),
                  width: d(89), height: d(98)),
            ),
          ),
          Positioned(
            left: d(158),
            right: d(148),
            top: d(34),
            height: d(94),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final v = await zfbEditTextDialog(context, '修改搜索文字', _hintText);
                if (v != null && v.isNotEmpty && mounted)
                  setState(() => _editedHint = v);
              },
              child: Container(
                padding: EdgeInsets.only(left: d(38), right: d(26)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(d(49)),
                ),
                child: Row(
                  children: [
                    ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                          Color(0xFF9B9B9B), BlendMode.srcIn),
                      child: SecureImage.asset(_wa('search-original.png'),
                          width: d(46), height: d(46)),
                    ),
                    SizedBox(width: d(18)),
                    Expanded(
                      child: Align(
                        alignment: const Alignment(-1.0, 0.25),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.35),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
                          child: Row(
                            key: ValueKey(_hintText),
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Text(
                                  _hintText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: d(49),
                                      height: 1.0,
                                      color: const Color(0xFF1F1F1F)),
                                ),
                              ),
                              if (showHot)
                                Padding(
                                  padding:
                                      EdgeInsets.only(left: d(8), top: d(4)),
                                  child: Text('热',
                                      style: TextStyle(
                                          fontSize: d(30),
                                          height: 1.0,
                                          color: const Color(0xFFFF3B30))),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                        width: d(1.6),
                        height: d(62),
                        color: const Color(0xFFCFC5BA)),
                    SizedBox(width: d(28)),
                    Text('搜索',
                        style: TextStyle(
                            fontSize: d(52),
                            height: 1.0,
                            color: const Color(0xFF9C9288))),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: d(lv == 5 ? 38 : 37),
            top: d(lv == 5 ? 54 : 55),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showWalletSettings,
              child: lv == 5
                  ? SecureImage.asset(_wa('wallet-s1-gold.png'),
                      width: d(44), height: d(53))
                  : _WalletYenIcon(size: d(45), color: _searchIconColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueSearchBar(double u) {
    double d(double px) => px * (1206 / 1080) * u;
    return SizedBox(
      height: d(127),
      child: Stack(
        children: [
          Positioned(
            left: d(35),
            top: d(32),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: SecureImage.asset(_wa('fb-assistant-v3.png'),
                  width: d(89), height: d(98)),
            ),
          ),
          Positioned(
            left: d(158),
            top: d(17),
            width: d(555),
            height: d(85),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(d(12)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: d(2),
                    top: d(20),
                    width: d(52),
                    height: d(56),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F0),
                        borderRadius: BorderRadius.circular(d(8)),
                      ),
                      child: Text('热',
                          style: TextStyle(
                              fontSize: d(30),
                              height: 1.0,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFF3B30))),
                    ),
                  ),
                  Positioned(
                    left: d(68),
                    right: d(14),
                    top: 0,
                    bottom: 0,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: Offset(0, d(6)),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          layoutBuilder: (currentChild, previousChildren) =>
                              Stack(
                            alignment: Alignment.centerLeft,
                            children: <Widget>[
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          ),
                          child: Text(
                            _hintText,
                            key: ValueKey(_hintText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: d(38),
                                height: 1.0,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1F1F1F)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: d(135),
            top: d(46),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: SecureImage.asset(_wa('fb-search.png'),
                  width: d(64), height: d(64)),
            ),
          ),
          Positioned(
            right: d(38),
            top: d(28),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showWalletSettings,
              child: SecureImage.asset(_wa('fb-wallet.png'),
                  width: d(74), height: d(74)),
            ),
          ),
        ],
      ),
    );
  }

  Color get _searchIconColor => switch (_s.blackLevel) {
        4 => Colors.white,
        5 || 6 => const Color(0xFFEED9BC),
        2 => const Color(0xFF2B3A50),
        _ => const Color(0xFF2E2E2E),
      };

  Widget _assetSummary(double u) {
    if (_s.blackLevel == 6) return _s2AssetSummary(u);
    final lv = _s.blackLevel;
    // 坐标取自原版 1080px 截图。
    double d(double px) => px * (1206 / 1080) * u;
    final label = switch (lv) {
      4 => const Color(0xFFE4F0FF),
      2 => const Color(0xFF45566F),
      5 => const Color(0xFFD7C4AF),
      6 => const Color(0xFFC9B7A6),
      _ => const Color(0xFF6E645C),
    };
    final value = switch (lv) {
      4 => Colors.white,
      2 => const Color(0xFF263449),
      5 => const Color(0xFFF4D7B4),
      6 => const Color(0xFFF4D7B4),
      _ => const Color(0xFF2E3035),
    };
    final capsule = switch (lv) {
      4 => Colors.white.withValues(alpha: 0.22),
      2 => Colors.white.withValues(alpha: 0.92),
      5 || 6 => Colors.white.withValues(alpha: 0.14),
      _ => Colors.white.withValues(alpha: 0.92),
    };
    final total = _s.blackMoneyTotalText.isEmpty
        ? fenComma(_s.blackMoneyTotal)
        : _s.blackMoneyTotalText;
    return SizedBox(
      height: d(265),
      child: Stack(
        children: [
          if (lv == 1)
            Positioned(
              left: d(612),
              top: d(18),
              child: Container(
                height: d(44),
                padding: EdgeInsets.symmetric(horizontal: d(16)),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4333C),
                  borderRadius: BorderRadius.circular(d(8)),
                ),
                child: Text('今日部分更新',
                    style: TextStyle(
                        fontSize: d(27), height: 1.0, color: Colors.white)),
              ),
            ),
          Positioned(
            left: d(28),
            top: d(56),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showTotalActions,
                  child: Text(lv == 4 ? '总资产（元）' : '总资产(元)',
                      style: TextStyle(fontSize: d(37), color: label)),
                ),
                SizedBox(width: d(16)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _hidden = !_hidden),
                  child: SizedBox(
                    width: d(56),
                    height: d(56),
                    child: Center(
                      child: _HeaderEyeIcon(
                          width: d(50),
                          off: _hidden,
                          dark: _isDark,
                          blue: lv == 4),
                    ),
                  ),
                ),
                SizedBox(width: d(lv == 5 ? 34 : 20)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showLevelMenu(),
                  child: Container(
                    height: d(lv == 5 ? 44 : 58),
                    padding: EdgeInsets.only(
                        left: d(lv == 5 ? 22 : 20),
                        right: d(lv == 5 ? 18 : 22)),
                    decoration: BoxDecoration(
                      color: capsule,
                      borderRadius: BorderRadius.circular(d(30)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (lv == 5)
                          SecureImage.asset(_wa('shield.png'),
                              width: d(40), height: d(40))
                        else
                          _HeaderShieldIcon(
                              size: d(lv == 4 ? 30 : 36),
                              dark: _isDark,
                              blue: lv == 4),
                        SizedBox(width: d(8)),
                        Text('免费升级保障',
                            style: TextStyle(
                                fontSize: d(lv == 5
                                    ? 26
                                    : (lv == 4 ? 26 : 31)),
                                color: _isDark
                                    ? label
                                    : (lv == 4
                                        ? Colors.white
                                        : const Color(0xFF453D37)))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: d(632),
            top: d(60),
            width: d(170),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '自定义昨日收益',
                value: _s.blackEarn,
                onSaved: (v) => _s.setBlackLicai(earn: v),
              ),
              child: Center(
                child: Text('昨日收益',
                    style: TextStyle(fontSize: d(40), color: label)),
              ),
            ),
          ),
          Positioned(
            left: d(870),
            top: d(60),
            width: d(190),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editFamily,
              child: Center(
                child: Text('家庭保障',
                    style: TextStyle(fontSize: d(40), color: label)),
              ),
            ),
          ),
          Positioned(
            left: d(760),
            top: d(52),
            child: Container(
                width: d(1.6),
                height: d(160),
                color: label.withValues(alpha: 0.28)),
          ),
          Positioned(
            left: d(lv == 4 ? 45 : (lv == 5 ? 33 : 30)),
            top: d(lv == 4 ? 103 : 119.5),
            width: d(500),
            height: d(100),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showTotalActions,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _hidden ? '****' : total,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: (_hidden ? d(62) : d(lv == 4 ? 84 : 75.5)),
                    height: 1.1,
                    color: value,
                    fontFamily: 'AlipayNumber',
                    fontWeight: FontWeight.w500,
                    letterSpacing: _hidden ? d(14) : (lv == 4 ? d(3) : 0),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: d(lv == 4 ? 616 : 560),
            width: d(245),
            top: d(lv == 4 ? 105 : 130),
            height: d(96),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '自定义昨日收益',
                value: _s.blackEarn,
                onSaved: (v) => _s.setBlackLicai(earn: v),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _hidden
                        ? '****'
                        : '${_s.blackEarn >= 0 ? '+' : ''}${fenTz0(_s.blackEarn)}',
                    style: TextStyle(
                      fontSize: (_hidden ? d(62) : d(74)),
                      height: 1.05,
                      color: value,
                      fontFamily: 'AlipayNumber',
                      letterSpacing: _hidden ? d(10) : 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: d(lv == 4 ? 915 : 908),
            width: d(138),
            top: d(lv == 4 ? 105 : 130),
            height: d(96),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editFamily,
              child: Center(
                child: _hidden
                    ? Text('****',
                        style: TextStyle(
                            fontSize: d(70), color: value, letterSpacing: d(8)))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${_s.blackFamilyNum}',
                            style: TextStyle(
                                fontSize: d(74),
                                height: 1.05,
                                color: value,
                                fontFamily: 'AlipayNumber'),
                          ),
                          SizedBox(width: d(6)),
                          Text('份',
                              style: TextStyle(fontSize: d(32), color: value)),
                        ],
                      ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: d(223),
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Container(
                  width: d(160),
                  height: d(48),
                  alignment: Alignment.center,
                  child: lv >= 4
                      ? AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 220),
                          child: Icon(Icons.expand_more,
                              size: d(50), color: label),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _expandableAssets(double u) {
    final s2 = _s.blackLevel == 6;
    final label = _isDark ? const Color(0xFFEBD5BD) : const Color(0xFF3F3530);
    final value = _isDark ? const Color(0xFFB8A999) : const Color(0xFF81766F);
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: (_expanded ? (s2 ? 863 : 954) : 0) * u,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            if (_expanded) ...[
              _assetRow(
                u,
                s2 ? -14 : 12,
                _MoneyCellData(
                    '余额',
                    fenComma(_s.blackBalance),
                    () => _editNumber(
                        title: '自定义余额',
                        value: _s.blackBalance,
                        onSaved: (v) => _s.setBlackLicai(balance: v))),
                _MoneyCellData(
                    '余额宝',
                    fenComma(_s.blackYueBao),
                    () => _editNumber(
                        title: '自定义余额宝',
                        value: _s.blackYueBao,
                        onSaved: (v) => _s.setBlackLicai(yueBao: v))),
                label,
                value,
              ),
              _assetRow(
                u,
                s2 ? 88 : 114,
                _MoneyCellData(
                  '定期',
                  fenComma(_s.blackDingQi),
                  () => _editNumber(
                      title: '自定义定期',
                      value: _s.blackDingQi,
                      onSaved: (v) => _s.setBlackLicai(dingQi: v)),
                  earn: fenTz0(_s.blackDingQiEarn),
                  onEarnTap: () => _editNumber(
                      title: '自定义定期收益',
                      value: _s.blackDingQiEarn,
                      onSaved: (v) => _s.setBlackLicai(dingQiEarn: v)),
                ),
                _MoneyCellData(
                  '基金',
                  fenComma(_s.blackFund),
                  () => _editNumber(
                      title: '自定义基金',
                      value: _s.blackFund,
                      onSaved: (v) => _s.setBlackLicai(fund: v)),
                  earn: fenTz0(_s.blackFundEarn),
                  onEarnTap: () => _editNumber(
                      title: '自定义基金收益',
                      value: _s.blackFundEarn,
                      onSaved: (v) => _s.setBlackLicai(fundEarn: v)),
                ),
                label,
                value,
              ),
              _assetRow(
                u,
                s2 ? 189 : 215,
                _MoneyCellData(
                  '黄金',
                  fenComma(_s.blackGold),
                  () => _editNumber(
                      title: '自定义黄金',
                      value: _s.blackGold,
                      onSaved: (v) => _s.setBlackLicai(gold: v)),
                  earn: '+${fenTz0(_s.blackGoldEarn)}',
                  onEarnTap: () => _editNumber(
                      title: '自定义黄金收益',
                      value: _s.blackGoldEarn,
                      onSaved: (v) => _s.setBlackLicai(goldEarn: v)),
                ),
                _MoneyCellData(
                  '帮你投',
                  fenComma(_s.blackBangNiTou),
                  () => _editNumber(
                      title: '自定义帮你投',
                      value: _s.blackBangNiTou,
                      onSaved: (v) => _s.setBlackLicai(bangNiTou: v)),
                  earn: '+${fenTz0(_s.blackBangNiTouEarn)}',
                  onEarnTap: () => _editNumber(
                      title: '自定义帮你投收益',
                      value: _s.blackBangNiTouEarn,
                      onSaved: (v) => _s.setBlackLicai(bangNiTouEarn: v)),
                ),
                label,
                value,
              ),
              if (!s2)
                Positioned(
                  left: 13 * u,
                  right: 13 * u,
                  top: 316 * u,
                  height: 87 * u,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '模拟页面'),
                    child: Row(
                      children: [
                        SizedBox(width: 22 * u),
                        Text('更多资产服务',
                            style: TextStyle(fontSize: 37 * u, color: label)),
                        SizedBox(width: 24 * u),
                        Text('去看看',
                            style: TextStyle(fontSize: 35 * u, color: value)),
                      ],
                    ),
                  ),
                ),
              _sectionLabel(u, s2 ? 305 : 425, '我的保障资产', value),
              Positioned(
                left: 13 * u,
                right: 13 * u,
                top: (s2 ? 389 : 509) * u,
                height: 106 * u,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _editFamily,
                  child: Row(
                    children: [
                      SizedBox(width: 22 * u),
                      Text('保险',
                          style: TextStyle(fontSize: 38 * u, color: label)),
                      SizedBox(width: 24 * u),
                      Text('${_s.blackFamilyNum}份保单保障中',
                          style: TextStyle(fontSize: 35 * u, color: value)),
                    ],
                  ),
                ),
              ),
              _sectionLabel(u, s2 ? 517 : 637, '我的额度', value),
              _creditRow(
                  u,
                  s2 ? 601 : 721,
                  '花呗',
                  '可用${fenComma(_s.blackHuaBei)}',
                  '借呗',
                  '可借${_credit(_s.blackJieBei)}',
                  label,
                  value,
                  () => _editNumber(
                      title: '自定义花呗',
                      value: _s.blackHuaBei,
                      onSaved: (v) => _s.setBlackLicai(huaBei: v)),
                  () => _editNumber(
                      title: '自定义借呗',
                      value: _s.blackJieBei,
                      onSaved: (v) => _s.setBlackLicai(jieBei: v))),
              _creditRow(
                  u,
                  s2 ? 703 : 823,
                  '备用金',
                  '可用${_credit(_s.blackBeiYongJin)}',
                  '网商贷',
                  '更新额度',
                  label,
                  value,
                  () => _editNumber(
                      title: '自定义备用金',
                      value: _s.blackBeiYongJin,
                      onSaved: (v) => _s.setBlackLicai(beiYongJin: v)),
                  () => showAppToast(context, '模拟页面')),
            ],
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 30 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Center(
                  child: AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: SvgPicture.asset(
                      _wa('fortune-collapse-down.svg'),
                      bundle: SecureAssets.bundle,
                      width: 34 * u,
                      height: 18 * u,
                      colorFilter: ColorFilter.mode(
                        _isDark
                            ? const Color(0xFFD5B894)
                            : const Color(0xFF9A897D),
                        BlendMode.srcIn,
                      ),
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

  Widget _sectionLabel(double u, double top, String text, Color color) {
    return Positioned(
      left: 35 * u,
      top: top * u,
      height: 63 * u,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: TextStyle(fontSize: 36 * u, color: color)),
      ),
    );
  }

  Widget _assetRow(double u, double top, _MoneyCellData left,
      _MoneyCellData right, Color label, Color value) {
    return Positioned(
      left: 13 * u,
      right: 13 * u,
      top: top * u,
      height: 102 * u,
      child: Row(
        children: [
          Expanded(child: _moneyCell(u, left, label, value)),
          Expanded(child: _moneyCell(u, right, label, value)),
        ],
      ),
    );
  }

  Widget _moneyCell(double u, _MoneyCellData data, Color label, Color value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 22 * u),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: data.onTap,
            child: Row(
              children: [
                Text(data.label,
                    style: TextStyle(fontSize: 38 * u, color: label)),
                SizedBox(width: 20 * u),
                Text(data.value,
                    style: TextStyle(fontSize: 35 * u, color: value)),
              ],
            ),
          ),
          if (data.earn != null) ...[
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: data.onEarnTap,
              child: Text(data.earn!,
                  style: TextStyle(fontSize: 38 * u, color: label)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _creditRow(
    double u,
    double top,
    String leftLabel,
    String leftValue,
    String rightLabel,
    String rightValue,
    Color label,
    Color value,
    VoidCallback onLeft,
    VoidCallback onRight,
  ) {
    Widget cell(String name, String amount, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 22 * u),
              child: Row(
                children: [
                  Text(name, style: TextStyle(fontSize: 38 * u, color: label)),
                  SizedBox(width: 22 * u),
                  Flexible(
                      child: Text(amount,
                          maxLines: 1,
                          style: TextStyle(fontSize: 35 * u, color: value))),
                ],
              ),
            ),
          ),
        );
    return Positioned(
      left: 13 * u,
      right: 13 * u,
      top: top * u,
      height: 102 * u,
      child: Row(children: [
        cell(leftLabel, leftValue, onLeft),
        cell(rightLabel, rightValue, onRight)
      ]),
    );
  }

  String _credit(int fen) {
    final s = fenComma(fen);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  Widget _memberCard(double u) {
    final lv = _s.blackLevel;
    double d(double px) => px * (1206 / 1080) * u;
    final dark = lv >= 5;
    final cream = dark ? const Color(0xFFE2CBA8) : const Color(0xFFFBF0DC);
    final cardH = switch (lv) {
      5 => d(213),
      6 => 297.0 * u,
      _ => d(183),
    };
    final badgeText = switch (lv) {
      1 => 'V1先享版',
      2 => 'V2',
      3 => 'V3',
      5 => 'S1',
      6 => 'S2',
      _ => 'V1',
    };
    final lightBox = switch (lv) {
      2 => const Color(0xFFD7DFF4),
      3 => const Color(0xFFE8C66D),
      _ => const Color(0xFFE3BB8F),
    };
    final cardColors = switch (lv) {
      2 => const [
          Color(0xFF272F6A),
          Color(0xFF38427F),
          Color(0xFF4C5799),
          Color(0xFF6470AB),
          Color(0xFF828CBD)
        ],
      3 => const [
          Color(0xFFB27D2C),
          Color(0xFFBE8B36),
          Color(0xFFD0A044),
          Color(0xFFE5BD5C),
          Color(0xFFF2D57B)
        ],
      5 => const [
          Color(0xFF060608),
          Color(0xFF0E0F14),
          Color(0xFF181920),
          Color(0xFF24252E)
        ],
      6 => const [
          Color(0xFF1A1918),
          Color(0xFF060607),
          Color(0xFF0A0A0C),
          Color(0xFF232325)
        ],
      _ => const [
          Color(0xFF8E4F22),
          Color(0xFFA46130),
          Color(0xFFBF8348),
          Color(0xFFD7A568),
          Color(0xFFDFB478)
        ],
    };
    final cardStops = cardColors.length == 5
        ? const [0.0, 0.26, 0.5, 0.74, 1.0]
        : const [0.0, 0.34, 0.66, 1.0];
    final expiry = _expiryDays > 0 ? _expiryDays : (lv == 1 ? 23 : 14);
    final card = Container(
      height: cardH,
      decoration: BoxDecoration(
        // 原版 S1 卡为四角 20px 圆角矩形 + 整圈浅金描边（实测 #EEE3C5，2px）。
        borderRadius: lv == 5
            ? BorderRadius.circular(d(20))
            : BorderRadius.vertical(
                top: Radius.circular((lv == 6 ? 38 : 16) * (1206 / 1080) * u)),
        border: lv == 6
            ? Border.all(color: const Color(0xFF8F7A55), width: 1.2 * u)
            : (lv == 5
                ? Border.all(color: const Color(0xFFEEE3C5), width: d(2))
                : null),
        image: lv == 6
            ? DecorationImage(
                image: SecureAssetImage(_wa('s2-reflection.png')),
                fit: BoxFit.cover,
              )
            : (lv == 5
                // 原版卡面切图：冷黑对角渐变 + 右上细斜纹，直接复用它保证像素一致。
                ? DecorationImage(
                    image: SecureAssetImage(_wa('card-bg.jpg')),
                    fit: BoxFit.cover,
                    alignment: Alignment.topLeft,
                  )
                : (lv >= 0 && lv <= 3
                    // 原版 V1先享/V1/V2/V3 磨砂颗粒卡面（按参考截图裁切修补出的干净卡底，已带颗粒）。
                    ? DecorationImage(
                        image: SecureAssetImage(_wa(lv == 0 ? 'v1-card.jpg' : 'v$lv-card.jpg')),
                        fit: BoxFit.fill,
                        alignment: Alignment.center,
                      )
                    : null)),
        gradient: lv <= 3 || lv >= 5
            ? null
            : LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: cardColors,
                stops: cardStops,
              ),
      ),
      child: ClipRRect(
        borderRadius: lv == 5
            ? BorderRadius.circular(d(20))
            : BorderRadius.vertical(
                top: Radius.circular((lv == 6 ? 38 : 16) * (1206 / 1080) * u)),
        child: Stack(
          children: [
            // 原版 S1 卡面下半部比切图更暗（实测 y650 #121317 vs 切图 #232429），
            // 叠一层向下加深的黑罩把它压回原版亮度曲线。
            if (lv == 5)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.5),
                      ],
                      stops: const [0.35, 1.0],
                    ),
                  ),
                ),
              ),
            // 磨砂颗粒：V1/V2/V3 卡底已自带颗粒纹理，不再叠加噪点。
            if (lv >= 5)
              Positioned.fill(
                child: Opacity(
                  opacity: lv == 6 ? 0.03 : (dark ? 0.08 : 0.06),
                  child: SecureImage.asset(
                    _wa('card-noise.png'),
                    repeat: ImageRepeat.repeat,
                    fit: BoxFit.none,
                    scale: 1,
                  ),
                ),
              ),
            // 玻璃高光：按原版采样分解为三层 ——
            // 1) 全宽顶部微亮带（整条顶边 +10，向下约 33px 衰减）；
            // 2) 左上角矩形强光斑（约 80×28，+50，右/下边缘软过渡）；
            // 3) 55% 宽度处窄反光条（约 x570-640，+31，向下 26px 衰减）。
            // 仅作用于普通蓝色主题（V1先享/V1/V2/V3 卡底已含原版高光纹理）。
            if (lv == 4)
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFFFFF2DF).withValues(alpha: 0.09),
                                const Color(0xFFFFF2DF).withValues(alpha: 0.09),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.0, 0.18],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        width: d(80),
                        height: d(28),
                        child: ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (rect) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white,
                                Colors.white,
                                Colors.transparent
                              ],
                              stops: [0.0, 0.75, 1.0],
                            ).createShader(rect),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                // 楔形斜渐变：下边界实测为直线 y + 0.3x = 27
                                //（x60 亮到 y21、x90 到 y9、x120 到 y1），
                                // 故 alpha 沿法向 (0.3,1) 衰减。
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: const Alignment(-0.79, 1.0),
                                  colors: [
                                    const Color(0xFFFFEFD6).withValues(alpha: 0.30),
                                    const Color(0xFFFFEFD6).withValues(alpha: 0.30),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.88, 0.96],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: d(505),
                        top: 0,
                        width: d(120),
                        height: d(26),
                        child: ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (rect) => const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white,
                                Colors.white,
                                Colors.transparent
                              ],
                              stops: [0.0, 0.55, 1.0],
                            ).createShader(rect),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Colors.transparent,
                                    const Color(0xFFFFEFD6).withValues(alpha: 0.27),
                                    const Color(0xFFFFEFD6).withValues(alpha: 0.27),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.16, 0.78, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              left: (lv == 6 ? 22 * u : (lv >= 5 ? 20 * u : 22 * u)),
              top: (lv == 6 ? 32 * u : (lv == 5 ? 20 * u : d(26))),
              height: (lv == 6 ? 56 * u : (lv >= 5 ? 40 * u : 61 * u)),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showLevelMenu,
                child: lv >= 5
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: lv == 6 ? 56 * u : 40 * u,
                            padding: EdgeInsets.symmetric(
                                horizontal: lv == 6 ? 8 * u : 7 * u),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: lv == 6
                                  ? const Color(0xFF141416)
                                  : const Color(0xFF111214),
                              border: Border.all(
                                  color: lv == 6
                                      ? const Color(0xFFB7A47E)
                                      : const Color(0xFFC9B78F),
                                  width: 1.0 * u),
                              borderRadius: BorderRadius.horizontal(
                                  left: Radius.circular(5 * u)),
                            ),
                            child: Text('财富黑耀卡',
                                style: TextStyle(
                                    fontSize: (lv == 6 ? 30 : 24) * u,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: 'SourceHanSans',
                                    color: const Color(0xFFE9CEA2),
                                    letterSpacing: lv == 6 ? 0 : 0.5 * u)),
                          ),
                          Container(
                            height: lv == 6 ? 56 * u : 40 * u,
                            width: lv == 6 ? 78 * u : 47 * u,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: lv == 6
                                    ? const [
                                        Color(0xFFFFFFFF),
                                        Color(0xFFC9C9CE)
                                      ]
                                    : const [
                                        Color(0xFFF7F7F7),
                                        Color(0xFF9C9CA0)
                                      ],
                              ),
                              borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(5 * u)),
                            ),
                            child: Text(badgeText,
                                style: TextStyle(
                                    fontSize: (lv == 6 ? 36 : 27) * u,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'SourceHanSans',
                                    color: const Color(0xFF26262A))),
                          ),
                        ],
                      )
                    // 原版 V1/V1先享/V2/V3：深灰(150×55px)「财富黑卡」+ 浅色等级块
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(10 * u),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 167 * u,
                              height: 61 * u,
                              alignment: Alignment.center,
                              color: const Color(0xFF252A31),
                              child: Text('财富黑卡',
                                  style: TextStyle(
                                      fontSize: 33 * u,
                                      height: 1.0,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'SourceHanSans',
                                      color: Colors.white)),
                            ),
                            Container(
                              width: (lv == 1 ? 156 : 67) * u,
                              height: 61 * u,
                              alignment: Alignment.center,
                              color: lightBox,
                              child: Text(badgeText,
                                  style: TextStyle(
                                      fontSize: 33 * u,
                                      height: 1.0,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: 'SourceHanSans',
                                      color: const Color(0xFF1F1B16))),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            if (lv == 1 || lv == 3)
              Positioned(
                left: d(30),
                top: d(103),
                child: Text('$expiry天后过期',
                    style: TextStyle(
                        fontSize: d(30),
                        height: 1.0,
                        color: lv == 3
                            ? const Color(0xFFFDF3DC)
                            : const Color(0xFFFFF6EA))),
              ),
            if (lv == 6)
              Positioned(
                left: 0,
                right: 0,
                top: 79 * u,
                child: Column(
                  children: [
                    Text('黑 耀 ✤ 挚 友',
                        style: TextStyle(
                            fontSize: 44 * u,
                            height: 1.0,
                            letterSpacing: 10 * u,
                            color: const Color(0xFFE7D3B4))),
                    SizedBox(height: 30 * u),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editName,
                      child: Text(_s.blackLicaiName,
                          style: TextStyle(
                              fontSize: 80 * u,
                              height: 1.0,
                              fontFamily: 'Sacramento',
                              color: const Color(0xFFEADBC2))),
                    ),
                  ],
                ),
              ),
            if (lv == 6)
              Positioned(
                right: 90 * u,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: null,
                  child: Center(
                    child: Text('›',
                        style: TextStyle(
                            fontSize: 84 * u, color: const Color(0xFFCFB489))),
                  ),
                ),
              ),
            if (lv != 6)
              Positioned(
                right: lv == 5 ? d(14) : d(39),
                top: lv == 5 ? d(24) : 0,
                bottom: lv == 5 ? null : 0,
                child: Transform.translate(
                  // 实测原版持卡人行比卡片垂直中心低约 11px。
                  offset: Offset(0, lv == 5 ? 0 : d(11)),
                  child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _editName,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Transform.translate(
                        offset: Offset(0, d(8)),
                        child: lv == 5
                            ? Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: d(10), vertical: d(3)),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF85827E),
                                  borderRadius: BorderRadius.circular(d(8)),
                                ),
                                child: Text('持卡人',
                                    style: TextStyle(
                                        fontSize: d(30),
                                        height: 1.0,
                                        color: const Color(0xFF111111))),
                              )
                            : Text('持卡人',
                                style: TextStyle(
                                    fontSize: d(36),
                                    height: 1.0,
                                    color:
                                        Colors.white.withValues(alpha: 0.9))),
                      ),
                      SizedBox(width: d(8)),
                      Transform.translate(
                        offset: Offset(0, d(2)),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                              maxWidth: lv == 5 ? d(300) : d(360)),
                          child: Text(
                            _s.blackLicaiName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: lv == 5 ? d(52) : d(64),
                                height: 1.0,
                                color: lv == 5
                                    ? const Color(0xFFE9CBB3)
                                    : const Color(0xFFFFFBF2),
                                fontFamily: 'Sacramento',
                                shadows: [
                                  Shadow(
                                      color: lv == 5
                                          ? const Color(0xFFE9CBB3)
                                              .withValues(alpha: 0.5)
                                          : Colors.white
                                              .withValues(alpha: 0.45),
                                      blurRadius: 2 * u),
                                ]),
                          ),
                        ),
                      ),
                      SizedBox(width: d(12)),
                      Opacity(
                        opacity: lv == 5 ? 0 : 1,
                        child: Text('›',
                            style: TextStyle(fontSize: d(44), color: cream)),
                      ),
                    ],
                  ),
                ),
                ),
              ),
          ],
        ),
      ),
    );
    if (lv == 5) {
      // 原版 S1 实测（1080px 屏，卡顶 y=464）：
      // 卡片 x=12..1068，右下四角 20px 圆角 + 整圈 2px 浅金描边；
      // 左下 tab 容器 x=0..509，顶 y=585（卡内 121），左上圆角 45 / 右上圆角 28；
      // 「市场」为纯白高亮块 x=0..264，「服务」为浅灰底 x=264..509；
      // 「尊享礼遇250000元/年 ›」印在卡片深色区（白块右侧）。
      final tabTop = d(121);
      final tabH = cardH - tabTop;
      return SizedBox(
        height: cardH,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 1) 深色卡：完整圆角矩形（金边 + 原版卡面切图）
            Positioned(
              left: d(12),
              right: d(12),
              top: 0,
              height: cardH,
              child: card,
            ),
            // 2) 左下 tab 容器：浅灰底，左上大圆角、右上小圆角
            Positioned(
              left: 0,
              top: tabTop,
              width: d(493),
              height: tabH,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F1F3),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(d(45)),
                    topRight: Radius.circular(d(28)),
                  ),
                ),
              ),
            ),
            // 3) 「市场」选中态：纯白高亮块
            Positioned(
              left: 0,
              top: tabTop,
              width: d(264),
              height: tabH,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(d(45)),
                    topRight: Radius.circular(d(28)),
                  ),
                ),
              ),
            ),
            // 4) 市场 / 服务 文字（同字号，市场深棕、服务浅灰）
            Positioned(
              left: d(92),
              top: d(150),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('市场',
                      style: TextStyle(
                          fontSize: d(43),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6E523E))),
                  SizedBox(width: d(184)),
                  Text('服务',
                      style: TextStyle(
                          fontSize: d(43),
                          height: 1.0,
                          color: const Color(0xFF9A9A9E))),
                ],
              ),
            ),
            // 5) 尊享礼遇（卡片深色区内、与 tab 同高）
            Positioned(
              right: d(75),
              top: d(155),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('尊享礼遇250000元/年',
                      style: TextStyle(
                          fontSize: d(37),
                          height: 1.0,
                          color: const Color(0xFFE9C5A7))),
                  SizedBox(width: d(8)),
                  Text('›',
                      style: TextStyle(
                          fontSize: d(30),
                          height: 1.0,
                          color: const Color(0xFFCFB489))),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: lv == 6 ? d(25) : d(40)),
      child: card,
    );
  }

  Widget _lowerContent(double u) {
    final lv = _s.blackLevel;
    if (lv == 6) return _s2Content(u);
    return Container(
      // 原版下半页是自上而下由近白过渡到浅灰的渐变（实测 #FDFDFE→#F0F2F7），
      // 这样才能让理财师/指数/基金的白卡显出层次。
      decoration: lv >= 5
          ? const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFDFDFE),
                  Color(0xFFF0F2F7),
                  Color(0xFFF1F3F7)
                ],
                stops: [0.0, 0.35, 1.0],
              ),
            )
          : BoxDecoration(
              color: lv == 4
                  ? const Color(0xFFEFF1F6)
                  // 原版 V1/V2/V3 黑卡下方底色：接近白的冷灰 #F0F3F8
                  : const Color(0xFFF0F3F8),
            ),
      child: Column(
        children: [
          if (lv == 4) ...[
            _welfareBar(u),
            _blueGrid(u),
            _sevenDayBanner(u),
            _pickPair(u),
            _blueIndexStrip(u),
            _etfHotPair(u),
            _blueBottomTabs(u),
            SizedBox(height: 190 * u),
          ] else ...[
            _serviceBlock(u),
            if (_advisorVisible) _advisorCard(u),
            if (lv == 0 || lv == 1)
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child:
                    _rewardVisible ? _rewardStrip(u) : const SizedBox.shrink(),
              ),
            if (lv == 3) _diamondBanner(u),
            _marketCard(u),
            if (lv == 1) _hotspotCard(u),
            if (lv == 2) ...[
              _fundPair(u, rankSub: '行业均衡TOP'),
            ],
            if (lv == 3) _fundPair(u, rankSub: '行业均衡TOP'),
            if (lv == 0) ...[
              _strategyCard(u),
            ],
            if (lv >= 5) ...[
              _bigFundCard(u),
              _fundTipBar(u),
              // 原版 S1 基金上报条到底部四卡之间留白约 248px，补足差值
              if (lv == 5) SizedBox(height: 29 * u),
              _strategyCard(u),
            ],
            SizedBox(height: 190 * u),
          ],
        ],
      ),
    );
  }

  // ---------------- S2 黑耀专用布局（坐标取自 1206px 原版截图） ----------------

  Widget _s2SearchBar(double u) {
    return SizedBox(
      height: 171 * u,
      child: Stack(
        children: [
          Positioned(
            left: 38 * u,
            top: 49 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: SecureImage.asset(_wa('assistant2.png'),
                  width: 94 * u, height: 94 * u),
            ),
          ),
          Positioned(
            left: 178 * u,
            right: 163 * u,
            top: 39 * u,
            height: 105 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Container(
                padding: EdgeInsets.only(left: 44 * u, right: 50 * u),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(53 * u),
                ),
                child: Row(
                  children: [
                    SecureImage.asset('assets/img/icon_search_ali.png',
                        width: 48 * u, height: 48 * u),
                    SizedBox(width: 18 * u),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.3),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: Row(
                          key: ValueKey(_hintText),
                          children: [
                            Flexible(
                              child: Text(
                                _hintText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 52 * u,
                                    height: 1.0,
                                    color: const Color(0xFF111111)),
                              ),
                            ),
                            if (_hintText != _hints[0])
                              Padding(
                                padding: EdgeInsets.only(left: 12 * u),
                                child: Text('热',
                                    style: TextStyle(
                                        fontSize: 26 * u,
                                        height: 1.0,
                                        color: const Color(0xFFFF4E33))),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                        width: 1.4 * u,
                        height: 56 * u,
                        color: const Color(0xFFD8D8D8)),
                    SizedBox(width: 24 * u),
                    Text('搜索',
                        style: TextStyle(
                            fontSize: 52 * u,
                            height: 1.0,
                            color: const Color(0xFF8A7B6D))),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 42 * u,
            top: 61 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showWalletSettings,
              child: _WalletYenIcon(
                  size: 44 * (1206 / 1080) * u, color: const Color(0xFFEED9BC)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _s2AssetSummary(double u) {
    const labelColor = Color(0xFFC2AC91);
    const valueColor = Color(0xFFF4DDB7);
    final total = _s.blackMoneyTotalText.isEmpty
        ? fenComma(_s.blackMoneyTotal)
        : _s.blackMoneyTotalText;
    return SizedBox(
      height: (_expanded ? 237 : 261) * u,
      child: Stack(
        children: [
          Positioned(
            left: 38 * u,
            top: 40 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showTotalActions,
              child: Text('总资产(元)',
                  style: TextStyle(
                      fontSize: 38 * u, height: 1.0, color: labelColor)),
            ),
          ),
          Positioned(
            left: 222 * u,
            top: 28 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _hidden = !_hidden),
              child: SizedBox(
                width: 72 * u,
                height: 66 * u,
                child: Center(
                  child: _HeaderEyeIcon(
                      width: 64 * u, off: _hidden, dark: true, blue: false),
                ),
              ),
            ),
          ),
          Positioned(
            left: 326 * u,
            top: 34 * u,
            height: 56 * u,
            child: Container(
              padding: EdgeInsets.only(left: 14 * u, right: 14 * u),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.0),
                borderRadius: BorderRadius.circular(28 * u),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                        Color(0xFFE1C28E), BlendMode.srcIn),
                    child: _HeaderShieldIcon(
                        size: 48 * u, dark: true, blue: false),
                  ),
                  SizedBox(width: 10 * u),
                  Text('免费升级保障',
                      style: TextStyle(
                          fontSize: 38 * u, height: 1.0, color: labelColor)),
                ],
              ),
            ),
          ),
          Positioned(
            right: 318 * u,
            top: 40 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '自定义昨日收益',
                value: _s.blackEarn,
                onSaved: (v) => _s.setBlackLicai(earn: v),
              ),
              child: Text('昨日收益',
                  style: TextStyle(fontSize: 38 * u, color: labelColor)),
            ),
          ),
          Positioned(
            right: 39 * u,
            top: 40 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editFamily,
              child: Text('家庭保障',
                  style: TextStyle(fontSize: 38 * u, color: labelColor)),
            ),
          ),
          Positioned(
            left: 921 * u,
            top: 13 * u,
            child: Container(
                width: 1.6 * u,
                height: 117 * u,
                color: Colors.white.withValues(alpha: 0.22)),
          ),
          Positioned(
            left: 38 * u,
            top: 119 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showTotalActions,
              child: Text(
                _hidden ? '****' : total,
                style: TextStyle(
                  fontSize: (_hidden ? 68 : 84) * u,
                  height: 1.0,
                  color: valueColor,
                  fontFamily: 'AlipayNumber',
                  fontWeight: FontWeight.w500,
                  letterSpacing: _hidden ? 14 * u : 0,
                ),
              ),
            ),
          ),
          Positioned(
            right: 320 * u,
            top: 121 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '自定义昨日收益',
                value: _s.blackEarn,
                onSaved: (v) => _s.setBlackLicai(earn: v),
              ),
              child: Text(
                _hidden
                    ? '****'
                    : '${_s.blackEarn >= 0 ? '+' : ''}${fenTz0(_s.blackEarn)}',
                style: TextStyle(
                  fontSize: (_hidden ? 68 : 74) * u,
                  height: 1.0,
                  color: valueColor,
                  fontFamily: 'AlipayNumber',
                  fontWeight: FontWeight.w500,
                  letterSpacing: _hidden ? 14 * u : 0,
                ),
              ),
            ),
          ),
          Positioned(
            right: 39 * u,
            top: 121 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editFamily,
              child: _hidden
                  ? Text('****',
                      style: TextStyle(
                          fontSize: 62 * u,
                          color: valueColor,
                          letterSpacing: 10 * u))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${_s.blackFamilyNum}',
                            style: TextStyle(
                                fontSize: 76 * u,
                                height: 1.0,
                                color: valueColor,
                                fontFamily: 'AlipayNumber',
                                fontWeight: FontWeight.w500)),
                        SizedBox(width: 6 * u),
                        Text('份',
                            style:
                                TextStyle(fontSize: 34 * u, color: valueColor)),
                      ],
                    ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: (_expanded ? 183 : 207) * u,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: SizedBox(
                  width: 140 * u,
                  height: 56 * u,
                  child: Center(
                    child: AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(Icons.expand_more,
                          size: 56 * u, color: const Color(0xFF8C7B69)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _s2Content(double u) {
    return Container(
      color: const Color(0xFF09092A),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40 * u)),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFCFCFD),
                Color(0xFFF7F8FA),
                Color(0xFFEFF1F6),
                Color(0xFFEFF1F6)
              ],
              stops: [0.0, 0.16, 0.48, 1.0],
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: 36 * u),
              _s2ServiceGrid(u),
              SizedBox(height: 32 * u),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 原版实测：左 31 设计单位棕色 + 右 27 灰底的双色指示条
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2.8 * u),
                    child: SizedBox(
                      width: 58 * u,
                      height: 5.6 * u,
                      child: Row(
                        children: [
                          Container(width: 31 * u, color: const Color(0xFFAF8A82)),
                          Expanded(child: Container(color: const Color(0xFFE8E8E8))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 39 * u),
              _s2ServiceRow(u),
              SizedBox(height: 56 * u),
              _s2AdvisorCard(u),
              SizedBox(height: 49 * u),
              _s2IndexCard(u),
              SizedBox(height: 26 * u),
              _s2FundCard(u),
              SizedBox(height: 42 * u),
              _s2BottomCards(u),
              SizedBox(height: 76 * u),
            ],
          ),
        ),
      ),
    );
  }

  Widget _s2ServiceGrid(double u) {
    const items = [
      ('yuebao', '余额宝'),
      ('wenjianlc', '稳健理财'),
      ('jijin', '基金'),
      ('gaoduanlc', '高端理财'),
      ('huangjin', '黄金'),
    ];
    // 原版实测（1080 截图）：左右各留 25 设计单位，5 列等分；图标墨迹宽 80~85px，
    // 较旧值放大 1.26 倍；标签 892..926。
    return SizedBox(
      height: 204 * u,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25 * u),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openService(item.$2),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 98 * u,
                        child: Center(
                          // 图标框大于行高，OverflowBox 解除父级 98*u 的高度约束
                          child: OverflowBox(
                            maxWidth: 122 * u,
                            maxHeight: 122 * u,
                            child: Transform.translate(
                              offset: Offset(0, 9 * u),
                              child: _gridIcon(item.$1, 6, 122 * u),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 54.2 * u),
                      Text(item.$2,
                          style: TextStyle(
                              fontSize: 42.5 * u,
                              height: 1.0,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF181818),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _s2ServiceRow(double u) {
    const items = [
      ('s2-service-calendar.png', '服务日历'),
      ('s2-service-xin.png', '鑫服务'),
      ('s2-service-v.png', '黑卡V中心'),
      ('s2-service-gift.png', '邀请有礼'),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 45 * u),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: 21 * u),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: Container(
                  height: 172 * u,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFFAFAFC)],
                    ),
                    borderRadius: BorderRadius.circular(24 * u),
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0x08000000),
                          blurRadius: 6 * u,
                          offset: Offset(0, 2 * u)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24 * u),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 20 * u,
                          top: 45 * u,
                          child: Text(items[i].$2,
                              style: TextStyle(
                                  fontSize: 35 * u,
                                  height: 1.0,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF222222),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: SecureImage.asset(_wa(items[i].$1),
                              width: 120 * u,
                              height: 120 * u,
                              fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _s2AdvisorCard(double u) {
    return Container(
      height: 188 * u,
      margin: EdgeInsets.symmetric(horizontal: 36 * u),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(24 * u)),
      child: Stack(
        children: [
          Positioned(
            left: 35 * u,
            top: 11 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAdvisorAvatarSheet(context),
              child: Container(
                width: 146 * u,
                height: 146 * u,
                padding: EdgeInsets.all(3.5 * u),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFCBA269),
                ),
                child: ClipOval(
                  child: advisorAvatar(_s.blackAdvisorAvatar,
                      width: 139 * u, height: 139 * u, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
          Positioned(
            left: 62 * u,
            top: 117 * u,
            child: Container(
              width: 112 * u,
              height: 48 * u,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF00B578),
                borderRadius: BorderRadius.circular(24 * u),
              ),
              child: Text('在线',
                  style: TextStyle(
                      fontSize: 30 * u, height: 1.0, color: Colors.white)),
            ),
          ),
          Positioned(
            left: 214 * u,
            top: 42 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAdvisorNameDialog(context),
              child: Text(_s.blackAdvisorName,
                  style: TextStyle(
                      fontSize: 46 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF181818))),
            ),
          ),
          Positioned(
            left: 214 * u,
            top: 112 * u,
            child: Text('黑曜理财师',
                style: TextStyle(
                    fontSize: 34 * u,
                    height: 1.0,
                    color: const Color(0xFF8A8A8E))),
          ),
          Positioned(
            right: 178 * u,
            top: 60 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child:
                  SecureImage.asset(_wa('chat.png'), width: 88 * u, height: 86 * u),
            ),
          ),
          Positioned(
            right: 180 * u,
            top: 27 * u,
            child: Container(
              width: 46 * u,
              height: 46 * u,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Color(0xFFF2473F), shape: BoxShape.circle),
              child: Text('3',
                  style: TextStyle(fontSize: 24 * u, color: Colors.white)),
            ),
          ),
          Positioned(
            right: 68 * u,
            top: 62 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child:
                  SecureImage.asset(_wa('call.png'), width: 82 * u, height: 78 * u),
            ),
          ),
        ],
      ),
    );
  }

  Widget _s2IndexCard(double u) {
    const names = ['上证指数', '深证成指', '创业板指'];
    const values = ['2961.18', '11790.95', '2768.62'];
    const changes = ['+0.74%', '-0.92%', '-0.22%'];
    const colors = [Color(0xFF0E9F7E), Color(0xFF0E9F7E), Color(0xFF0E9F7E)];
    return Container(
      height: 188 * u,
      margin: EdgeInsets.symmetric(horizontal: 43 * u),
      padding: EdgeInsets.fromLTRB(30 * u, 52 * u, 24 * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(24 * u)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              flex: i == 0 ? 107 : (i == 1 ? 101 : 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '模拟页面'),
                    child: Text('${names[i]} ›',
                        style: TextStyle(
                            fontSize: 44 * u,
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF222222))),
                  ),
                  SizedBox(height: 32 * u),
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _editIndex(i, true),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(values[i],
                                style: TextStyle(
                                    fontSize: 50 * u,
                                    height: 1.0,
                                    color: colors[i],
                                    fontFamily: 'AlipayNumber',
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ),
                      SizedBox(width: 50 * u),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editIndex(i, false),
                        child: Text(changes[i],
                            style: TextStyle(
                                fontSize: 32 * u,
                                fontWeight: FontWeight.w500,
                                color: colors[i])),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _s2FundCard(double u) {
    return Container(
      height: 426 * u,
      margin: EdgeInsets.symmetric(horizontal: 43 * u),
      padding: EdgeInsets.fromLTRB(30 * u, 58 * u, 30 * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(24 * u)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('基金\n自选',
                  style: TextStyle(
                      fontSize: 46 * u,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF202020))),
              SizedBox(width: 44 * u),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('星图汇聚MTT50E...',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 42 * u,
                            height: 1.0,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF202020))),
                    SizedBox(height: 14 * u),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 10 * u, vertical: 5 * u),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E6),
                        borderRadius: BorderRadius.circular(6 * u),
                      ),
                      child: Text('超10万人自选 牛年绩优基',
                          style: TextStyle(
                              fontSize: 28 * u,
                              height: 1.0,
                              color: const Color(0xFFB58C71))),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12 * u),
              Padding(
                padding: EdgeInsets.only(top: 2 * u, right: 48 * u),
                child: Text('详情',
                    style: TextStyle(
                        fontSize: 30 * u,
                        height: 1.0,
                        color: const Color(0xFF5B7BA6))),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('+5.70%',
                      style: TextStyle(
                          fontSize: 52 * u,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFE85B68))),
                  SizedBox(height: 8 * u),
                  Text('近6个月涨跌幅',
                      style: TextStyle(
                          fontSize: 26 * u,
                          height: 1.0,
                          color: const Color(0xFF9A928D))),
                ],
              ),
            ],
          ),
          SizedBox(height: 26 * u),
          Container(
            height: 169 * u,
            padding: EdgeInsets.fromLTRB(33 * u, 26 * u, 24 * u, 18 * u),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F5F7),
              borderRadius: BorderRadius.circular(16 * u),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipOval(
                  child: advisorAvatar(_s.blackAdvisorAvatar,
                      width: 48 * u, height: 48 * u, fit: BoxFit.cover),
                ),
                SizedBox(width: 14 * u),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('本基金连年正收益，投资体验不错',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 36 * u,
                              height: 1.0,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF202020))),
                      SizedBox(height: 42 * u),
                      Text('连续3年取得正收益，产品都有什么亮点？',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 30 * u,
                              height: 1.0,
                              color: const Color(0xFF9A9A9E))),
                    ],
                  ),
                ),
                SizedBox(width: 10 * u),
                Text('去了解 ›',
                    style: TextStyle(
                        fontSize: 28 * u, color: const Color(0xFF5B7BA6))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _s2BottomCards(double u) {
    const titles = ['配底仓', '抓机会', '诊持仓', '盘友圈'];
    const subs = ['追求稳健', '看行情机会', '看理财建议', '小理蚁聊聊'];
    return Container(
      height: 190 * u,
      margin: EdgeInsets.symmetric(horizontal: 44 * u),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20 * u)),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: Column(
                  children: [
                    SizedBox(height: 56 * u),
                    Text(titles[i],
                        style: TextStyle(
                            fontSize: 42 * u,
                            height: 1.0,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF393432))),
                    SizedBox(height: 21 * u),
                    Text(subs[i],
                        style: TextStyle(
                            fontSize: 26 * u,
                            height: 1.0,
                            color: const Color(0xFF9A928D))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static const Set<String> _fbIconNames = {
    'yuebao',
    'jijin',
    'huangjin',
    'yanglao',
    'dingqi',
    'gupiao',
    'jinjielc',
    'gengduo',
  };

  /// 宫格几何，全部按 1206px 原版实测。
  ({
    double icon,
    double gap,
    double font,
    double rowGap,
    double padTop,
    double padBottom
  }) _gridMetrics(int lv) => switch (lv) {
        4 => (
            icon: 92.0,
            gap: 30.0,
            font: 56.0,
            rowGap: 50.0,
            padTop: 63.0,
            padBottom: 22.0
          ),
        2 => (
            icon: 100.0,
            gap: 27.0,
            font: 38.0,
            rowGap: 25.0,
            padTop: 26.0,
            padBottom: 33.0
          ),
        5 => (
            icon: 100.0,
            gap: 8.0,
            font: 49.0,
            rowGap: 52.0,
            padTop: 0.0,
            padBottom: 47.0
          ),
        6 => (
            icon: 56.0,
            gap: 26.0,
            font: 25.0,
            rowGap: 22.0,
            padTop: 18.0,
            padBottom: 16.0
          ),
        _ => (
            icon: 100.0,
            gap: 27.0,
            font: 38.0,
            rowGap: 25.0,
            padTop: 26.0,
            padBottom: 33.0
          ),
      };

  /// 按目标色给资源图统一换色，保留原图明暗层次（亮度映射，alpha 不变）。
  Widget _tint(Widget child, Color c, {double gain = 1.92}) {
    final r = c.r * gain, g = c.g * gain, b = c.b * gain;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(<double>[
        0.299 * r, 0.587 * r, 0.114 * r, 0, 0, //
        0.299 * g, 0.587 * g, 0.114 * g, 0, 0, //
        0.299 * b, 0.587 * b, 0.114 * b, 0, 0, //
        0, 0, 0, 1, 0, //
      ]),
      child: child,
    );
  }

  /// 色相旋转(约200°) + 饱和度1.7 的合成矩阵：铜色立体图标 → 亮蓝，alpha 原样保留。
  static const List<double> _v2BlueMatrix = <double>[
    -0.9205, 2.2727, -0.3524, 0, 0, //
    0.4703, 0.1781, 0.3518, 0, 0, //
    1.0111, 1.4413, -1.4523, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  /// 宫格图标全部取自资源包：V2 通过保 alpha 矩阵转蓝；
  /// S2 使用原版设计稿的黑金切图，其余黑卡档使用资源包立体套。
  Widget _gridIcon(String name, int lv, double size) {
    Widget img(String file, [double factor = 1.0]) => SecureImage.asset(_wa(file),
        width: size * factor, height: size * factor, fit: BoxFit.contain);
    if (lv == 4) {
      final fb =
          _fbIconNames.contains(name) ? 'fb-$name.png' : 'blue-vivid-$name.png';
      return img(fb);
    }
    if (lv == 6) return img('s2-$name.png');
    if (lv == 5) {
      final k = size / 160;
      if (name == 'zhishu') {
        return Transform.translate(
          offset: Offset(0, -3 * k),
          child: Transform.scale(
            scaleY: 0.975,
            child: ColorFiltered(
              colorFilter:
                  const ColorFilter.mode(Color(0xFFA1816E), BlendMode.srcIn),
              child: img('grid-zhishu.png', 0.62),
            ),
          ),
        );
      }
      if (name == 'gupiao') {
        return Transform.translate(
          offset: Offset(0, -1 * k),
          child: Transform.scale(
            scaleY: 1.02,
            child: ColorFiltered(
              colorFilter:
                  const ColorFilter.mode(Color(0xFF9C7563), BlendMode.srcIn),
              child: img('icon-gupiao.png', 0.655),
            ),
          ),
        );
      }
      if (name == 'baoxian') {
        return Transform.translate(
          offset: Offset(3 * k, 1 * k),
          child: Transform.scale(
            scaleY: 1.0,
            child: ColorFiltered(
              colorFilter:
                  const ColorFilter.mode(Color(0xFF9C7563), BlendMode.srcIn),
              child: img('insurance-s1-clean.png', 0.73),
            ),
          ),
        );
      }
      if (name == 'jijin') {
        return Transform.translate(
          offset: Offset(3 * k, -0.5 * k),
          child: Transform.scale(
            scaleX: 1.075,
            child: img('fortune-jijin.png', 0.655),
          ),
        );
      }
      final factor = switch (name) {
        'yuebao' => 0.67,
        'wenjianlc' => 0.70,
        'huangjin' => 0.675,
        'dingqi' => 0.685,
        'gaoduanlc' => 0.665,
        'gengduo' => 0.695,
        _ => 0.69,
      };
      final offsetY = switch (name) {
        'huangjin' => -1.0,
        'dingqi' => -1.0,
        'gaoduanlc' => -3.0,
        _ => 0.0,
      };
      return Transform.translate(
        offset: Offset(0, offsetY * k),
        child: img('fortune-$name.png', factor),
      );
    }
    String file;
    double factor = 1.0;
    switch (name) {
      case 'gupiao':
        file = 'icon-gupiao.png';
        factor = 0.88;
        break;
      case 'baoxian':
        final icon = img('icon-baoxian-alpha.png', 1.05);
        return Transform.translate(
          offset: Offset(size * 0.036, 0),
          child: lv == 2
              ? ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_v2BlueMatrix),
                  child: icon,
                )
              : icon,
        );
      case 'bangnitou':
        file = 'icon-bangnitou.png';
        factor = 0.92;
        break;
      case 'zhishu':
        file = 'grid-zhishu.png';
        factor = 0.86;
        break;
      case 'yanglao':
        file = 'yanglao-v3.png';
        factor = 1.0;
        break;
      case 'jinjielc':
        file = 'heika-jinjielc.png';
        break;
      default:
        file = 'hk-$name.png';
    }
    final base = img(file, factor);
    // V2 蓝卡：原版是把同一套立体图标整体色相旋转到蓝色（保留白镂空与明暗）。
    // 用色相旋转矩阵而不是 BlendMode.color —— 后者会把透明区域涂成不透明色块。
    if (lv == 2) {
      return ColorFiltered(
        colorFilter: const ColorFilter.matrix(_v2BlueMatrix),
        child: base,
      );
    }
    // 指数+：V1先享为铜色，S1 使用独立样式。
    if (name == 'zhishu' && lv < 5) {
      return ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0xFF9C7347), BlendMode.srcIn),
        child: base,
      );
    }
    return base;
  }

  Widget _serviceBlock(double u) {
    final lv = _s.blackLevel;
    final body = Column(
      children: [
        _serviceGrid(u),
        if (lv == 6) _subServiceRow(u) else if (lv != 5) _smallServices(u),
      ],
    );
    if (lv >= 5 || lv == 4) return body;
    // 原版 V1/V2/V3：财富黑卡下方是一整块磨砂玻璃底 ——
    // 自卡底近白 #FEFEFF 向下平滑过渡到冷灰 #F0F3F8，并叠一层细颗粒噪点；
    // 颜色取自资源包整屏参考图 wealth-reference-v1/v2-classic 的逐点采样。
    final isV2 = lv == 2;
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isV2
                      ? const [
                          Color(0xFFFCFCFE),
                          Color(0xFFF8F9FB),
                          Color(0xFFF1F4F9),
                          Color(0xFFF0F3F8),
                        ]
                      : const [
                          Color(0xFFFEFEFF),
                          Color(0xFFF7FAFC),
                          Color(0xFFF2F5F9),
                          Color(0xFFF0F3F8),
                        ],
                  stops: isV2
                      ? const [0.0, 0.22, 0.58, 1.0]
                      : const [0.0, 0.20, 0.56, 1.0],
                ),
              ),
            ),
          ),
          // 细颗粒磨砂层（复用卡面噪点贴图，低透明度平铺）
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.05,
                child: SecureImage.asset(
                  _wa('card-noise.png'),
                  repeat: ImageRepeat.repeat,
                  fit: BoxFit.none,
                  scale: 1,
                ),
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }

  Widget _serviceGrid(double u) {
    final lv = _s.blackLevel;
    final List<(String, String)> items = switch (lv) {
      4 => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('huangjin', '黄金'),
          ('yanglao', '养老金'),
          ('dingqi', '定期'),
          ('gupiao', '股票'),
          ('jinjielc', '进阶理财'),
          ('gengduo', '更多'),
        ],
      1 => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('huangjin', '黄金'),
          ('gupiao', '股票'),
          ('dingqi', '定期'),
          ('baoxian', '保险'),
          ('gaoduanlc', '高端理财'),
          ('zhishu', '指数+'),
          ('gengduo', '更多'),
        ],
      2 => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('huangjin', '黄金'),
          ('gupiao', '股票'),
          ('baoxian', '保险'),
          ('gaoduanlc', '高端理财'),
          ('yanglao', '养老金'),
          ('bangnitou', '帮你投'),
          ('gengduo', '更多'),
        ],
      3 => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('huangjin', '黄金'),
          ('gupiao', '股票'),
          ('dingqi', '定期'),
          ('baoxian', '保险'),
          ('gaoduanlc', '高端理财'),
          ('yanglao', '养老金'),
          ('gengduo', '更多'),
        ],
      5 => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('huangjin', '黄金'),
          ('gupiao', '股票'),
          ('dingqi', '定期'),
          ('baoxian', '保险'),
          ('gaoduanlc', '高端理财'),
          ('zhishu', '指数+'),
          ('gengduo', '更多'),
        ],
      6 => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('gaoduanlc', '高端理财'),
          ('huangjin', '黄金'),
        ],
      _ => const [
          ('yuebao', '余额宝'),
          ('wenjianlc', '稳健理财'),
          ('jijin', '基金'),
          ('huangjin', '黄金'),
          ('gupiao', '股票'),
          ('dingqi', '定期'),
          ('baoxian', '保险'),
          ('gaoduanlc', '高端理财'),
          ('bangnitou', '帮你投'),
          ('gengduo', '更多'),
        ],
    };
    final tags = switch (lv) {
      4 => const {'更多': '保玻璃'},
      2 => const {'股票': '最高98元'},
      5 => const {'基金': '机构偏爱'},
      _ => const <String, String>{},
    };

    final g = _gridMetrics(lv);
    // k：把 1206 基准设计值换算成 1080 截图实测像素（蓝档保持原基准不动）。
    final k = lv == 4 ? u : u * (1206 / 1080);
    final iconBox =
        (lv == 4 ? g.icon : (lv == 5 ? g.icon * 1.6 : g.icon * 1.12)) * k;
    final labelGap = lv == 4 ? g.gap * u : (lv == 5 ? 4.0 * k : g.gap * k);
    final labelFont = lv == 5 ? 38.0 : g.font;
    final rowGap = (lv == 4 ? g.rowGap : (lv == 5 ? 0.0 : g.rowGap)) * k;

    Widget iconFor(String name) => _gridIcon(name, lv, iconBox);

    Widget cell(int index) {
      final (icon, label) = items[index];
      final iconWidget = iconFor(icon);
      return SizedBox(
        width: (lv == 4 ? 200.0 : 206.4) * k,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openService(label),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: iconBox,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    iconWidget,
                    if (tags.containsKey(label))
                      Positioned(
                        top: -8 * u,
                        right: 52 * u,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8 * u, vertical: 2 * u),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFFFF7F5C), Color(0xFFFB4C43)],
                            ),
                            borderRadius: BorderRadius.circular(20 * u),
                          ),
                          child: Text(tags[label]!,
                              style: TextStyle(
                                  fontSize: 20 * u,
                                  height: 1.15,
                                  color: Colors.white)),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: labelGap),
              Transform.translate(
                offset: Offset(0, lv == 5 ? ((index < 5 ? 2 : 1) * k) : 0),
                child: Text(label,
                    style: TextStyle(
                        fontSize: labelFont * k,
                        height: 1.1,
                        fontWeight: FontWeight.w500,
                        color: lv >= 5
                            ? const Color(0xFF2E2A28)
                            : const Color(0xFF3B322C))),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(lv == 5 ? 26 * u : 24 * k, g.padTop * k,
          lv == 5 ? 26 * u : 24 * k, g.padBottom * k),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 5 && i < items.length; i++) cell(i),
            ],
          ),
          if (items.length > 5) ...[
            SizedBox(height: rowGap),
            Row(
              children: [
                for (var i = 5; i < 10 && i < items.length; i++) cell(i),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _smallServices(double u) {
    // v：1 单位 = 1 个 1080 截图物理像素（原版实测：图标 46、文字 46、行高 130）。
    final v = u * (1206 / 1080);
    final items = [
      ('service-calendar.png', '服务日历'),
      ('service-xin.png', '鑫服务'),
      ('service-compare.png', '产品对比'),
      ('service-private.png', '私享会'),
    ];
    return Container(
      height: 175 * v,
      child: Stack(
        children: [
          Positioned(
            left: 26 * v,
            right: 26 * v,
            top: 8 * v,
            child: Container(height: 1 * v, color: const Color(0xFFE1E4E9)),
          ),
          Positioned(
            left: 56 * v,
            right: 0,
            top: 28 * v,
            height: 78 * v,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) ...[
                      SizedBox(width: 16 * v),
                      Container(
                          width: 1 * v,
                          height: 34 * v,
                          color: const Color(0xFFDCD5CF)),
                      SizedBox(width: (i == 2 ? 70 : 37) * v),
                    ],
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '模拟页面'),
                      child: Row(
                        children: [
                          SecureImage.asset(_wa(items[i].$1),
                              width: 40 * v,
                              height: 40 * v,
                              fit: BoxFit.contain),
                          SizedBox(width: 18 * v),
                          Text(items[i].$2,
                              style: TextStyle(
                                  fontSize: 36 * v,
                                  height: 1.0,
                                  color: const Color(0xFF66686B))),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(width: 24 * v),
                ],
              ),
            ),
          ),
          Positioned(
            left: 592 * v,
            bottom: 61 * v,
            child: Container(
                width: 20 * v, height: 4 * v, color: const Color(0xFF8E7D73)),
          ),
        ],
      ),
    );
  }

  Widget _advisorCard(double u) {
    // 统一换算成 1080 截图物理像素（原版实测比 1206 基准大约 11.7%）。
    u = u * (1206 / 1080);
    final lv = _s.blackLevel;
    final named = lv == 2 || lv >= 5;
    final name = named ? _s.blackAdvisorName : '财富黑卡理财师';
    final badge = '3';
    return Container(
      height: (lv == 5 ? 172 : (lv == 2 ? 178 : (lv == 3 ? 200 : 198))) * u,
      margin: EdgeInsets.fromLTRB(
          (lv >= 5 ? 40 : 32) * u, 0, (lv >= 5 ? 40 : 32) * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18 * u)),
      child: Stack(
        children: [
          Positioned(
            left: (lv == 5 ? 18 : 32) * u,
            top: 14 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAdvisorAvatarSheet(context),
              child: Container(
                width: (lv == 5 ? 126 : 122) * u,
                height: (lv == 5 ? 126 : 122) * u,
                padding: EdgeInsets.all(lv == 2 ? 3 * u : 0),
                decoration: lv == 2
                    ? const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0xFFCBA269))
                    : null,
                child: ClipOval(
                  child: advisorAvatar(
                    named
                        ? _s.blackAdvisorAvatar
                        : _wa('advisor-group.png'),
                    width: (lv == 5 ? 126 : 122) * u,
                    height: (lv == 5 ? 126 : 122) * u,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          if (named)
            Positioned(
              left: (lv == 5 ? 34 : 54) * u,
              top: (lv == 5 ? 96 : 112) * u,
              child: Container(
                height: (lv == 5 ? 46 : 52) * u,
                padding:
                    EdgeInsets.symmetric(horizontal: (lv == 5 ? 14 : 16) * u),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71),
                  borderRadius: BorderRadius.circular((lv == 5 ? 23 : 26) * u),
                ),
                child: Text('在线',
                    style: TextStyle(
                        fontSize: (lv == 5 ? 32 : 32) * u,
                        height: 1.0,
                        color: Colors.white)),
              ),
            ),
          Positioned(
            left: (lv == 5 ? 181 : (lv == 2 ? 190 : 200)) * u,
            top: (lv == 5 ? 35 : (lv == 2 ? 41 : 0)) * u,
            bottom: (lv == 5 || lv == 2) ? null : 0,
            right: 190 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAdvisorNameDialog(context),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (named)
                      Text(name,
                          style: TextStyle(
                              fontSize: (lv == 5 ? 44 : 44) * u,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF302B29))),
                    if (lv == 5) SizedBox(height: 16 * u),
                    Text(named ? (lv >= 5 ? '黑曜理财师' : '财富黑卡理财师') : name,
                        style: TextStyle(
                            fontSize: named ? (lv == 5 ? 32 : 26) * u : 42 * u,
                            height: 1.2,
                            fontWeight:
                                named ? FontWeight.w400 : FontWeight.w600,
                            color: named
                                ? (lv >= 5
                                    ? const Color(0xFF9A928D)
                                    : const Color(0xFF9A928D))
                                : const Color(0xFF302B29))),
                  ],
                ),
              ),
            ),
          ),
          if (named)
            Positioned(
              right: (lv >= 5 ? 26 : 34) * u,
              top: 56 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child:
                    SecureImage.asset(_wa('call.png'), width: 64 * u, height: 64 * u),
              ),
            ),
          Positioned(
            right: (named ? (lv >= 5 ? 134 : 142) : 64) * u,
            top: 56 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: SizedBox(
                width: 84 * u,
                height: 84 * u,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: SecureImage.asset(_wa('chat.png'),
                          width: 78 * u, height: 74 * u),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 40 * u,
                        height: 40 * u,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            color: Color(0xFFE8503F), shape: BoxShape.circle),
                        child: Text(badge,
                            style: TextStyle(
                                fontSize: 22 * u, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardStrip(double u) {
    u = u * (1206 / 1080);
    return Container(
      height: 140 * u,
      margin: EdgeInsets.fromLTRB(32 * u, 28 * u, 32 * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18 * u)),
      child: Row(
        children: [
          SizedBox(width: 34 * u),
          SecureImage.asset(_wa('reward2.png'), width: 40 * u, height: 56 * u),
          SizedBox(width: 14 * u),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Text(
                '学理财知识，领88.00元财运红包',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    TextStyle(fontSize: 32 * u, color: const Color(0xFF5E534C)),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '模拟页面'),
            child: Container(
              width: 170 * u,
              height: 64 * u,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border:
                    Border.all(color: const Color(0xFFD8D1CC), width: 1.5 * u),
                borderRadius: BorderRadius.circular(32 * u),
              ),
              child: Text('去领取',
                  style: TextStyle(
                      fontSize: 30 * u,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2F2A26))),
            ),
          ),
          SizedBox(width: 20 * u),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _rewardVisible = false),
            child:
                Icon(Icons.close, size: 30 * u, color: const Color(0xFF393431)),
          ),
          SizedBox(width: 30 * u),
        ],
      ),
    );
  }

  Widget _marketCard(double u) {
    u = u * (1206 / 1080);
    final lv = _s.blackLevel;
    final names = lv >= 5 ? ['上证指数', '深证成指', '创业板指'] : ['上证指数', '道琼斯', '纳斯达克'];
    final hot = _hotReview;
    final values = lv >= 5
        ? const ['2961.18', '11790.95', '2768.62']
        : [_s.blackIdxVal1, _s.blackIdxVal2, _s.blackIdxVal3];
    final changes = lv >= 5
        ? const ['+0.74%', '-0.92%', '-0.22%']
        : [_s.blackIdxChg1, _s.blackIdxChg2, _s.blackIdxChg3];
    final colors = lv >= 5
        ? const [Color(0xFFDF5C70), Color(0xFF219D7B), Color(0xFF219D7B)]
        : const [Color(0xFF219D7B), Color(0xFF219D7B), Color(0xFFDF5C70)];
    final hasHot = lv < 5 && lv != 1;
    return Container(
      height: (hasHot ? 259 : (lv >= 5 ? 174 : 194)) * u,
      margin: EdgeInsets.fromLTRB(
          (lv >= 5 ? 40 : 32) * u,
          lv < 5
              ? (lv == 1 ? 42 : (lv == 2 ? 41 : (lv == 3 ? 46 : 42))) * u
              : 40 * u,
          (lv >= 5 ? 40 : 32) * u,
          0),
      padding: EdgeInsets.fromLTRB(
          (lv >= 5 ? 22 : 30) * u,
          (lv == 1 ? 30 : (lv == 5 ? 47 : (hasHot ? 44 : 24))) * u,
          (lv >= 5 ? 22 : 30) * u,
          0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18 * u)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: (hasHot ? 126 : 118) * u,
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showAppToast(context, '模拟页面'),
                          child: Text('${names[i]} ›',
                              style: TextStyle(
                                  fontSize: 38 * u,
                                  height: 1.1,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF403A37))),
                        ),
                        SizedBox(height: 12 * u),
                        Row(
                          children: [
                            Flexible(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _editIndex(i, true),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(values[i],
                                      style: TextStyle(
                                          fontSize: 40 * u,
                                          height: 1.1,
                                          color: colors[i],
                                          fontFamily: 'AlipayNumber')),
                                ),
                              ),
                            ),
                            SizedBox(width: 12 * u),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _editIndex(i, false),
                              child: Text(changes[i],
                                  style: TextStyle(
                                      fontSize: 24 * u, color: colors[i])),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (hasHot) ...[
            Container(height: 1 * u, color: const Color(0xFFEFF1F5)),
            SizedBox(height: 10 * u),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  _editText('修改每日热评', _hotReview, (v) => _hotReview = v),
              child: Row(
                children: [
                  Container(
                    height: 44 * u,
                    padding: EdgeInsets.symmetric(horizontal: 10 * u),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF806452),
                      borderRadius: BorderRadius.circular(7 * u),
                    ),
                    child: Text('每日热评',
                        style:
                            TextStyle(fontSize: 22 * u, color: Colors.white)),
                  ),
                  SizedBox(width: 14 * u),
                  Expanded(
                    child: Text(
                      hot,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 26 * u, color: const Color(0xFF554B46)),
                    ),
                  ),
                  SecureImage.asset(_wa('chevron-navy.png'),
                      width: 20 * u, height: 26 * u),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _strategyCard(double u) {
    u = u * (1206 / 1080);
    final titles = _strategyTitles;
    final subtitles = _strategySubs;
    return Container(
      height: (_s.blackLevel == 0 ? 180 : 202) * u,
      margin: EdgeInsets.fromLTRB(
          (_s.blackLevel >= 5 ? 40 : 32) * u,
          (_s.blackLevel == 0 ? 33 : 18) * u,
          (_s.blackLevel >= 5 ? 40 : 32) * u,
          0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18 * u),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 30 * u,
                    child: Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editText('修改策略标题', titles[i],
                            (v) => titles[i] = v),
                        child: Text(
                          titles[i],
                          style: TextStyle(
                            fontSize: (_s.blackLevel == 0 ? 42 : 38) * u,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF393432),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 102 * u,
                    child: Center(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editText('修改策略副标题', subtitles[i],
                            (v) => subtitles[i] = v),
                        child: Text(
                          subtitles[i],
                          style: TextStyle(
                            fontSize: 26 * u,
                            color: const Color(0xFF9A928D),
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
    );
  }

  Widget _community(double u) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 32 * u),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30 * u),
            child: Text(
              '更真实的理财交流社区',
              style: TextStyle(
                fontSize: 30 * u,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF373230),
              ),
            ),
          ),
        ),
        SizedBox(height: 14 * u),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _pickCommunityImage,
          child: Container(
            height: 56 * u,
            width: 574 * u,
            margin: EdgeInsets.only(left: 30 * u),
            padding: EdgeInsets.symmetric(horizontal: 22 * u),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28 * u),
            ),
            child: Row(
              children: [
                SecureImage.asset(
                  _wa('community-speaker.png'),
                  width: 30 * u,
                  height: 30 * u,
                ),
                SizedBox(width: 12 * u),
                Expanded(
                  child: Text(
                    '蚂蚁财富社区治理公告（持续更新中）',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22 * u,
                      color: const Color(0xFF9B9692),
                    ),
                  ),
                ),
                Text(
                  '›',
                  style: TextStyle(
                    fontSize: 28 * u,
                    color: const Color(0xFFAAA5A1),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_communityImage != null)
          Padding(
            padding: EdgeInsets.fromLTRB(27 * u, 18 * u, 27 * u, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16 * u),
              child: Image.file(
                _communityImage!,
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
      ],
    );
  }

  // ---------------- 普通蓝色主题专用板块 ----------------

  Widget _welfareBar(double u) {
    return Container(
      height: 96 * u,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: const Color(0xFF0A62EC),
        borderRadius: BorderRadius.circular(22 * u),
      ),
      child: Row(
        children: [
          SizedBox(width: 28 * u),
          SecureImage.asset(_wa('benefit-title.png'),
              width: 180 * u, height: 58 * u, fit: BoxFit.contain),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '模拟页面'),
            child: Row(
              children: [
                Text('本月专属福利，攒米兑好礼',
                    style: TextStyle(
                        fontSize: 30 * u, color: const Color(0xFFFFE08A))),
                SizedBox(width: 4 * u),
                Icon(Icons.chevron_right,
                    size: 32 * u, color: const Color(0xFFFFE08A)),
              ],
            ),
          ),
          SizedBox(width: 22 * u),
        ],
      ),
    );
  }

  Widget _blueGrid(double u) {
    final items = const [
      ('yuebao', '余额宝'),
      ('wenjianlc', '稳健理财'),
      ('jijin', '基金'),
      ('huangjin', '黄金'),
      ('yanglao', '养老金'),
      ('dingqi', '定期'),
      ('gupiao', '股票'),
      ('jinjielc', '进阶理财'),
      ('gengduo', '更多'),
    ];
    final g = _gridMetrics(4);
    Widget cell(int i) {
      final (icon, label) = items[i];
      return SizedBox(
        width: 236 * u,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openService(label),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: g.icon * u,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    _gridIcon(icon, 4, g.icon * u),
                    if (label == '更多')
                      Positioned(
                        top: -28 * u,
                        right: 4 * u,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8 * u, vertical: 3 * u),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8503F),
                            borderRadius: BorderRadius.circular(6 * u),
                          ),
                          child: Text('保玻璃',
                              style: TextStyle(
                                  fontSize: 20 * u,
                                  height: 1.1,
                                  color: Colors.white)),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: g.gap * u),
              Text(label,
                  style: TextStyle(
                      fontSize: g.font * u,
                      height: 1.1,
                      color: const Color(0xFF3F3A37))),
            ],
          ),
        ),
      );
    }

    return Container(
      padding:
          EdgeInsets.fromLTRB(10 * u, g.padTop * u, 10 * u, g.padBottom * u),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF4F7F8)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26 * u)),
      ),
      child: Column(
        children: [
          Row(children: [for (var i = 0; i < 5; i++) cell(i)]),
          SizedBox(height: g.rowGap * u),
          Row(children: [for (var i = 5; i < items.length; i++) cell(i)]),
        ],
      ),
    );
  }

  Widget _sevenDayBanner(double u) {
    u = u * (1206 / 1179);
    return Container(
      height: 392 * u,
      margin: EdgeInsets.fromLTRB(20 * u, 38 * u, 20 * u, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE9ED), Color(0xFFFFF9FA)],
        ),
        borderRadius: BorderRadius.circular(30 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 7 * u,
            child: Center(
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 24 * u, vertical: 5 * u),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFDDE3),
                  borderRadius: BorderRadius.circular(24 * u),
                ),
                child: Text('稳健理财',
                    style: TextStyle(
                        fontSize: 37 * u,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFE8503F))),
              ),
            ),
          ),
          Positioned(
            right: 78 * u,
            top: 58 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Icon(Icons.close,
                  size: 42 * u, color: const Color(0xFF8C8681)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 89 * u,
            child: Center(
              child: Text('7日理财好品，兼具灵活与收益',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                      fontSize: 69 * u,
                      height: 1.0,
                      letterSpacing: 0.15 * u,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF171717))),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 183 * u,
            child: Transform.translate(
              offset: Offset(-3 * u, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, t) in ['超短期', '收益升级', '灵活取用'].indexed) ...[
                    if (i > 0) SizedBox(width: 69 * u),
                    Text(t,
                        style: TextStyle(
                            fontSize: 36 * u,
                            height: 1.0,
                            color: const Color(0xFFC95667))),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            left: 224 * u,
            right: 224 * u,
            top: 247 * u,
            height: 95 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1677FF), Color(0xFF3E8BFF)]),
                  borderRadius: BorderRadius.circular(49 * u),
                ),
                child: Text('去看看',
                    style: TextStyle(
                        fontSize: 44 * u,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickPair(double u) {
    u = u * (1206 / 1179);
    return Padding(
      padding: EdgeInsets.fromLTRB(22 * u, 14 * u, 22 * u, 0),
      child: Row(
        children: [
          Expanded(child: _bluePickCard(u, false)),
          SizedBox(width: 28 * u),
          Expanded(child: _bluePickCard(u, true)),
        ],
      ),
    );
  }

  Widget _bluePickCard(double u, bool stock) {
    return Container(
      height: 460 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 24 * u,
            top: 30 * u,
            child: Text(stock ? '股票自选' : '基金自选',
                style: TextStyle(
                    fontSize: 34 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1677FF))),
          ),
          if (stock) ...[
            Positioned(
              left: 17 * u,
              top: 68 * u,
              child: Row(
                children: [
                  Text('江苏金租',
                      style: TextStyle(
                          fontSize: 44 * u,
                          height: 1.0,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF202124))),
                  SizedBox(width: 16 * u),
                  Text('+2.77 %',
                      style: TextStyle(
                          fontSize: 38 * u,
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE8506B))),
                ],
              ),
            ),
            Positioned(
              left: 17 * u,
              top: 140 * u,
              child: Text('创历史新高',
                  style: TextStyle(
                      fontSize: 50 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF202124))),
            ),
          ] else ...[
            Positioned(
              left: 41 * u,
              top: 67 * u,
              child: Text('泰康安益纯债债券A',
                  style: TextStyle(
                      fontSize: 44 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF202124))),
            ),
            Positioned(
              left: 40 * u,
              top: 133 * u,
              child: Row(
                children: [
                  Text('+2.84%',
                      style: TextStyle(
                          fontSize: 55 * u,
                          height: 1.0,
                          fontFamily: 'AlipayNumber',
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE8506B))),
                  SizedBox(width: 18 * u),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 10 * u, vertical: 3 * u),
                    color: const Color(0xFFEAF2FF),
                    child: Text('超30万人关注',
                        style: TextStyle(
                            fontSize: 28 * u,
                            height: 1.0,
                            color: const Color(0xFF1677FF))),
                  ),
                ],
              ),
            ),
          ],
          Positioned(
            left: (stock ? 28 : 42) * u,
            top: 238 * u,
            child: Text(stock ? '最高价7.88' : '近一年净值增长',
                style: TextStyle(
                    fontSize: 42 * u,
                    height: 1.0,
                    color: const Color(0xFF9299A3))),
          ),
          Positioned(
            left: (stock ? 28 : 42) * u,
            bottom: 63 * u,
            child: Container(
              width: 166 * u,
              height: 76 * u,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF1677FF),
                borderRadius: BorderRadius.circular(33 * u),
              ),
              child: Text('加自选',
                  style: TextStyle(
                      fontSize: 36 * u, height: 1.0, color: Colors.white)),
            ),
          ),
          Positioned(
            right: (stock ? 8 : 20) * u,
            bottom: 20 * u,
            child: SecureImage.asset(
              _wa(stock ? 'blue-stock-candles.png' : 'blue-fund-chart.png'),
              width: (stock ? 230 : 255) * u,
              height: (stock ? 190 : 160) * u,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueIndexStrip(double u) {
    u = u * (1206 / 1179);
    const names = ['道琼斯', '纳斯达克', '标普500'];
    const values = ['52347.55', '25136.27', '7561.67'];
    const changes = ['+0.10%', '-0.91%', '-0.40%'];
    const colors = [
      Color(0xFFD85C70),
      Color(0xFF42A39B),
      Color(0xFF42A39B),
    ];
    return Container(
      height: 190 * u,
      margin: EdgeInsets.fromLTRB(22 * u, 20 * u, 22 * u, 0),
      padding: EdgeInsets.fromLTRB(82 * u, 40 * u, 20 * u, 0),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FD),
        borderRadius: BorderRadius.circular(28 * u),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == 2 ? 12 * u : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${names[i]} ›',
                        style: TextStyle(
                            fontSize: 42 * u,
                            height: 1.0,
                            color: const Color(0xFF42464D))),
                    SizedBox(height: 14 * u),
                    Row(
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(values[i],
                                style: TextStyle(
                                    fontSize: 46 * u,
                                    height: 1.0,
                                    fontFamily: 'AlipayNumber',
                                    color: colors[i])),
                          ),
                        ),
                        SizedBox(width: 12 * u),
                        Text(changes[i],
                            style: TextStyle(
                                fontSize: 28 * u,
                                height: 1.0,
                                color: colors[i])),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _etfHotPair(double u) {
    u = u * (1206 / 1179);
    return Padding(
      padding: EdgeInsets.fromLTRB(62 * u, 20 * u, 62 * u, 0),
      child: Row(
        children: [
          Expanded(flex: 41, child: _blueEtfCard(u)),
          SizedBox(width: 26 * u),
          Expanded(flex: 59, child: _blueHotCard(u)),
        ],
      ),
    );
  }

  Widget _blueEtfCard(double u) {
    const items = [
      ('1', '科创半导...ETF', '-2.62 %'),
      ('2', '通信ET...ETF', '-5.64 %'),
      ('3', '半导体设...ETF', '-2.06 %'),
    ];
    return Container(
      height: 640 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 36 * u,
            top: 26 * u,
            child: RichText(
              text: TextSpan(children: [
                TextSpan(
                    text: '热',
                    style: TextStyle(
                        fontSize: 48 * u,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD85068))),
                TextSpan(
                    text: '门ETF',
                    style: TextStyle(
                        fontSize: 48 * u,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF202124))),
              ]),
            ),
          ),
          for (var i = 0; i < items.length; i++) ...[
            Positioned(
              left: 34 * u,
              top: (120 + i * 140) * u,
              child: Text(items[i].$1,
                  style: TextStyle(
                      fontSize: 78 * u,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      color: i == 0
                          ? const Color(0xFFE96B7B)
                          : const Color(0xFFF3C1C6))),
            ),
            Positioned(
              left: 140 * u,
              top: (118 + i * 140) * u,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(items[i].$2,
                      style: TextStyle(
                          fontSize: 42 * u,
                          height: 1.0,
                          color: const Color(0xFF303238))),
                  SizedBox(height: 22 * u),
                  Text(items[i].$3,
                      style: TextStyle(
                          fontSize: 42 * u,
                          height: 1.0,
                          color: const Color(0xFF42A39B))),
                ],
              ),
            ),
          ],
          Positioned(
            left: 0,
            right: 0,
            bottom: 24 * u,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: i == 0 ? 42 * u : 12 * u,
                    height: 10 * u,
                    margin: EdgeInsets.symmetric(horizontal: 5 * u),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? const Color(0xFF1677FF)
                          : const Color(0xFFD7DEE8),
                      borderRadius: BorderRadius.circular(5 * u),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueHotCard(double u) {
    return Container(
      height: 640 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 36 * u,
            top: 28 * u,
            child: Text('投什么·今日风口',
                style: TextStyle(
                    fontSize: 48 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF202124))),
          ),
          Positioned(
            left: 36 * u,
            top: 136 * u,
            child: Text('石油石化',
                style: TextStyle(
                    fontSize: 64 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202124))),
          ),
          Positioned(
            left: 36 * u,
            top: 224 * u,
            child: Text('+1.94 %',
                style: TextStyle(
                    fontSize: 58 * u,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFE8506B))),
          ),
          Positioned(
            right: 20 * u,
            top: 130 * u,
            child: SecureImage.asset(_wa('blue-oil-chart.png'),
                width: 260 * u, height: 190 * u, fit: BoxFit.contain),
          ),
          Positioned(
            left: 36 * u,
            right: 36 * u,
            bottom: 64 * u,
            height: 250 * u,
            child: Container(
              padding: EdgeInsets.fromLTRB(28 * u, 28 * u, 28 * u, 0),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5FA),
                borderRadius: BorderRadius.circular(18 * u),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SecureImage.asset(_wa('blue-hot-diamond.png'),
                          width: 48 * u, height: 48 * u, fit: BoxFit.contain),
                      SizedBox(width: 12 * u),
                      Text('石油石化大涨',
                          style: TextStyle(
                              fontSize: 42 * u,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF303238))),
                    ],
                  ),
                  SizedBox(height: 24 * u),
                  Text('中东局势波谲云诡，国际油价维持高位',
                      style: TextStyle(
                          fontSize: 36 * u,
                          height: 1.45,
                          color: const Color(0xFF6B7684))),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24 * u,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: i == 0 ? 42 * u : 12 * u,
                    height: 10 * u,
                    margin: EdgeInsets.symmetric(horizontal: 5 * u),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? const Color(0xFF1677FF)
                          : const Color(0xFFD7DEE8),
                      borderRadius: BorderRadius.circular(5 * u),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueBottomTabs(double u) {
    u = u * (1206 / 1179);
    return SizedBox(
      height: 180 * u,
      child: Row(
        children: [
          for (final item in const ['理财好品', '理财服务', '盘友圈'])
            Expanded(
              child: Center(
                child: Text(item,
                    style: TextStyle(
                        fontSize: 44 * u,
                        height: 1.0,
                        fontWeight:
                            item == '盘友圈' ? FontWeight.w700 : FontWeight.w500,
                        color: const Color(0xFF24262B))),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- 黑卡各等级专用板块 ----------------

  Widget _hotspotCard(double u) {
    u = u * (1206 / 1080);
    return Container(
      margin: EdgeInsets.fromLTRB(44 * u, 26 * u, 44 * u, 0),
      height: 640 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24 * u),
      ),
      padding: EdgeInsets.fromLTRB(34 * u, 30 * u, 34 * u, 0),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Opacity(
              opacity: 0.82,
              child: SecureImage.asset(
                _wa('hotspot-newspaper-alpha.png'),
                width: 210 * u,
                height: 225 * u,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 12 * u, vertical: 4 * u),
                    decoration: BoxDecoration(
                      color: const Color(0xFF806452),
                      borderRadius: BorderRadius.circular(7 * u),
                    ),
                    child: Text('热评',
                        style:
                            TextStyle(fontSize: 28 * u, color: Colors.white)),
                  ),
                  SizedBox(width: 14 * u),
                  Text('2026年9月30日更新',
                      style: TextStyle(
                          fontSize: 28 * u, color: const Color(0xFF9A928D))),
                ],
              ),
              SizedBox(height: 20 * u),
              Text('国庆长假，投资何去何从？',
                  style: TextStyle(
                      fontSize: 54 * u,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2E2A28))),
              SizedBox(height: 18 * u),
              Text(
                  '国庆长假前A股成交额创一年多新低，机构复盘建议“持股过节”。同时，债券基金假期计息，在长假前的交易时段买入可享假期收益。',
                  style: TextStyle(
                      fontSize: 34 * u,
                      height: 1.4,
                      color: const Color(0xFF6B625C))),
              const Spacer(),
              Row(
                children: [
                  Text('影响维度：',
                      style: TextStyle(
                          fontSize: 30 * u, color: const Color(0xFF9A928D))),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 12 * u, vertical: 3 * u),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1EA),
                      borderRadius: BorderRadius.circular(5 * u),
                    ),
                    child: Text('国内市场',
                        style: TextStyle(
                            fontSize: 28 * u, color: const Color(0xFFE8503F))),
                  ),
                  const Spacer(),
                  Container(
                    height: 68 * u,
                    padding: EdgeInsets.symmetric(horizontal: 28 * u),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7A5B45),
                      borderRadius: BorderRadius.circular(34 * u),
                    ),
                    child: Text('查看报告',
                        style:
                            TextStyle(fontSize: 32 * u, color: Colors.white)),
                  ),
                ],
              ),
              SizedBox(height: 26 * u),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fundPair(double u, {required String rankSub}) {
    u = u * (1206 / 1080);
    final rankTitle = _rankTitle ?? (_s.blackLevel == 3 ? '领航清单' : '基金排行');
    return Padding(
      padding: EdgeInsets.fromLTRB(32 * u, 18 * u, 32 * u, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              height: 345 * u,
              padding: EdgeInsets.fromLTRB(35 * u, 35 * u, 35 * u, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20 * u),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('基金自选',
                      style: TextStyle(
                          fontSize: 46 * u,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E2A28))),
                  SizedBox(height: 16 * u),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _editText('修改自选基金名称', _watchName, (v) => _watchName = v),
                    child: Text(_watchName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 32 * u, color: const Color(0xFF6B625C))),
                  ),
                  SizedBox(height: 14 * u),
                  Row(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            _editText('修改自选涨跌幅', _watchPct, (v) => _watchPct = v),
                        child: Text(_watchPct,
                            style: TextStyle(
                                fontSize: 50 * u,
                                height: 1.1,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF12A47A))),
                      ),
                      SizedBox(width: 12 * u),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            _editText('修改自选标签', _watchTag, (v) => _watchTag = v),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10 * u, vertical: 3 * u),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF5EC),
                            borderRadius: BorderRadius.circular(5 * u),
                          ),
                          child: Text(_watchTag,
                              style: TextStyle(
                                  fontSize: 24 * u,
                                  color: const Color(0xFF5C8F4A))),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12 * u),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _editText(
                        '修改收益周期', _watchPeriod, (v) => _watchPeriod = v),
                    child: Text(_watchPeriod,
                        style: TextStyle(
                            fontSize: 28 * u, color: const Color(0xFF9A928D))),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 24 * u),
          Expanded(
            child: Container(
              height: 345 * u,
              padding: EdgeInsets.fromLTRB(35 * u, 35 * u, 35 * u, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20 * u),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _editText('修改排行标题', rankTitle, (v) => _rankTitle = v),
                    child: Text(rankTitle,
                        style: TextStyle(
                            fontSize: 46 * u,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2E2A28))),
                  ),
                  SizedBox(height: 16 * u),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _editText('修改排行副标题', _rankSubText,
                        (v) => _rankSubText = v),
                    child: Text(_rankSubText,
                        style: TextStyle(
                            fontSize: 28 * u, color: const Color(0xFF9A928D))),
                  ),
                  SizedBox(height: 20 * u),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _editText('修改排行第一行', _rank1Text, (v) => _rank1Text = v),
                    child: Text(_rank1Text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 32 * u, color: const Color(0xFFE8503F))),
                  ),
                  SizedBox(height: 14 * u),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _editText('修改排行第二行', _rank2Text, (v) => _rank2Text = v),
                    child: Text(_rank2Text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 32 * u, color: const Color(0xFFE8503F))),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bigFundCard(double u) {
    final lv = _s.blackLevel;
    final name =
        _bigFundName ?? (lv == 6 ? '星图汇景MTT50E...' : '星图中证半导体产...');
    final pct = _bigFundPct ?? (lv == 6 ? '+5.70%' : '+83.73%');
    final sub = _bigFundSub ??
        (lv == 6
            ? '超10万人自选 年度绿优基'
            : (lv == 5 ? '本周超60万人浏览  高性价比' : '本基金超60万人浏览 高性价比'));
    return Container(
      margin: EdgeInsets.fromLTRB(44 * u, (lv == 5 ? 20 : 26) * u, 44 * u, 0),
      height: (lv == 6 ? 830 : (lv == 5 ? 218 : 320)) * u,
      padding: EdgeInsets.fromLTRB(30 * u, 12 * u, (lv == 5 ? 36 : 30) * u, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: lv == 5
            ? BorderRadius.vertical(top: Radius.circular(24 * u))
            : BorderRadius.circular(24 * u),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.translate(
                offset: Offset(0, lv == 5 ? 27 * u : 0),
                child: Text('基金\n自选',
                    style: TextStyle(
                        fontSize: 36 * u,
                        height: lv == 5 ? 1.95 : 1.3,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2E2A28))),
              ),
              SizedBox(width: (lv == 5 ? 66 : 24) * u),
              Expanded(
                child: Transform.translate(
                  offset: Offset(0, lv == 5 ? 33 * u : 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editText(
                            '修改基金名称', name, (v) => _bigFundName = v),
                        child: Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: (lv == 5 ? 38 : 34) * u,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF2E2A28))),
                      ),
                      SizedBox(height: 10 * u),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editText(
                            '修改基金推荐语', sub, (v) => _bigFundSub = v),
                        child: Container(
                          padding: lv == 5
                              ? EdgeInsets.symmetric(
                                  horizontal: 8 * u, vertical: 4 * u)
                              : EdgeInsets.zero,
                          decoration: lv == 5
                              ? BoxDecoration(
                                  color: const Color(0xFFF6F0E8),
                                  borderRadius: BorderRadius.circular(5 * u),
                                )
                              : null,
                          child: Text(sub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: (lv == 5 ? 26 : 24) * u,
                                  color: const Color(0xFF9A928D))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('详情',
                      style: TextStyle(
                          fontSize: 26 * u,
                          color: lv == 5
                              ? const Color(0xFF9A928D)
                              : const Color(0xFF1677FF))),
                  SizedBox(height: (lv == 5 ? 9 : 2) * u),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _editText('修改涨跌幅', pct, (v) => _bigFundPct = v),
                    child: Text(pct,
                        style: TextStyle(
                            fontSize: (lv == 5 ? 48 : 44) * u,
                            height: 1.1,
                            fontWeight:
                                lv == 5 ? FontWeight.w500 : FontWeight.w600,
                            color: const Color(0xFFE8503F))),
                  ),
                  SizedBox(height: 1 * u),
                  Text('近6个月涨跌幅',
                      style: TextStyle(
                          fontSize: 22 * u, color: const Color(0xFF9A928D))),
                ],
              ),
            ],
          ),
          if (lv != 5) ...[
            SizedBox(height: 30 * u),
            Container(height: 1 * u, color: const Color(0xFFEFF1F5)),
            const Spacer(),
            Align(
              alignment: Alignment.center,
              child: SecureImage.asset(_wa('fund-logo.png'),
                  width: 240 * u, height: 60 * u, fit: BoxFit.contain),
            ),
            SizedBox(height: 40 * u),
          ],
        ],
      ),
    );
  }

  Widget _fundTipBar(double u) {
    final lv = _s.blackLevel;
    final tipTitle = _tipTitle ??
        (lv == 5
            ? '基金上报盘面新变化，投资体验不错'
            : (lv == 6 ? '本基金连年正收益，投资体验不错' : '基金上报提振市场变化，投资体验不错'));
    final tipSub = _tipSub ??
        (lv == 5
            ? '市场认可度进一步提高，基金有什么亮点？'
            : (lv == 6 ? '连续3年取得正收益，产品都有什么亮点？' : '市场认可度进一步提高，基金有什么亮点？'));
    if (lv == 5) {
      return Container(
        height: 222 * u,
        margin: EdgeInsets.fromLTRB(44 * u, 0, 44 * u, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24 * u)),
        ),
        child: Container(
          height: 167 * u,
          margin: EdgeInsets.symmetric(horizontal: 11 * u),
          padding: EdgeInsets.fromLTRB(45 * u, 24 * u, 42 * u, 0),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F9),
            borderRadius: BorderRadius.circular(16 * u),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipOval(
                    child: SecureImage.asset(_wa('advisor-s1.png'),
                        width: 40 * u, height: 40 * u, fit: BoxFit.cover),
                  ),
                  SizedBox(width: 32 * u),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 4 * u),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            _editText('修改上报标题', tipTitle, (v) => _tipTitle = v),
                        child: Text(tipTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 37 * u,
                                letterSpacing: -0.7 * u,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF9F5458))),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 16 * u),
                    child: Text('去了解 ›',
                        style: TextStyle(
                            fontSize: 26 * u, color: const Color(0xFF8A9BA8))),
                  ),
                ],
              ),
              SizedBox(height: 12 * u),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _editText('修改上报副标题', tipSub, (v) => _tipSub = v),
                child: Text(tipSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 36 * u, color: const Color(0xFF9A928D))),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      margin: EdgeInsets.fromLTRB(44 * u, 24 * u, 44 * u, 0),
      padding: EdgeInsets.fromLTRB(28 * u, 24 * u, 28 * u, 24 * u),
      decoration: BoxDecoration(
        // 原版 S1「基金上报」直接印在页面浅灰底上，没有白色卡片
        color: lv == 5 ? Colors.transparent : Colors.white,
        borderRadius: BorderRadius.circular(20 * u),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 14 * u,
            height: 14 * u,
            margin: EdgeInsets.only(top: 12 * u),
            decoration: const BoxDecoration(
                color: Color(0xFFE8503F), shape: BoxShape.circle),
          ),
          SizedBox(width: 14 * u),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _editText('修改上报标题', tipTitle, (v) => _tipTitle = v),
                  child: Text(tipTitle,
                      style: TextStyle(
                          fontSize: 28 * u, color: const Color(0xFF2E2A28))),
                ),
                SizedBox(height: 8 * u),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      _editText('修改上报副标题', tipSub, (v) => _tipSub = v),
                  child: Text(tipSub,
                      style: TextStyle(
                          fontSize: 24 * u, color: const Color(0xFF9A928D))),
                ),
              ],
            ),
          ),
          SizedBox(width: 12 * u),
          Text('去了解',
              style:
                  TextStyle(fontSize: 24 * u, color: const Color(0xFF1677FF))),
        ],
      ),
    );
  }

  Widget _cardTabs(double u) {
    return Row(
      children: [
        Container(
          height: 84 * u,
          padding: EdgeInsets.symmetric(horizontal: 52 * u),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24 * u)),
          ),
          child: Text('市场',
              style: TextStyle(
                  fontSize: 40 * u,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2E2A28))),
        ),
        SizedBox(width: 20 * u),
        Text('尊享服务',
            style: TextStyle(fontSize: 36 * u, color: const Color(0xFF8E8E93))),
      ],
    );
  }

  Widget _subServiceRow(double u) {
    final items = [
      ('service-calendar.png', '服务日历'),
      ('service-xin.png', '鑫服务'),
      ('member-icon.png', '黑卡V中心'),
      ('service-gift.png', '邀请有礼'),
    ];
    return Container(
      color: const Color(0xFFF1F2F6),
      padding: EdgeInsets.fromLTRB(8 * u, 8 * u, 8 * u, 10 * u),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: Container(
                  height: 100 * u,
                  margin: EdgeInsets.symmetric(horizontal: 4 * u),
                  padding: EdgeInsets.fromLTRB(12 * u, 10 * u, 6 * u, 6 * u),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFF5F5F7)],
                    ),
                    borderRadius: BorderRadius.circular(14 * u),
                  ),
                  child: Stack(
                    children: [
                      Text(items[i].$2,
                          style: TextStyle(
                              fontSize: 21 * u,
                              color: const Color(0xFF3F3A37))),
                      Positioned(
                        right: 4 * u,
                        bottom: 2 * u,
                        child: _tint(
                            SecureImage.asset(_wa(items[i].$1),
                                width: 70 * u, height: 70 * u),
                            const Color(0xFF9BA1AA),
                            gain: 1.55),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _diamondBanner(double u) {
    u = u * (1206 / 1080);
    return Container(
      margin: EdgeInsets.fromLTRB(32 * u, 26 * u, 32 * u, 0),
      height: 246 * u,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20 * u),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showAppToast(context, '模拟页面'),
          child: SecureImage.asset(
            _wa('v3-gift-banner.png'),
            width: double.infinity,
            height: 246 * u,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _refinedBanner(double u) {
    return Container(
      margin: EdgeInsets.fromLTRB(35 * u, 26 * u, 35 * u, 0),
      padding: EdgeInsets.fromLTRB(26 * u, 22 * u, 26 * u, 22 * u),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20 * u),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('财富黑卡臻选',
                  style: TextStyle(
                      fontSize: 34 * u,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2E2A28))),
              SizedBox(width: 14 * u),
              Text('大额长期配置选择',
                  style: TextStyle(
                      fontSize: 26 * u, color: const Color(0xFF9A928D))),
              const Spacer(),
              Text('详细了解 ›',
                  style: TextStyle(
                      fontSize: 24 * u, color: const Color(0xFF9A928D))),
            ],
          ),
          SizedBox(height: 20 * u),
          Row(
            children: [
              for (final t in ['绝对收益考核', '5年表现稳定', '产品容量有限']) ...[
                SecureImage.asset(_wa('certificate.png'),
                    width: 30 * u, height: 30 * u),
                SizedBox(width: 8 * u),
                Text(t,
                    style: TextStyle(
                        fontSize: 26 * u, color: const Color(0xFF6B625C))),
                SizedBox(width: 22 * u),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _openService(String label) {
    if (label == '余额宝') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbYuebaoPage()));
    } else if (label == '基金') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbFundMainPage()));
    } else if (label == '黄金') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbGoldPage()));
    } else {
      Navigator.of(context).push(
          AppPageRoute(builder: (_) => ZfbWealthServicePage(title: label)));
    }
  }

  Future<void> _pickCommunityImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null && mounted)
      setState(() => _communityImage = File(picked.path));
  }

  Future<void> _editIndex(int index, bool valueField) async {
    final names = ['上证指数', '道琼斯', '纳斯达克'];
    final values = [_s.blackIdxVal1, _s.blackIdxVal2, _s.blackIdxVal3];
    final changes = [_s.blackIdxChg1, _s.blackIdxChg2, _s.blackIdxChg3];
    final result = await _showEditor(
      title: valueField ? '自定义${names[index]}' : '自定义${names[index]}涨跌幅',
      subtitle: '请输入要显示的数据',
      initial: valueField ? values[index] : changes[index],
    );
    if (result == null) return;
    if (index == 0) {
      _s.setBlackLicai(
          idxVal1: valueField ? result : null,
          idxChg1: valueField ? null : result);
    } else if (index == 1) {
      _s.setBlackLicai(
          idxVal2: valueField ? result : null,
          idxChg2: valueField ? null : result);
    } else {
      _s.setBlackLicai(
          idxVal3: valueField ? result : null,
          idxChg3: valueField ? null : result);
    }
  }

  Future<void> _editNumber({
    required String title,
    required int value,
    required ValueChanged<int> onSaved,
  }) async {
    final result = await _showEditor(
      title: title,
      subtitle: '支持中文和负数输入，如: 好几个亿',
      initial: fenTz0(value),
      keyboardType:
          const TextInputType.numberWithOptions(decimal: true, signed: true),
    );
    if (result == null) return;
    final parsed = parseFen(result);
    if (parsed != null) onSaved(parsed);
  }

  Future<void> _editFamily() async {
    final result = await _showEditor(
      title: '自定义家庭保障',
      initial: '${_s.blackFamilyNum}',
      keyboardType: TextInputType.number,
    );
    final parsed = result == null ? null : int.tryParse(result);
    if (parsed != null) _s.setBlackLicai(familyNum: parsed);
  }

  Future<void> _editName() async {
    final result = await _showEditor(
      title: '自定义艺术签名',
      subtitle: '比如林小思是LinXiaoSi，记得每个字拼音首字母大写',
      initial: _s.blackLicaiName,
    );
    if (result != null) _s.setBlackLicai(licaiName: result);
  }

  /// 解析自定义金额：支持负数/小数/中文数字与 万/亿（如「好几个亿」）
  static int? _parseAmountFen(String raw) {
    var t = raw.trim().replaceAll(RegExp(r'[,，\s¥￥]'), '');
    if (t.isEmpty) return null;
    var neg = false;
    if (t.startsWith('-') || t.startsWith('−') || t.startsWith('负')) {
      neg = true;
      t = t.substring(1);
    }
    if (t.isEmpty) return null;
    if (RegExp(r'^\d+(\.\d+)?$').hasMatch(t)) {
      final v = double.tryParse(t);
      if (v == null || !v.isFinite) return null;
      final fen = (v * 100).round();
      return neg ? -fen : fen;
    }
    const cnDigits = <String, int>{
      '零': 0, '〇': 0, '一': 1, '壹': 1, '二': 2, '两': 2, '贰': 2,
      '三': 3, '叁': 3, '四': 4, '肆': 4, '五': 5, '伍': 5, '六': 6,
      '陆': 6, '七': 7, '柒': 7, '八': 8, '捌': 8, '九': 9, '玖': 9,
    };
    const cnSmall = <String, int>{
      '十': 10, '拾': 10, '百': 100, '佰': 100, '千': 1000, '仟': 1000,
    };
    const cnBig = <String, double>{'万': 1e4, '萬': 1e4, '亿': 1e8, '億': 1e8};
    double total = 0, section = 0, num = 0;
    var hasNum = false;
    var any = false;
    var i = 0;
    while (i < t.length) {
      final ch = t[i];
      if (RegExp(r'[0-9.]').hasMatch(ch)) {
        final m = RegExp(r'^\d+\.?\d*').firstMatch(t.substring(i));
        if (m == null) {
          i++;
          continue;
        }
        num = double.tryParse(m.group(0)!) ?? 0;
        hasNum = true;
        any = true;
        i += m.group(0)!.length;
        if (i < t.length) {
          final nx = t[i];
          if (cnBig.containsKey(nx)) {
            total += num * cnBig[nx]!;
            num = 0;
            hasNum = false;
            i++;
          } else if (cnSmall.containsKey(nx)) {
            section += num * cnSmall[nx]!;
            num = 0;
            hasNum = false;
            i++;
          }
        }
        continue;
      }
      if (cnDigits.containsKey(ch)) {
        num = num * 10 + cnDigits[ch]!;
        hasNum = true;
        any = true;
        i++;
        continue;
      }
      if (cnSmall.containsKey(ch)) {
        if (!hasNum) num = 1;
        section += num * cnSmall[ch]!;
        num = 0;
        hasNum = false;
        any = true;
        i++;
        continue;
      }
      if (cnBig.containsKey(ch)) {
        section += num;
        if (section == 0 && !hasNum) section = 1;
        total += section * cnBig[ch]!;
        section = 0;
        num = 0;
        hasNum = false;
        any = true;
        i++;
        continue;
      }
      i++;
    }
    if (!any) return null;
    total += section + num;
    final fen = (total * 100).round();
    return neg ? -fen : fen;
  }

  /// 黑卡修改数据弹窗（复用与原版 1080px 实测一致的弹窗尺寸与样式）
  Future<String?> _showEditor({
    required String title,
    String? subtitle,
    String initial = '',
    TextInputType? keyboardType,
  }) async {
    final isInteger = keyboardType == TextInputType.number;
    return showZfbBlackDataDialog(
      context,
      title: title,
      subtitle: subtitle,
      initial: initial,
      integer: isInteger,
      confirmValidator: (t) {
        if (t.trim().isEmpty) return false;
        if (title == '自定义余额') return _parseAmountFen(t) != null;
        if (title.contains('收益') || title.contains('金额') || title.contains('余额')) {
          return parseFen(t) != null;
        }
        if (title == '自定义家庭保障' || title.contains('数量')) {
          final v = int.tryParse(t.trim());
          return v != null && v >= 0;
        }
        return true;
      },
    );
  }

  Future<void> _showTotalActions() async {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final action = await showAppSheet<String>(
      context: context,
      useSafeArea: false,
      showDragHandle: false,
      barrierColor: const Color(0x66000000),
      shape: const RoundedRectangleBorder(),
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 31 * u),
          Text('点击页面头部可智能改全部余额',
              style:
                  TextStyle(fontSize: 25 * u, color: const Color(0xFF9A938E))),
          SizedBox(height: 22 * u),
          _sheetAction(u, '自定义余额', () => Navigator.pop(sheetContext, 'custom')),
          _sheetAction(u, '秒变千万富翁', () => Navigator.pop(sheetContext, 'rich')),
          _sheetAction(
            u,
            _chargeEnabled ? '关闭充电加余额' : '开启充电加余额',
            () => Navigator.pop(sheetContext, 'charge'),
            subtitle: '手机充电时余额嘎嘎往上涨',
            height: 126,
          ),
          Container(height: 17 * u, color: const Color(0xFFF5F5F5)),
          _sheetAction(u, '取消', () => Navigator.pop(sheetContext), height: 111),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'custom') {
      final result = await _showEditor(
        title: '自定义余额',
        subtitle: '支持中文和负数输入，如: 好几个亿',
        initial: _s.blackMoneyTotalText.isEmpty
            ? fenTz0(_s.blackMoneyTotal)
            : _s.blackMoneyTotalText,
      );
      if (result != null) {
        final fen = _parseAmountFen(result);
        if (fen != null) {
          // 与原版一致：解析数值 → 千分位两位小数展示，并按原收益率重算昨日收益
          final t0 = _s.blackMoneyTotal;
          final e0 = _s.blackEarn;
          final newEarn = t0 > 0 ? (fen * e0 / t0).round() : e0;
          _s.setBlackLicai(moneyTotal: fen, moneyTotalText: '', earn: newEarn);
        }
      }
    } else if (action == 'rich') {
      _s.setBlackLicai(moneyTotal: 1000000000, moneyTotalText: '');
    } else if (action == 'charge') {
      setState(() => _chargeEnabled = !_chargeEnabled);
      showAppToast(context, _chargeEnabled ? '已开启充电加余额' : '已关闭充电加余额');
    }
  }

  Future<void> _showWalletSettings() async {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final level = switch (_s.blackLevel) {
      1 => 'V1先享',
      2 => 'V2',
      3 => 'V3',
      4 => '普通蓝色',
      5 => 'S1',
      6 => 'S2',
      _ => 'V1',
    };
    final action = await showAppSheet<String>(
      context: context,
      useSafeArea: false,
      showDragHandle: false,
      barrierColor: const Color(0x66000000),
      shape: const RoundedRectangleBorder(),
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _sheetAction(u, '调节字体大小', () => Navigator.pop(sheetContext, 'font'),
              height: 105),
          _sheetAction(
              u, '修改财富黑卡等级', () => Navigator.pop(sheetContext, 'level'),
              subtitle: '当前等级: $level', height: 122),
          if (_s.blackLevel != 4)
            _sheetAction(
                u, '设置过期天数', () => Navigator.pop(sheetContext, 'expiry'),
                height: 105),
          _sheetAction(
              u, '一键变超级有钱人', () => Navigator.pop(sheetContext, 'superRich'),
              height: 105),
          _sheetAction(u, '一键变有钱人', () => Navigator.pop(sheetContext, 'rich'),
              height: 105),
          _sheetAction(u, '一键变穷人', () => Navigator.pop(sheetContext, 'poor'),
              height: 105),
          _sheetAction(
              u, '修改搜索框文字', () => Navigator.pop(sheetContext, 'search'),
              height: 105),
          _sheetAction(u, _advisorVisible ? '隐藏理财师板块' : '显示理财师板块',
              () => Navigator.pop(sheetContext, 'advisor'),
              height: 105),
          _sheetAction(u, _memberVisible ? '隐藏黑卡轮播图' : '显示黑卡轮播图',
              () => Navigator.pop(sheetContext, 'member'),
              height: 105),
          Container(height: 16 * u, color: const Color(0xFFF5F5F5)),
          _sheetAction(u, '取消', () => Navigator.pop(sheetContext), height: 105),
        ],
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'font':
        final result = await _showEditor(
          title: '调节字体大小',
          subtitle: '请输入字体缩放比例（0.8～1.4）',
          initial: _fontScale.toStringAsFixed(1),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        );
        final scale = result == null ? null : double.tryParse(result);
        if (scale != null) {
          setState(() => _fontScale = scale.clamp(0.8, 1.4));
        }
      case 'level':
        await _showLevelMenu();
      case 'expiry':
        final result = await _showEditor(
          title: '设置过期天数',
          subtitle: '请输入财富黑卡剩余天数',
          initial: '$_expiryDays',
          keyboardType: TextInputType.number,
        );
        final days = result == null ? null : int.tryParse(result);
        if (days != null && days >= 0) {
          setState(() => _expiryDays = days);
        }
      case 'superRich':
        _s.setBlackLicai(
            moneyTotal: 1051336242,
            moneyTotalText: '',
            earn: 65183,
            familyNum: 15);
      case 'rich':
        _s.setBlackLicai(
            moneyTotal: 54061059, moneyTotalText: '', earn: 3352, familyNum: 9);
      case 'poor':
        _s.setBlackLicai(
            moneyTotal: 30822, moneyTotalText: '', earn: 2, familyNum: 0);
      case 'search':
        final result = await _showEditor(
          title: '修改搜索框文字',
          subtitle: '请输入搜索框提示文字',
          initial: _hintText,
        );
        if (result != null) setState(() => _editedHint = result);
      case 'advisor':
        setState(() => _advisorVisible = !_advisorVisible);
      case 'member':
        setState(() => _memberVisible = !_memberVisible);
    }
  }

  Widget _sheetAction(double u, String text, VoidCallback onTap,
      {String? subtitle, double height = 110, double fontSize = 39}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height * u,
        width: double.infinity,
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text,
                style: TextStyle(
                    fontSize: fontSize * u, color: const Color(0xFF383331))),
            if (subtitle != null) ...[
              SizedBox(height: 5 * u),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 23 * u, color: const Color(0xFF9A938E))),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showLevelMenu() => showZfbBlackLevelMenu(context);
}

/// 财富黑卡等级菜单（理财页徽章点击 / 我的页长按「支付宝会员」均可打开）
Future<void> showZfbBlackLevelMenu(BuildContext context) async {
    final _s = ZfbThemeStore.instance;
    final u = MediaQuery.sizeOf(context).width / 1206;
    final items = [
      ('普通蓝色主题', ''),
      ('V1先享版', '获得方式：曾经有活动可免费领取'),
      ('V1', '获得方式：近30天平均资产30万即可达成'),
      ('V2', '获得方式：近30天平均资产50万即可达成'),
      ('V3', '获得方式：近30天平均资产100万即可达成'),
      ('S1', '黑曜理财师专属服务'),
      ('S2', '黑曜挚友专属服务'),
    ];
    final levels = [4, 1, 0, 2, 3, 5, 6];
    final selected = await showAppSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      showDragHandle: false,
      barrierColor: const Color(0x66000000),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u))),
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(sheetContext, i),
              child: Container(
                height: (i == 0 ? 188 : 214) * u,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                      bottom: BorderSide(color: Color(0xFFF0EFEE), width: 1)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(items[i].$1,
                        style: TextStyle(
                            fontSize: 64 * u,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF3B3532))),
                    if (items[i].$2.isNotEmpty) ...[
                      SizedBox(height: 22 * u),
                      Text(items[i].$2,
                          style: TextStyle(
                              fontSize: 43 * u,
                              color: const Color(0xFF96908B))),
                    ],
                  ],
                ),
              ),
            ),
          Container(height: 29 * u, color: const Color(0xFFF5F5F5)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(sheetContext),
            child: Container(
              height: 190 * u,
              width: double.infinity,
              color: Colors.white,
              alignment: Alignment.center,
              child: Text('取消',
                  style: TextStyle(
                      fontSize: 64 * u, color: const Color(0xFF383331))),
            ),
          ),
        ],
      ),
    );
    if (selected != null) {
      final lv = levels[selected];
      _s.setBlackLicai(level: lv);
      // 原版「普通蓝色主题」= 普通支付宝蓝色主题；其余等级为财富黑卡黑金版。
      _s.setBlack(lv != 4);
    }
}

class _MoneyCellData {
  final String label;
  final String value;
  final VoidCallback onTap;
  final String? earn;
  final VoidCallback? onEarnTap;

  const _MoneyCellData(this.label, this.value, this.onTap,
      {this.earn, this.onEarnTap});
}

/// 总资产右侧的眼睛图标，直接使用资源包内的原版素材。
class _HeaderEyeIcon extends StatelessWidget {
  final double width;
  final bool off;
  final bool dark;
  final bool blue;

  const _HeaderEyeIcon({
    required this.width,
    this.off = false,
    this.dark = false,
    this.blue = false,
  });

  @override
  Widget build(BuildContext context) {
    final name = dark
        ? (off ? 'dark-eye-off.png' : 'dark-eye.png')
        : blue
            ? (off ? 'blue-eye-off-white.png' : 'blue-eye-white.png')
            : (off ? 'eye-off-gray.png' : 'eye-gray.png');
    return SecureImage.asset(_wa(name), width: width, fit: BoxFit.contain);
  }
}

/// “免费升级保障”前的盾牌，直接使用资源包内的原版素材。
class _HeaderShieldIcon extends StatelessWidget {
  final double size;
  final bool dark;
  final bool blue;

  const _HeaderShieldIcon({
    required this.size,
    this.dark = false,
    this.blue = false,
  });

  @override
  Widget build(BuildContext context) {
    final image = SecureImage.asset(
      _wa('shield-white.png'),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
    if (blue || dark) return image;
    // 金色主题原版为灰盾白勾（实测 #4C4C4C），对勾保留镂空透出白底。
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(Color(0xFF4C4C4C), BlendMode.srcIn),
      child: image,
    );
  }
}

/// 搜索框右侧的“钱包 / ¥”图标，使用资源包内的透明原版切图。
class _WalletYenIcon extends StatelessWidget {
  final double size;
  final Color color;

  const _WalletYenIcon({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      child: SecureImage.asset(
        _wa('wallet-s1-gold.png'),
        width: size,
        height: size * (51 / 44),
        fit: BoxFit.fill,
      ),
    );
  }
}

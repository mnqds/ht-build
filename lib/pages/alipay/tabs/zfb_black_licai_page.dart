import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/app_transitions.dart';
import '../../../widgets/common/ui.dart';
import '../zfb_fund_main_page.dart';
import '../zfb_yuebao_page.dart';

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

/// 新版星图理财页，所有坐标以原版 1206px 截图为基准。
class ZfbBlackLicaiPage extends StatefulWidget {
  const ZfbBlackLicaiPage({super.key});

  @override
  State<ZfbBlackLicaiPage> createState() => _ZfbBlackLicaiPageState();
}

class _ZfbBlackLicaiPageState extends State<ZfbBlackLicaiPage> {
  static const _hints = ['重仓星图科技的基金'];
  final _s = ZfbThemeStore.instance;

  Timer? _hintTimer;
  int _hintIndex = 0;
  bool _expanded = false;
  bool _hidden = false;
  bool _rewardVisible = true;
  bool _chargeEnabled = false;
  bool _advisorVisible = true;
  bool _memberVisible = true;
  double _fontScale = 1.0;
  int _expiryDays = 0;
  String _hintText = _hints[0];
  File? _communityImage;

  @override
  void initState() {
    super.initState();
    _hintTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted)
        setState(() => _hintIndex = (_hintIndex + 1) % _hints.length);
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  bool get _isBlue => _s.blackLevel == 2 || _s.blackLevel == 4;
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
                color: const Color(0xFFF1F2F6),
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
    return SizedBox(
      height: 120 * u,
      child: Stack(
        children: [
          Positioned(
            left: 30 * u,
            top: 44 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: Image.asset(_wa('assistant2.png'),
                  width: 44 * u, height: 52 * u),
            ),
          ),
          Positioned(
            left: 103 * u,
            right: 96 * u,
            top: 46 * u,
            height: 61 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(31 * u),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: 14 * u,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          width: 44 * u,
                          height: 32 * u,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF4E33),
                            borderRadius: BorderRadius.circular(6 * u),
                          ),
                          child: Text('热',
                              style: TextStyle(
                                  fontSize: 20 * u,
                                  height: 1.0,
                                  color: Colors.white)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 70 * u,
                      right: 80 * u,
                      top: 0,
                      bottom: 0,
                      child: Align(
                        alignment: Alignment.centerLeft,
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
                            key: ValueKey(_hintIndex),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  _hintText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 26 * u,
                                      color: const Color(0xFF2B2B2B)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 22 * u,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Image.asset(_wa('search-original.png'),
                            width: 38 * u, height: 38 * u),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 24 * u,
            top: 48 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showWalletSettings,
              child: _WalletYenIcon(size: 44 * u, color: _searchIconColor),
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
    final lv = _s.blackLevel;
    final label = switch (lv) {
      4 => const Color(0xFFE4F0FF),
      2 => const Color(0xFF45566F),
      5 => const Color(0xFFD7C4AF),
      6 => const Color(0xFFC9B7A6),
      _ => const Color(0xFF8B8989),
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
      height: (lv == 4 ? 149 : 172) * u,
      child: Stack(
        children: [
          Positioned(
            left: 24 * u,
            top: 17 * u,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showTotalActions,
                  child: Text('总资产(元)',
                      style: TextStyle(fontSize: 24 * u, color: label)),
                ),
                SizedBox(width: 9 * u),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _hidden = !_hidden),
                  child: SizedBox(
                    width: 42 * u,
                    height: 42 * u,
                    child: Center(
                      child: _HeaderEyeIcon(
                          width: 34 * u,
                          off: _hidden,
                          dark: _isDark,
                          blue: _isBlue),
                    ),
                  ),
                ),
                SizedBox(width: 12 * u),
                Container(
                  height: 42 * u,
                  padding: EdgeInsets.only(left: 12 * u, right: 14 * u),
                  decoration: BoxDecoration(
                    color: capsule,
                    borderRadius: BorderRadius.circular(21 * u),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _HeaderShieldIcon(
                          size: 22 * u, dark: _isDark, blue: _isBlue),
                      SizedBox(width: 8 * u),
                      Text('免费升级保障',
                          style: TextStyle(
                              fontSize: 21 * u,
                              color: _isDark
                                  ? label
                                  : (lv == 4
                                      ? Colors.white
                                      : const Color(0xFF453D37)))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 880 * u,
            top: 25 * u,
            width: 200 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '修改昨日收益',
                value: _s.blackEarn,
                onSaved: (v) => _s.setBlackLicai(earn: v),
              ),
              child: Center(
                child: Text('昨日收益',
                    style: TextStyle(fontSize: 24 * u, color: label)),
              ),
            ),
          ),
          Positioned(
            left: 1042 * u,
            top: 25 * u,
            width: 160 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editFamily,
              child: Center(
                child: Text('家庭保障',
                    style: TextStyle(fontSize: 24 * u, color: label)),
              ),
            ),
          ),
          if (lv == 4)
            Positioned(
              left: 905 * u,
              top: 16 * u,
              child: Container(
                  width: 1.2 * u,
                  height: 116 * u,
                  color: Colors.white.withValues(alpha: 0.28)),
            ),
          Positioned(
            left: 22 * u,
            top: 70 * u,
            right: 500 * u,
            height: 66 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showTotalActions,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _hidden ? '****' : total,
                    style: TextStyle(
                      fontSize: (_hidden ? 38 : 51) * u,
                      height: 1.05,
                      color: value,
                      fontFamily: 'AlipayNumber',
                      fontWeight: FontWeight.w500,
                      letterSpacing: _hidden ? 12 * u : 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 880 * u,
            width: 200 * u,
            top: 80 * u,
            height: 60 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editNumber(
                title: '修改昨日收益',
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
                      fontSize: (_hidden ? 40 : 46) * u,
                      height: 1.05,
                      color: value,
                      fontFamily: 'AlipayNumber',
                      letterSpacing: _hidden ? 8 * u : 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 1042 * u,
            width: 160 * u,
            top: 80 * u,
            height: 60 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editFamily,
              child: Center(
                child: _hidden
                    ? Text('****',
                        style: TextStyle(
                            fontSize: 44 * u,
                            color: value,
                            letterSpacing: 6 * u))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${_s.blackFamilyNum}',
                            style: TextStyle(
                                fontSize: 46 * u,
                                height: 1.05,
                                color: value,
                                fontFamily: 'AlipayNumber'),
                          ),
                          SizedBox(width: 4 * u),
                          Text('份',
                              style: TextStyle(fontSize: 22 * u, color: value)),
                        ],
                      ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 118 * u,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Container(
                  width: 120 * u,
                  height: 50 * u,
                  alignment: Alignment.center,
                  child: AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(Icons.expand_more, size: 40 * u, color: label),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _expandableAssets(double u) {
    final label = _isDark ? const Color(0xFFEBD5BD) : const Color(0xFF3F3530);
    final value = _isDark ? const Color(0xFFB8A999) : const Color(0xFF81766F);
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: (_expanded ? 954 : 0) * u,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            if (_expanded) ...[
              _assetRow(
                u,
                12,
                _MoneyCellData(
                    '余额',
                    fenComma(_s.blackBalance),
                    () => _editNumber(
                        title: '修改余额',
                        value: _s.blackBalance,
                        onSaved: (v) => _s.setBlackLicai(balance: v))),
                _MoneyCellData(
                    '余额宝',
                    fenComma(_s.blackYueBao),
                    () => _editNumber(
                        title: '修改余额宝',
                        value: _s.blackYueBao,
                        onSaved: (v) => _s.setBlackLicai(yueBao: v))),
                label,
                value,
              ),
              _assetRow(
                u,
                114,
                _MoneyCellData(
                  '定期',
                  fenComma(_s.blackDingQi),
                  () => _editNumber(
                      title: '修改定期',
                      value: _s.blackDingQi,
                      onSaved: (v) => _s.setBlackLicai(dingQi: v)),
                  earn: fenTz0(_s.blackDingQiEarn),
                  onEarnTap: () => _editNumber(
                      title: '修改定期收益',
                      value: _s.blackDingQiEarn,
                      onSaved: (v) => _s.setBlackLicai(dingQiEarn: v)),
                ),
                _MoneyCellData(
                  '基金',
                  fenComma(_s.blackFund),
                  () => _editNumber(
                      title: '修改基金',
                      value: _s.blackFund,
                      onSaved: (v) => _s.setBlackLicai(fund: v)),
                  earn: fenTz0(_s.blackFundEarn),
                  onEarnTap: () => _editNumber(
                      title: '修改基金收益',
                      value: _s.blackFundEarn,
                      onSaved: (v) => _s.setBlackLicai(fundEarn: v)),
                ),
                label,
                value,
              ),
              _assetRow(
                u,
                215,
                _MoneyCellData(
                  '黄金',
                  fenComma(_s.blackGold),
                  () => _editNumber(
                      title: '修改黄金',
                      value: _s.blackGold,
                      onSaved: (v) => _s.setBlackLicai(gold: v)),
                  earn: '+${fenTz0(_s.blackGoldEarn)}',
                  onEarnTap: () => _editNumber(
                      title: '修改黄金收益',
                      value: _s.blackGoldEarn,
                      onSaved: (v) => _s.setBlackLicai(goldEarn: v)),
                ),
                _MoneyCellData(
                  '帮你投',
                  fenComma(_s.blackBangNiTou),
                  () => _editNumber(
                      title: '修改帮你投',
                      value: _s.blackBangNiTou,
                      onSaved: (v) => _s.setBlackLicai(bangNiTou: v)),
                  earn: '+${fenTz0(_s.blackBangNiTouEarn)}',
                  onEarnTap: () => _editNumber(
                      title: '修改帮你投收益',
                      value: _s.blackBangNiTouEarn,
                      onSaved: (v) => _s.setBlackLicai(bangNiTouEarn: v)),
                ),
                label,
                value,
              ),
              Positioned(
                left: 13 * u,
                right: 13 * u,
                top: 316 * u,
                height: 87 * u,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAppToast(context, '开发中'),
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
              _sectionLabel(u, 425, '我的保障资产', value),
              Positioned(
                left: 13 * u,
                right: 13 * u,
                top: 509 * u,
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
              _sectionLabel(u, 637, '我的额度', value),
              _creditRow(
                  u,
                  721,
                  '花呗',
                  '可用${fenComma(_s.blackHuaBei)}',
                  '借呗',
                  '可借${_credit(_s.blackJieBei)}',
                  label,
                  value,
                  () => _editNumber(
                      title: '修改花呗',
                      value: _s.blackHuaBei,
                      onSaved: (v) => _s.setBlackLicai(huaBei: v)),
                  () => _editNumber(
                      title: '修改借呗',
                      value: _s.blackJieBei,
                      onSaved: (v) => _s.setBlackLicai(jieBei: v))),
              _creditRow(
                  u,
                  823,
                  '备用金',
                  '可用${_credit(_s.blackBeiYongJin)}',
                  '网商贷',
                  '更新额度',
                  label,
                  value,
                  () => _editNumber(
                      title: '修改备用金',
                      value: _s.blackBeiYongJin,
                      onSaved: (v) => _s.setBlackLicai(beiYongJin: v)),
                  () => showAppToast(context, '开发中')),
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
    final dark = lv >= 5;
    final cream = dark ? const Color(0xFFE2CBA8) : const Color(0xFFFBF0DC);
    final cardH = switch (lv) { 5 => 141.0, 6 => 175.0, _ => 122.0 };
    final badgeName = lv >= 5 ? '财富黑曜卡' : '财富黑卡';
    final badgeText = switch (lv) {
      1 => 'V1先享版',
      2 => 'V2',
      3 => 'V3',
      5 => 'S1',
      6 => 'S2',
      _ => 'V1',
    };
    final lightBox = switch (lv) {
      2 => const Color(0xFFDDE2F5),
      5 || 6 => const Color(0xFFE4D3AC),
      3 => const Color(0xFFF8EAC1),
      _ => const Color(0xFFF3DCB4),
    };
    final cardColors = switch (lv) {
      2 => const [
          Color(0xFF2B335D),
          Color(0xFF444E8D),
          Color(0xFF626EA9),
          Color(0xFF828DC0)
        ],
      3 => const [
          Color(0xFF876632),
          Color(0xFFCFA047),
          Color(0xFFE5BF62),
          Color(0xFFF0D37C)
        ],
      5 => const [
          Color(0xFF2A2320),
          Color(0xFF15100F),
          Color(0xFF1D1A1A),
          Color(0xFF221E1D)
        ],
      6 => const [
          Color(0xFF1A1918),
          Color(0xFF060607),
          Color(0xFF0A0A0C),
          Color(0xFF232325)
        ],
      _ => const [
          Color(0xFF774A2E),
          Color(0xFFB47741),
          Color(0xFFCD985D),
          Color(0xFFE0B579)
        ],
    };
    const cardStops = [0.0, 0.34, 0.66, 1.0];
    final expiry = _expiryDays > 0 ? _expiryDays : (lv == 1 ? 23 : 14);
    final card = Container(
      height: cardH * u,
      margin: EdgeInsets.symmetric(horizontal: 21 * u),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14 * u)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: cardColors,
          stops: cardStops,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14 * u)),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: dark ? 0.18 : 0.30,
                child: Image.asset(
                  _wa('card-noise.png'),
                  repeat: ImageRepeat.repeat,
                  fit: BoxFit.none,
                  scale: 1,
                ),
              ),
            ),
            Positioned(
              left: 18 * u,
              top: 17 * u,
              height: 34 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showLevelMenu,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (lv == 0 || lv == 1 || lv == 2 || lv == 3)
                      Image.asset(
                          _wa('badge-v${lv == 0 || lv == 1 ? 1 : lv}.png'),
                          height: 34 * u,
                          fit: BoxFit.contain)
                    else ...[
                      Container(
                        height: 34 * u,
                        padding: EdgeInsets.only(left: 10 * u, right: 10 * u),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF252A31),
                          borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(7 * u)),
                        ),
                        child: Text(badgeName,
                            style: TextStyle(
                                fontSize: 22 * u,
                                height: 1.0,
                                color: const Color(0xFFF6F1E8),
                                letterSpacing: 0.5 * u)),
                      ),
                      Container(
                        height: 34 * u,
                        padding: EdgeInsets.symmetric(horizontal: 10 * u),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: lightBox,
                          borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(7 * u)),
                        ),
                        child: Text(badgeText,
                            style: TextStyle(
                                fontSize: 20 * u,
                                height: 1.0,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF2A2622))),
                      ),
                    ],
                    if (lv == 1)
                      Container(
                        height: 34 * u,
                        padding: EdgeInsets.symmetric(horizontal: 8 * u),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: lightBox,
                          borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(7 * u)),
                        ),
                        child: Text('先享版',
                            style: TextStyle(
                                fontSize: 20 * u,
                                height: 1.0,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF2A2622))),
                      ),
                  ],
                ),
              ),
            ),
            if (lv == 1 || lv == 3)
              Positioned(
                left: 19 * u,
                top: 62 * u,
                child: Text('$expiry天后过期',
                    style: TextStyle(
                        fontSize: 24 * u,
                        height: 1.0,
                        color: lv == 3
                            ? const Color(0xFFFDF3DC)
                            : const Color(0xFFF7E3C6))),
              ),
            if (lv == 5)
              Positioned(
                right: 34 * u,
                bottom: 56 * u,
                child: Row(
                  children: [
                    Text('尊享礼遇250000元/年',
                        style: TextStyle(
                            fontSize: 20 * u,
                            color: const Color(0xFFE3CB9F))),
                    SizedBox(width: 6 * u),
                    Text('›',
                        style: TextStyle(
                            fontSize: 24 * u, color: const Color(0xFFCFB489))),
                  ],
                ),
              ),
            if (lv == 6)
              Positioned(
                left: 0,
                right: 0,
                top: 34 * u,
                child: Column(
                  children: [
                    Text('黑 耀 ✦ 挚 友',
                        style: TextStyle(
                            fontSize: 30 * u,
                            height: 1.0,
                            letterSpacing: 2 * u,
                            color: const Color(0xFFE7D3B4))),
                    SizedBox(height: 10 * u),
                    Text(_s.blackLicaiName,
                        style: TextStyle(
                            fontSize: 40 * u,
                            height: 1.0,
                            fontFamily: 'Sacramento',
                            color: const Color(0xFFEADBC2))),
                  ],
                ),
              ),
            if (lv == 6)
              Positioned(
                right: 22 * u,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _editName,
                  child: Center(
                    child: Text('›',
                        style: TextStyle(
                            fontSize: 26 * u, color: const Color(0xFFCFB489))),
                  ),
                ),
              ),
            if (lv != 6)
              Positioned(
                right: 30 * u,
                top: lv == 5 ? 10 * u : 0,
                bottom: lv == 5 ? null : 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _editName,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Transform.translate(
                        offset: Offset(0, 6 * u),
                        child: Text('持卡人',
                            style: TextStyle(
                                fontSize: 20 * u,
                                height: 1.0,
                                color: Colors.white.withValues(alpha: 0.86))),
                      ),
                      SizedBox(width: 6 * u),
                      Transform.translate(
                        offset: Offset(0, 4 * u),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 260 * u),
                          child: Text(
                            _s.blackLicaiName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 46 * u,
                                height: 1.0,
                                color: const Color(0xFFFFFBF2),
                                fontFamily: 'Sacramento',
                                shadows: [
                                  Shadow(
                                      color:
                                          Colors.white.withValues(alpha: 0.45),
                                      blurRadius: 2 * u),
                                ]),
                          ),
                        ),
                      ),
                      SizedBox(width: 10 * u),
                      Text('›',
                          style: TextStyle(fontSize: 26 * u, color: cream)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (lv == 5) {
      return SizedBox(
        height: cardH * u,
        child: Stack(
          children: [
            Positioned(
                left: 0, right: 0, top: 0, height: cardH * u, child: card),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 43 * u,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.only(topRight: Radius.circular(200 * u)),
                ),
                padding: EdgeInsets.only(left: 34 * u, bottom: 2 * u),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: 88 * u,
                        child: Center(
                          child: Text('市场',
                              style: TextStyle(
                                  fontSize: 26 * u,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2E2A28))),
                        ),
                      ),
                      Text('服务',
                          style: TextStyle(
                              fontSize: 24 * u,
                              height: 1.0,
                              color: const Color(0xFF8E8E93))),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return card;
  }

  Widget _lowerContent(double u) {
    final lv = _s.blackLevel;
    return Container(
      color: const Color(0xFFF1F2F6),
      child: Column(
        children: [
          if (lv == 4) ...[
            _welfareBar(u),
            _blueGrid(u),
            _sevenDayBanner(u),
            _pickPair(u),
            _blueIndexStrip(u),
            _etfHotPair(u),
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
            if (lv == 1) ...[
              _hotspotCard(u),
              _fundPair(u, rankSub: '行业均衡TOP'),
            ],
            if (lv == 2) ...[
              _fundPair(u, rankSub: '行业均衡TOP'),
            ],
            if (lv == 3) _fundPair(u, rankSub: '行业均衡TOP'),
            if (lv == 0) ...[
              _strategyCard(u),
              _community(u),
            ],
            if (lv >= 5) ...[
              _bigFundCard(u),
              _fundTipBar(u),
              _strategyCard(u),
            ],
            SizedBox(height: 190 * u),
          ],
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
  ({double icon, double gap, double font, double rowGap, double padTop, double padBottom})
      _gridMetrics(int lv) => switch (lv) {
            4 => (
                icon: 52.0,
                gap: 22.0,
                font: 26.0,
                rowGap: 31.0,
                padTop: 24.0,
                padBottom: 22.0
              ),
            2 => (
                icon: 52.0,
                gap: 27.0,
                font: 25.0,
                rowGap: 26.0,
                padTop: 25.0,
                padBottom: 22.0
              ),
            5 => (
                icon: 55.0,
                gap: 27.0,
                font: 25.0,
                rowGap: 22.0,
                padTop: 25.0,
                padBottom: 24.0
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
                icon: 54.0,
                gap: 27.0,
                font: 25.0,
                rowGap: 22.0,
                padTop: 24.0,
                padBottom: 24.0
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

  /// 宫格图标全部取自资源包，不重绘：
  /// 普通蓝色=fb 亮蓝套；黑卡各档=heika 高清立体套按档调色；S2=黑金。
  Widget _gridIcon(String name, int lv, double size) {
    Widget img(String file) =>
        Image.asset(_wa(file), width: size, height: size, fit: BoxFit.contain);
    if (lv == 4) {
      final fb =
          _fbIconNames.contains(name) ? 'fb-$name.png' : 'blue-vivid-$name.png';
      return img(fb);
    }
    final tint = switch (lv) {
      2 => const Color(0xFF445CA3),
      3 => const Color(0xFFC89765),
      5 => const Color(0xFFB87A63),
      _ => const Color(0xFF8B695C),
    };
    if (name == 'zhishu') return _tint(img('grid-zhishu.png'), tint);
    if (name == 'yanglao') return _tint(img('fb-yanglao.png'), tint);
    if (name == 'jinjielc') return _tint(img('heika-jinjielc.png'), tint);
    if (name == 'bangnitou') return _tint(img('hk-quanqiutz.png'), tint);
    return _tint(img('hk-$name.png'), tint);
  }

  /// S2 黑金效果：近黑底 + 由黑到金的竖向渐变叠色。
  Widget _blackGold(Widget child) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ColorFiltered(
          colorFilter:
              const ColorFilter.mode(Color(0xFF17141A), BlendMode.srcIn),
          child: child,
        ),
        Opacity(
          opacity: 0.72,
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF17141A), Color(0xFF3A2C1E), Color(0xFFDDB47F)],
              stops: [0.0, 0.45, 1.0],
            ).createShader(rect),
            child: child,
          ),
        ),
      ],
    );
  }

  Widget _serviceBlock(double u) {
    final lv = _s.blackLevel;
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _serviceGrid(u),
          if (lv == 6) _subServiceRow(u) else _smallServices(u),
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
    final hk = lv != 4; // 高清立体套自带约 13% 透明留白
    final iconBox = hk ? g.icon * 1.39 : g.icon;
    final trim = hk ? g.icon * 0.19 : 0.0;
    final labelGap = g.gap - trim;
    final labelFont = g.font;
    final rowGap = g.rowGap - trim;

    Widget iconFor(String name) => _gridIcon(name, lv, iconBox * u);

    Widget cell(int index) {
      final (icon, label) = items[index];
      final iconWidget = iconFor(icon);
      return SizedBox(
        width: 236 * u,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _openService(label),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: iconBox * u,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (lv == 6) _blackGold(iconWidget) else iconWidget,
                    if (tags.containsKey(label))
                      Positioned(
                        top: -8 * u,
                        right: 52 * u,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6 * u, vertical: 2 * u),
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
                                  fontSize: 18 * u,
                                  height: 1.15,
                                  color: Colors.white)),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: labelGap * u),
              Text(label,
                  style: TextStyle(
                      fontSize: labelFont * u,
                      height: 1.1,
                      color: lv >= 5
                          ? const Color(0xFF2E2A28)
                          : const Color(0xFF3F3A37))),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
          10 * u, (g.padTop - trim) * u, 10 * u, g.padBottom * u),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 5 && i < items.length; i++) cell(i),
            ],
          ),
          if (items.length > 5) ...[
            SizedBox(height: rowGap * u),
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
    final items = [
      ('service-calendar.png', '服务日历'),
      ('service-xin.png', '鑫服务'),
      ('service-compare.png', '产品对比'),
      ('service-private.png', '私享会'),
      ('service-gift.png', '邀请有礼'),
    ];
    return SizedBox(
      height: 108 * u,
      child: Stack(
        children: [
          Positioned(
            left: 26 * u,
            right: 26 * u,
            top: 8 * u,
            child: Container(height: 1 * u, color: const Color(0xFFE1E4E9)),
          ),
          Positioned(
            left: 30 * u,
            right: 0,
            top: 26 * u,
            height: 56 * u,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) ...[
                      SizedBox(width: 16 * u),
                      Container(
                          width: 1 * u,
                          height: 22 * u,
                          color: const Color(0xFFDCD5CF)),
                      SizedBox(width: 16 * u),
                    ],
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '开发中'),
                      child: Row(
                        children: [
                          Image.asset(_wa(items[i].$1),
                              width: 44 * u, height: 44 * u),
                          SizedBox(width: 4 * u),
                          Text(items[i].$2,
                              style: TextStyle(
                                  fontSize: 22 * u,
                                  color: const Color(0xFF5A4F47))),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(width: 24 * u),
                ],
              ),
            ),
          ),
          Positioned(
            left: 592 * u,
            bottom: 12 * u,
            child: Container(
                width: 16 * u, height: 4 * u, color: const Color(0xFF8E7D73)),
          ),
        ],
      ),
    );
  }

  Widget _advisorCard(double u) {
    final lv = _s.blackLevel;
    final named = lv == 2 || lv >= 5;
    final name = switch (lv) {
      2 => '王少杰',
      5 || 6 => '王少杰',
      _ => '财富黑卡理财师',
    };
    final badge = lv == 2 ? '13' : '9';
    return Container(
      height: 102 * u,
      margin: EdgeInsets.fromLTRB(24 * u, 0, 24 * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14 * u)),
      child: Stack(
        children: [
          Positioned(
            left: 16 * u,
            top: 6 * u,
            child: ClipOval(
                child: Image.asset(_wa('advisor-group.png'),
                    width: 90 * u, height: 90 * u)),
          ),
          if (named)
            Positioned(
              left: 22 * u,
              top: 76 * u,
              child: Container(
                height: 22 * u,
                padding: EdgeInsets.symmetric(horizontal: 7 * u),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71),
                  borderRadius: BorderRadius.circular(11 * u),
                ),
                child: Text('在线',
                    style: TextStyle(
                        fontSize: 15 * u,
                        height: 1.0,
                        color: Colors.white)),
              ),
            ),
          Positioned(
            left: 124 * u,
            top: 0,
            bottom: 0,
            right: 150 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (named)
                      Text(name,
                          style: TextStyle(
                              fontSize: 30 * u,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF302B29))),
                    Text(
                        named
                            ? (lv >= 5 ? '黑曜理财师' : '财富黑卡理财师')
                            : name,
                        style: TextStyle(
                            fontSize: named ? 20 * u : 30 * u,
                            height: 1.2,
                            fontWeight:
                                named ? FontWeight.w400 : FontWeight.w600,
                            color: named
                                ? (lv >= 5
                                    ? const Color(0xFFB07A4A)
                                    : const Color(0xFF9A928D))
                                : const Color(0xFF302B29))),
                  ],
                ),
              ),
            ),
          ),
          if (named)
            Positioned(
              right: 104 * u,
              top: 26 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '开发中'),
                child: Image.asset(_wa('call.png'),
                    width: 52 * u, height: 52 * u),
              ),
            ),
          Positioned(
            right: 20 * u,
            top: 26 * u,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: SizedBox(
                width: 60 * u,
                height: 60 * u,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: Image.asset(_wa('chat.png'),
                          width: 56 * u, height: 54 * u),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 30 * u,
                        height: 30 * u,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            color: Color(0xFFE8503F), shape: BoxShape.circle),
                        child: Text(badge,
                            style: TextStyle(
                                fontSize: 16 * u, color: Colors.white)),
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
    return Container(
      height: 76 * u,
      margin: EdgeInsets.fromLTRB(24 * u, 11 * u, 24 * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14 * u)),
      child: Row(
        children: [
          SizedBox(width: 16 * u),
          Image.asset(_wa('reward2.png'), width: 26 * u, height: 36 * u),
          SizedBox(width: 10 * u),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: Text(
                '学理财知识，领88.00元财运红包',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    TextStyle(fontSize: 23 * u, color: const Color(0xFF5E534C)),
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '开发中'),
            child: Container(
              width: 124 * u,
              height: 46 * u,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border:
                    Border.all(color: const Color(0xFFD8D1CC), width: 1 * u),
                borderRadius: BorderRadius.circular(23 * u),
              ),
              child: Text('去领取',
                  style: TextStyle(
                      fontSize: 22 * u,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2F2A26))),
            ),
          ),
          SizedBox(width: 14 * u),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _rewardVisible = false),
            child:
                Icon(Icons.close, size: 22 * u, color: const Color(0xFF393431)),
          ),
          SizedBox(width: 16 * u),
        ],
      ),
    );
  }

  Widget _marketCard(double u) {
    final lv = _s.blackLevel;
    final names = lv >= 5
        ? ['上证指数', '深证成指', '创业板指']
        : ['上证指数', '道琼斯', '纳斯达克'];
    final hot = switch (lv) {
      1 => '央企两万亿投向六张网',
      _ => '突破2900点！或迎反转好时机',
    };
    final values = lv >= 5
        ? const ['2961.18', '11790.95', '2768.62']
        : [_s.blackIdxVal1, _s.blackIdxVal2, _s.blackIdxVal3];
    final changes = lv >= 5
        ? const ['+0.74%', '-0.92%', '-0.22%']
        : [_s.blackIdxChg1, _s.blackIdxChg2, _s.blackIdxChg3];
    final colors = lv >= 5
        ? const [Color(0xFFDF5C70), Color(0xFF219D7B), Color(0xFF219D7B)]
        : const [Color(0xFF219D7B), Color(0xFF219D7B), Color(0xFFDF5C70)];
    final hasHot = lv < 5;
    return Container(
      height: (hasHot ? 158 : 118) * u,
      margin: EdgeInsets.fromLTRB(
          24 * u, hasHot ? 11 * u : 31 * u, 24 * u, 0),
      padding: EdgeInsets.fromLTRB(24 * u, 20 * u, 24 * u, 0),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14 * u)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: (hasHot ? 88 : 84) * u,
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showAppToast(context, '开发中'),
                          child: Text('${names[i]} ›',
                              style: TextStyle(
                                  fontSize: 26 * u,
                                  height: 1.1,
                                  color: const Color(0xFF403A37))),
                        ),
                        SizedBox(height: 10 * u),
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
                                          fontSize: 36 * u,
                                          height: 1.1,
                                          color: colors[i],
                                          fontFamily: 'AlipayNumber')),
                                ),
                              ),
                            ),
                            SizedBox(width: 14 * u),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _editIndex(i, false),
                              child: Text(changes[i],
                                  style: TextStyle(
                                      fontSize: 20 * u, color: colors[i])),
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
            SizedBox(height: 6 * u),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '开发中'),
              child: Row(
                children: [
                  Container(
                    height: 32 * u,
                    padding: EdgeInsets.symmetric(horizontal: 8 * u),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF806452),
                      borderRadius: BorderRadius.circular(6 * u),
                    ),
                    child: Text('每日热评',
                        style:
                            TextStyle(fontSize: 17 * u, color: Colors.white)),
                  ),
                  SizedBox(width: 10 * u),
                  Expanded(
                    child: Text(
                      hot,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 20 * u, color: const Color(0xFF554B46)),
                    ),
                  ),
                  Image.asset(_wa('chevron-navy.png'),
                      width: 14 * u, height: 18 * u),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _strategyCard(double u) {
    final titles = ['配底仓', '抓机会', '诊持仓', '盘友圈'];
    final subtitles = ['追求稳健', '看行情机会', '看理财建议', '小理蚁聊聊'];
    return Container(
      height: 84 * u,
      margin: EdgeInsets.fromLTRB(24 * u, 11 * u, 24 * u, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14 * u),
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
                    top: 16 * u,
                    child: Center(
                      child: Text(
                        titles[i],
                        style: TextStyle(
                          fontSize: 26 * u,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF393432),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 50 * u,
                    child: Center(
                      child: Text(
                        subtitles[i],
                        style: TextStyle(
                          fontSize: 18 * u,
                          color: const Color(0xFF9A928D),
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
                Image.asset(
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
      height: 70 * u,
      margin: EdgeInsets.only(left: 17 * u, right: 17 * u),
      decoration: BoxDecoration(
        color: const Color(0xFF0A62EC),
        borderRadius: BorderRadius.circular(10 * u),
      ),
      child: Row(
        children: [
          SizedBox(width: 22 * u),
          Image.asset(_wa('benefit-title.png'),
              width: 150 * u, height: 44 * u, fit: BoxFit.contain),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '开发中'),
            child: Row(
              children: [
                Text('本月专属福利，攒米兑好礼',
                    style: TextStyle(
                        fontSize: 24 * u, color: const Color(0xFFFFE08A))),
                SizedBox(width: 4 * u),
                Icon(Icons.chevron_right,
                    size: 26 * u, color: const Color(0xFFFFE08A)),
              ],
            ),
          ),
          SizedBox(width: 18 * u),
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
                    if (label == '黄金')
                      Positioned(
                        top: -10 * u,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6 * u, vertical: 2 * u),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8503F),
                            borderRadius: BorderRadius.circular(5 * u),
                          ),
                          child: Text('有惊喜',
                              style: TextStyle(
                                  fontSize: 18 * u,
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
      padding: EdgeInsets.fromLTRB(
          10 * u, g.padTop * u, 10 * u, g.padBottom * u),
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
    return Container(
      margin: EdgeInsets.fromLTRB(13 * u, 12 * u, 13 * u, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFECEE), Color(0xFFFFF8F8)],
        ),
        borderRadius: BorderRadius.circular(18 * u),
      ),
      child: Column(
        children: [
          SizedBox(height: 16 * u),
          Stack(
            children: [
              Center(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14 * u, vertical: 4 * u),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFFD9E0), Color(0xFFFFEFF2)]),
                    borderRadius: BorderRadius.circular(16 * u),
                  ),
                  child: Text('稳健理财',
                      style: TextStyle(
                          fontSize: 22 * u,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE8503F))),
                ),
              ),
              Positioned(
                right: 20 * u,
                top: 16 * u,
                child: Icon(Icons.close,
                    size: 28 * u, color: const Color(0xFF8C8681)),
              ),
            ],
          ),
          SizedBox(height: 14 * u),
          Text('7日理财好品，兼具灵活与收益',
              style: TextStyle(
                  fontSize: 40 * u,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2E2A28))),
          SizedBox(height: 14 * u),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final t in ['超短期', '收益升级', '灵活取用']) ...[
                Text(t,
                    style: TextStyle(
                        fontSize: 26 * u, color: const Color(0xFFE8503F))),
                SizedBox(width: 30 * u),
              ],
            ],
          ),
          SizedBox(height: 18 * u),
          Container(
            height: 72 * u,
            margin: EdgeInsets.symmetric(horizontal: 86 * u),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF1677FF), Color(0xFF3E8BFF)]),
              borderRadius: BorderRadius.circular(36 * u),
            ),
            child: Text('去看看',
                style: TextStyle(
                    fontSize: 30 * u,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ),
          SizedBox(height: 20 * u),
        ],
      ),
    );
  }

  Widget _pickPair(double u) {
    return Padding(
      padding: EdgeInsets.fromLTRB(13 * u, 12 * u, 13 * u, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              height: 274 * u,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18 * u),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14 * u, vertical: 6 * u),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(16 * u),
                            topRight: Radius.circular(18 * u)),
                      ),
                      child: Text('基金自选',
                          style: TextStyle(
                              fontSize: 26 * u,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1677FF))),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18 * u, 34 * u, 18 * u, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('泰康安益纯债债券A',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 27 * u,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF2E2A28))),
                        SizedBox(height: 8 * u),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('+2.84%',
                                style: TextStyle(
                                    fontSize: 32 * u,
                                    height: 1.1,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFE8503F))),
                            SizedBox(width: 8 * u),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6 * u, vertical: 1 * u),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2FF),
                                borderRadius: BorderRadius.circular(4 * u),
                              ),
                              child: Text('超30万人关注',
                                  style: TextStyle(
                                      fontSize: 16 * u,
                                      color: const Color(0xFF1677FF))),
                            ),
                          ],
                        ),
                        SizedBox(height: 6 * u),
                        Text('近一年净值增长',
                            style: TextStyle(
                                fontSize: 20 * u,
                                color: const Color(0xFF9AA3AE))),
                        SizedBox(height: 8 * u),
                        Container(
                          width: 104 * u,
                          height: 40 * u,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1677FF),
                            borderRadius: BorderRadius.circular(20 * u),
                          ),
                          child: Text('加自选',
                              style: TextStyle(
                                  fontSize: 20 * u, color: Colors.white)),
                        ),
                        SizedBox(height: 6 * u),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Image.asset(_wa('fund-spark.png'),
                              width: 150 * u, height: 58 * u,
                              fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 18 * u),
          Expanded(
            child: Container(
              height: 274 * u,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18 * u),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14 * u, vertical: 6 * u),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(16 * u),
                            topRight: Radius.circular(18 * u)),
                      ),
                      child: Text('股票自选',
                          style: TextStyle(
                              fontSize: 26 * u,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1677FF))),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18 * u, 34 * u, 18 * u, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('江苏金租',
                                style: TextStyle(
                                    fontSize: 27 * u,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF2E2A28))),
                            SizedBox(width: 8 * u),
                            Text('+2.77 %',
                                style: TextStyle(
                                    fontSize: 24 * u,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFE8503F))),
                          ],
                        ),
                        SizedBox(height: 8 * u),
                        Text('创历史新高',
                            style: TextStyle(
                                fontSize: 32 * u,
                                height: 1.1,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF2E2A28))),
                        SizedBox(height: 6 * u),
                        Text('最高价7.88',
                            style: TextStyle(
                                fontSize: 20 * u,
                                color: const Color(0xFF9AA3AE))),
                        SizedBox(height: 8 * u),
                        Row(
                          children: [
                            Container(
                              width: 104 * u,
                              height: 40 * u,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1677FF),
                                borderRadius: BorderRadius.circular(20 * u),
                              ),
                              child: Text('加自选',
                                  style: TextStyle(
                                      fontSize: 20 * u, color: Colors.white)),
                            ),
                            const Spacer(),
                            _candles(u),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _candles(double u) {
    const heights = [46.0, 78.0, 62.0, 96.0];
    const greens = [true, false, true, false];
    return SizedBox(
      height: 110 * u,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < heights.length; i++) ...[
            Container(
              width: 26 * u,
              height: heights[i] * u,
              decoration: BoxDecoration(
                color: greens[i]
                    ? const Color(0xFF12A47A)
                    : const Color(0xFFE8503F),
                borderRadius: BorderRadius.circular(3 * u),
              ),
            ),
            if (i != heights.length - 1) SizedBox(width: 10 * u),
          ],
        ],
      ),
    );
  }

  Widget _blueIndexStrip(double u) {
    final names = ['道琼斯', '纳斯达克', '标普500'];
    final values = ['52347.55', '25136.27', '7561.67'];
    final changes = ['+0.10%', '-0.91%', '-0.40%'];
    final colors = [
      const Color(0xFFE8503F),
      const Color(0xFF12A47A),
      const Color(0xFF12A47A),
    ];
    return Container(
      height: 118 * u,
      margin: EdgeInsets.fromLTRB(13 * u, 24 * u, 13 * u, 0),
      padding: EdgeInsets.symmetric(horizontal: 24 * u),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F1FC),
        borderRadius: BorderRadius.circular(16 * u),
      ),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('${names[i]} ',
                          style: TextStyle(
                              fontSize: 30 * u,
                              color: const Color(0xFF4A5568))),
                      Text('›',
                          style: TextStyle(
                              fontSize: 26 * u,
                              color: const Color(0xFF9AA3AE))),
                    ],
                  ),
                  SizedBox(height: 8 * u),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(values[i],
                              style: TextStyle(
                                  fontSize: 30 * u,
                                  height: 1.1,
                                  fontFamily: 'AlipayNumber',
                                  color: colors[i])),
                        ),
                      ),
                      SizedBox(width: 10 * u),
                      Text(changes[i],
                          style:
                              TextStyle(fontSize: 20 * u, color: colors[i])),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _etfHotPair(double u) {
    return Padding(
      padding: EdgeInsets.fromLTRB(13 * u, 24 * u, 13 * u, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              height: 366 * u,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18 * u),
              ),
              padding: EdgeInsets.fromLTRB(18 * u, 16 * u, 18 * u, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(
                          text: '热',
                          style: TextStyle(
                              fontSize: 30 * u,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFE8503F))),
                      TextSpan(
                          text: '门ETF',
                          style: TextStyle(
                              fontSize: 30 * u,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2E2A28))),
                    ]),
                  ),
                  SizedBox(height: 12 * u),
                  for (final item in const [
                    ('1', '科创半导...ETF', '-2.62 %'),
                    ('2', '通信ET...ETF', '-5.64 %'),
                    ('3', '半导体设...ETF', '-2.06 %'),
                  ]) ...[
                    Row(
                      children: [
                        Text(item.$1,
                            style: TextStyle(
                                fontSize: 34 * u,
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                fontStyle: FontStyle.italic,
                                color: const Color(0xFFFFC2C8))),
                        SizedBox(width: 10 * u),
                        Expanded(
                          child: Text(item.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 24 * u,
                                  color: const Color(0xFF2E2A28))),
                        ),
                        Text(item.$3,
                            style: TextStyle(
                                fontSize: 22 * u,
                                color: const Color(0xFF12A47A))),
                      ],
                    ),
                    SizedBox(height: 18 * u),
                  ],
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Container(
                          width: i == 0 ? 26 * u : 8 * u,
                          height: 8 * u,
                          margin: EdgeInsets.symmetric(horizontal: 4 * u),
                          decoration: BoxDecoration(
                            color: i == 0
                                ? const Color(0xFF1677FF)
                                : const Color(0xFFD7DEE8),
                            borderRadius: BorderRadius.circular(4 * u),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 18 * u),
                ],
              ),
            ),
          ),
          SizedBox(width: 18 * u),
          Expanded(
            child: Container(
              height: 366 * u,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18 * u),
              ),
              padding: EdgeInsets.fromLTRB(24 * u, 24 * u, 24 * u, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(
                          text: '投什么',
                          style: TextStyle(
                              fontSize: 34 * u,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2E2A28))),
                      TextSpan(
                          text: '·今日风口',
                          style: TextStyle(
                              fontSize: 34 * u,
                              color: const Color(0xFF2E2A28))),
                    ]),
                  ),
                  SizedBox(height: 18 * u),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('石油石化',
                              style: TextStyle(
                                  fontSize: 42 * u,
                                  height: 1.1,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2E2A28))),
                          SizedBox(height: 8 * u),
                          Text('+1.94 %',
                              style: TextStyle(
                                  fontSize: 38 * u,
                                  height: 1.1,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFE8503F))),
                        ],
                      ),
                      const Spacer(),
                      Image.asset(_wa('fund-spark.png'),
                          width: 150 * u, height: 76 * u, fit: BoxFit.contain),
                    ],
                  ),
                  SizedBox(height: 16 * u),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(16 * u, 16 * u, 16 * u, 16 * u),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF5FF),
                      borderRadius: BorderRadius.circular(12 * u),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.diamond,
                                size: 26 * u, color: const Color(0xFF1677FF)),
                            SizedBox(width: 6 * u),
                            Text('石油石化大涨',
                                style: TextStyle(
                                    fontSize: 28 * u,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2E2A28))),
                          ],
                        ),
                        SizedBox(height: 8 * u),
                        Text('中东局势波谲云诡，国际油价维持高位',
                            style: TextStyle(
                                fontSize: 26 * u,
                                height: 1.35,
                                color: const Color(0xFF6B7684))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 黑卡各等级专用板块 ----------------

  Widget _hotspotCard(double u) {
    return Container(
      margin: EdgeInsets.fromLTRB(35 * u, 26 * u, 35 * u, 0),
      height: 300 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22 * u),
      ),
      padding: EdgeInsets.fromLTRB(28 * u, 24 * u, 28 * u, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10 * u, vertical: 3 * u),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8503F),
                  borderRadius: BorderRadius.circular(6 * u),
                ),
                child: Text('热点',
                    style: TextStyle(fontSize: 22 * u, color: Colors.white)),
              ),
              SizedBox(width: 12 * u),
              Text('2026年9月30日更新',
                  style: TextStyle(
                      fontSize: 22 * u, color: const Color(0xFF9A928D))),
            ],
          ),
          SizedBox(height: 14 * u),
          Text('国庆长假，投资何去何从？',
              style: TextStyle(
                  fontSize: 40 * u,
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2E2A28))),
          SizedBox(height: 12 * u),
          Text('国庆长假前A股成交额创一年多新低，机构复盘建议“持股过节”。同时，债券基金假期计息，在长假前的交易时段买入可享假期收益。',
              style: TextStyle(
                  fontSize: 26 * u,
                  height: 1.4,
                  color: const Color(0xFF6B625C))),
          const Spacer(),
          Row(
            children: [
              Text('影响维度：',
                  style: TextStyle(
                      fontSize: 24 * u, color: const Color(0xFF9A928D))),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10 * u, vertical: 2 * u),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1EA),
                  borderRadius: BorderRadius.circular(4 * u),
                ),
                child: Text('国内市场',
                    style: TextStyle(
                        fontSize: 22 * u, color: const Color(0xFFE8503F))),
              ),
              const Spacer(),
              Container(
                height: 52 * u,
                padding: EdgeInsets.symmetric(horizontal: 22 * u),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF7A5B45),
                  borderRadius: BorderRadius.circular(26 * u),
                ),
                child: Text('查看报告',
                    style: TextStyle(fontSize: 26 * u, color: Colors.white)),
              ),
            ],
          ),
          SizedBox(height: 20 * u),
        ],
      ),
    );
  }

  Widget _fundPair(double u, {required String rankSub}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24 * u, 11 * u, 24 * u, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              height: 226 * u,
              padding: EdgeInsets.fromLTRB(24 * u, 22 * u, 24 * u, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22 * u),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('基金自选',
                      style: TextStyle(
                          fontSize: 32 * u,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2E2A28))),
                  SizedBox(height: 12 * u),
                  Text('示例沪深300ETF联接...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 26 * u, color: const Color(0xFF6B625C))),
                  SizedBox(height: 10 * u),
                  Row(
                    children: [
                      Text('-0.81%',
                          style: TextStyle(
                              fontSize: 40 * u,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF12A47A))),
                      SizedBox(width: 10 * u),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8 * u, vertical: 2 * u),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF5EC),
                          borderRadius: BorderRadius.circular(4 * u),
                        ),
                        child: Text('稳健优选',
                            style: TextStyle(
                                fontSize: 20 * u,
                                color: const Color(0xFF5C8F4A))),
                      ),
                    ],
                  ),
                  SizedBox(height: 8 * u),
                  Text('近6月',
                      style: TextStyle(
                          fontSize: 22 * u, color: const Color(0xFF9A928D))),
                ],
              ),
            ),
          ),
          SizedBox(width: 18 * u),
          Expanded(
            child: Container(
              height: 226 * u,
              padding: EdgeInsets.fromLTRB(24 * u, 22 * u, 24 * u, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22 * u),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_s.blackLevel == 3 ? '领航清单' : '基金排行',
                      style: TextStyle(
                          fontSize: 32 * u,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2E2A28))),
                  SizedBox(height: 12 * u),
                  Text(rankSub,
                      style: TextStyle(
                          fontSize: 22 * u, color: const Color(0xFF9A928D))),
                  SizedBox(height: 14 * u),
                  Text('1. 精选基金...+89.07%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 26 * u, color: const Color(0xFFE8503F))),
                  SizedBox(height: 10 * u),
                  Text('2. 精选基金...+88.69%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 26 * u, color: const Color(0xFFE8503F))),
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
    final name = lv == 6 ? '星图汇景MTT50E...' : '星图中证半导体产...';
    final pct = lv == 6 ? '+5.70%' : '+83.73%';
    final sub = lv == 6 ? '超10万人自选 年度绿优基' : '本基金超60万人浏览 高性价比';
    return Container(
      margin: EdgeInsets.fromLTRB(35 * u, 26 * u, 35 * u, 0),
      height: 830 * u,
      padding: EdgeInsets.fromLTRB(28 * u, 26 * u, 28 * u, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24 * u),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('基金\n自选',
                  style: TextStyle(
                      fontSize: 36 * u,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2E2A28))),
              SizedBox(width: 24 * u),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 34 * u,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF2E2A28))),
                    SizedBox(height: 10 * u),
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 24 * u,
                            color: const Color(0xFF9A928D))),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('详情',
                      style: TextStyle(
                          fontSize: 26 * u, color: const Color(0xFF1677FF))),
                  SizedBox(height: 8 * u),
                  Text(pct,
                      style: TextStyle(
                          fontSize: 44 * u,
                          height: 1.1,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFE8503F))),
                  SizedBox(height: 6 * u),
                  Text('近6个月涨跌幅',
                      style: TextStyle(
                          fontSize: 22 * u, color: const Color(0xFF9A928D))),
                ],
              ),
            ],
          ),
          SizedBox(height: 30 * u),
          Container(height: 1 * u, color: const Color(0xFFEFF1F5)),
          const Spacer(),
          Align(
            alignment: Alignment.center,
            child: Image.asset(_wa('fund-logo.png'),
                width: 240 * u, height: 60 * u, fit: BoxFit.contain),
          ),
          SizedBox(height: 40 * u),
        ],
      ),
    );
  }

  Widget _fundTipBar(double u) {
    final lv = _s.blackLevel;
    return Container(
      margin: EdgeInsets.fromLTRB(35 * u, 24 * u, 35 * u, 0),
      padding: EdgeInsets.fromLTRB(24 * u, 20 * u, 24 * u, 20 * u),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18 * u),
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
                Text(
                    lv == 6
                        ? '本基金连年正收益，投资体验不错'
                        : '基金上报提振市场变化，投资体验不错',
                    style: TextStyle(
                        fontSize: 28 * u, color: const Color(0xFF2E2A28))),
                SizedBox(height: 8 * u),
                Text(
                    lv == 6
                        ? '连续3年取得正收益，产品都有什么亮点？'
                        : '市场认可度进一步提高，基金有什么亮点？',
                    style: TextStyle(
                        fontSize: 24 * u, color: const Color(0xFF9A928D))),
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
                onTap: () => showAppToast(context, '开发中'),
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
                            Image.asset(_wa(items[i].$1),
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
    return Container(
      margin: EdgeInsets.fromLTRB(13 * u, 26 * u, 13 * u, 0),
      height: 246 * u,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * u),
        gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF5C2E14), Color(0xFF9A5622), Color(0xFFC68A46)]),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 30 * u,
            top: 26 * u,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12 * u, vertical: 4 * u),
              decoration: BoxDecoration(
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55), width: 1.2 * u),
                borderRadius: BorderRadius.circular(6 * u),
              ),
              child: Text('黑卡V钻礼遇',
                  style: TextStyle(fontSize: 22 * u, color: Colors.white)),
            ),
          ),
          Positioned(
            left: 30 * u,
            top: 84 * u,
            child: Text('定制资产计划书领999V钻',
                style: TextStyle(
                    fontSize: 44 * u,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFFFF3E2))),
          ),
          Positioned(
            left: 30 * u,
            top: 148 * u,
            child: Row(
              children: [
                Text('可兑话费红包等好礼',
                    style: TextStyle(
                        fontSize: 26 * u,
                        color: const Color(0xFFF4DCBE))),
                SizedBox(width: 24 * u),
                Container(
                  height: 52 * u,
                  padding: EdgeInsets.symmetric(horizontal: 26 * u),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A1C0A),
                    borderRadius: BorderRadius.circular(26 * u),
                  ),
                  child: Text('去看看',
                      style: TextStyle(fontSize: 26 * u, color: Colors.white)),
                ),
              ],
            ),
          ),
          Positioned(
            left: 30 * u,
            bottom: 18 * u,
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: i == 0 ? 26 * u : 8 * u,
                    height: 8 * u,
                    margin: EdgeInsets.only(right: 6 * u),
                    decoration: BoxDecoration(
                      color: i == 0
                          ? const Color(0xFF6FA8FF)
                          : Colors.white.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(4 * u),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            right: 24 * u,
            bottom: 24 * u,
            child: Image.asset(_wa('reward2.png'),
                width: 120 * u, height: 140 * u, fit: BoxFit.contain),
          ),
        ],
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
                Image.asset(_wa('certificate.png'),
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
    } else {
      showAppToast(context, '开发中');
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
      title: valueField ? '修改${names[index]}' : '修改${names[index]}涨跌幅',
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
      subtitle: '支持正数和负数输入',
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
      title: '修改家庭保障',
      subtitle: '请输入家庭保障份数',
      initial: '${_s.blackFamilyNum}',
      keyboardType: TextInputType.number,
    );
    final parsed = result == null ? null : int.tryParse(result);
    if (parsed != null) _s.setBlackLicai(familyNum: parsed);
  }

  Future<void> _editName() async {
    final result = await _showEditor(
      title: '修改艺术签名',
      subtitle: '比如林小思是LinXiaoSi，记得每个字拼音首字母大写',
      initial: _s.blackLicaiName,
    );
    if (result != null) _s.setBlackLicai(licaiName: result);
  }

  Future<String?> _showEditor({
    required String title,
    required String subtitle,
    String initial = '',
    TextInputType? keyboardType,
  }) async {
    final controller = TextEditingController(text: initial);
    final result = await showAppDialog<String>(
      context: context,
      builder: (dialogContext) {
        final u = MediaQuery.sizeOf(dialogContext).width / 1206;
        return Transform.translate(
          offset: Offset(0, -36 * u),
          child: Dialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(horizontal: 141 * u),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20 * u)),
            child: SizedBox(
              height: 474 * u,
              child: Column(
                children: [
                  SizedBox(height: 65 * u),
                  Text(title,
                      style: TextStyle(
                          fontSize: 40 * u,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF302D2B))),
                  SizedBox(height: 14 * u),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 35 * u),
                    child: Text(
                      subtitle,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 25 * u,
                          height: 1.35,
                          color: const Color(0xFF8C8682)),
                    ),
                  ),
                  SizedBox(height: 35 * u),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 52 * u),
                    child: Container(
                      height: 74 * u,
                      color: const Color(0xFFFAFAFA),
                      child: StatefulBuilder(
                        builder: (context, setFieldState) => TextField(
                          controller: controller,
                          keyboardType: keyboardType,
                          onChanged: (_) => setFieldState(() {}),
                          style: TextStyle(
                              fontSize: 33 * u, color: const Color(0xFF373230)),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.fromLTRB(
                                20 * u, 18 * u, 8 * u, 18 * u),
                            suffixIcon: controller.text.isEmpty
                                ? null
                                : GestureDetector(
                                    onTap: () {
                                      controller.clear();
                                      setFieldState(() {});
                                    },
                                    child: Icon(Icons.cancel,
                                        size: 36 * u,
                                        color: const Color(0xFFD3D0CE)),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(height: 1 * u, color: const Color(0xFFF0EFEE)),
                  SizedBox(
                    height: 98 * u,
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.pop(dialogContext),
                            child: Center(
                                child: Text('取消',
                                    style: TextStyle(
                                        fontSize: 34 * u,
                                        color: const Color(0xFF1677FF)))),
                          ),
                        ),
                        Container(width: 1 * u, color: const Color(0xFFF0EFEE)),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (controller.text.trim().isEmpty) return;
                              Navigator.pop(dialogContext, controller.text);
                            },
                            child: Center(
                                child: Text('确认',
                                    style: TextStyle(
                                        fontSize: 34 * u,
                                        color: const Color(0xFF1677FF)))),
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
      },
    );
    controller.dispose();
    return result;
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
      );
      if (result != null) _s.setBlackLicai(moneyTotalText: result);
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
        if (result != null) setState(() => _hintText = result);
      case 'advisor':
        setState(() => _advisorVisible = !_advisorVisible);
      case 'member':
        setState(() => _memberVisible = !_memberVisible);
    }
  }

  Widget _sheetAction(double u, String text, VoidCallback onTap,
      {String? subtitle, double height = 110}) {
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
                    fontSize: 39 * u, color: const Color(0xFF383331))),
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

  Future<void> _showLevelMenu() async {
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
      useSafeArea: false,
      showDragHandle: false,
      barrierColor: const Color(0x66000000),
      shape: const RoundedRectangleBorder(),
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(sheetContext, i),
              child: Container(
                height: (i == 0 ? 111 : 124) * u,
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
                            fontSize: 39 * u, color: const Color(0xFF3B3532))),
                    if (items[i].$2.isNotEmpty) ...[
                      SizedBox(height: 6 * u),
                      Text(items[i].$2,
                          style: TextStyle(
                              fontSize: 23 * u,
                              color: const Color(0xFF96908B))),
                    ],
                  ],
                ),
              ),
            ),
          Container(height: 16 * u, color: const Color(0xFFF5F5F5)),
          _sheetAction(u, '取消', () => Navigator.pop(sheetContext), height: 110),
        ],
      ),
    );
    if (selected != null) _s.setBlackLicai(level: levels[selected]);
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
    return Image.asset(_wa(name), width: width, fit: BoxFit.contain);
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
    final image = Image.asset(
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

/// 搜索框右侧的“钱包 / ¥”图标，直接使用资源包内的原版 SVG。
class _WalletYenIcon extends StatelessWidget {
  final double size;
  final Color color;

  const _WalletYenIcon({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      _wa('fortune-header-wallet.svg'),
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}


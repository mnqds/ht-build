import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/zfb_theme_store.dart';
import '../../widgets/common/ui.dart';
import 'zfb_advisor_edit.dart';
import 'zfb_main_page.dart';
import '../../res/secure_assets.dart';

String _wa(String name) => 'assets/img/xingtu_ali_wealth_$name';
String _ta(String name) => 'assets/images/alipay/total_assets/$name';

/// 总资产：按财富黑卡等级切换界面（6 档黑卡模板 + 普通蓝色主题），
/// 所有坐标以原版星图 1080px 宽实机截图为准。
class ZfbTotalAssetsNewPage extends StatefulWidget {
  const ZfbTotalAssetsNewPage({super.key});

  @override
  State<ZfbTotalAssetsNewPage> createState() => _ZfbTotalAssetsNewPageState();
}

class _ZfbTotalAssetsNewPageState extends State<ZfbTotalAssetsNewPage> {
  final _s = ZfbThemeStore.instance;

  bool _collapsed = false; // 黑卡大卡「未来保障」收起
  int _tab = 2; // 黑卡 tabs 默认「投资机会」
  int _blueTab = 0; // 蓝色主题 tabs 默认「领取福利」
  bool _blueAssetOpen = false;
  bool _hidden = false; // 隐藏金额（点击眼睛/长按金额）
  bool _chargingBonus = false; // 充电加余额开关

  static const _ink = Color(0xFF222222);
  static const _grey = Color(0xFF999999);
  static const _subGrey = Color(0xFF777777);
  static const _red = Color(0xFFD03946);
  static const _redDeep = Color(0xFFDC3F3F);
  static const _green = Color(0xFF00B578);
  static const _blue = Color(0xFF1677FF);

  String _signed(int fen) {
    final sign = fen > 0 ? '+' : (fen < 0 ? '-' : '');
    return '$sign${ZfbThemeStore.fmtMoney(fen.abs())}';
  }

  String _money(int fen) => _hidden ? '****' : ZfbThemeStore.fmtMoney(fen);
  String _moneySigned(int fen) => _hidden ? '****' : _signed(fen);

  int get _huoQi => _s.blackBalance + _s.blackYueBao + _s.blackFund;
  int get _wenJian => _s.blackDingQi + _s.blackBangNiTou;
  int get _jinJie => _s.blackGold;
  int get _creditTotal => _s.blackHuaBei + _s.blackJieBei + _s.blackBeiYongJin;

  void _toggleHidden() => setState(() => _hidden = !_hidden);

  String _plain(int fen) {
    final neg = fen < 0;
    final abs = fen.abs();
    final s = '${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
    return neg ? '-$s' : s;
  }

  /// 按当前「昨日收益/总资产」收益率，随总资产变动重算昨日收益。
  int _earnForTotal(int newTotal) {
    final t0 = _s.blackMoneyTotal;
    final e0 = _s.blackEarn;
    if (t0 <= 0) return e0;
    return (newTotal * e0 / t0).round();
  }

  /// 修改总资产：只改总资产并按原收益率重算昨日收益，各资产分项不变（与原版一致）。
  void _setTotal(int fen) {
    _s.setBlackLicai(moneyTotal: fen, earn: _earnForTotal(fen));
  }

  /// 「秒变千万富翁」：随机生成 1000万~1300万 的总资产。
  void _richQuick() {
    final rnd = Random();
    _setTotal(1000000000 + rnd.nextInt(300000001));
  }

  /// 修改资产分项：分项生效，总资产同步增减差额，昨日收益按原收益率重算。
  void _saveParts({
    int? balance,
    int? yueBao,
    int? yueBaoEarn,
    int? dingQi,
    int? dingQiEarn,
    int? fund,
    int? fundEarn,
    int? gold,
    int? goldEarn,
    int? bangNiTou,
    int? bangNiTouEarn,
    int? huQiEarn,
    int? wenJianEarn,
    int? earn,
    int? familyNum,
  }) {
    final oldTotal = _s.blackMoneyTotal;
    var total = oldTotal;
    if (balance != null) total += balance - _s.blackBalance;
    if (yueBao != null) total += yueBao - _s.blackYueBao;
    if (dingQi != null) total += dingQi - _s.blackDingQi;
    if (fund != null) total += fund - _s.blackFund;
    if (gold != null) total += gold - _s.blackGold;
    if (bangNiTou != null) total += bangNiTou - _s.blackBangNiTou;
    _s.setBlackLicai(
      moneyTotal: total,
      earn: earn ?? (total != oldTotal ? _earnForTotal(total) : null),
      balance: balance,
      yueBao: yueBao,
      yueBaoEarn: yueBaoEarn,
      dingQi: dingQi,
      dingQiEarn: dingQiEarn,
      fund: fund,
      fundEarn: fundEarn,
      gold: gold,
      goldEarn: goldEarn,
      bangNiTou: bangNiTou,
      bangNiTouEarn: bangNiTouEarn,
      huQiEarn: huQiEarn,
      wenJianEarn: wenJianEarn,
      familyNum: familyNum,
    );
  }

  /// 三笔钱分组（0 活期资产 / 1 稳健理财 / 2 进阶理财）改金额：
  /// 差额计入对应主资产，并联动总资产与昨日收益。
  void _setGroup(int group, int fen) {
    switch (group) {
      case 0:
        _saveParts(balance: _s.blackBalance + (fen - _huoQi));
        break;
      case 1:
        _saveParts(dingQi: _s.blackDingQi + (fen - _wenJian));
        break;
      default:
        _saveParts(gold: _s.blackGold + (fen - _jinJie));
        break;
    }
  }

  // ---------------- 原版自定义金额弹框 ----------------
  /// 解析金额（元）为分；支持负数、小数、中文数字与 万/亿 单位（如「好几个亿」）。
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

  Future<void> _showAmountDialog(
    BuildContext context, {
    required String title,
    String? subtitle,
    required ValueChanged<int> onSure,
    String initial = '',
    bool integer = false,
  }) async {
    final ctrl = TextEditingController(text: initial);
    ctrl.selection = TextSelection.collapsed(offset: initial.length);
    final ink = const Color(0xFF1A1A1A);
    final blue = const Color(0xFF1677FF);
    await showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1080.0;
        double d(double v) => v * u;
        Widget btn(String text, VoidCallback onTap) => Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Center(
                  child: Text(text,
                      style: TextStyle(
                          fontSize: d(56),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: blue,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            );
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: d(828),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(d(40)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: d(136)),
                  Text(title,
                      style: TextStyle(
                          fontSize: d(54),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          color: ink,
                          fontFamily: 'SourceHanSans')),
                  if (subtitle != null) ...[
                    SizedBox(height: d(35)),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: d(38),
                            height: 1.0,
                            color: const Color(0xFF666666),
                            fontFamily: 'SourceHanSans')),
                  ],
                  SizedBox(height: d(subtitle != null ? 93 : 96)),
                  Container(
                    width: d(654),
                    height: d(129),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(d(16)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            autofocus: true,
                            cursorColor: blue,
                            cursorWidth: d(5),
                            cursorHeight: d(84),
                            keyboardType: integer
                                ? TextInputType.number
                                : TextInputType.text,
                            style: TextStyle(
                                fontSize: d(48),
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                color: ink),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.only(left: d(29)),
                            ),
                          ),
                        ),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: ctrl,
                          builder: (_, val, __) => val.text.isEmpty
                              ? SizedBox(width: d(66))
                              : GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    ctrl.clear();
                                    ctrl.selection = const TextSelection.collapsed(
                                        offset: 0);
                                  },
                                  child: Container(
                                    width: d(38),
                                    height: d(38),
                                    margin: EdgeInsets.only(right: d(34)),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFC8C8C8),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(Icons.close,
                                        size: d(22), color: Colors.white),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: d(93)),
                  Container(height: d(1.5), color: const Color(0xFFE5E5E5)),
                  SizedBox(
                    height: d(151.5),
                    child: Row(
                      children: [
                        btn('取消', () => Navigator.pop(ctx)),
                        Container(width: d(1.5), color: const Color(0xFFE5E5E5)),
                        btn('确认', () {
                          if (integer) {
                            final v = int.tryParse(ctrl.text.trim());
                            if (v == null || v < 0) return;
                            Navigator.pop(ctx);
                            onSure(v);
                            return;
                          }
                          final fen = _parseAmountFen(ctrl.text);
                          if (fen == null) return;
                          Navigator.pop(ctx);
                          onSure(fen);
                        }),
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
    // 弹窗退场动画结束后再释放输入控制器，避免 TextField 仍挂载时报错。
    Future.delayed(const Duration(milliseconds: 600), ctrl.dispose);
  }

  /// 原版总资产点击后的底部操作表。
  Future<void> _showTotalSheet(BuildContext context) async {
    int action = -1;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      isScrollControlled: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1080.0;
        double d(double v) => v * u;
        final ink = const Color(0xFF222222);
        final grey = const Color(0xFF999999);
        Widget row(String text, int act, {String? sub, double h = 171}) =>
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                action = act;
                Navigator.pop(ctx);
              },
              child: SizedBox(
                height: d(h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(text,
                        style: TextStyle(
                            fontSize: d(52),
                            height: 1.0,
                            fontWeight: FontWeight.w600,
                            color: ink,
                            fontFamily: 'SourceHanSans')),
                    if (sub != null) ...[
                      SizedBox(height: d(20)),
                      Text(sub,
                          style: TextStyle(
                              fontSize: d(34),
                              height: 1.0,
                              color: grey,
                              fontFamily: 'SourceHanSans')),
                    ],
                  ],
                ),
              ),
            );
        Widget line() => Container(height: d(1.2), color: const Color(0xFFEEEEEE));
        return Container(
          height: d(904),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(d(36))),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SizedBox(
                height: d(169),
                child: Center(
                  child: Text('点击页面头部可智能改全部余额',
                      style: TextStyle(
                          fontSize: d(36),
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: grey,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
              line(),
              row('自定义余额', 0),
              line(),
              row('秒变千万富翁', 1),
              line(),
              row('开启充电加余额', 2,
                  sub: '手机充电时余额嘎嘎往上涨', h: 194),
              Container(height: d(28), color: const Color(0xFFEEEEEE)),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    action = -2;
                    Navigator.pop(ctx);
                  },
                  child: Center(
                    child: Text('取消',
                        style: TextStyle(
                            fontSize: d(50),
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: ink,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!context.mounted) return;
    if (action == 0) {
      await _showAmountDialog(context,
          title: '自定义余额',
          subtitle: '支持中文和负数输入，如: 好几个亿',
          initial: _plain(_s.blackMoneyTotal),
          onSure: _setTotal);
    } else if (action == 1) {
      _richQuick();
    } else if (action == 2) {
      setState(() => _chargingBonus = !_chargingBonus);
      showAppToast(context, _chargingBonus ? '已开启充电加余额' : '已关闭充电加余额');
    }
  }

  /// 眼睛图标：隐藏时叠加斜线（原版 visibility_off 样式）。
  Widget _eyeIcon(double u, Color color, {double size = 44}) {
    double d(double v) => v * u;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleHidden,
      child: SizedBox(
        width: d(size),
        height: d(size),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(d(size), d(size)),
              painter: _EyePainter(color),
            ),
            if (_hidden)
              Positioned.fill(
                child: CustomPaint(painter: _EyeSlashPainter(color)),
              ),
          ],
        ),
      ),
    );
  }

  void _goLicai(BuildContext context) {
    ZfbThemeStore.instance.setBlack(true);
    Navigator.of(context).pushReplacement(
      AppPageRoute(builder: (_) => const ZfbMainPage(initialIndex: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final u = mq.size.width / 1080.0;
    final statusTop = mq.padding.top / u; // 状态栏物理像素
    final screenH = mq.size.height / u;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFFEDF1F3),
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFEDF1F3),
        body: ListenableBuilder(
          listenable: _s,
          builder: (context, _) {
            final lv = _s.blackLevel;
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: const [
                          Color(0xFFD6EAFB),
                          Color(0xFFDDECF8),
                          Color(0xFFEDF1F3),
                          Color(0xFFEDF1F3),
                        ],
                        stops: [
                          0.0,
                          (191 / screenH).clamp(0.0, 0.5),
                          (700 / screenH).clamp(0.01, 0.95),
                          1.0,
                        ],
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    _header(context, u, statusTop),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: lv == 4
                            ? _blueContent(context, u)
                            : _blackContent(context, u, lv),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header(BuildContext context, double u, double statusTop) {
    double d(double v) => v * u;
    // 模拟器状态栏 72px（24dp）；异形屏安全区更高时头部整体增高，不挤压标题栏
    const baseStatusTop = 72.0;
    const barH = 191.0 - baseStatusTop; // 119px（含上边距 7 + 标题栏 112）
    final extraTop =
        (statusTop - baseStatusTop).clamp(0.0, double.infinity).toDouble();
    return Container(
      height: d(191.0 + extraTop),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD5E9F9), Color(0xFFDBECFA)],
        ),
      ),
      padding: EdgeInsets.only(top: d(statusTop)),
      child: Padding(
        padding: EdgeInsets.only(top: d(7)),
        child: SizedBox(
        height: d(barH - 7),
        child: Stack(
          children: [
            Positioned(
              left: d(38),
              top: 0,
              bottom: 0,
              width: d(66),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Center(
                  child: CustomPaint(
                    size: Size(d(30), d(56)),
                    painter: _BackPainter(const Color(0xFF1A1A1A)),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(d(16), 0),
                child: Center(
                  child: Text('总资产',
                      style: TextStyle(
                          fontSize: d(49),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
            Positioned(
              right: d(60),
              top: 0,
              bottom: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _goLicai(context),
                child: Center(
                  child: Text('去理财',
                      style: TextStyle(
                          fontSize: d(44),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  TextStyle _ts(double size, Color color,
          {FontWeight w = FontWeight.w400,
          String? font,
          double? height,
          TextDecoration? deco}) =>
      TextStyle(
        fontSize: size,
        color: color,
        fontWeight: w,
        fontFamily: font,
        height: height,
        decoration: deco,
        decorationColor: color,
      );

  // ---------------- 黑卡模板 ----------------
  Widget _blackContent(BuildContext context, double u, int lv) {
    return Column(
      children: [
        _bigCard(context, u, lv),
        SizedBox(height: u * 28),
        _advisorCard(context, u, lv),
        SizedBox(height: u * 31),
        _assetCard(context, u, lv),
        SizedBox(height: u * 60),
      ],
    );
  }

  Widget _bigCard(BuildContext context, double u, int lv) {
    double d(double v) => v * u;
    final showFuture = !_collapsed && lv != 2;
    final cardH = showFuture ? 1254.0 : 948.0;
    final panelH = showFuture ? 817.0 : 512.0;
    final cream = lv == 3 ? const Color(0xFFFFF3DC) : const Color(0xFFF8ECD6);
    final valueColor = lv == 2 ? Colors.white : cream;
    final labelColor = lv == 0 || lv == 1
        ? const Color(0xFFF1D1AC)
        : lv == 3
            ? const Color(0xFFEAD7B8)
            : cream.withValues(alpha: 0.82);

    BoxDecoration deco;
    if (lv == 5) {
      deco = BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF111519),
              Color(0xFF282B2F),
              Color(0xFF404246)
            ]),
        borderRadius: BorderRadius.circular(d(36)),
      );
    } else if (lv == 6) {
      deco = BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF050509),
              Color(0xFF141418),
              Color(0xFF242429)
            ]),
        borderRadius: BorderRadius.circular(d(36)),
      );
    } else {
      final colors = switch (lv) {
        2 => const [
            Color(0xFF12336F),
            Color(0xFF0C2A68),
            Color(0xFF0B235B),
            Color(0xFF0A1840)
          ],
        3 => const [
            Color(0xFFAB7017),
            Color(0xFFC09240),
            Color(0xFFCBA24D),
            Color(0xFFE0C070),
            Color(0xFFECD383)
          ],
        _ => const [
            Color(0xFFA8471E),
            Color(0xFFB35424),
            Color(0xFFC86E36),
            Color(0xFFDB8846),
            Color(0xFFE5954D)
          ],
      };
      deco = BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: colors),
        borderRadius: BorderRadius.circular(d(36)),
      );
    }

    return Container(
      height: d(cardH),
      margin: EdgeInsets.symmetric(horizontal: d(24)),
      decoration: deco,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (lv == 5 || lv == 6)
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: d(427),
              child: SecureImage.asset(
                _wa(lv == 5 ? 'card-bg.jpg' : 's2-reflection.png'),
                fit: BoxFit.cover,
              ),
            ),
          // 顶部 pill
          Positioned(
            top: d(12),
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                height: d(48),
                padding: EdgeInsets.symmetric(horizontal: d(16)),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: lv == 3 ? 0.30 : 0.22),
                  borderRadius: BorderRadius.circular(d(24)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SecureImage.asset(_wa('shield-white.png'),
                        width: d(26), height: d(26)),
                    SizedBox(width: d(18)),
                    Text(lv == 3 ? '升百万保障' : '保障中',
                        style: _ts(d(34), cream,
                            w: FontWeight.w600, height: 1.0)),
                  ],
                ),
              ),
            ),
          ),
          // 徽章
          Positioned(left: d(35), top: d(103), child: _badge(u, lv)),
          // 右上角文案
          if (lv == 1) ...[
            Positioned(
              left: d(342),
              top: d(116),
              child: Text('23天后过期',
                  style: _ts(d(34), cream,
                      w: FontWeight.w600, height: 1.0)),
            ),
            Positioned(
              right: d(108),
              top: d(116),
              child: Text('尊享礼遇 ›',
                  style: _ts(d(38), cream,
                      w: FontWeight.w600, height: 1.0)),
            ),
          ] else
            Positioned(
              right: d(lv == 3 ? 40 : 160),
              top: d(116),
              child: lv == 3
                  ? Text('满闲送立减权益待领取…',
                      style: _ts(d(38), cream,
                          w: FontWeight.w600,
                          height: 1.0,
                          deco: TextDecoration.underline))
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('权益月月可领',
                            style: _ts(d(38), cream,
                                w: FontWeight.w600, height: 1.0)),
                        SizedBox(width: d(13)),
                        Text('›',
                            style: _ts(d(27), cream,
                                w: FontWeight.w600, height: 1.0)),
                      ],
                    ),
            ),
          // 标签行
          Positioned(
            left: d(36),
            top: d(223),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('我的资产 (元) ›',
                    style: _ts(d(35), labelColor,
                        w: FontWeight.w500, height: 1.0)),
                SizedBox(width: d(17)),
                Transform.translate(
                  offset: Offset(0, d(-6.5)),
                  child: _eyeIcon(u, labelColor),
                ),
              ],
            ),
          ),
          Positioned(
            left: d(lv == 1 ? 444 : 618),
            top: d(227),
            child: Text(lv == 1 ? '↑ 今日收益更新部分 ›' : '昨日收益 ›',
                style: _ts(d(lv == 1 ? 33 : 35), labelColor,
                    w: FontWeight.w500, height: 1.0)),
          ),
          Positioned(
            right: d(35),
            top: d(227),
            child: Text('家庭保障 ›',
                style: _ts(d(35), labelColor,
                    w: FontWeight.w500, height: 1.0)),
          ),
          // 数值行
          Positioned(
            left: d(35),
            top: d(299),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showTotalSheet(context),
              onLongPress: _toggleHidden,
              child: Text(
                _money(_s.blackMoneyTotal),
                style: _ts(d(76), valueColor,
                    w: FontWeight.w500,
                    font: 'AlipayNumber',
                    height: 1.0),
              ),
            ),
          ),
          Positioned(
            left: d(558),
            top: d(299),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义昨日收益',
                  subtitle: '支持中文和负数输入，如: 好几个亿',
                  initial: _plain(_s.blackEarn),
                  onSure: (fen) => _s.setBlackLicai(earn: fen)),
              onLongPress: _toggleHidden,
              child: Text(
                _moneySigned(_s.blackEarn),
                style: _ts(d(76), valueColor,
                    w: FontWeight.w500,
                    font: 'AlipayNumber',
                    height: 1.0),
              ),
            ),
          ),
          Positioned(
            right: d(35),
            top: d(297),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义保单数量',
                  integer: true,
                  initial: '${_s.blackFamilyNum}',
                  onSure: (v) => _s.setBlackLicai(familyNum: v)),
              onLongPress: _toggleHidden,
              child: _hidden
                  ? Text('****',
                      style: _ts(d(58), valueColor,
                          w: FontWeight.w500,
                          font: 'AlipayNumber',
                          height: 1.0))
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${_s.blackFamilyNum}',
                            style: _ts(d(74), valueColor,
                                w: FontWeight.w500,
                                font: 'AlipayNumber',
                                height: 1.0)),
                        SizedBox(width: d(14)),
                        Text('份',
                            style: _ts(d(72), valueColor,
                                w: FontWeight.w600, height: 1.0)),
                      ],
                    ),
            ),
          ),
          // 白色三笔钱面板
          Positioned(
            left: d(11),
            top: d(427),
            width: d(1010),
            height: d(panelH),
            child: _moneyPanel(context, u, lv, showFuture),
          ),
        ],
      ),
    );
  }

  Widget _badge(double u, int lv) {
    double d(double v) => v * u;
    final s1 = lv >= 5;
    final label = s1 ? '财富黑耀卡' : '财富黑卡';
    final String lvText = switch (lv) {
      1 => 'V1先享版',
      2 => 'V2',
      3 => 'V3',
      5 => 'S1',
      6 => 'S2',
      _ => 'V1',
    };
    final List<Color> rightColors = switch (lv) {
      1 => const [Color(0xFFF0CDA6), Color(0xFFE2BA8E)],
      2 => const [Color(0xFFD7DFF4), Color(0xFFE2E8F7)],
      3 => const [Color(0xFFF2D98F), Color(0xFFE3BE68)],
      5 || 6 => const [Color(0xFFF7F7F7), Color(0xFF9C9CA0)],
      _ => const [Color(0xFFEDD0B4), Color(0xFFE2BA8E)],
    };
    return Container(
      height: d(s1 ? 56 : 56),
      padding: EdgeInsets.all(s1 ? d(1.2) : 0),
      decoration: s1
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(d(8)),
              border: Border.all(color: const Color(0xFFD9C7A2), width: d(1.2)),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(d(s1 ? 7 : 8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: d(s1 ? 11 : 15)),
              alignment: Alignment.center,
              color: s1
                  ? (lv == 6
                      ? const Color(0xFF141416)
                      : const Color(0xFF111214))
                  : const Color(0xFF252A31),
              child: s1
                  ? Text(label,
                      style: _ts(d(24), const Color(0xFFE9CEA2),
                          w: FontWeight.w400,
                          height: 1.0,
                          font: 'SourceHanSans'))
                  : SecureImage.asset(_wa('heika_text.png'),
                      height: d(32), fit: BoxFit.contain),
            ),
            Container(
              height: double.infinity,
              width: s1 ? d(68) : ((!s1 && lv != 1) ? d(52) : null),
              padding: EdgeInsets.symmetric(
                  horizontal: d(lv == 1 ? 10 : (s1 ? 0 : 8))),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: s1
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: lv == 6
                            ? const [Color(0xFFEDEDF0), Color(0xFFC4C4C9)]
                            : rightColors)
                    : LinearGradient(colors: rightColors),
              ),
              child: Text(lvText,
                  style: _ts(d(s1 ? 27 : (lv == 1 ? 24 : 27)),
                      s1
                          ? const Color(0xFF1E1E22)
                          : const Color(0xFF2F2B28),
                      w: s1 ? FontWeight.w500 : FontWeight.w600,
                      height: 1.0,
                      font: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moneyPanel(BuildContext context, double u, int lv, bool showFuture) {
    double d(double v) => v * u;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FF),
        borderRadius: BorderRadius.circular(d(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: d(29),
            top: d(26),
            child: SecureImage.asset(_ta('sanbiqian.jpg'),
                width: d(57), height: d(65), fit: BoxFit.contain),
          ),
          Positioned(
            left: d(93),
            top: d(40),
            child: Text('三笔钱分布',
                style: _ts(d(46), _ink,
                    w: FontWeight.w700,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            right: d(34),
            top: d(44),
            child: Text('去规划 ›',
                style: _ts(d(35), const Color(0xFF999999), height: 1.0)),
          ),
          Positioned(
            left: d(13),
            right: d(14),
            top: d(118),
            child: Column(
              children: [
                SizedBox(
                  height: d(67),
                  child: Row(
                    children: [
                      Expanded(flex: 325, child: _tableHeader(u, '灵活取用')),
                      SizedBox(width: d(16)),
                      Expanded(flex: 643, child: _tableHeader(u, '投资增值')),
                    ],
                  ),
                ),
                SizedBox(
                  height: d(269),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 311,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(d(8)),
                          ),
                          child: _assetCell(
                            u,
                            '活期资产',
                            _huoQi,
                            _s.blackHuQiEarn,
                            onTapValue: () => _showAmountDialog(context,
                                title: '自定义金额',
                                onSure: (fen) => _setGroup(0, fen)),
                            onTapEarn: () => _showAmountDialog(context,
                                title: '自定义收益',
                                subtitle: '支持中文和负数输入，如: 好几个亿',
                                initial: _plain(_s.blackHuQiEarn),
                                onSure: (fen) => _saveParts(huQiEarn: fen)),
                          ),
                        ),
                      ),
                      SizedBox(width: d(17)),
                      Expanded(
                        flex: 655,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(d(8)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _assetCell(
                                  u,
                                  '稳健理财',
                                  _wenJian,
                                  _s.blackWenJianEarn,
                                  onTapValue: () => _showAmountDialog(context,
                                      title: '自定义金额',
                                      onSure: (fen) => _setGroup(1, fen)),
                                  onTapEarn: () => _showAmountDialog(context,
                                      title: '自定义收益',
                                      subtitle: '支持中文和负数输入，如: 好几个亿',
                                      initial: _plain(_s.blackWenJianEarn),
                                      onSure: (fen) =>
                                          _saveParts(wenJianEarn: fen)),
                                ),
                              ),
                              Container(
                                  width: d(1),
                                  height: d(269),
                                  color: const Color(0xFFF0F2F7)),
                              Expanded(
                                child: _assetCell(
                                  u,
                                  '进阶理财',
                                  _jinJie,
                                  _s.blackGoldEarn,
                                  onTapValue: () => _showAmountDialog(context,
                                      title: '自定义金额',
                                      onSure: (fen) => _setGroup(2, fen)),
                                  onTapEarn: () => _showAmountDialog(context,
                                      title: '自定义收益',
                                      subtitle: '支持中文和负数输入，如: 好几个亿',
                                      initial: _plain(_s.blackGoldEarn),
                                      onSure: (fen) =>
                                          _saveParts(goldEarn: fen)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showFuture) ...[
                  SizedBox(height: d(18)),
                  SizedBox(
                    height: d(66),
                    child: Row(
                      children: [
                        Expanded(flex: 325, child: _tableHeader(u, '未来保障')),
                        SizedBox(width: d(16)),
                        Expanded(flex: 643, child: const SizedBox.shrink()),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: d(223),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(d(8)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: d(328),
                            child: _futureCell(u, '养老金', '待开启'),
                          ),
                          Container(
                              width: d(1),
                              height: d(223),
                              color: const Color(0xFFEAECEF)),
                          Expanded(
                            child: _futureCell(u, '人身保障', '0 份保单',
                                left: 38),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: d(8),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _collapsed = !_collapsed),
              child: Center(
                child: SecureImage.asset(_ta('arrow.jpg'),
                    width: d(40), height: d(40), fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tableHeader(double u, String text) {
    double d(double v) => v * u;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEBF1FD), Color(0xFFFFFFFF)],
        ),
        borderRadius: BorderRadius.circular(d(8)),
      ),
      padding: EdgeInsets.only(left: d(28), top: d(15)),
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: _ts(d(32), _ink,
              w: FontWeight.w700, font: 'SourceHanSans', height: 1.0)),
    );
  }

  Widget _assetCell(double u, String label, int valueFen, int earnFen,
      {VoidCallback? onTapValue, VoidCallback? onTapEarn}) {
    double d(double v) => v * u;
    final earnColor = earnFen >= 0 ? _red : _green;
    return Padding(
      padding: EdgeInsets.only(left: d(27), top: d(37)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ›', style: _ts(d(38), _grey, height: 1.0)),
          SizedBox(height: d(30)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapValue,
            onLongPress: _toggleHidden,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(_money(valueFen),
                  maxLines: 1,
                  softWrap: false,
                  style: _ts(d(52), _ink,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ),
          SizedBox(height: d(20)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapEarn,
            onLongPress: _toggleHidden,
            child: Text(_moneySigned(earnFen),
                style: _ts(d(50), earnColor,
                    w: FontWeight.w500,
                    font: 'AlipayNumber',
                    height: 1.0)),
          ),
        ],
      ),
    );
  }

  Widget _futureCell(double u, String label, String value, {double left = 33}) {
    double d(double v) => v * u;
    return Padding(
      padding: EdgeInsets.only(left: d(left), top: d(39)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ›', style: _ts(d(38), _grey, height: 1.0)),
          SizedBox(height: d(33)),
          Text(value,
              style: _ts(d(50), _ink,
                  w: FontWeight.w600,
                  font: 'SourceHanSans',
                  height: 1.0)),
        ],
      ),
    );
  }

  Widget _advisorCard(BuildContext context, double u, int lv) {
    double d(double v) => v * u;
    final named = lv == 2 || lv >= 5;
    final name = named ? _s.blackAdvisorName : '财富黑卡理财师';
    final sub = named
        ? (lv >= 5 ? '黑曜理财师' : '财富黑卡理财师')
        : '欢迎找我咨询理财相关建议';
    final avatar = named
        ? _s.blackAdvisorAvatar
        : _wa('advisor-group.png');
    const tabs = ['持仓分析', '收益分析', '投资机会', '专属福利', '保障分析'];
    final avLeft = named ? 62.0 : 68.0;
    final avTop = named ? 37.0 : 52.0;
    final avSize = named ? 136.0 : 134.0;
    return Container(
      height: d(822),
      margin: EdgeInsets.symmetric(horizontal: d(25)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: d(avLeft),
            top: d(avTop),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: named ? () => showAdvisorAvatarSheet(context) : null,
              child: Container(
                width: d(avSize),
                height: d(avSize),
                padding: EdgeInsets.all(d(named ? 2 : 4)),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFF0DDB6), Color(0xFFB98A4E)],
                  ),
                ),
                child: ClipOval(
                  child: advisorAvatar(avatar, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
          if (named)
            Positioned(
              left: d(86),
              top: d(128),
              child: Container(
                height: d(52),
                padding: EdgeInsets.symmetric(horizontal: d(16)),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF08B87A),
                  borderRadius: BorderRadius.circular(d(26)),
                ),
                child: Text('在线',
                    style: _ts(d(34), Colors.white,
                        w: FontWeight.w600, height: 1.0)),
              ),
            ),
          Positioned(
            left: d(223),
            top: d(named ? 64 : 71),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: named ? () => showAdvisorNameDialog(context) : null,
              child: Text(name,
                  style: _ts(d(44), _ink,
                      w: FontWeight.w600,
                      font: 'SourceHanSans',
                      height: 1.0)),
            ),
          ),
          Positioned(
            left: d(223),
            top: d(named ? 133 : 142),
            child: Text(sub,
                style: _ts(d(named ? 32 : 35), _subGrey, height: 1.0)),
          ),
          Positioned(
            left: d(named ? 764 : 866),
            top: d(52),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: SizedBox(
                width: d(96),
                height: d(96),
                child: Stack(
                  children: [
                    Positioned(
                      left: d(-8),
                      bottom: 0,
                      child: SecureImage.asset(_wa('chat.png'),
                          width: d(80), height: d(80)),
                    ),
                    Positioned(
                      left: d(32),
                      top: d(1),
                      child: Container(
                        width: d(48),
                        height: d(48),
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            color: Color(0xFFFC383C), shape: BoxShape.circle),
                        child: Text('3',
                            style: _ts(d(31), Colors.white,
                                w: FontWeight.w600, height: 1.0)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (named)
            Positioned(
              left: d(870),
              top: d(70),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child:
                    SecureImage.asset(_wa('call.png'), width: d(78), height: d(78)),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            top: d(named ? 253 : 275),
            height: d(68),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _tab = i),
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.only(top: d(8)),
                              child: Text(tabs[i],
                                  style: _ts(
                                      d(38),
                                      _tab == i ? _blue : _ink,
                                      w: _tab == i
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      height: 1.0)),
                            ),
                          ),
                          if (_tab == i)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: d(2),
                              child: Center(
                                child: Container(
                                  width: d(116),
                                  height: d(6),
                                  decoration: BoxDecoration(
                                    color: _blue,
                                    borderRadius: BorderRadius.circular(d(3)),
                                  ),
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
          Positioned(
            left: d(30),
            top: d(named ? 351 : 373),
            width: d(970),
            height: d(named ? 451 : 420),
            child: _investCard(context, u, lv),
          ),
        ],
      ),
    );
  }

  Widget _investCard(BuildContext context, double u, int lv) {
    double d(double v) => v * u;
    const navy = Color(0xFF17234F);
    final Widget body;
    if (lv == 2 || lv >= 5) {
      const invGrey = Color(0xFF8A8F99);
      body = Stack(
        children: [
          Positioned(
            left: d(17),
            top: d(50),
            child: Text('美联储如期降息25个基点',
                style: _ts(d(44), navy,
                    w: FontWeight.w500,
                    font: 'PingFangSC',
                    height: 1.0)),
          ),
          Positioned(
            left: d(17),
            top: d(159),
            child: Text('产品名称  持有中',
                style: _ts(d(33), invGrey, height: 1.0)),
          ),
          Positioned(
            left: d(376),
            top: d(159),
            child: Text('近一年净值增长',
                style: _ts(d(33), invGrey, height: 1.0)),
          ),
          Positioned(
            left: d(17),
            top: d(233),
            child: Text('汇添富喜享添利…',
                style: _ts(d(36), navy,
                    w: FontWeight.w500,
                    font: 'PingFangSC',
                    height: 1.0)),
          ),
          Positioned(
            left: d(377),
            top: d(228),
            child: Text('+5.84%',
                style: _ts(d(46), const Color(0xFFD75062),
                    w: FontWeight.w700,
                    font: 'AlipayNumber',
                    height: 1.0)),
          ),
          Positioned(
            right: d(26),
            top: d(77),
            child: _fedArt(u),
          ),
          Positioned(
            left: d(17),
            bottom: d(55),
            child: Text('固收+股债灵活配置价值凸显',
                style: _ts(d(32), _subGrey, height: 1.0)),
          ),
          Positioned(
            right: d(19),
            bottom: d(46),
            child: _pillButton(context, u, '去看看'),
          ),
        ],
      );
    } else if (lv == 3) {
      body = Stack(
        children: [
          Positioned(
            left: d(21),
            top: d(47),
            child: Text('仍有QD额度！汇聚全球AI+储能龙头',
                style: _ts(d(42), navy,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(21),
            top: d(95),
            width: d(454),
            height: d(110),
            child: _qdBlock(u, '英伟达+AMD', '主要成分股'),
          ),
          Positioned(
            left: d(485),
            top: d(95),
            width: d(454),
            height: d(110),
            child: _qdBlock(u, '超59%', '成立以来涨幅'),
          ),
          Positioned(
            left: d(21),
            bottom: d(43),
            child: Text('本基金成立以来最高涨幅超55%',
                style: _ts(d(30), _subGrey, height: 1.0)),
          ),
          Positioned(
            right: d(24),
            bottom: d(28),
            child: _pillButton(context, u, '去看看'),
          ),
        ],
      );
    } else {
      body = Stack(
        children: [
          Positioned(
            left: d(21),
            top: d(50),
            child: Text('定活理财 追求更高收益',
                style: _ts(d(42), navy,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(21),
            top: d(124),
            child: Text('产品名称',
                style: _ts(d(32), _grey, height: 1.0)),
          ),
          Positioned(
            left: d(170),
            top: d(116),
            child: Container(
              padding:
                  EdgeInsets.symmetric(horizontal: d(10), vertical: d(5)),
              decoration: BoxDecoration(
                color: const Color(0xFFFDE9E7),
                borderRadius: BorderRadius.circular(d(6)),
              ),
              child: Text('中低风险',
                  style: _ts(d(30), const Color(0xFFD9463F),
                      w: FontWeight.w600, height: 1.0)),
            ),
          ),
          Positioned(
            left: d(331),
            top: d(124),
            child: Text('期望年化收益',
                style: _ts(d(32), _grey, height: 1.0)),
          ),
          Positioned(
            left: d(19),
            top: d(221),
            child: Text('定活理财 | 180天',
                style: _ts(d(42), navy,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(331),
            top: d(218),
            child: Text('3.9%~4.7%',
                style: _ts(d(48), const Color(0xFFD75062),
                    w: FontWeight.w500,
                    font: 'AlipayNumber',
                    height: 1.0)),
          ),
          Positioned(
            right: d(25),
            top: d(130),
            child: _monthlyArt(u),
          ),
          Positioned(
            left: d(21),
            bottom: d(43),
            child: Text('帮你投 | 每月可取用闲钱赚更多',
                style: _ts(d(32), _subGrey, height: 1.0)),
          ),
          Positioned(
            right: d(24),
            bottom: d(28),
            child: _pillButton(context, u, '去了解'),
          ),
        ],
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FF),
        borderRadius: BorderRadius.circular(d(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }

  Widget _pillButton(BuildContext context, double u, String label) {
    double d(double v) => v * u;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, '模拟页面'),
      child: Container(
        width: d(176),
        height: d(68),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.circular(d(34)),
        ),
        child: Text(label,
            style: _ts(d(34), Colors.white,
                w: FontWeight.w700, height: 1.0)),
      ),
    );
  }

  Widget _qdBlock(double u, String title, String sub) {
    double d(double v) => v * u;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE6F0FF),
        borderRadius: BorderRadius.circular(d(12)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: _ts(d(40), _blue,
                  w: FontWeight.w700, height: 1.0)),
          SizedBox(height: d(14)),
          Text(sub, style: _ts(d(26), _grey, height: 1.0)),
        ],
      ),
    );
  }

  Widget _fedArt(double u) {
    double d(double v) => v * u;
    Widget bar(double h) => Container(
          width: d(14),
          height: d(h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(d(3)),
          ),
        );
    return SizedBox(
      width: d(190),
      height: d(160),
      child: Stack(
        children: [
          Positioned(
            left: d(44),
            top: d(34),
            child: Transform.rotate(
              angle: 0.16,
              child: Container(
                width: d(126),
                height: d(92),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A4C), Color(0xFFFFC15A)],
                  ),
                  borderRadius: BorderRadius.circular(d(12)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        bar(24),
                        SizedBox(width: d(6)),
                        bar(40),
                        SizedBox(width: d(6)),
                        bar(56),
                      ],
                    ),
                    SizedBox(height: d(12)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: d(16),
            top: d(20),
            child: Transform.rotate(
              angle: -0.14,
              child: Container(
                width: d(110),
                height: d(84),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E4),
                  borderRadius: BorderRadius.circular(d(10)),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 6,
                        offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: d(8), vertical: d(3)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6A3D),
                        borderRadius: BorderRadius.circular(d(4)),
                      ),
                      child: Text('利好事件',
                          style: _ts(d(18), Colors.white,
                              w: FontWeight.w700, height: 1.0)),
                    ),
                    SizedBox(height: d(8)),
                    Text('美联储降息',
                        style: _ts(d(20), const Color(0xFF5B3B22),
                            w: FontWeight.w600, height: 1.0)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthlyArt(double u) {
    double d(double v) => v * u;
    return SizedBox(
      width: d(270),
      height: d(170),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _WreathPainter(const Color(0xFFF7C3CE), d(15)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: d(33),
            child: Center(
              child: Text('每月可取',
                  style: _ts(d(42), const Color(0xFFC8415B),
                      w: FontWeight.w600, height: 1.0)),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: d(102),
            child: Center(
              child: Text('灵活又省心',
                  style: _ts(d(30), const Color(0xFF8A8F99), height: 1.0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowCell(
      double u, String label, int valueFen, int? earnFen,
      {VoidCallback? onTapValue, VoidCallback? onTapEarn}) {
    double d(double v) => v * u;
    final earnColor = earnFen != null && earnFen < 0 ? _green : _red;
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: d(40),
          child: Text(label, style: _ts(d(46), _grey, height: 1.0)),
        ),
        Positioned(
          left: d(3),
          top: d(110),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapValue,
            onLongPress: _toggleHidden,
            child: Text(_money(valueFen),
                style: _ts(d(55), _ink,
                    w: FontWeight.w500,
                    font: 'AlipayNumber',
                    height: 1.0)),
          ),
        ),
        if (earnFen != null)
          Positioned(
            right: 0,
            bottom: d(51),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTapEarn,
              onLongPress: _toggleHidden,
              child: Text(_moneySigned(earnFen),
                  style: _ts(d(40), earnColor,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ),
      ],
    );
  }

  Widget _assetCard(BuildContext context, double u, int lv) {
    double d(double v) => v * u;
    VoidCallback tapAmount(String name, ValueChanged<int> onSure) => () =>
        _showAmountDialog(context,
            title: '自定义$name',
            subtitle: '长按金额可隐藏，修改后自动更新收益',
            onSure: onSure);
    VoidCallback tapEarn(String name, int cur, ValueChanged<int> onSure) => () =>
        _showAmountDialog(context,
            title: '自定义$name收益',
            subtitle: '支持中文和负数输入，如: 好几个亿',
            initial: _plain(cur),
            onSure: onSure);
    Widget row(List<Widget> cells) => SizedBox(
          height: d(219),
          child: Stack(
            children: [
              Positioned(
                  left: d(39), top: 0, bottom: 0, width: d(440), child: cells[0]),
              Positioned(
                  left: d(546), top: 0, bottom: 0, right: d(38), child: cells[1]),
            ],
          ),
        );
    return Container(
      height: d(1148),
      margin: EdgeInsets.only(left: d(33), right: d(35)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: d(40),
            top: d(43),
            child: SecureImage.asset(_ta('licaizc.png'),
                width: d(68), height: d(68), fit: BoxFit.contain),
          ),
          Positioned(
            left: d(148),
            top: d(58),
            child: Text('理财资产',
                style: _ts(d(54), _ink,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: d(138),
            child: Column(
              children: [
                Container(height: d(1), color: const Color(0xFFF3F3F3)),
                row([
                  _rowCell(u, '余额', _s.blackBalance, null,
                      onTapValue: tapAmount(
                          '余额', (fen) => _saveParts(balance: fen))),
                  _rowCell(u, '余额宝', _s.blackYueBao, _s.blackYueBaoEarn,
                      onTapValue: tapAmount(
                          '余额宝', (fen) => _saveParts(yueBao: fen)),
                      onTapEarn: tapEarn('余额宝', _s.blackYueBaoEarn,
                          (fen) => _saveParts(yueBaoEarn: fen))),
                ]),
                Container(height: d(1), color: const Color(0xFFF3F3F3)),
                row([
                  _rowCell(u, '定期', _s.blackDingQi, _s.blackDingQiEarn,
                      onTapValue:
                          tapAmount('定期', (fen) => _saveParts(dingQi: fen)),
                      onTapEarn: tapEarn('定期', _s.blackDingQiEarn,
                          (fen) => _saveParts(dingQiEarn: fen))),
                  _rowCell(u, '基金', _s.blackFund, _s.blackFundEarn,
                      onTapValue:
                          tapAmount('基金', (fen) => _saveParts(fund: fen)),
                      onTapEarn: tapEarn('基金', _s.blackFundEarn,
                          (fen) => _saveParts(fundEarn: fen))),
                ]),
                Container(height: d(1), color: const Color(0xFFF3F3F3)),
                row([
                  _rowCell(u, '黄金', _s.blackGold, _s.blackGoldEarn,
                      onTapValue:
                          tapAmount('黄金', (fen) => _saveParts(gold: fen)),
                      onTapEarn: tapEarn('黄金', _s.blackGoldEarn,
                          (fen) => _saveParts(goldEarn: fen))),
                  _rowCell(u, '帮你投', _s.blackBangNiTou,
                      _s.blackBangNiTouEarn,
                      onTapValue: tapAmount(
                          '帮你投', (fen) => _saveParts(bangNiTou: fen)),
                      onTapEarn: tapEarn('帮你投', _s.blackBangNiTouEarn,
                          (fen) => _saveParts(bangNiTouEarn: fen))),
                ]),
                Container(height: d(1), color: const Color(0xFFF3F3F3)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: d(795),
            height: d(353),
            child: Container(
              color: const Color(0xFFFCFCFC),
              child: Stack(
                children: [
                  Positioned(
                    left: d(39),
                    top: d(49),
                    child: _reportCell(context, u, '8月理财月报',
                        _hidden ? '****' : '+333.33', '月收益', '分析收益 ›'),
                  ),
                  Positioned(
                    left: d(546),
                    top: d(49),
                    child: _reportCell(
                        context,
                        u,
                        '本年理财成绩',
                        _hidden ? '****' : '+3.33%',
                        '收益率',
                        _hidden ? '跑赢****的财友 ›' : '跑赢88.66%的财友 ›'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCell(BuildContext context, double u, String title, String value,
      String desc, String button) {
    double d(double v) => v * u;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _ts(d(34), _grey, height: 1.0)),
        SizedBox(height: d(38)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: _toggleHidden,
          child: Text(value,
              style: _ts(d(55), _redDeep,
                  w: FontWeight.w500,
                  font: 'AlipayNumber',
                  height: 1.0)),
        ),
        SizedBox(height: d(26)),
        Text(desc, style: _ts(d(32), _grey, height: 1.0)),
        SizedBox(height: d(34)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showAppToast(context, '模拟页面'),
          child: Container(
            height: d(63),
            padding: EdgeInsets.symmetric(horizontal: d(24)),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F3FF),
              borderRadius: BorderRadius.circular(d(31.5)),
            ),
            child: Text(button,
                style: _ts(d(32), const Color(0xFF239BFF),
                    w: FontWeight.w500, height: 1.0)),
          ),
        ),
      ],
    );
  }

  // ---------------- 普通蓝色主题 ----------------
  Widget _blueContent(BuildContext context, double u) {
    double d(double v) => v * u;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: d(27)),
        _aiBanner(u),
        SizedBox(height: d(38)),
        _blueOverview(context, u),
        SizedBox(height: d(14)),
        _blueDots(u),
        SizedBox(height: d(27)),
        _blueTabsCard(context, u),
        SizedBox(height: d(30)),
        _blueAssetCard(context, u),
        SizedBox(height: d(29)),
        _protectionCard(context, u),
        SizedBox(height: d(29)),
        _creditCard(context, u),
        SizedBox(
          height: d(115),
          child: Center(
            child: Text('更多服务',
                style: _ts(d(40), _ink,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: d(24), right: d(24)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: d(500), height: d(690), child: _ledgerCard(u)),
              SizedBox(width: d(16)),
              Expanded(child: SizedBox(height: d(330), child: _certCard(u))),
            ],
          ),
        ),
        SizedBox(
          height: d(110),
          child: Center(
            child: Text('资产账户信息 ›',
                style: _ts(d(36), _grey, height: 1.0)),
          ),
        ),
        SizedBox(height: bottomPad + d(60)),
      ],
    );
  }

  Widget _aiBanner(double u) {
    double d(double v) => v * u;
    return Padding(
      padding: EdgeInsets.only(left: d(54), right: d(76)),
      child: Row(
        children: [
          Container(
            width: d(66),
            height: d(80),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(d(18)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text('AI',
                    style: _ts(d(38), _blue,
                        w: FontWeight.w900,
                        height: 1.0,
                        font: 'SourceHanSans')),
                Positioned(
                  right: d(9),
                  top: d(14),
                  child: Icon(Icons.auto_awesome,
                      size: d(14), color: const Color(0xFF3C8CFF)),
                ),
              ],
            ),
          ),
          SizedBox(width: d(23)),
          Expanded(
            child: Container(
              height: d(89),
              padding: EdgeInsets.only(left: d(34)),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(d(44.5)),
              ),
              child: Text('全球轮动：这些基金帮你捕捉 ›',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ts(d(36), const Color(0xFF30353B),
                      w: FontWeight.w600, height: 1.0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _overviewPill(double u) {
    double d(double v) => v * u;
    return Container(
      height: d(48),
      padding: EdgeInsets.symmetric(horizontal: d(14)),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(d(24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SecureImage.asset(_wa('shield-white.png'),
              width: d(26), height: d(26)),
          SizedBox(width: d(8)),
          Text('升百万保障',
              style: _ts(d(27), Colors.white,
                  w: FontWeight.w600, height: 1.0)),
        ],
      ),
    );
  }

  Widget _blueOverview(BuildContext context, double u) {
    double d(double v) => v * u;
    final labelColor = Colors.white.withValues(alpha: 0.82);
    return Container(
      height: d(328),
      margin: EdgeInsets.symmetric(horizontal: d(24)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF1878FD), Color(0xFF3B84F8)],
        ),
        borderRadius: BorderRadius.circular(d(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: d(40),
            top: d(50),
            child: Text('资产概览',
                style: _ts(d(42), Colors.white,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(236),
            top: d(34),
            child: _overviewPill(u),
          ),
          Positioned(
            left: d(40),
            top: d(158),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('我的资产 (元) ›',
                    style: _ts(d(32), labelColor,
                        w: FontWeight.w500, height: 1.0)),
                SizedBox(width: d(14)),
                _eyeIcon(u, Colors.white, size: 40),
              ],
            ),
          ),
          Positioned(
            left: d(626),
            top: d(158),
            child: Text('昨日收益 ›',
                style: _ts(d(32), labelColor,
                    w: FontWeight.w500, height: 1.0)),
          ),
          Positioned(
            right: d(42),
            top: d(158),
            child: Text('家庭保障 ›',
                style: _ts(d(32), labelColor,
                    w: FontWeight.w500, height: 1.0)),
          ),
          Positioned(
            left: d(40),
            top: d(219),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showTotalSheet(context),
              onLongPress: _toggleHidden,
              child: Text(_money(_s.blackMoneyTotal),
                  style: _ts(d(68), Colors.white,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ),
          Positioned(
            left: d(582),
            top: d(220),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义昨日收益',
                  subtitle: '支持中文和负数输入，如: 好几个亿',
                  initial: _plain(_s.blackEarn),
                  onSure: (fen) => _s.setBlackLicai(earn: fen)),
              onLongPress: _toggleHidden,
              child: Text(_moneySigned(_s.blackEarn),
                  style: _ts(d(68), Colors.white,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ),
          Positioned(
            right: d(40),
            top: d(214),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义保单数量',
                  integer: true,
                  initial: '${_s.blackFamilyNum}',
                  onSure: (v) => _s.setBlackLicai(familyNum: v)),
              onLongPress: _toggleHidden,
              child: _hidden
                  ? Text('****',
                      style: _ts(d(58), Colors.white,
                          w: FontWeight.w500,
                          font: 'AlipayNumber',
                          height: 1.0))
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${_s.blackFamilyNum}',
                            style: _ts(d(68), Colors.white,
                                w: FontWeight.w500,
                                font: 'AlipayNumber',
                                height: 1.0)),
                        SizedBox(width: d(14)),
                        Text('份',
                            style: _ts(d(58), Colors.white,
                                w: FontWeight.w600, height: 1.0)),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueDots(double u) {
    double d(double v) => v * u;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: d(36),
          height: d(9),
          decoration: BoxDecoration(
            color: _blue,
            borderRadius: BorderRadius.circular(d(4.5)),
          ),
        ),
        SizedBox(width: d(9)),
        Container(
          width: d(12),
          height: d(9),
          decoration: BoxDecoration(
            color: const Color(0xFFC9D4E2),
            borderRadius: BorderRadius.circular(d(4.5)),
          ),
        ),
      ],
    );
  }

  Widget _blueTabsCard(BuildContext context, double u) {
    double d(double v) => v * u;
    const tabs = ['领取福利', '资产升级', '选好产品', '收益分析'];
    return Container(
      height: d(548),
      margin: EdgeInsets.only(left: d(23), right: d(24)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: d(112),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _blueTab = i),
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.only(top: d(42)),
                              child: Text(tabs[i],
                                  style: _ts(
                                      d(38),
                                      _blueTab == i ? _blue : _ink,
                                      w: _blueTab == i
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      height: 1.0)),
                            ),
                          ),
                          if (_blueTab == i)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: d(15),
                              child: Center(
                                child: Container(
                                  width: d(132),
                                  height: d(6),
                                  decoration: BoxDecoration(
                                    color: _blue,
                                    borderRadius: BorderRadius.circular(d(3)),
                                  ),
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
          Positioned(
            left: d(15),
            right: d(15),
            top: d(124),
            height: d(409),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(d(24)),
              child: _blueTab < 3
                  ? SecureImage.asset(
                      const [
                        'assets/img/ali_total_tab_reward.png',
                        'assets/img/ali_total_tab_upgrade.png',
                        'assets/img/ali_total_tab_products.png',
                      ][_blueTab],
                      fit: BoxFit.fill,
                    )
                  : _blueProfitTab(context, u),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueProfitTab(BuildContext context, double u) {
    double d(double v) => v * u;
    return Container(
      color: const Color(0xFFF4F8FF),
      child: Stack(
        children: [
          Positioned(
            left: d(32),
            top: d(44),
            child: Text(_hidden ? '8月理财收益 **** 元' : '8月理财收益 +333.33 元',
                style: _ts(d(44), const Color(0xFF0F2F66),
                    w: FontWeight.w700,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(32),
            top: d(134),
            child: Text(
                _hidden
                    ? '本年收益率 ****，跑赢****的财友'
                    : '本年收益率 +3.33%，跑赢88.66%的财友',
                style: _ts(d(32), _grey, height: 1.0)),
          ),
          Positioned(
            left: d(32),
            bottom: d(42),
            child: Text('收益每日更新，数据仅供参考',
                style: _ts(d(30), _grey, height: 1.0)),
          ),
          Positioned(
            right: d(40),
            bottom: d(50),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Container(
                width: d(168),
                height: d(76),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(d(38)),
                ),
                child: Text('去看看',
                    style: _ts(d(36), Colors.white,
                        w: FontWeight.w700, height: 1.0)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blueAssetCard(BuildContext context, double u) {
    double d(double v) => v * u;
    final h = _blueAssetOpen ? 761.0 : 575.0;
    VoidCallback tapAmount(String name, ValueChanged<int> onSure) => () =>
        _showAmountDialog(context,
            title: '自定义$name',
            subtitle: '长按金额可隐藏，修改后自动更新收益',
            onSure: onSure);
    Widget cell(String label, int valueFen, VoidCallback onTap) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: _ts(d(36), _grey, height: 1.0)),
            SizedBox(height: d(35)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              onLongPress: _toggleHidden,
              child: Text(_money(valueFen),
                  style: _ts(d(44), _ink,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ],
        );
    return Container(
      height: d(h),
      margin: EdgeInsets.symmetric(horizontal: d(24)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: d(36),
            top: d(44),
            child: SecureImage.asset(_ta('licaizc.png'),
                width: d(60), height: d(60), fit: BoxFit.contain),
          ),
          Positioned(
            left: d(120),
            top: d(48),
            child: Text('理财资产',
                style: _ts(d(46), _ink,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
              left: d(37),
              top: d(189),
              child: cell('余额', _s.blackBalance, tapAmount(
                  '余额', (fen) => _saveParts(balance: fen)))),
          Positioned(
              left: d(356),
              top: d(189),
              child: cell('余额宝', _s.blackYueBao, tapAmount(
                  '余额宝', (fen) => _saveParts(yueBao: fen)))),
          Positioned(
            right: d(42),
            top: d(224),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义余额宝收益',
                  subtitle: '支持中文和负数输入，如: 好几个亿',
                  initial: _plain(_s.blackYueBaoEarn),
                  onSure: (fen) => _saveParts(yueBaoEarn: fen)),
              onLongPress: _toggleHidden,
              child: Text(_moneySigned(_s.blackYueBaoEarn),
                  style: _ts(d(36), _grey,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ),
          Positioned(
              left: d(37),
              top: d(375),
              child: cell('定期', _s.blackDingQi, tapAmount(
                  '定期', (fen) => _saveParts(dingQi: fen)))),
          Positioned(
              left: d(356),
              top: d(375),
              child: cell('基金', _s.blackFund,
                  tapAmount('基金', (fen) => _saveParts(fund: fen)))),
          if (_blueAssetOpen) ...[
            Positioned(
                left: d(37),
                top: d(561),
                child: cell('黄金', _s.blackGold,
                    tapAmount('黄金', (fen) => _saveParts(gold: fen)))),
            Positioned(
                left: d(356),
                top: d(561),
                child: cell('帮你投', _s.blackBangNiTou,
                    tapAmount('帮你投', (fen) => _saveParts(bangNiTou: fen)))),
          ],
          Positioned(
            left: 0,
            right: 0,
            bottom: d(8),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _blueAssetOpen = !_blueAssetOpen),
              child: Center(
                child: Transform.rotate(
                  angle: _blueAssetOpen ? 0 : 3.1415926,
                  child: SecureImage.asset(_ta('arrow.jpg'),
                      width: d(40), height: d(40), fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _protectionCard(BuildContext context, double u) {
    double d(double v) => v * u;
    Widget col(String title, String sub, double left) => Positioned(
          left: d(left),
          top: d(318),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: _ts(d(36), _ink,
                      w: FontWeight.w600,
                      font: 'SourceHanSans',
                      height: 1.0)),
              SizedBox(height: d(24)),
              Text(sub, style: _ts(d(32), const Color(0xFF9AA0A8), height: 1.0)),
            ],
          ),
        );
    return Container(
      height: d(794),
      margin: EdgeInsets.symmetric(horizontal: d(24)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: d(32),
            top: d(42),
            child: SecureImage.asset(_wa('tb-protect.png'),
                width: d(56), height: d(56), fit: BoxFit.contain),
          ),
          Positioned(
            left: d(108),
            top: d(44),
            child: Text('保障资产',
                style: _ts(d(48), _ink,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(36),
            top: d(172),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义保单数量',
                  integer: true,
                  initial: '${_s.blackFamilyNum}',
                  onSure: (v) => _s.setBlackLicai(familyNum: v)),
              onLongPress: _toggleHidden,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_hidden ? '****' : '${_s.blackFamilyNum}',
                      style: _ts(d(72), _ink,
                          w: FontWeight.w500,
                          font: 'AlipayNumber',
                          height: 1.0)),
                  SizedBox(width: d(12)),
                  Padding(
                    padding: EdgeInsets.only(bottom: d(8)),
                    child: Text('份免费保单',
                        style: _ts(d(46), _ink,
                            w: FontWeight.w600,
                            font: 'SourceHanSans',
                            height: 1.0)),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: d(46),
            top: d(176),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Text('›',
                  style: _ts(d(48), const Color(0xFF9AA0A8), height: 1.0)),
            ),
          ),
          col('人身保障 ›', '未保障', 36),
          col('储蓄｜养老 ›', '未保障', 348),
          col('家财车宠 ›', '未保障', 652),
          Positioned(
            left: 0,
            right: 0,
            top: d(486),
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF7F8FA),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    left: d(36),
                    top: d(55),
                    child: Text('签到领取安心豆，兑“好礼”',
                        style: _ts(d(40), _ink,
                            w: FontWeight.w600,
                            font: 'SourceHanSans',
                            height: 1.0)),
                  ),
                  Positioned(
                    left: d(36),
                    top: d(130),
                    child: Text('10份黄金票 ✓ 每月可签3次',
                        style: _ts(d(34), const Color(0xFFD87A28),
                            w: FontWeight.w600, height: 1.0)),
                  ),
                  Positioned(
                    left: d(36),
                    top: d(172),
                    child: Text('可兑换 ✓ 攒豆还可兑换更多好礼',
                        style: _ts(d(32), const Color(0xFF9A9A9A), height: 1.0)),
                  ),
                  Positioned(
                    left: d(36),
                    top: d(232),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '模拟页面'),
                      child: Text('去签到 ›',
                          style: _ts(d(36), _blue,
                              w: FontWeight.w500, height: 1.0)),
                    ),
                  ),
                  Positioned(
                    right: d(26),
                    bottom: d(47),
                    child: SecureImage.asset(_ta('ali_total_piggy.png'),
                        width: d(250), height: d(180), fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _creditCard(BuildContext context, double u) {
    double d(double v) => v * u;
    return Container(
      height: d(478),
      margin: EdgeInsets.symmetric(horizontal: d(24)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(32)),
      ),
      child: Stack(
        children: [
          Positioned(
            left: d(32),
            top: d(42),
            child: Container(
              width: d(56),
              height: d(56),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3D9BFF), Color(0xFF1166F5)],
                ),
              ),
              alignment: Alignment.center,
              child: SizedBox(
                width: d(28),
                height: d(21),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(d(3.5)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: d(5.8),
                      height: d(4),
                      child: Container(color: _blue),
                    ),
                    Positioned(
                      right: d(4),
                      bottom: d(4.5),
                      width: d(7),
                      height: d(3),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _blue,
                          borderRadius: BorderRadius.circular(d(1.2)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: d(108),
            top: d(44),
            child: Text('信用资产',
                style: _ts(d(46), _ink,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(36),
            top: d(176),
            child: Row(
              children: [
                Text('我的可用额度(元)',
                    style: _ts(d(34), _grey, height: 1.0)),
                SizedBox(width: d(8)),
                Icon(Icons.error_outline, size: d(32), color: _grey),
              ],
            ),
          ),
          Positioned(
            left: d(36),
            top: d(250),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAmountDialog(context,
                  title: '自定义可用额度',
                  subtitle: '长按金额可隐藏，修改后自动更新收益',
                  initial: _plain(_creditTotal),
                  onSure: (fen) {
                    final delta = fen - _creditTotal;
                    _s.setBlackLicai(jieBei: _s.blackJieBei + delta);
                  }),
              onLongPress: _toggleHidden,
              child: Text(_money(_creditTotal),
                  style: _ts(d(64), _ink,
                      w: FontWeight.w500,
                      font: 'AlipayNumber',
                      height: 1.0)),
            ),
          ),
          Positioned(
            left: d(506),
            top: d(182),
            child: Text('信用卡 ›',
                style: _ts(d(36), _ink,
                    w: FontWeight.w600,
                    font: 'SourceHanSans',
                    height: 1.0)),
          ),
          Positioned(
            left: d(506),
            top: d(278),
            child: Text('2000免费额度起',
                style: _ts(d(32), _grey, height: 1.0)),
          ),
          Positioned(
            left: d(36),
            top: d(374),
            child: Text('动账金额较大的是转账收款共+1000元',
                style: _ts(d(30), _grey, height: 1.0)),
          ),
        ],
      ),
    );
  }

  Widget _ledgerCard(double u) {
    double d(double v) => v * u;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF3FBFF), Color(0xFFE6F6FF)],
        ),
        borderRadius: BorderRadius.circular(d(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: d(-40),
            bottom: d(40),
            child: Transform.rotate(
              angle: -0.35,
              child: Container(
                width: d(260),
                height: d(260),
                decoration: BoxDecoration(
                  color: const Color(0x334FA8FF),
                  borderRadius: BorderRadius.circular(d(48)),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: d(32), top: d(36)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('资产记账本',
                    style: _ts(d(40), _ink,
                        w: FontWeight.w700,
                        font: 'SourceHanSans',
                        height: 1.0)),
                SizedBox(height: d(42)),
                Text('多渠道资产汇总查看',
                    style: _ts(d(34), _ink,
                        w: FontWeight.w600,
                        font: 'SourceHanSans',
                        height: 1.3)),
                Text('全资产涨跌一目了然',
                    style: _ts(d(34), _ink,
                        w: FontWeight.w600,
                        font: 'SourceHanSans',
                        height: 1.3)),
                SizedBox(height: d(34)),
                Text('快速截图导入', style: _ts(d(32), _grey, height: 1.6)),
                Text('个性化资产归类', style: _ts(d(32), _grey, height: 1.6)),
              ],
            ),
          ),
          Positioned(
            left: d(28),
            bottom: d(44),
            child: Container(
              height: d(68),
              padding: EdgeInsets.symmetric(horizontal: d(26)),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFD8EBFF),
                borderRadius: BorderRadius.circular(d(34)),
              ),
              child: Text('开始记账 ›',
                  style: _ts(d(34), _blue,
                      w: FontWeight.w600, height: 1.0)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _certCard(double u) {
    double d(double v) => v * u;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7FCFF), Color(0xFFEDF7FF)],
        ),
        borderRadius: BorderRadius.circular(d(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: d(-30),
            top: d(-20),
            child: Container(
              width: d(160),
              height: d(160),
              decoration: BoxDecoration(
                color: const Color(0x224FA8FF),
                borderRadius: BorderRadius.circular(d(40)),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: d(32), top: d(36)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('资产证明',
                    style: _ts(d(40), _ink,
                        w: FontWeight.w700,
                        font: 'SourceHanSans',
                        height: 1.0)),
                SizedBox(height: d(38)),
                Text('超过1.4亿人正在体验',
                    style: _ts(d(34), _ink,
                        w: FontWeight.w600,
                        font: 'SourceHanSans',
                        height: 1.0)),
                SizedBox(height: d(34)),
                Container(
                  height: d(68),
                  padding: EdgeInsets.symmetric(horizontal: d(26)),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F1FF),
                    borderRadius: BorderRadius.circular(d(34)),
                  ),
                  child: Text('提供证明 ›',
                      style: _ts(d(34), _blue,
                          w: FontWeight.w600, height: 1.0)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EyePainter extends CustomPainter {
  final Color color;
  const _EyePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.112
      ..strokeJoin = StrokeJoin.round;
    final s = w * 0.112;
    final left = Offset(s / 2, cy);
    final right = Offset(w - s / 2, cy);
    final c = w * 0.38;
    final path = Path()
      ..moveTo(left.dx, left.dy)
      ..cubicTo(w * 0.28, cy - c, w * 0.72, cy - c, right.dx, right.dy)
      ..cubicTo(w * 0.72, cy + c, w * 0.28, cy + c, left.dx, left.dy)
      ..close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(w / 2, cy), w * 0.146, paint);
  }

  @override
  bool shouldRepaint(covariant _EyePainter old) => old.color != color;
}

class _EyeSlashPainter extends CustomPainter {
  final Color color;
  const _EyeSlashPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.095
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.13, size.height * 0.12),
      Offset(size.width * 0.87, size.height * 0.88),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _EyeSlashPainter old) => old.color != color;
}

class _BackPainter extends CustomPainter {
  final Color color;
  const _BackPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(size.width * 0.82, size.height * 0.04)
      ..lineTo(size.width * 0.2, size.height * 0.5)
      ..lineTo(size.width * 0.82, size.height * 0.96);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BackPainter old) => old.color != color;
}

class _WreathPainter extends CustomPainter {
  final Color color;
  final double leafW;
  const _WreathPainter(this.color, this.leafW);

  @override
  void paint(Canvas canvas, Size size) {
    final pts = <List<double>>[
      [0.205, 0.86, 0.62],
      [0.162, 0.752, 0.48],
      [0.13, 0.638, 0.34],
      [0.105, 0.52, 0.2],
      [0.092, 0.4, 0.06],
      [0.09, 0.278, -0.1],
      [0.102, 0.155, -0.28],
    ];
    for (final side in [false, true]) {
      for (var i = 0; i < pts.length; i++) {
        final e = pts[i];
        final x = side ? size.width - e[0] * size.width : e[0] * size.width;
        final y = e[1] * size.height;
        final ang = side ? -e[2] : e[2];
        final c = Color.lerp(color, const Color(0xFFFCE4E9), i / 8)!;
        final p = Paint()..color = c;
        final lw = leafW * (i == pts.length - 1 ? 0.78 : (i == 0 ? 0.9 : 1.0));
        final lh = leafW * 2.15;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(ang);
        canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: lw, height: lh), p);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WreathPainter old) =>
      old.color != color || old.leafW != leafW;
}

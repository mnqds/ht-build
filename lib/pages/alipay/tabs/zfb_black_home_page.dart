import 'dart:async';
import 'dart:io' show File;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/zfb_theme_store.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../zfb_black_service_msg_page.dart';
import '../zfb_cainiao_page.dart';
import '../zfb_chuxing_page.dart';
import '../zfb_kabao_page.dart';
import '../zfb_pay_code_page.dart';
import '../zfb_scan_page.dart';
import '../zfb_scale.dart';
import '../zfb_shouji_chongzhi_page.dart';
import '../zfb_shenghuo_jf_page.dart';
import '../zfb_yibao_page.dart';
import '../zfb_gengduo_page.dart';
import '../zfb_merchant_transfer_page.dart';
import '../zfb_credit_loan_page.dart';
import '../zfb_mobile_hall_page.dart';
import '../zfb_credit_card_page.dart';
import '../zfb_font_size_page.dart';
import '../zfb_merchant_transfer_page.dart';
import 'zfb_black_messages_page.dart' show pushZfbBlackAddFriendPage;
import 'zfb_black_licai_page.dart' show showZfbBlackLevelMenu;
import '../../../res/secure_assets.dart';

/// 新版星图小支首页。所有位置均以原版 1206px 截图实测值换算。
class ZfbBlackHomePage extends StatefulWidget {
  const ZfbBlackHomePage({super.key});

  @override
  State<ZfbBlackHomePage> createState() => _ZfbBlackHomePageState();
}

class _ZfbBlackHomePageState extends State<ZfbBlackHomePage>
    with SingleTickerProviderStateMixin {
  static const _rotatingHints = ['水电缴费', '信用卡还款', '手机充值'];

  final _store = ZfbThemeStore.instance;
  Timer? _hintTimer;
  late final AnimationController _hintController;
  int _hintIndex = 0;
  int _nextHintIndex = 1;
  String _fontSizeLabel = '标准';
  bool _blurInBg = false;
  bool _payLimitOn = false;
  String? _customBgPath;
  final List<String> _searchHistory = [];
  final List<(String, String)> _autoReplyRules = [];
  bool _plusOpen = false;

  @override
  void initState() {
    super.initState();
    _hintIndex = _rotatingHints.indexOf(_store.blackSearchText);
    if (_hintIndex < 0) _hintIndex = 0;
    _nextHintIndex = (_hintIndex + 1) % _rotatingHints.length;
    _hintController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _hintTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (!mounted ||
          !_rotatingHints.contains(_store.blackSearchText) ||
          _hintController.isAnimating) {
        return;
      }
      setState(() {
        _nextHintIndex = (_hintIndex + 1) % _rotatingHints.length;
      });
      _hintController.forward(from: 0).then((_) {
        if (!mounted) return;
        setState(() {
          _hintIndex = _nextHintIndex;
          _hintController.value = 0;
        });
      });
    });
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _hintController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final u = width / 1206;
    final statusTop = MediaQuery.paddingOf(context).top;
    final headerHeight = statusTop + 125 * u;

    return DefaultTextStyle(
      // 原版字体渲染会在文字下方出现黄色双下划线，这里统一关闭
      style: const TextStyle(
        fontFamily: 'SourceHanSans',
        decoration: TextDecoration.none,
        decorationColor: Colors.transparent,
      ),
      child: AnnotatedRegion(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: ListenableBuilder(
          listenable: Listenable.merge([_store, ZfbFontScale.scale]),
          builder: (context, _) {
            final scaled = MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(ZfbFontScale.scale.value));
            return MediaQuery(
              data: scaled,
              child: Container(
              color: const Color(0xFFFAFAFA),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: statusTop + 446 * u,
                    child: _customBgPath == null
                        ? CustomPaint(
                            painter: _NavyHeaderPainter(actionTop: headerHeight),
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(_customBgPath!),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox(),
                              ),
                              Container(color: const Color(0x55000000)),
                            ],
                          ),
                  ),
                  Positioned(
                    top: headerHeight,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.zero,
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          _mainActions(u),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFAFA),
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(59 * u)),
                            ),
                            child: Column(
                              children: [
                                _appsAndCommon(u),
                                _recentMessages(u),
                                if (!_store.blackPureMode) _recommend(width),
                                SizedBox(height: 190 * u),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: headerHeight,
                    child: _fixedHeader(u, statusTop),
                  ),
                ],
              ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _fixedHeader(double u, double statusTop) {
    return Stack(
      children: [
        Positioned(
          left: 38 * u,
          top: statusTop + 9 * u,
          width: 147 * u,
          height: 107 * u,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _editAddress,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 61 * u,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          _store.blackAddress,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 43 * u,
                            height: 1.1,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans',
                          ),
                        ),
                      ),
                      SizedBox(width: 10 * u),
                      Padding(
                        padding: EdgeInsets.only(top: 8 * u),
                        child: SvgPicture.asset(
                          RImg.xingtuAliCityDown,
                          bundle: SecureAssets.bundle,
                          width: 24 * u,
                          height: 16 * u,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_store.blackWeather} ${_store.blackTemp}°C',
                  style: TextStyle(
                    fontSize: 29 * u,
                    height: 1.25,
                    color: const Color(0xFFD5DBE9),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 185 * u,
          top: statusTop + 18 * u,
          width: 884 * u,
          height: 90 * u,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showHomeSearch,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(45 * u),
              ),
              child: Row(
                children: [
                  SizedBox(width: 43 * u),
                  Icon(Icons.search,
                      size: 49 * u, color: const Color(0xFF777777)),
                  SizedBox(width: 32 * u),
                  Expanded(child: _searchHint(u)),
                  Container(
                      width: 2 * u,
                      height: 48 * u,
                      color: const Color(0xFFDDDDDD)),
                  SizedBox(width: 30 * u),
                  Text(
                    '搜索',
                    style: TextStyle(
                      fontSize: 43 * u,
                      color: const Color(0xFF222222),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  SizedBox(width: 37 * u),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          // 圆形「+」：对标原版，圆环外径 62、圆心 x=1137.5（搜索框右缘1069与屏右1206中点）
          left: 1106 * u,
          top: statusTop,
          width: 63 * u,
          height: 125 * u,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showPlusMenu,
            child: Center(
              child: Transform.rotate(
                angle: _plusOpen ? math.pi / 4 : 0,
                child: SecureImage.asset(
                  RImg.iconAlipayHomeBlackAddBg,
                  width: 63 * u,
                  height: 63 * u,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchHint(double u) {
    final textStyle = TextStyle(
      fontSize: 43 * u,
      color: const Color(0xFF333333),
      fontFamily: 'SourceHanSans',
    );
    if (!_rotatingHints.contains(_store.blackSearchText)) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          _store.blackSearchText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle,
        ),
      );
    }
    return SizedBox(
      height: 90 * u,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _hintController,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_hintController.value);
            return Stack(
              children: [
                Positioned.fill(
                  child: FractionalTranslation(
                    translation: Offset(0, -t),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(_rotatingHints[_hintIndex], style: textStyle),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: FractionalTranslation(
                    translation: Offset(0, 1 - t),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(_rotatingHints[_nextHintIndex],
                          style: textStyle),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _mainActions(double u) {
    const items = [
      (RImg.xingtuAliHomeSaoyisao, '扫一扫'),
      (RImg.xingtuAliHomeShoufukuan, '收付款'),
      (RImg.xingtuAliHomeChuxing, '出行'),
      (RImg.xingtuAliHomeKabao, '卡包'),
    ];
    return SizedBox(
      height: 262 * u,
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openApp(item.$2),
                child: Column(
                  children: [
                    SizedBox(height: 30 * u),
                    SizedBox(
                      width: 140 * u,
                      height: 140 * u,
                      child: Center(
                        child: Transform.translate(
                          offset: Offset(0, -1 * u),
                          child: SecureImage.asset(
                            item.$1,
                            width: 116 * u,
                            height: 116 * u,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: Offset(0, 2 * u),
                      child: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 44 * u,
                          height: 1.25,
                          color: const Color(0xFFE2E2E2),
                          fontFamily: 'SourceHanSans',
                        ),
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

  Widget _appsAndCommon(double u) {
    // 原版实测（1080px）：网格 x[32..1048] y[453..864]，格子 203.2x205.5；
    // 常用白卡 x[33..1046] y[902..1251]，格子 190x165；图标 ink 90 / 常用 86
    const apps = [
      (RImg.XingtuAliGridJiebei, '借呗'),
      (RImg.XingtuAliGridShenghuojf, '生活缴费'),
      (RImg.XingtuAliGridShoujiyyt, '手机营业厅'),
      (RImg.XingtuAliGridXinyongka, '我的信用卡'),
      (RImg.XingtuAliGridSenlin, '蚂蚁森林'),
      (RImg.XingtuAliGridMiaosha, '天天秒杀'),
      (RImg.XingtuAliGridZhuanzhang, '转账'),
      (RImg.XingtuAliGridCainiao, '菜鸟'),
      (RImg.XingtuAliGridBaba, '芭芭农场'),
      (RImg.XingtuAliGridGengduo, '更多'),
    ];
    const commons = [
      (RImg.XingtuAliGridMayibao, '蚂蚁保'),
      (RImg.XingtuAliMoreLicai, '理财直播'),
      (RImg.XingtuAliGridHuangjin, '黄金'),
      (RImg.XingtuAliGridTaobaosg, '淘宝闪购'),
      (RImg.XingtuAliMoreJindou, '金豆夺宝'),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 39 * u),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 36 * u),
          child: Column(
            children: [
              _appRow(apps.sublist(0, 5), u),
              _appRow(apps.sublist(5), u),
            ],
          ),
        ),
        SizedBox(height: 42 * u),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 37 * u),
          child: Container(
            padding: EdgeInsets.only(top: 36 * u, bottom: 56 * u),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(31 * u),
            ),
            child: Column(
              children: [
                // 「常用」胶囊 + 「全部 ›」
                SizedBox(
                  height: 59 * u,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 36 * u),
                    child: Row(
                      children: [
                        Container(
                          width: 105 * u,
                          height: 59 * u,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD9EAFD),
                            borderRadius: BorderRadius.circular(11 * u),
                          ),
                          child: Text(
                            '常用',
                            style: TextStyle(
                              fontSize: 32 * u,
                              height: 1,
                              color: const Color(0xFF4E8FD0),
                              fontFamily: 'SourceHanSans',
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {},
                          child: Row(
                            children: [
                              Text(
                                '全部',
                                style: TextStyle(
                                  fontSize: 36 * u,
                                  height: 1.2,
                                  color: const Color(0xFF888888),
                                  fontFamily: 'SourceHanSans',
                                ),
                              ),
                              SizedBox(width: 5 * u),
                              Icon(Icons.chevron_right,
                                  size: 26 * u,
                                  color: const Color(0xFF999999)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 56 * u),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 36 * u),
                  child: _appRow(commons, u, common: true),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 应用/常用图标点击：已探测出原版有子页面的入口先接上菜鸟页
  void _openApp(String label) {
    switch (label) {
      case '扫一扫':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbScanPage()));
        break;
      case '收付款':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbPayCodePage()));
        break;
      case '我的快递':
      case '菜鸟':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbCainiaoPage()));
        break;
      case '出行':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbChuxingPage()));
        break;
      case '卡包':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbKabaoPage()));
        break;
      case '手机充值':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbShoujiChongzhiPage()));
        break;
      case '生活缴费':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbShenghuoJfPage()));
        break;
      case '医保':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbYibaoPage()));
        break;
      case '更多':
      case '全部':
      case '淘宝闪购':
      case '金豆夺宝':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbGengduoPage()));
        break;
      case '转账':
        Navigator.of(context).push(
            AppPageRoute(builder: (_) => const ZfbMerchantTransferPage()));
        break;
      case '借呗':
        Navigator.of(context).push(
            AppPageRoute(builder: (_) => const ZfbCreditLoanPage()));
        break;
      case '手机营业厅':
        Navigator.of(context).push(
            AppPageRoute(builder: (_) => const ZfbMobileHallPage()));
        break;
      case '我的信用卡':
        Navigator.of(context).push(
            AppPageRoute(builder: (_) => const ZfbCreditCardPage()));
        break;
      default:
        break;
    }
  }

  /// 应用/常用格子：原版网格 203.2x205.5（图标 ink 90、标签 32u #555），
  /// 常用行 190x165（图标 ink 86）
  Widget _appRow(List<(String, String)> items, double u,
      {bool common = false}) {
    return SizedBox(
      height: (common ? 184 : 229) * u,
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openApp(item.$2),
                child: Padding(
                  padding: EdgeInsets.only(top: (common ? 0 : 26) * u),
                  child: Column(
                    mainAxisAlignment: common
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      // 原版 144px 素材 ink 占 126px，绘制盒 115u/112u → ink 90/86
                      SizedBox(
                        width: (common ? 104 : 108) * u,
                        height: (common ? 104 : 108) * u,
                        child: OverflowBox(
                          maxWidth: (common ? 112 : 115) * u,
                          maxHeight: (common ? 112 : 115) * u,
                          child: SecureImage.asset(
                            item.$1,
                            width: (common ? 112 : 115) * u,
                            height: (common ? 112 : 115) * u,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                      SizedBox(height: (common ? 38 : 34) * u),
                      Text(
                        item.$2,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34 * u,
                          height: 1.2,
                          color: const Color(0xFF555555),
                          fontFamily: 'SourceHanSans',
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

  /// 原版正文用 Source Han Sans Bold，工程只有 Regular/Medium，
  /// 用 4 向 0.5px 同色投影补足笔画厚度（原版竖干 4~5px，Medium 只有 3~4px）
  List<Shadow> _boldInk(Color c) => [
        Shadow(color: c, offset: const Offset(0.5, 0)),
        Shadow(color: c, offset: const Offset(-0.5, 0)),
        Shadow(color: c, offset: const Offset(0, 0.5)),
        Shadow(color: c, offset: const Offset(0, -0.5)),
      ];

  /// 最近消息：数值按原版 1080px 截图实测（1du ≈ 0.8955px）
  /// 卡片 x[22..1058] y[1305..1626]，圆角 28px，内边距左右 31px
  Widget _recentMessages(double u) {
    final count = _store.blackRecentCount.trim();
    void openMessages() => Navigator.of(context).push(
          ZfbSlideRoute(builder: (_) => const ZfbBlackServiceMsgPage()),
        );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: _editRecentMessages,
      child: Container(
        margin: EdgeInsets.fromLTRB(24 * u, 60 * u, 24 * u, 0),
        padding: EdgeInsets.only(
          top: 33 * u,
          bottom: 38 * u,
          left: 35 * u,
          right: 35 * u,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(31 * u),
        ),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部：文字 ink 高 39px，字距 40.5px
          SizedBox(
            height: 54 * u,
            child: Row(
              children: [
                Text(
                  '最近消息',
                  style: TextStyle(
                    fontSize: 41 * u,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF333333),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
                const Spacer(),
                if (count.isNotEmpty) ...[
                  Text(
                    '$count条新消息',
                    style: TextStyle(
                      fontSize: 41 * u,
                      height: 1.2,
                      color: const Color(0xFF999999),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  SizedBox(width: 11 * u),
                  Container(
                    width: 13 * u,
                    height: 13 * u,
                    decoration: const BoxDecoration(
                        color: Color(0xFFFA3A3A), shape: BoxShape.circle),
                  ),
                  SizedBox(width: 13 * u),
                ],
                // 原版箭头 ink 12x22px，线宽 2.5px，颜色 #CCCCCC，右缘距卡片 31px
                Transform.translate(
                  offset: Offset(0, -4 * u),
                  child: _MsgChevron(u: u),
                ),
              ],
            ),
          ),
          SizedBox(height: 32 * u),
          // 第一行：图标 32px 圆点在 40px 槽位内居中，行高 115du
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: openMessages,
            child: SizedBox(
              height: 115 * u,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44 * u,
                    height: 54 * u,
                    child: OverflowBox(
                      maxWidth: 60 * u,
                      maxHeight: 60 * u,
                      child: SecureImage.asset(RImg.xingtuAliMsgZhima,
                          width: 45 * u, height: 45 * u),
                    ),
                  ),
                  SizedBox(width: 24 * u),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _store.blackRecentName,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                            fontSize: 43 * u,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF222222),
                            fontFamily: 'SourceHanSans',
                          ),
                        ),
                        SizedBox(height: 7 * u),
                        Text(
                          _store.blackRecentSummary,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                            fontSize: 44 * u,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF333333),
                            fontFamily: 'SourceHanSans',
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 32 * u),
                  // 时间与第二行文字行盒对齐（61du 处起）
                  Padding(
                    padding: EdgeInsets.only(top: 61 * u),
                    child: Text(
                      _store.blackRecentTime,
                      style: TextStyle(
                        fontSize: 34 * u,
                        height: 1.2,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFAAAAAA),
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 35 * u),
          // 第二行：1条常看 | 需关注
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: openMessages,
            child: SizedBox(
              height: 54 * u,
              child: Row(
                children: [
                  SizedBox(
                    width: 44 * u,
                    child: OverflowBox(
                      maxWidth: 60 * u,
                      maxHeight: 60 * u,
                      child: SecureImage.asset(RImg.xingtuAliMsgChangkan,
                          width: 45 * u, height: 45 * u),
                    ),
                  ),
                  SizedBox(width: 24 * u),
                  Text(
                    _store.blackRecentSecondText,
                    style: TextStyle(
                      fontSize: 44 * u,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF333333),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  if (_store.blackRecentSecondLabel.isNotEmpty) ...[
                    Container(
                      width: 2.2 * u,
                      height: 33 * u,
                      margin: EdgeInsets.symmetric(horizontal: 26 * u),
                      color: const Color(0xFF333333),
                    ),
                    Text(
                      _store.blackRecentSecondLabel,
                      style: TextStyle(
                        fontSize: 44 * u,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF333333),
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _recommend(double width) {
    return Padding(
      padding: EdgeInsets.only(top: 39 * width / 1206),
      child: Column(
        children: [
          SecureImage.asset(RImg.xingtuAliRecommendTabs,
              width: width, fit: BoxFit.fitWidth),
          SecureImage.asset(RImg.xingtuAliRecommendDefault,
              width: width, fit: BoxFit.fitWidth),
        ],
      ),
    );
  }

  Future<void> _showPlusMenu() async {
    if (_plusOpen) return;
    setState(() => _plusOpen = true);
    final selected = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (dialogContext, _, __) {
        final u = MediaQuery.sizeOf(dialogContext).width / 1206;
        final statusTop = MediaQuery.paddingOf(dialogContext).top;
        return Stack(
          children: [
            Positioned(
              right: 23 * u,
              top: statusTop + 128 * u,
              child: Material(
                color: const Color(0xD1000000),
                borderRadius: BorderRadius.circular(16 * u),
                child: SizedBox(
                  width: 395 * u,
                  height: 755 * u,
                  child: Column(
                    children: [
                      _plusItem(u, Icons.qr_code_scanner, '扫一扫'),
                      _plusItem(u, Icons.currency_yuan, '收款'),
                      _plusItem(u, Icons.person_add_alt_1_outlined, '添加朋友'),
                      _plusItem(u, Icons.access_time, '历史记录'),
                      _plusItem(u, Icons.settings_outlined, '小支设置'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      transitionBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    );
    if (!mounted) return;
    setState(() => _plusOpen = false);
    if (selected == null) return;
    switch (selected) {
      case '扫一扫':
        _openApp('扫一扫');
      case '收款':
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbPayCodePage()));
      case '添加朋友':
        pushZfbBlackAddFriendPage(context);
      case '历史记录':
        _showHistorySheet();
      case '小支设置':
        _showSettings();
    }
  }

  Widget _plusItem(double u, IconData icon, String label) {
    final Widget iconWidget;
    if (icon == Icons.qr_code_scanner) {
      iconWidget = SizedBox(
        width: 68 * u,
        height: 68 * u,
        child: Center(
          child: SecureImage.asset(
            RImg.xingtuAliHomeSaoyisao,
            width: 96 * u,
            height: 96 * u,
            color: Colors.white,
          ),
        ),
      );
    } else if (icon == Icons.currency_yuan) {
      iconWidget = SizedBox(
        width: 68 * u,
        height: 68 * u,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 72 * u,
              height: 72 * u,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 6 * u),
              ),
            ),
            Icon(Icons.currency_yuan, size: 48 * u, color: Colors.white),
          ],
        ),
      );
    } else {
      iconWidget = Icon(icon, size: 68 * u, color: Colors.white);
    }
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(label),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 44 * u),
          child: Row(
            children: [
              iconWidget,
              SizedBox(width: 29 * u),
              Text(
                label,
                style: TextStyle(
                  fontSize: 44 * u,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSettings() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x80000000),
      builder: (sheetContext) {
        final u = MediaQuery.sizeOf(sheetContext).width / 1206;
        return Material(
          color: const Color(0xFFF5F5F5),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      _settingRow(u, '返回主页', '调节字体大小'),
                      _settingRow(u, '修改财富黑卡等级', '替换首页相册背景图'),
                      _settingRow(u, '聊天关键词自动回复', '开启后台显示内容模糊'),
                      _settingRow(
                        u,
                        _store.blackPureMode ? '关闭首页纯净模式' : '开启首页纯净模式',
                        '修改搜索框文字',
                      ),
                      _settingRow(u, '修改最近消息', '修改首页角标'),
                      _settingRow(u, '开启支付功能限制弹窗', '备份/恢复数据', rightBlue: true),
                      _settingAction(u, '不懂操作？联系客服', blue: true, height: 174),
                    ],
                  ),
                ),
                SizedBox(height: 20 * u),
                _settingAction(u, '取消', height: 170),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || action == null || action == '取消') return;
    switch (action) {
      case '返回主页':
        Navigator.of(context).popUntil((r) => r.isFirst);
      case '调节字体大小':
        await Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbFontSizePage()));
      case '修改财富黑卡等级':
        await showZfbBlackLevelMenu(context);
      case '替换首页相册背景图':
        await _pickHomeBg();
      case '聊天关键词自动回复':
        await _showAutoReplySheet();
      case '开启后台显示内容模糊':
        setState(() => _blurInBg = !_blurInBg);
        showAppToast(context, _blurInBg ? '已开启后台显示内容模糊' : '已关闭后台显示内容模糊');
      case '开启支付功能限制弹窗':
        setState(() => _payLimitOn = !_payLimitOn);
        await _showPayLimitDialog();
      case '开启首页纯净模式':
      case '关闭首页纯净模式':
        _store.setBlackHome(pureMode: !_store.blackPureMode);
      case '修改搜索框文字':
        await _editSearchText();
      case '修改最近消息':
        await _editRecentMessages();
      case '修改首页角标':
        await _editHomeBadges();
      case '备份/恢复数据':
        await _showBackupSheet();
      case '不懂操作？联系客服':
        await _showServiceDialog();
    }
  }

  // ------------------------------------------------------------ 设置子功能
  Future<void> _showFontSizeSheet() async {
    final options = ['小', '标准', '大', '特大'];
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        void pop(String v) => Navigator.of(ctx).pop(v);
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u)),
          ),
          padding: EdgeInsets.only(bottom: 26 * u),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 36 * u),
              Text('调节字体大小',
                  style: TextStyle(
                      fontSize: 34 * u, color: const Color(0xFF999999))),
              SizedBox(height: 18 * u),
              for (final o in options)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => pop(o),
                  child: SizedBox(
                    height: 118 * u,
                    child: Center(
                      child: Text(
                        o,
                        style: TextStyle(
                          fontSize: 44 * u,
                          fontWeight: o == _fontSizeLabel
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: o == _fontSizeLabel
                              ? const Color(0xFF1677FF)
                              : const Color(0xFF222222),
                          fontFamily: 'SourceHanSans',
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(height: 14 * u),
              Container(height: 12 * u, color: const Color(0xFFF5F5F5)),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => pop('取消'),
                child: SizedBox(
                  height: 116 * u,
                  child: Center(
                    child: Text('取消',
                        style: TextStyle(
                            fontSize: 44 * u,
                            color: const Color(0xFF222222),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || picked == null || picked == '取消') return;
    setState(() => _fontSizeLabel = picked);
    showAppToast(context, '字体大小已设置为$picked');
  }

  Future<void> _pickHomeBg() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        void pop(String v) => Navigator.of(ctx).pop(v);
        Widget row(String label, VoidCallback onTap) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SizedBox(
                height: 130 * u,
                child: Center(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 44 * u,
                          color: const Color(0xFF222222),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            );
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u)),
          ),
          padding: EdgeInsets.only(bottom: 26 * u),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 30 * u),
              Text('替换首页相册背景图',
                  style: TextStyle(
                      fontSize: 34 * u, color: const Color(0xFF999999))),
              row('从相册选择', () => pop('pick')),
              Container(height: 1, color: const Color(0xFFF0F0F0)),
              row('恢复默认背景', () => pop('reset')),
              SizedBox(height: 14 * u),
              Container(height: 12 * u, color: const Color(0xFFF5F5F5)),
              row('取消', () => pop('cancel')),
            ],
          ),
        );
      },
    );
    if (!mounted || source == null || source == 'cancel') return;
    if (source == 'reset') {
      setState(() => _customBgPath = null);
      showAppToast(context, '已恢复默认背景');
      return;
    }
    try {
      final f = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (f == null || !mounted) return;
      setState(() => _customBgPath = f.path);
      showAppToast(context, '首页背景图已替换');
    } catch (_) {
      if (mounted) showAppToast(context, '无法访问相册');
    }
  }

  Future<void> _showAutoReplySheet() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        void pop(String v) => Navigator.of(ctx).pop(v);
        return Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.72),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u)),
          ),
          padding: EdgeInsets.only(bottom: 26 * u),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 34 * u),
                Text('聊天关键词自动回复',
                    style: TextStyle(
                        fontSize: 34 * u, color: const Color(0xFF999999))),
                SizedBox(height: 12 * u),
                if (_autoReplyRules.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 32 * u),
                    child: Text('暂无自动回复规则',
                        style: TextStyle(
                            fontSize: 40 * u,
                            color: const Color(0xFFAAAAAA),
                            fontFamily: 'SourceHanSans')),
                  )
                else
                  for (final r in _autoReplyRules)
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 56 * u, vertical: 20 * u),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('关键词：${r.$1}',
                                    style: TextStyle(
                                        fontSize: 40 * u,
                                        color: const Color(0xFF222222),
                                        fontFamily: 'SourceHanSans')),
                                SizedBox(height: 8 * u),
                                Text('回复：${r.$2}',
                                    style: TextStyle(
                                        fontSize: 38 * u,
                                        color: const Color(0xFF777777),
                                        fontFamily: 'SourceHanSans')),
                              ],
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => pop('del:${r.$1}'),
                            child: Padding(
                              padding: EdgeInsets.all(12 * u),
                              child: Text('删除',
                                  style: TextStyle(
                                      fontSize: 38 * u,
                                      color: const Color(0xFFFF3B30),
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ),
                        ],
                      ),
                    ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => pop('add'),
                  child: SizedBox(
                    height: 120 * u,
                    child: Center(
                      child: Text('添加自动回复规则',
                          style: TextStyle(
                              fontSize: 44 * u,
                              color: const Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
                SizedBox(height: 14 * u),
                Container(height: 12 * u, color: const Color(0xFFF5F5F5)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => pop('cancel'),
                  child: SizedBox(
                    height: 116 * u,
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 44 * u,
                              color: const Color(0xFF222222),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || action == null || action == 'cancel') return;
    if (action == 'add') {
      await _showMultiEdit(
        title: '添加自动回复规则',
        fields: const [
          _EditField('关键词', '', hint: '例如 在吗'),
          _EditField('自动回复内容', '', hint: '例如 在的，稍后回复你'),
        ],
        onConfirm: (values) {
          final kw = values[0].trim();
          final reply = values[1].trim();
          if (kw.isEmpty || reply.isEmpty) {
            showAppToast(context, '关键词和回复内容不能为空');
            return;
          }
          setState(() => _autoReplyRules.add((kw, reply)));
          showAppToast(context, '已添加自动回复规则');
        },
      );
    } else if (action.startsWith('del:')) {
      final kw = action.substring(4);
      setState(() => _autoReplyRules.removeWhere((e) => e.$1 == kw));
      showAppToast(context, '已删除规则');
    }
  }

  Future<void> _showPayLimitDialog() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28 * u)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 52 * u),
              Text('支付功能限制${_payLimitOn ? '已开启' : '已关闭'}',
                  style: TextStyle(
                      fontSize: 46 * u,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF111111),
                      fontFamily: 'SourceHanSans')),
              SizedBox(height: 30 * u),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 52 * u),
                child: Text(
                  _payLimitOn
                      ? '开启后，向他人付款前将弹出提示确认，防止误操作。'
                      : '已关闭支付限制提示。',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 38 * u,
                      height: 1.5,
                      color: const Color(0xFF666666),
                      fontFamily: 'SourceHanSans'),
                ),
              ),
              SizedBox(height: 44 * u),
              Container(height: 1, color: const Color(0xFFEEEEEE)),
              SizedBox(
                height: 120 * u,
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(ctx).pop(true),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 60 * u),
                      child: Text('知道了',
                          style: TextStyle(
                              fontSize: 44 * u,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (ok == true && mounted) {
      showAppToast(context, _payLimitOn ? '已开启支付功能限制弹窗' : '已关闭支付功能限制弹窗');
    }
  }

  Future<void> _showBackupSheet() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        void pop(String v) => Navigator.of(ctx).pop(v);
        Widget row(String label, VoidCallback onTap) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: SizedBox(
                height: 130 * u,
                child: Center(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: 44 * u,
                          color: const Color(0xFF222222),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            );
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u)),
          ),
          padding: EdgeInsets.only(bottom: 26 * u),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 30 * u),
              Text('备份/恢复数据',
                  style: TextStyle(
                      fontSize: 34 * u, color: const Color(0xFF999999))),
              row('备份数据', () => pop('backup')),
              Container(height: 1, color: const Color(0xFFF0F0F0)),
              row('恢复数据', () => pop('restore')),
              SizedBox(height: 14 * u),
              Container(height: 12 * u, color: const Color(0xFFF5F5F5)),
              row('取消', () => pop('cancel')),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null || action == 'cancel') return;
    if (action == 'backup') {
      showAppToast(context, '数据已备份到本地');
    } else if (action == 'restore') {
      showAppToast(context, '数据已恢复');
    }
  }

  Future<void> _showServiceDialog() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28 * u)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 52 * u),
              Text('联系客服',
                  style: TextStyle(
                      fontSize: 46 * u,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF111111),
                      fontFamily: 'SourceHanSans')),
              SizedBox(height: 30 * u),
              Text('客服热线：95188\n服务时间：9:00-18:00',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 40 * u,
                      height: 1.6,
                      color: const Color(0xFF555555),
                      fontFamily: 'SourceHanSans')),
              SizedBox(height: 44 * u),
              Container(height: 1, color: const Color(0xFFEEEEEE)),
              SizedBox(
                height: 120 * u,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(ctx).pop(false),
                        child: Center(
                          child: Text('取消',
                              style: TextStyle(
                                  fontSize: 44 * u,
                                  color: const Color(0xFF222222),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                    Container(width: 1, height: 120 * u, color: const Color(0xFFEEEEEE)),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(ctx).pop(true),
                        child: Center(
                          child: Text('拨打',
                              style: TextStyle(
                                  fontSize: 44 * u,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1677FF),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
    if (ok == true && mounted) showAppToast(context, '正在拨打 95188…');
  }

  Future<void> _showHistorySheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        return Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u)),
          ),
          padding: EdgeInsets.only(bottom: 26 * u),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 34 * u),
                Text('历史记录',
                    style: TextStyle(
                        fontSize: 36 * u,
                        color: const Color(0xFF222222),
                        fontWeight: FontWeight.w600,
                        fontFamily: 'SourceHanSans')),
                SizedBox(height: 16 * u),
                if (_searchHistory.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 44 * u),
                    child: Text('暂无历史记录',
                        style: TextStyle(
                            fontSize: 40 * u,
                            color: const Color(0xFFAAAAAA),
                            fontFamily: 'SourceHanSans')),
                  )
                else
                  for (final h in _searchHistory.reversed)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(ctx).pop(),
                      child: SizedBox(
                        height: 110 * u,
                        child: Center(
                          child: Text(h,
                              style: TextStyle(
                                  fontSize: 42 * u,
                                  color: const Color(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ),
                if (_searchHistory.isNotEmpty) ...[
                  SizedBox(height: 12 * u),
                  Container(height: 12 * u, color: const Color(0xFFF5F5F5)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(_searchHistory.clear);
                      Navigator.of(ctx).pop();
                      showAppToast(context, '已清空历史记录');
                    },
                    child: SizedBox(
                      height: 116 * u,
                      child: Center(
                        child: Text('清空历史记录',
                            style: TextStyle(
                                fontSize: 44 * u,
                                color: const Color(0xFF222222),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showHomeSearch() async {
    final ctrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final u = MediaQuery.sizeOf(ctx).width / 1206;
        final inset = MediaQuery.viewInsetsOf(ctx).bottom;
        void submit(String v) {
          final kw = v.trim();
          if (kw.isNotEmpty) {
            _searchHistory.remove(kw);
            _searchHistory.add(kw);
          }
          Navigator.of(ctx).pop();
          if (kw.isNotEmpty) showAppToast(context, '搜索：$kw');
        }

        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30 * u)),
            ),
            padding: EdgeInsets.fromLTRB(34 * u, 40 * u, 34 * u, 40 * u),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 92 * u,
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: 30 * u),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(46 * u),
                    ),
                    child: TextField(
                      controller: ctrl,
                      autofocus: true,
                      style: TextStyle(
                          fontSize: 40 * u,
                          color: const Color(0xFF222222),
                          fontFamily: 'SourceHanSans'),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: _store.blackSearchText,
                        hintStyle: TextStyle(
                            fontSize: 40 * u,
                            color: const Color(0xFF999999),
                            fontFamily: 'SourceHanSans'),
                      ),
                      onSubmitted: submit,
                    ),
                  ),
                ),
                SizedBox(width: 22 * u),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => submit(ctrl.text),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20 * u),
                    child: Text('搜索',
                        style: TextStyle(
                            fontSize: 44 * u,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1677FF),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _settingRow(double u, String left, String right,
      {bool rightBlue = false}) {
    return Container(
      height: 168 * u,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(child: _settingButton(left, u)),
          Expanded(child: _settingButton(right, u, blue: rightBlue)),
        ],
      ),
    );
  }

  Widget _settingAction(double u, String label,
      {bool blue = false, required double height}) {
    return Container(
      height: height * u,
      color: Colors.white,
      child: _settingButton(label, u, blue: blue),
    );
  }

  Widget _settingButton(String label, double u, {bool blue = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).pop(label),
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 42 * u,
            color: blue ? const Color(0xFF1677FF) : const Color(0xFF222222),
            fontFamily: 'SourceHanSans',
          ),
        ),
      ),
    );
  }

  Future<void> _editAddress() async {
    await _showMultiEdit(
      title: '修改城市与天气',
      fields: [
        _EditField('城市', _store.blackAddress),
        _EditField('天气', _store.blackWeather),
        _EditField('温度(°C)', '${_store.blackTemp}', number: true),
      ],
      onConfirm: (values) => _store.setBlackHome(
        address: values[0].trim(),
        weather: values[1].trim(),
        temp: int.tryParse(values[2].trim()),
      ),
    );
  }

  Future<void> _editSearchText() async {
    await _showSingleEdit(
      title: '修改搜索框文字',
      initial: _store.blackSearchText,
      onConfirm: (value) => _store.setBlackHome(searchText: value),
    );
  }

  Future<void> _editRecentMessages() async {
    await _showMultiEdit(
      title: '修改最近消息',
      fields: [
        _EditField('新消息条数', _store.blackRecentCount,
            hint: '留空跟随消息页未读数', number: true),
        _EditField('消息名称', _store.blackRecentName),
        _EditField('消息摘要', _store.blackRecentSummary),
        _EditField('消息时间', _store.blackRecentTime),
        _EditField('第二行文字', _store.blackRecentSecondText),
        _EditField('第二行标签', _store.blackRecentSecondLabel),
      ],
      onConfirm: (values) => _store.setBlackHome(
        recentCount: values[0],
        recentName: values[1],
        recentSummary: values[2],
        recentTime: values[3],
        recentSecondText: values[4],
        recentSecondLabel: values[5],
      ),
    );
  }

  Future<void> _editHomeBadges() async {
    await _showMultiEdit(
      title: '修改首页角标',
      fields: [
        _EditField('出行角标', _store.blackBadgeTravel),
        _EditField('借呗角标', _store.blackBadgeJiebei),
        _EditField('信用卡角标', _store.blackBadgeCreditCard),
      ],
      onConfirm: (values) => _store.setBlackHome(
        badgeTravel: values[0],
        badgeJiebei: values[1],
        badgeCreditCard: values[2],
      ),
    );
  }

  Future<void> _showSingleEdit({
    required String title,
    required String initial,
    required ValueChanged<String> onConfirm,
  }) async {
    final controller = TextEditingController(text: initial);
    final confirmed = await _showEditDialog(
      title: title,
      top: 382,
      height: 632,
      width: 924,
      contentHeight: 479,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0),
        child: _SingleField(controller: controller),
      ),
    );
    final value = controller.text;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (confirmed == true && mounted) onConfirm(value);
    controller.dispose();
  }

  Future<void> _showMultiEdit({
    required String title,
    required List<_EditField> fields,
    required ValueChanged<List<String>> onConfirm,
  }) async {
    final controllers = [
      for (final field in fields) TextEditingController(text: field.value)
    ];
    final confirmed = await _showEditDialog(
      title: title,
      top: 192,
      height: 232 + fields.length * 135 + 45 + 151,
      contentHeight: 232 + fields.length * 135 + 45,
      content: Column(
        children: [
          for (var i = 0; i < fields.length; i++)
            _multiField(fields[i], controllers[i]),
          const Spacer(),
        ],
      ),
    );
    final values = [for (final c in controllers) c.text];
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (confirmed == true && mounted) onConfirm(values);
    for (final c in controllers) {
      c.dispose();
    }
  }

  Future<bool?> _showEditDialog({
    required String title,
    required double top,
    required double height,
    double width = 996,
    required double contentHeight,
    required Widget content,
  }) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭',
      barrierColor: const Color(0x78000000),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, _, __) {
        final u = MediaQuery.sizeOf(dialogContext).width / 1206;
        return Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: top * u),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28 * u),
              child: SizedBox(
                width: width * u,
                height: height * u,
                child: Column(
                  children: [
                    SizedBox(
                      height: contentHeight * u,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: 232 * u,
                            child: Center(
                              child: Transform.translate(
                                offset: Offset(0, 31 * u),
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 54 * u,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF111111),
                                    fontFamily: 'SourceHanSans',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 232 * u,
                            left: 58 * u,
                            right: 57 * u,
                            bottom: 0,
                            child: content,
                          ),
                        ],
                      ),
                    ),
                    Container(height: 1 * u, color: const Color(0xFFE8E8E8)),
                    Expanded(
                      child: Row(
                        children: [
                          _dialogAction('取消', u, false),
                          Container(
                              width: 1 * u, color: const Color(0xFFE8E8E8)),
                          _dialogAction('确认', u, true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.86, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Widget _dialogAction(String label, double u, bool confirm) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(confirm),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 48 * u,
              fontWeight: confirm ? FontWeight.w600 : FontWeight.normal,
              color: const Color(0xFF1677FF),
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
      ),
    );
  }

  Widget _multiField(_EditField field, TextEditingController controller) {
    return LayoutBuilder(
      builder: (context, _) {
        final u = MediaQuery.sizeOf(context).width / 1206;
        return Container(
          height: 135 * u,
          decoration: const BoxDecoration(
            border:
                Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 273 * u,
                child: Text(
                  field.label,
                  style: TextStyle(
                    fontSize: 42 * u,
                    color: const Color(0xFF555555),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType:
                      field.number ? TextInputType.number : TextInputType.text,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 42 * u,
                    color: const Color(0xFF333333),
                    fontFamily: 'SourceHanSans',
                  ),
                  cursorColor: const Color(0xFF1677FF),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: field.hint,
                    hintStyle: TextStyle(
                      fontSize: 40 * u,
                      color: const Color(0xFFAAAAAA),
                      fontFamily: 'SourceHanSans',
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavyHeaderPainter extends CustomPainter {
  const _NavyHeaderPainter({required this.actionTop});

  final double actionTop;

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final actionArea = Rect.fromLTRB(0, actionTop, size.width, size.height);
    final actionShader = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0D2459), Color(0xFF0A1C42), Color(0xFF081535)],
      stops: [0, 0.58, 1],
    ).createShader(actionArea);
    canvas.drawRect(fullRect, Paint()..shader = actionShader);

    if (actionTop > 0) {
      final headerRect = Rect.fromLTWH(0, 0, size.width, actionTop);
      canvas.drawRect(
        headerRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF061334), Color(0x00061334)],
          ).createShader(headerRect),
      );
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, actionTop, size.width, size.height));
    canvas.translate(0, actionTop);
    final u = size.width / 1206;
    canvas.scale(u);

    void polygon(List<Offset> points, Color color) {
      final path = Path()..moveTo(points[0].dx, points[0].dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    polygon(const [
      Offset(155, -20),
      Offset(240, -20),
      Offset(385, 321),
      Offset(300, 321)
    ], const Color(0x660B1E49));
    polygon(const [
      Offset(505, -20),
      Offset(625, -20),
      Offset(505, 321),
      Offset(390, 321)
    ], const Color(0x55081633));
    polygon(const [
      Offset(650, -20),
      Offset(720, -20),
      Offset(875, 321),
      Offset(785, 321)
    ], const Color(0x77132A59));
    polygon(const [
      Offset(745, -20),
      Offset(900, -20),
      Offset(820, 321),
      Offset(675, 321)
    ], const Color(0x9906132F));
    polygon(const [
      Offset(900, -20),
      Offset(960, -20),
      Offset(1120, 321),
      Offset(1020, 321)
    ], const Color(0x5513284F));

    final linePaint = Paint()
      ..color = const Color(0x40315378)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(222, -10), const Offset(365, 321), linePaint);
    canvas.drawLine(const Offset(430, -10), const Offset(555, 321), linePaint);
    canvas.drawLine(const Offset(1000, -10), const Offset(865, 321), linePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NavyHeaderPainter oldDelegate) =>
      oldDelegate.actionTop != actionTop;
}

class _SingleField extends StatelessWidget {
  const _SingleField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(86 * u, 35 * u, 86 * u, 0),
        child: Container(
          height: 125 * u,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F4),
            borderRadius: BorderRadius.circular(12 * u),
          ),
          padding: EdgeInsets.symmetric(horizontal: 36 * u),
          child: TextField(
            controller: controller,
            autofocus: true,
            maxLines: 1,
            cursorColor: const Color(0xFF1677FF),
            style: TextStyle(
              fontSize: 48 * u,
              color: const Color(0xFF333333),
              fontFamily: 'SourceHanSans',
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 33 * u),
              suffixIcon: GestureDetector(
                onTap: controller.clear,
                child: Icon(Icons.cancel,
                    size: 48 * u, color: const Color(0xFFC7C7C7)),
              ),
              suffixIconConstraints:
                  BoxConstraints(maxWidth: 48 * u, maxHeight: 48 * u),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditField {
  const _EditField(this.label, this.value,
      {this.hint = '', this.number = false});

  final String label;
  final String value;
  final String hint;
  final bool number;
}

/// 最近消息右侧箭头：ink 12x22px，线宽 2.5px，颜色 #CCCCCC
class _MsgChevron extends StatelessWidget {
  const _MsgChevron({required this.u});

  final double u;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 13 * u,
      height: 24 * u,
      child: CustomPaint(painter: const _MsgChevronPainter()),
    );
  }
}

class _MsgChevronPainter extends CustomPainter {
  const _MsgChevronPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.215;
    final paint = Paint()
      ..color = const Color(0xFFCCCCCC)
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.miter
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(stroke * 0.45, stroke * 0.45)
      ..lineTo(size.width - stroke * 0.6, size.height / 2)
      ..lineTo(stroke * 0.45, size.height - stroke * 0.45);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

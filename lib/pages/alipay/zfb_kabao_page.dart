import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 小支首页 → 卡包（新版星图）
///
/// 全部尺寸/坐标均为原版 1206×2622 截图 + uiautomator dump + 像素扫描实测值 × u。
/// 所有元素直接挂在页面唯一的外层 Stack 上，使用屏幕绝对坐标（与出行页一致）。
class ZfbKabaoPage extends StatefulWidget {
  const ZfbKabaoPage({super.key});

  @override
  State<ZfbKabaoPage> createState() => _ZfbKabaoPageState();
}

class _ZfbKabaoPageState extends State<ZfbKabaoPage> {
  /// 0=我的券 1=神券 2=会员卡 3=票（证件 tab 原版无内容，点击不切换）
  int _tab = 0;

  static const Color _bg = Color(0xFFEFF3F5);
  static const Color _inkDark = Color(0xFF333333);
  static const Color _blue = Color(0xFF1577FD);
  static const Color _red = Color(0xFFFD3C2F);
  static const Color _pink = Color(0xFFFEF2F4);
  static const Color _blueCard = Color(0xFFDBECFB);
  static const Color _beige = Color(0xFFFDEFD9);
  static const Color _gray = Color(0xFF999999);
  static const Color _willeBg = Color(0xFFFEDADA);
  static const Color _chipBg = Color(0xFFD0D5D9);
  static const Color _badgeBg = Color(0xFFC0DAFF);
  static const Color _line = Color(0xFFD0D5D9);

  static const double _inkY = 0.36;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final u = width / 1206;
    final v = width / 1080;
    final extraTop = iosTopExtra(context);
    final children = <Widget>[
      ..._topTabs(context, v),
      if (_tab == 0) ...[
        ..._couponChipsNew(v),
        ..._couponSectionNew(v),
        ..._recommendSectionNew(v),
      ] else if (_tab == 1) ...[
        ..._shenquanSection(u),
      ] else if (_tab == 2) ...[
        ..._memberSection(u),
      ] else ...[
        ..._ticketSection(u),
      ],
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.zero,
          child: SizedBox(
            width: double.infinity,
            height: (_tab == 0 ? 3400 : 2622) * (_tab == 0 ? v : u) + extraTop,
            child: Stack(
              children: [
                Positioned.fill(
                  top: extraTop,
                  child: Stack(children: children),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 顶部 tab 行 ====================

  /// 五个 tab：文案、中心 x、下划线 left/width、点击区宽度
  static const List<List<double>> _tabMeta = [
    [135, 88, 94, 100],
    [372, 337, 73, 126],
    [664, 617, 94, 100],
    [881.5, 866, 31, 70],
    [1083.5, 1052, 63, 70],
  ];
  static const List<String> _tabNames = ['我的券', '神券', '会员卡', '票', '证件'];

  List<Widget> _topTabsOld(BuildContext context, double u) {
    final list = <Widget>[
      // 返回
      Positioned(
        left: 0,
        top: 72 * u,
        width: 80 * u,
        height: 98 * u,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.maybePop(context),
          child: Center(
            child: SizedBox(
              width: 36 * u,
              height: 36 * u,
              child: SecureImage.asset(RImg.AliCardbagBack, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    ];
    for (int i = 0; i < _tabNames.length; i++) {
      final m = _tabMeta[i];
      final active = _tab == i;
      // 证件（index 4）在原版无内容，点击不切换
      final enabled = i <= 3;
      list.add(
        Positioned(
          left: (m[0] - m[3] / 2) * u,
          top: 72 * u,
          width: m[3] * u,
          height: 98 * u,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? () => setState(() => _tab = i) : null,
            child: Center(
              child: Text(
                _tabNames[i],
                style: TextStyle(
                  fontSize: 30 * u,
                  height: 1.0,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? _blue : _inkDark,
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
          ),
        ),
      );
      if (active) {
        list.add(
          Positioned(
            left: m[1] * u,
            top: 154 * u,
            width: m[2] * u,
            height: 3 * u,
            child: const ColoredBox(color: _blue),
          ),
        );
      }
      if (i == 1) {
        list.add(
          Positioned(
            left: 410 * u,
            top: 107 * u,
            width: 46 * u,
            height: 26 * u,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _badgeBg,
                borderRadius: BorderRadius.circular(13 * u),
              ),
              child: Center(
                child: Text(
                  '团购',
                  style: TextStyle(
                    fontSize: 18 * u,
                    height: 1.0,
                    color: _blue,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
    list.add(_threeDots(u, 1180, 121, _inkDark));
    return list;
  }

  // ==================== 我的券：第二行 chips ====================

  List<Widget> _couponChips(double u) {
    return [
      Positioned(
        left: 16 * u,
        top: 179 * u,
        width: 150 * u,
        height: 46 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _chipBg,
            borderRadius: BorderRadius.circular(23 * u),
          ),
        ),
      ),
      _tc('全部(15)', u, 91, 202, 28, _inkDark,
          width: 150, weight: FontWeight.w500),
      _tc('碰一下', u, 257, 202, 28, const Color(0xFF666666), width: 120),
      _tc('即将过期', u, 421.5, 202, 28, const Color(0xFF666666), width: 180),
      _tc('最近领', u, 586, 202, 28, const Color(0xFF666666), width: 120),
      Positioned(
        left: 1128 * u,
        top: 184 * u,
        width: 36 * u,
        height: 36 * u,
        child: SecureImage.asset(RImg.AliCardbagFilter, fit: BoxFit.contain),
      ),
    ];
  }

  Widget _threeDots(double u, double cx, double cy, Color color) {
    return Positioned(
      left: (cx - 22) * u,
      top: (cy - 3) * u,
      width: 44 * u,
      height: 6 * u,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (int i = 0; i < 3; i++)
            Container(
              width: 6 * u,
              height: 6 * u,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
        ],
      ),
    );
  }

  // ==================== 我的券（券卡区）====================

  List<Widget> _couponSection(double u) {
    return [
      // 组1 碰一下支付
      ..._groupHeader(u, 265, RImg.AliCardbagGroupAlipay, '碰一下支付'),
      ..._couponCard(
        u,
        top: 311,
        bottom: 465,
        color: _blueCard,
        radiusBottom: true,
        left: [
          _priceBig(u, '1.8', 378),
          _priceYuan(u, 158, 383),
          _t('无门槛', u, 72, 410, 24, _gray),
        ],
        right: [
          _t('碰一下支付券', u, 215, 346, 32, _inkDark,
              weight: FontWeight.w600),
          _t('后天14:00过期', u, 215, 383, 24, _red),
          _t('规则', u, 348, 383, 22, _gray),
          _ruleArrow(u, 372, 383),
        ],
        willExpire: true,
        useTop: 345,
      ),
      // 组2 其他
      ..._groupHeader(u, 507, RImg.AliCardbagGroupOther, '其他'),
      ..._couponCard(
        u,
        top: 552,
        bottom: 706,
        color: _pink,
        radiusBottom: true,
        left: [
          _t('最高优惠', u, 72, 612, 26, _red),
          _priceBig(u, '10.18', 647),
          _priceYuan(u, 196, 652),
        ],
        right: [
          _t('最高10.18元财运红包', u, 215, 588, 32, _inkDark,
              weight: FontWeight.w600),
          _t('11月10日11:32过期', u, 215, 627, 24, _gray),
          _t('规则', u, 372, 627, 22, _gray),
          _ruleArrow(u, 396, 627),
        ],
        willExpire: false,
        useTop: 587,
      ),
      // 组3 外卖红包
      ..._groupHeaderCustom(u, 748, '外卖红包'),
      ..._couponCard(
        u,
        top: 794,
        bottom: 948,
        color: _pink,
        radiusBottom: false,
        left: [
          _priceBig(u, '11', 862),
          _priceYuan(u, 132, 866),
          _t('满11元可用', u, 72, 894, 24, _gray),
        ],
        right: [
          _t('购物红包', u, 215, 829, 32, _inkDark,
              weight: FontWeight.w600),
          _t('今天23:59过期', u, 215, 866, 24, _red),
          _t('规则', u, 340, 866, 22, _gray),
          _ruleArrow(u, 364, 866),
        ],
        willExpire: true,
        useTop: 828,
      ),
      // c3/c4 之间白条
      Positioned(
        left: 35 * u,
        top: 948 * u,
        width: 1136 * u,
        height: 3 * u,
        child: const ColoredBox(color: Colors.white),
      ),
      ..._couponCard(
        u,
        top: 951,
        bottom: 1113,
        color: _pink,
        radiusBottom: true,
        left: [
          _priceBig(u, '13', 1026),
          _priceYuan(u, 138, 1030),
          _t('满16元可用', u, 72, 1059, 24, _gray),
        ],
        right: [
          _t('新人红包', u, 215, 994, 32, _inkDark,
              weight: FontWeight.w600),
          _t('今天23:59过期', u, 215, 1031, 24, _red),
          _t('规则', u, 340, 1031, 22, _gray),
          _ruleArrow(u, 364, 1031),
        ],
        willExpire: true,
        useTop: 993,
      ),
      // 展开(9张)
      Positioned(
        left: 1011 * u,
        top: 1099 * u,
        width: 167 * u,
        height: 45 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22 * u),
            border:
                Border.all(color: const Color(0xFFE5E5E5), width: 1 * u),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '展开(9张)',
                style: TextStyle(
                  fontSize: 22 * u,
                  height: 1.0,
                  color: _inkDark,
                  fontFamily: 'SourceHanSans',
                ),
              ),
              SizedBox(width: 6 * u),
              SizedBox(
                width: 18 * u,
                height: 18 * u,
                child: SecureImage.asset(RImg.AliCardbagFoldDown,
                    fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
      // 组4 网商银行·余利宝
      ..._groupHeader(u, 1184, RImg.AliCardbagGroupBank, '网商银行·余利宝'),
      ..._couponCard(
        u,
        top: 1230,
        bottom: 1384,
        color: _pink,
        radiusBottom: true,
        left: [
          _t('优惠', u, 72, 1310, 34, _red, weight: FontWeight.w600),
        ],
        right: [
          _t('网商账户红包', u, 215, 1265, 32, _inkDark,
              weight: FontWeight.w600),
          _t('11月09日23:59过期', u, 215, 1302, 24, _red),
          _t('规则', u, 372, 1302, 22, _gray),
          _ruleArrow(u, 396, 1302),
        ],
        willExpire: false,
        useTop: 1264,
      ),
      // 组5 由蚂蚁财富提供
      ..._groupHeader(u, 1426, RImg.AliCardbagGroupFortune, '由蚂蚁财富提供'),
      ..._couponCard(
        u,
        top: 1471,
        bottom: 1625,
        color: _pink,
        radiusBottom: true,
        left: [
          _t('优惠', u, 72, 1551, 34, _red, weight: FontWeight.w600),
        ],
        right: [
          _t('定投省钱卡', u, 215, 1507, 32, _inkDark,
              weight: FontWeight.w600),
          _t('11月10日11:32过期', u, 215, 1544, 24, _gray),
          _t('规则', u, 348, 1544, 22, _gray),
          _ruleArrow(u, 372, 1544),
        ],
        willExpire: false,
        useTop: 1505,
      ),
    ];
  }

  /// 分组头（白底 + 顶部圆角），绝对坐标
  List<Widget> _groupHeader(double u, double top, String icon, String title) {
    return [
      Positioned(
        left: 35 * u,
        top: top * u,
        width: 1136 * u,
        height: 46 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(28 * u)),
          ),
        ),
      ),
      Positioned(
        left: 42 * u,
        top: (top + 3) * u,
        width: 40 * u,
        height: 40 * u,
        child: SecureImage.asset(icon, fit: BoxFit.contain),
      ),
      _t(title, u, 96, top + 23, 26, _inkDark, weight: FontWeight.w600),
    ];
  }

  /// 外卖红包分组头（自绘红包图标）
  List<Widget> _groupHeaderCustom(double u, double top, String title) {
    return [
      Positioned(
        left: 35 * u,
        top: top * u,
        width: 1136 * u,
        height: 46 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(28 * u)),
          ),
        ),
      ),
      Positioned(
        left: 47 * u,
        top: (top + 8) * u,
        width: 30 * u,
        height: 30 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF6B5B), Color(0xFFE53935)],
            ),
            borderRadius: BorderRadius.circular(7 * u),
          ),
          child: Center(
            child: Text(
              '¥',
              style: TextStyle(
                fontSize: 20 * u,
                height: 1.0,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        ),
      ),
      _t(title, u, 96, top + 23, 26, _inkDark, weight: FontWeight.w600),
    ];
  }

  /// 单张券卡的全部元素（绝对坐标）
  List<Widget> _couponCard(
    double u, {
    required double top,
    required double bottom,
    required Color color,
    required bool radiusBottom,
    required List<Widget> left,
    required List<Widget> right,
    required bool willExpire,
    required double useTop,
  }) {
    return [
      Positioned(
        left: 35 * u,
        top: top * u,
        width: 1136 * u,
        height: (bottom - top) * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: radiusBottom
                ? BorderRadius.vertical(bottom: Radius.circular(28 * u))
                : BorderRadius.zero,
          ),
        ),
      ),
      // 竖向虚线
      Positioned(
        left: 196 * u,
        top: (top + 14) * u,
        width: 2 * u,
        height: (bottom - top - 28) * u,
        child: _DashedVLine(u: u, height: (bottom - top - 28) * u),
      ),
      ...left,
      ...right,
      if (willExpire) _willExpireLabel(u, top),
      _useButton(u, useTop),
    ];
  }

  Widget _priceBig(double u, String s, double cy) {
    return _t(s, u, 72, cy, 46, _red, weight: FontWeight.w700);
  }

  Widget _priceYuan(double u, double inkLeft, double cy) {
    return _t('元', u, inkLeft, cy, 24, _red);
  }

  Widget _ruleArrow(double u, double cx, double cy) {
    return Positioned(
      left: (cx - 10) * u,
      top: (cy - 10) * u,
      width: 20 * u,
      height: 20 * u,
      child: SecureImage.asset(RImg.AliCardbagRuleArrow, fit: BoxFit.contain),
    );
  }

  Widget _willExpireLabel(double u, double top) {
    return Positioned(
      right: 50 * u,
      top: (top + 13) * u,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10 * u, vertical: 3 * u),
        decoration: BoxDecoration(
          color: _willeBg,
          borderRadius: BorderRadius.circular(10 * u),
        ),
        child: Text(
          '将过期',
          style: TextStyle(
            fontSize: 18 * u,
            height: 1.0,
            color: _red,
            fontFamily: 'SourceHanSans',
          ),
        ),
      ),
    );
  }

  Widget _useButton(double u, double top) {
    return Positioned(
      left: 1056 * u,
      top: top * u,
      width: 115 * u,
      height: 39 * u,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _red,
          borderRadius: BorderRadius.circular(19.5 * u),
        ),
        child: Center(
          child: Text(
            '去使用',
            style: TextStyle(
              fontSize: 24 * u,
              height: 1.0,
              color: Colors.white,
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 我的券（1080 实屏重排）====================
  List<Widget> _topTabs(BuildContext context, double v) {
    final list = <Widget>[
      Positioned(
        left: 24 * v,
        top: 126 * v,
        width: 68 * v,
        height: 68 * v,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.maybePop(context),
          child: Center(
            child: SizedBox(
              width: 38 * v,
              height: 38 * v,
              child: SecureImage.asset(RImg.AliCardbagBack, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    ];
    const names = ['我的券', '神券', '会员卡', '票', '证件'];
    const cxs = [183.0, 375.0, 608.0, 758.0, 883.0];
    for (int i = 0; i < names.length; i++) {
      final active = _tab == i;
      final enabled = i <= 3;
      list.add(Positioned(
        left: (cxs[i] - 80) * v,
        top: 120 * v,
        width: 160 * v,
        height: 78 * v,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => setState(() => _tab = i) : null,
          child: Center(
            child: Text(
              names[i],
              style: TextStyle(
                fontSize: 44 * v,
                height: 1.0,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? _blue : _inkDark,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        ),
      ));
      if (active) {
        list.add(Positioned(
          left: (cxs[i] - 48) * v,
          top: 184 * v,
          width: 96 * v,
          height: 5 * v,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(2.5 * v),
            ),
          ),
        ));
      }
    }
    // 神券右侧「团购」角标（原版蓝底白字）
    list.add(Positioned(
      left: 440 * v,
      top: 137 * v,
      width: 88 * v,
      height: 40 * v,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.circular(8 * v),
        ),
        child: Center(
          child: Text('团购',
              style: TextStyle(
                  fontSize: 26 * v,
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
        ),
      ),
    ));
    // 右侧三点
    list.add(Positioned(
      left: 988 * v,
      top: 157 * v,
      width: 44 * v,
      height: 8 * v,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (int i = 0; i < 3; i++)
            Container(
              width: 8 * v,
              height: 8 * v,
              decoration:
                  const BoxDecoration(color: _inkDark, shape: BoxShape.circle),
            ),
        ],
      ),
    ));
    return list;
  }

  List<Widget> _couponChipsNew(double v) {
    Widget chip(String label, double cx, double width, Color color,
        {double size = 36, FontWeight weight = FontWeight.w400}) {
      return Positioned(
        left: (cx - width / 2) * v,
        top: 234 * v,
        width: width * v,
        height: 87 * v,
        child: Center(
          child: Text(label,
              style: TextStyle(
                  fontSize: size * v,
                  height: 1.0,
                  fontWeight: weight,
                  color: color,
                  fontFamily: 'SourceHanSans')),
        ),
      );
    }

    return [
      Positioned(
        left: 47 * v,
        top: 234 * v,
        width: 238 * v,
        height: 87 * v,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFD8DDE1),
            borderRadius: BorderRadius.circular(44 * v),
          ),
        ),
      ),
      chip('全部(15)', 166, 238, _inkDark, size: 38, weight: FontWeight.w500),
      chip('碰一下', 400, 150, const Color(0xFF666666)),
      chip('即将过期', 650, 200, const Color(0xFF666666)),
      chip('最近领', 893, 160, const Color(0xFFAAB0B6)),
      Positioned(
        left: 986 * v,
        top: 250 * v,
        width: 50 * v,
        height: 50 * v,
        child: SecureImage.asset(RImg.AliCardbagFilter, fit: BoxFit.contain),
      ),
    ];
  }

  Widget _nText(String s, double v, double left, double top, double size,
      Color color,
      {FontWeight w = FontWeight.w400, String family = 'SourceHanSans'}) {
    return Positioned(
      left: left * v,
      top: top * v,
      child: Text(s,
          style: TextStyle(
              fontSize: size * v,
              height: 1.0,
              fontWeight: w,
              color: color,
              fontFamily: family)),
    );
  }

  Widget _nChevron(double v, double left, double top,
      {Color color = const Color(0xFF999999), double size = 20}) {
    return Positioned(
      left: left * v,
      top: top * v,
      child: Icon(Icons.chevron_right, size: size * v, color: color),
    );
  }

  List<Widget> _groupNew(double v, double top, double bottom, String icon,
      String title) {
    return [
      Positioned(
        left: 36 * v,
        top: top * v,
        width: 1008 * v,
        height: (bottom - top) * v,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26 * v),
          ),
        ),
      ),
      Positioned(
        left: 56 * v,
        top: (top + 24) * v,
        width: 46 * v,
        height: 46 * v,
        child: SecureImage.asset(icon, fit: BoxFit.contain),
      ),
      _nText(title, v, 112, top + 29, 36, _inkDark, w: FontWeight.w600),
    ];
  }

  List<Widget> _groupNewCustom(double v, double top, double bottom, String title) {
    return [
      Positioned(
        left: 36 * v,
        top: top * v,
        width: 1008 * v,
        height: (bottom - top) * v,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26 * v),
          ),
        ),
      ),
      Positioned(
        left: 58 * v,
        top: (top + 26) * v,
        width: 42 * v,
        height: 42 * v,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF6B5B), Color(0xFFE53935)],
            ),
            borderRadius: BorderRadius.circular(9 * v),
          ),
          child: Center(
            child: Text('¥',
                style: TextStyle(
                    fontSize: 26 * v,
                    height: 1.0,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'SourceHanSans')),
          ),
        ),
      ),
      _nText(title, v, 112, top + 29, 36, _inkDark, w: FontWeight.w600),
    ];
  }

  List<Widget> _couponSectionNew(double v) {
    List<Widget> buildCoupon({
      required double top,
      required double height,
      required Color color,
      required List<Widget> left,
      required List<Widget> right,
      bool willExpire = false,
      double btnTop = 55,
    }) {
      return [
        Positioned(
          left: 48 * v,
          top: top * v,
          width: 984 * v,
          height: height * v,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20 * v),
            child: ColoredBox(color: color),
          ),
        ),
        Positioned(
          left: 284 * v,
          top: (top + 20) * v,
          width: 2 * v,
          height: (height - 40) * v,
          child: _DashedVLine(u: v, height: (height - 40) * v),
        ),
        ...left,
        ...right,
        Positioned(
          right: 40 * v,
          top: (top + 10) * v,
          child: willExpire
              ? Container(
                  width: 104 * v,
                  height: 32 * v,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDE0E2),
                    borderRadius: BorderRadius.circular(8 * v),
                  ),
                  child: Text('将过期',
                      style: TextStyle(
                          fontSize: 19 * v,
                          height: 1.0,
                          color: _red,
                          fontFamily: 'SourceHanSans')),
                )
              : const SizedBox.shrink(),
        ),
        Positioned(
          left: 853 * v,
          top: (top + btnTop) * v,
          width: 134 * v,
          height: 46 * v,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _red,
              borderRadius: BorderRadius.circular(23 * v),
            ),
            child: Center(
              child: Text('去使用',
                  style: TextStyle(
                      fontSize: 25 * v,
                      height: 1.0,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ),
      ];
    }

    Widget txt(double absLeft, double relTop, double size, Color c,
        {FontWeight w = FontWeight.w400, String? text, String? s}) {
      return _couponAbsText(s ?? text ?? '', v, absLeft, relTop, size, c, w: w);
    }

    List<Widget> lr(double top, double leftAbs, double relTop, double size,
        Color c, String s,
        {FontWeight w = FontWeight.w400}) {
      return [
        Positioned(
          left: leftAbs * v,
          top: (top + relTop) * v,
          child: Text(s,
              style: TextStyle(
                  fontSize: size * v,
                  height: 1.0,
                  fontWeight: w,
                  color: c,
                  fontFamily: 'SourceHanSans')),
        ),
      ];
    }

    List<Widget> rule(double top, double relTop, double absLeft) => [
          Positioned(
            left: absLeft * v,
            top: (top + relTop) * v,
            child: Text('规则',
                style: TextStyle(
                    fontSize: 22 * v,
                    height: 1.0,
                    color: const Color(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ),
          Positioned(
            left: (absLeft + 50) * v,
            top: (top + relTop - 2) * v,
            child: Icon(Icons.chevron_right,
                size: 20 * v, color: const Color(0xFF999999)),
          ),
        ];

    return [
      // -------- 组1 碰一下支付 --------
      ..._groupNew(v, 354, 704, RImg.AliCardbagGroupAlipay, '碰一下支付'),
      ...buildCoupon(
        top: 446,
        height: 231,
        color: _blueCard,
        willExpire: true,
        left: [
          ...lr(446, 96, 64, 58, _red, '1.8', w: FontWeight.w700),
          ...lr(446, 196, 96, 26, _red, '元'),
          ...lr(446, 96, 142, 24, const Color(0xFF999999), '无门槛'),
        ],
        right: [
          ...lr(446, 287, 34, 34, _inkDark, '碰一下支付券', w: FontWeight.w600),
          ...lr(446, 287, 86, 26, _red, '后天14:00过期'),
          ...rule(446, 86, 525),
        ],
      ),
      // -------- 组2 其他 --------
      ..._groupNew(v, 727, 1077, RImg.AliCardbagGroupOther, '其他'),
      ...buildCoupon(
        top: 819,
        height: 230,
        color: _pink,
        left: [
          ...lr(819, 96, 64, 27, _red, '最高优惠'),
          ...lr(819, 96, 96, 54, _red, '10.18', w: FontWeight.w700),
          ...lr(819, 252, 124, 26, _red, '元'),
        ],
        right: [
          ...lr(819, 287, 38, 33, _inkDark, '最高10.18元财运红包',
              w: FontWeight.w600),
          ...lr(819, 287, 88, 25, const Color(0xFF999999), '11月10日11:32过期'),
          ...rule(819, 88, 540),
        ],
      ),
      // -------- 组3 外卖红包（两张）--------
      ..._groupNewCustom(v, 1099, 1749, '外卖红包'),
      ...buildCoupon(
        top: 1191,
        height: 231,
        color: _pink,
        willExpire: true,
        left: [
          ...lr(1191, 96, 66, 58, _red, '11', w: FontWeight.w700),
          ...lr(1191, 178, 98, 26, _red, '元'),
          ...lr(1191, 96, 144, 24, const Color(0xFF999999), '满11元可用'),
        ],
        right: [
          ...lr(1191, 287, 34, 34, _inkDark, '购物红包', w: FontWeight.w600),
          ...lr(1191, 287, 86, 26, _red, '今天23:59过期'),
          ...rule(1191, 86, 470),
        ],
      ),
      ...buildCoupon(
        top: 1446,
        height: 231,
        color: _pink,
        willExpire: true,
        left: [
          ...lr(1446, 96, 66, 58, _red, '13', w: FontWeight.w700),
          ...lr(1446, 178, 98, 26, _red, '元'),
          ...lr(1446, 96, 144, 24, const Color(0xFF999999), '满16元可用'),
        ],
        right: [
          ...lr(1446, 287, 34, 34, _inkDark, '新人红包', w: FontWeight.w600),
          ...lr(1446, 287, 86, 26, _red, '今天23:59过期'),
          ...rule(1446, 86, 470),
        ],
      ),
      // 展开(9张)
      Positioned(
        left: 828 * v,
        top: 1684 * v,
        width: 202 * v,
        height: 54 * v,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(27 * v),
            border: Border.all(color: const Color(0xFFE8E8E8), width: 1 * v),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('展开(9张)',
                  style: TextStyle(
                      fontSize: 24 * v,
                      height: 1.0,
                      color: _inkDark,
                      fontFamily: 'SourceHanSans')),
              SizedBox(width: 6 * v),
              SizedBox(
                width: 20 * v,
                height: 20 * v,
                child: SecureImage.asset(RImg.AliCardbagFoldDown,
                    fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
      // -------- 组4 网商银行·余利宝 --------
      ..._groupNew(v, 1772, 2122, RImg.AliCardbagGroupBank, '网商银行·余利宝'),
      ...buildCoupon(
        top: 1864,
        height: 230,
        color: _pink,
        left: [
          ...lr(1864, 96, 96, 38, _red, '优惠', w: FontWeight.w600),
        ],
        right: [
          ...lr(1864, 287, 38, 33, _inkDark, '网商账户红包', w: FontWeight.w600),
          ...lr(1864, 287, 88, 25, const Color(0xFF999999), '11月09日23:59过期'),
          ...rule(1864, 88, 540),
        ],
      ),
      // -------- 组5 由蚂蚁财富提供 --------
      ..._groupNew(v, 2144, 2494, RImg.AliCardbagGroupFortune, '由蚂蚁财富提供'),
      ...buildCoupon(
        top: 2236,
        height: 231,
        color: _pink,
        left: [
          ...lr(2236, 96, 96, 38, _red, '优惠', w: FontWeight.w600),
        ],
        right: [
          ...lr(2236, 287, 34, 34, _inkDark, '定投省钱卡', w: FontWeight.w600),
          ...lr(2236, 287, 86, 25, const Color(0xFF999999), '11月10日11:32过期'),
          ...rule(2236, 86, 470),
        ],
      ),
    ];
  }

  Widget _couponAbsText(String s, double v, double absLeft, double relTop,
      double size, Color c,
      {FontWeight w = FontWeight.w400}) {
    return const SizedBox.shrink();
  }

  List<Widget> _recommendSectionNew(double v) {
    return [
      Positioned(
        left: 0,
        right: 0,
        top: 2534 * v,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 60 * v, height: 2 * v, color: _line),
            SizedBox(width: 14 * v),
            Container(
              width: 34 * v,
              height: 34 * v,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFF8A65), Color(0xFFFF5252)]),
                borderRadius: BorderRadius.circular(8 * v),
              ),
              child: Text('¥',
                  style: TextStyle(
                      fontSize: 22 * v,
                      height: 1.0,
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
            ),
            SizedBox(width: 8 * v),
            Text('推荐好券',
                style: TextStyle(
                    fontSize: 30 * v,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: _inkDark,
                    fontFamily: 'SourceHanSans')),
            SizedBox(width: 12 * v),
            Text('券后更划算',
                style: TextStyle(
                    fontSize: 24 * v,
                    height: 1.0,
                    color: _gray,
                    fontFamily: 'SourceHanSans')),
            SizedBox(width: 14 * v),
            Container(width: 60 * v, height: 2 * v, color: _line),
          ],
        ),
      ),
      _recBeige(v, 2590, '出行优惠', '顺风车商家券', '5', '满0.1元可用'),
      _recBeige(v, 2800, '生活缴费', '生活缴费红包', '1', '无门槛'),
      _recBeige(v, 3010, '支付宝小荷包', '线上线下通用支付红包', '0.38', '满0.39元可用'),
    ];
  }

  Widget _recBeige(double v, double top, String group, String title,
      String price, String sub) {
    return Positioned(
      left: 48 * v,
      top: top * v,
      width: 984 * v,
      height: 194 * v,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 4 * v, bottom: 10 * v),
            child: Row(
              children: [
                Container(
                  width: 34 * v,
                  height: 34 * v,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B7FF7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.local_activity,
                      size: 20 * v, color: Colors.white),
                ),
                SizedBox(width: 8 * v),
                Text(group,
                    style: TextStyle(
                        fontSize: 28 * v,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: _inkDark,
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: 14 * v, vertical: 6 * v),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8A00),
                    borderRadius: BorderRadius.circular(16 * v),
                  ),
                  child: Text('立即领取',
                      style: TextStyle(
                          fontSize: 20 * v,
                          height: 1.0,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
          Container(
            width: 984 * v,
            height: 138 * v,
            padding: EdgeInsets.symmetric(horizontal: 20 * v),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFFF3E2), Color(0xFFFFF8EE)]),
              borderRadius: BorderRadius.circular(20 * v),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 210 * v,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(price,
                              style: TextStyle(
                                  fontSize: 48 * v,
                                  height: 1.0,
                                  fontWeight: FontWeight.w700,
                                  color: _red,
                                  fontFamily: 'SourceHanSans')),
                          SizedBox(width: 2 * v),
                          Padding(
                            padding: EdgeInsets.only(bottom: 8 * v),
                            child: Text('元',
                                style: TextStyle(
                                    fontSize: 24 * v,
                                    height: 1.0,
                                    color: _red,
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                      SizedBox(height: 8 * v),
                      Text(sub,
                          style: TextStyle(
                              fontSize: 22 * v,
                              height: 1.0,
                              color: const Color(0xFF999999),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: 30 * v,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: _inkDark,
                              fontFamily: 'SourceHanSans')),
                      SizedBox(height: 14 * v),
                      Text('限部分场景可用',
                          style: TextStyle(
                              fontSize: 23 * v,
                              height: 1.0,
                              color: const Color(0xFF999999),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 推荐好券区 ====================

  List<Widget> _recommendSection(double u) {
    return [
      // 分隔行
      Positioned(
          left: 345 * u,
          top: 1709 * u,
          width: 110 * u,
          height: 1 * u,
          child: const ColoredBox(color: _line)),
      Positioned(
          left: 758 * u,
          top: 1709 * u,
          width: 120 * u,
          height: 1 * u,
          child: const ColoredBox(color: _line)),
      Positioned(
        left: 460 * u,
        top: 1695 * u,
        width: 30 * u,
        height: 30 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF8A65), Color(0xFFFF5252)],
            ),
            borderRadius: BorderRadius.circular(7 * u),
          ),
          child: Center(
            child: Text('¥',
                style: TextStyle(
                    fontSize: 20 * u,
                    height: 1.0,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'SourceHanSans')),
          ),
        ),
      ),
      _t('推荐好券', u, 502, 1710, 26, _inkDark, weight: FontWeight.w600),
      _t('券后更划算', u, 630, 1710, 22, _gray),
      _threeDots(u, 1180, 1710, _gray),
      // 出行优惠
      ..._recHeader(u, 1766, RImg.AliCardbagGroupAlipay, '出行优惠'),
      ..._recCard(
        u,
        top: 1803,
        bottom: 1993,
        price: '5',
        priceCx: 95,
        priceCy: 1873.5,
        priceSize: 50,
        yuanCx: 119,
        yuanCy: 1878.5,
        sub: '满0.1元可用',
        subCy: 1906,
        subLeft: 49,
        title: '顺风车商家券',
        titleCy: 1842.5,
        desc: '限顺风车可用',
        descCy: 1879,
        btnTop: 1840,
      ),
      // 生活缴费
      ..._recHeader(u, 1993, RImg.AliCardbagGroupUtility, '生活缴费'),
      ..._recCard(
        u,
        top: 2030,
        bottom: 2200,
        radiusBottom: false,
        price: '1',
        priceCx: 95,
        priceCy: 2100.5,
        priceSize: 50,
        yuanCx: 119,
        yuanCy: 2105.5,
        sub: '无门槛',
        subCy: 2133,
        subLeft: 75,
        title: '生活缴费红包',
        titleCy: 2069.5,
        desc: '缴费立减',
        descCy: 2106,
        btnTop: 2067,
      ),
      Positioned(
        left: 76 * u,
        top: 2200 * u,
        width: 1095 * u,
        height: 3 * u,
        child: const ColoredBox(color: Colors.white),
      ),
      ..._recCard(
        u,
        top: 2203,
        bottom: 2385,
        price: '3',
        priceCx: 95,
        priceCy: 2265.5,
        priceSize: 50,
        yuanCx: 119,
        yuanCy: 2270.5,
        sub: '无门槛',
        subCy: 2298,
        subLeft: 75,
        title: '电费红包',
        titleCy: 2234.5,
        desc: '缴电费可用',
        descCy: 2271,
        btnTop: 2232,
      ),
      // 支付宝小荷包
      ..._recHeader(u, 2385, RImg.AliCardbagGroupPocket, '支付宝小荷包'),
      ..._recCard(
        u,
        top: 2422,
        bottom: 2612,
        price: '0.38',
        priceCx: 95,
        priceCy: 2492.5,
        priceSize: 50,
        yuanCx: 146,
        yuanCy: 2497.5,
        sub: '满0.39元可用',
        subCy: 2525,
        subLeft: 43,
        title: '线上线下通用支付红包',
        titleCy: 2461.5,
        desc: '限小荷包支付可用',
        descCy: 2498,
        btnTop: 2459,
      ),
      // 应用商店专区（只露顶边）
      ..._recHeader(u, 2612, RImg.AliCardbagGroupAlipay, '应用商店专区'),
    ];
  }

  List<Widget> _recHeader(double u, double top, String icon, String title) {
    return [
      Positioned(
        left: 76 * u,
        top: top * u,
        width: 1095 * u,
        height: 37 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(28 * u)),
          ),
        ),
      ),
      Positioned(
        left: 88 * u,
        top: top * u,
        width: 36 * u,
        height: 36 * u,
        child: SecureImage.asset(icon, fit: BoxFit.contain),
      ),
      _t(title, u, 132, top + 18.5, 25, _inkDark, weight: FontWeight.w600),
    ];
  }

  List<Widget> _recCard(
    double u, {
    required double top,
    required double bottom,
    bool radiusBottom = true,
    required String price,
    required double priceCx,
    required double priceCy,
    required double priceSize,
    required double yuanCx,
    required double yuanCy,
    required String sub,
    required double subCy,
    required double subLeft,
    required String title,
    required double titleCy,
    required String desc,
    required double descCy,
    required double btnTop,
  }) {
    return [
      Positioned(
        left: 76 * u,
        top: top * u,
        width: 1095 * u,
        height: (bottom - top) * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _beige,
            borderRadius: radiusBottom
                ? BorderRadius.vertical(bottom: Radius.circular(28 * u))
                : BorderRadius.zero,
          ),
        ),
      ),
      _tc(price, u, priceCx, priceCy, priceSize, _red,
          width: 140, weight: FontWeight.w700),
      _tc('元', u, yuanCx, yuanCy, 24, _red, width: 40),
      _t(sub, u, subLeft, subCy, 22, _gray),
      _t(title, u, 198, titleCy, 30, _inkDark, weight: FontWeight.w600),
      _t(desc, u, 198, descCy, 24, _gray),
      _lingquButton(u, btnTop),
    ];
  }

  Widget _lingquButton(double u, double top) {
    return Positioned(
      left: 1056 * u,
      top: top * u,
      width: 115 * u,
      height: 39 * u,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFD9B35), Color(0xFFFEB76E)],
          ),
          borderRadius: BorderRadius.circular(19.5 * u),
        ),
        child: Center(
          child: Text(
            '立即领取',
            style: TextStyle(
              fontSize: 24 * u,
              height: 1.0,
              color: Colors.white,
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 神券 tab ====================

  static const List<List<String>> _cateItems = [
    ['附近美食', RImg.AliCardbagGridFood],
    ['大牌好券', RImg.AliCardbagGridBrand],
    ['天天领好礼', RImg.AliCardbagGridGift],
    ['超市便利', RImg.AliCardbagGridMarket],
    ['水果生鲜', RImg.AliCardbagGridFruit],
  ];
  static const List<double> _cateLefts = [16, 156, 295, 435, 574];
  static const List<double> _cateWidths = [140, 139, 140, 139, 140];

  List<Widget> _shenquanSection(double u) {
    final list = <Widget>[
      // 搜索栏
      Positioned(
        left: 17 * u,
        top: 179 * u,
        width: 978 * u,
        height: 62 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(31 * u),
            border: Border.all(color: const Color(0xFFF73456), width: 2 * u),
          ),
        ),
      ),
      _t('北京', u, 49, 209, 30, _inkDark, weight: FontWeight.w500),
      Positioned(
        left: 110 * u,
        top: 200 * u,
        width: 19 * u,
        height: 18 * u,
        child: SecureImage.asset(RImg.AliCardbagCaret, fit: BoxFit.contain),
      ),
      Positioned(
        left: 144 * u,
        top: 193 * u,
        width: 2 * u,
        height: 32 * u,
        child: const ColoredBox(color: Color(0xFFE5E5E5)),
      ),
      _t('附近美食', u, 167, 209, 30, const Color(0xFFB3B3B3)),
      // 搜索按钮
      Positioned(
        left: 891 * u,
        top: 183 * u,
        width: 88 * u,
        height: 52 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF73456),
            borderRadius: BorderRadius.circular(26 * u),
          ),
        ),
      ),
      _tc('搜索', u, 935, 209, 28, Colors.white,
          width: 88, weight: FontWeight.w600),
      // 订单
      Positioned(
        left: 1006 * u,
        top: 179 * u,
        width: 96 * u,
        height: 62 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(31 * u),
          ),
        ),
      ),
      _tc('订单', u, 1054, 209, 30, _inkDark, width: 96),
      // 分类
      Positioned(
        left: 1125 * u,
        top: 177 * u,
        width: 65 * u,
        height: 64 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18 * u),
          ),
        ),
      ),
      Positioned(
        left: 1139 * u,
        top: 191 * u,
        width: 36 * u,
        height: 36 * u,
        child: SecureImage.asset(RImg.AliCardbagScan, fit: BoxFit.contain),
      ),
    ];

    // 五个分类入口
    for (int i = 0; i < _cateItems.length; i++) {
      final left = _cateLefts[i];
      final w = _cateWidths[i];
      final cx = left + w / 2;
      list.add(Positioned(
        left: (cx - 42) * u,
        top: 283 * u,
        width: 84 * u,
        height: 84 * u,
        child: SecureImage.asset(_cateItems[i][1], fit: BoxFit.contain),
      ));
      list.add(_tc(_cateItems[i][0], u, cx, 375, 26, _inkDark, width: w));
    }

    // banner
    list.add(Positioned(
      left: 0,
      top: 418 * u,
      width: 1206 * u,
      height: 249 * u,
      child: SecureImage.asset(RImg.AliCardbagBanner, fit: BoxFit.fill),
    ));

    // 推荐 chips
    list.addAll([
      _t('推荐', u, 40, 712, 32, _red, weight: FontWeight.w700),
      Positioned(
        left: 39 * u,
        top: 733 * u,
        width: 46 * u,
        height: 5 * u,
        child: const ColoredBox(color: _red),
      ),
      _t('秋日神价节', u, 145, 722, 30, _red, weight: FontWeight.w500),
      _tc('奶茶咖啡', u, 393, 722, 30, _inkDark, width: 150),
      _tc('快餐小吃', u, 543.5, 722, 30, _inkDark, width: 151),
      _tc('烘焙甜点', u, 694, 722, 30, _inkDark, width: 150),
      _tc('火锅烧烤', u, 844.5, 722, 30, _inkDark, width: 151),
    ]);

    // 筛选行
    list.addAll(_filterPills(u));

    // 空状态卡片
    list.addAll([
      Positioned(
        left: 17 * u,
        top: 855 * u,
        width: 1172 * u,
        height: 477 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24 * u),
          ),
        ),
      ),
      Positioned(
        left: 510 * u,
        top: 985 * u,
        width: 186 * u,
        height: 134 * u,
        child: SecureImage.asset(RImg.AliCardbagEmpty, fit: BoxFit.contain),
      ),
      _tc('暂无可点的店', u, 603, 1148, 30, _gray, width: 240),
      Positioned(
        left: 554 * u,
        top: 1167 * u,
        width: 98 * u,
        height: 68 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(34 * u),
            border: Border.all(color: _blue, width: 2 * u),
          ),
        ),
      ),
      _tc('刷新', u, 603, 1201, 28, _blue, width: 98),
    ]);
    return list;
  }

  List<Widget> _filterPills(double u) {
    const pills = <List<double>>[
      [24, 146],
      [198, 162],
      [360, 200],
      [572, 182],
    ];
    final list = <Widget>[];
    for (final p in pills) {
      list.add(Positioned(
        left: p[0] * u,
        top: 784 * u,
        width: p[1] * u,
        height: 48 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24 * u),
          ),
        ),
      ));
    }
    list.addAll([
      _t('附近', u, 72, 808, 28, _inkDark),
      Positioned(
        left: 130 * u,
        top: 801 * u,
        width: 15 * u,
        height: 15 * u,
        child: SecureImage.asset(RImg.AliCardbagCaret, fit: BoxFit.contain),
      ),
      _tc('离我最近', u, 279.5, 808, 28, _inkDark, width: 162),
      _jianBadge(u, 383, 793),
      _t('2元无门槛', u, 415, 808, 28, _inkDark),
      _jianBadge(u, 585, 793),
      _t('满20减4', u, 617, 808, 28, _inkDark),
    ]);
    return list;
  }

  Widget _jianBadge(double u, double left, double top) {
    return Positioned(
      left: left * u,
      top: top * u,
      width: 27 * u,
      height: 30 * u,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF5343F),
          borderRadius: BorderRadius.circular(7 * u),
        ),
        child: Center(
          child: Text(
            '减',
            style: TextStyle(
              fontSize: 18 * u,
              height: 1.0,
              color: Colors.white,
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
      ),
    );
  }

  // ==================== 会员卡 tab ====================

  static const Map<String, String> _subIcons = {
    'coupon': RImg.AliCardbagEntryCoupon,
    'crown': RImg.AliCardbagEntryCrown,
    'points': RImg.AliCardbagEntryPoints,
    'truck': RImg.AliCardbagEntryTruck,
    'wallet': RImg.AliCardbagEntryWallet,
  };

  List<Widget> _memberSection(double u) {
    final list = <Widget>[];
    void card(
      double top,
      double h,
      String title, {
      String? tag,
      String? inline,
      List<List<String>>? subs,
    }) {
      list.add(Positioned(
        left: 16 * u,
        top: top * u,
        width: 1174 * u,
        height: h * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF3F1), Color(0xFFFFFFFF)],
            ),
            borderRadius: BorderRadius.circular(24 * u),
          ),
        ),
      ));
      // 左侧红色会员卡图标
      list.add(Positioned(
        left: 43 * u,
        top: (top + 21) * u,
        width: 54 * u,
        height: 54 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF5343F),
            borderRadius: BorderRadius.circular(12 * u),
          ),
          child: Center(
            child: Container(
              width: 30 * u,
              height: 22 * u,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4 * u),
              ),
              child: Align(
                alignment: const Alignment(0, 0.6),
                child: Container(
                  height: 6 * u,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5343F),
                    borderRadius: BorderRadius.circular(2 * u),
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      list.add(_t(title, u, 118, top + (h > 120 ? 44 : 38), 32, _inkDark,
          weight: FontWeight.w600));
      if (tag != null) {
        list.add(Positioned(
          left: 232 * u,
          top: (top + 27) * u,
          width: 58 * u,
          height: 34 * u,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFF0E7DD),
              borderRadius: BorderRadius.circular(6 * u),
            ),
            child: Center(
              child: Text(
                tag,
                style: TextStyle(
                  fontSize: 22 * u,
                  height: 1.0,
                  color: const Color(0xFF6B4E2E),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
          ),
        ));
      }
      if (inline != null) {
        list.add(_t(inline, u, 118, top + 76, 24, _gray));
      }      if (subs != null) {
        for (int i = 0; i < subs.length; i++) {
          final ix = 88.0 + i * 222;
          list.add(Positioned(
            left: ix * u,
            top: (top + 103) * u,
            width: 31 * u,
            height: 30 * u,
            child: SecureImage.asset(_subIcons[subs[i][1]]!,
                fit: BoxFit.contain),
          ));
          list.add(_t(subs[i][0], u, ix + 40, top + 118, 24, _gray));
        }
      }
      // 右侧箭头
      list.add(Positioned(
        left: 1137 * u,
        top: (top + 35) * u,
        width: 19 * u,
        height: 27 * u,
        child: SecureImage.asset(RImg.AliCardbagArrowRight,
            fit: BoxFit.contain),
      ));
    }

    card(181, 159, '鲜果会员', tag: 'VIP1', subs: [
      ['领券中心', 'coupon'],
      ['会员专享', 'crown'],
    ]);
    card(353, 100, '便利店会员', inline: '积分：0      余额：0');
    card(466, 159, '汉堡超级会员卡', subs: [
      ['会员中心', 'crown'],
      ['我的券', 'coupon'],
    ]);
    card(638, 159, '咖啡集享卡', subs: [
      ['积分', 'points'],
      ['会员中心', 'crown'],
    ]);
    card(809, 159, '披萨会员卡', subs: [
      ['积分', 'points'],
      ['会员中心', 'crown'],
    ]);
    card(981, 100, '面馆');
    card(1095, 100, '茶饮');
    card(1208, 159, '外送会员', subs: [
      ['外送点单', 'truck'],
      ['会员特惠', 'crown'],
    ]);
    card(1380, 159, '炸鸡会员', subs: [
      ['积分', 'points'],
      ['我的卡包', 'wallet'],
      ['积分兑换', 'points'],
    ]);
    card(1551, 159, '超市会员卡', subs: [
      ['领券中心', 'coupon'],
      ['会员中心', 'crown'],
    ]);
    return list;
  }

  // ==================== 票 tab ====================

  List<Widget> _ticketSection(double u) {
    const rows = <List<Object>>[
      ['飞机票 / 火车票 / 汽车票', RImg.AliCardbagTicketTravel, 343.0, 371.0],
      ['电影票/演出票/话剧票', RImg.AliCardbagTicketShow, 422.0, 449.0],
      ['门票 / 景点票', RImg.AliCardbagTicketScenic, 500.0, 528.0],
    ];
    final list = <Widget>[
      // 可用票卡片
      Positioned(
        left: 16 * u,
        top: 181 * u,
        width: 1174 * u,
        height: 405 * u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24 * u),
          ),
        ),
      ),
      _t('可用票', u, 50, 220, 32, _inkDark, weight: FontWeight.w600),
      _t('你还没有以下可用票', u, 40, 290, 26, _gray),
    ];
    for (final r in rows) {
      list.add(Positioned(
        left: 36 * u,
        top: (r[2] as double) * u,
        width: 56 * u,
        height: 56 * u,
        child: SecureImage.asset(r[1] as String, fit: BoxFit.contain),
      ));
      list.add(_t(r[0] as String, u, 116, r[3] as double, 29, _inkDark));
    }
    list.addAll([
      // 发票行
      Positioned(
        left: 0,
        top: 603 * u,
        width: 1206 * u,
        height: 97 * u,
        child: const ColoredBox(color: Colors.white),
      ),
      _t('发票', u, 28, 651, 30, _inkDark),
      _tc('查看全部', u, 1085, 651, 26, _gray, width: 130),
      Positioned(
        left: 1150 * u,
        top: 641 * u,
        width: 15 * u,
        height: 21 * u,
        child: SecureImage.asset(RImg.AliCardbagArrowRight, fit: BoxFit.contain),
      ),
      _tc('已经到底了', u, 603, 760, 26, const Color(0xFFBBBBBB), width: 200),
    ]);
    return list;
  }

  // ==================== 文本工具 ====================

  Widget _t(
    String s,
    double u,
    double inkLeft,
    double inkCenterY,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
  }) {
    return Positioned(
      left: (inkLeft - size * 0.06) * u,
      top: (inkCenterY - size * _inkY) * u,
      child: Text(
        s,
        style: TextStyle(
          fontSize: size * u,
          height: 1.0,
          color: color,
          fontWeight: weight,
          fontFamily: 'SourceHanSans',
        ),
      ),
    );
  }

  Widget _tc(
    String s,
    double u,
    double cx,
    double cy,
    double size,
    Color color, {
    required double width,
    FontWeight weight = FontWeight.w400,
  }) {
    return Positioned(
      left: (cx - width / 2) * u,
      top: (cy - size * _inkY) * u,
      width: width * u,
      child: Text(
        s,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size * u,
          height: 1.0,
          color: color,
          fontWeight: weight,
          fontFamily: 'SourceHanSans',
        ),
      ),
    );
  }
}

/// 竖向虚线
class _DashedVLine extends StatelessWidget {
  const _DashedVLine({required this.u, required this.height});
  final double u;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(2 * u, height),
      painter: _DashPainter(u),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.u);
  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..strokeWidth = 2 * u
      ..strokeCap = StrokeCap.round;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(Offset(size.width / 2, y),
          Offset(size.width / 2, y + 6 * u), p);
      y += 12 * u;
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => oldDelegate.u != u;
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 菜鸟（ali-cainiao）子页面。
///
/// 所有位置/尺寸均以原版 APK 在 1206×2622 截图上的实测像素为准：
/// 顶部蓝底 `#0066FC` 0..434、工具白卡 y347..485、任务金卡 y510..799、
/// 在途包裹白卡 y824..1960、两张商品图 y1991..2512、底部导航 y2513..2622。
class ZfbCainiaoPage extends StatelessWidget {
  const ZfbCainiaoPage({super.key});

  static const _blue = Color(0xFF0066FC);
  static const _pageBg = Color(0xFFF0F4F5);
  static const _ink = Color(0xFF202020);
  static const _gray = Color(0xFF858885);
  static const _sub = Color(0xFF555555);
  static const _link = Color(0xFF1166F0);

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final extraTop = iosTopExtra(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamily: 'SourceHanSans',
          decoration: TextDecoration.none,
          decorationColor: Colors.transparent,
        ),
        child: Scaffold(
          backgroundColor: _pageBg,
          body: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      _header(context, u, extraTop),
                      SizedBox(height: 25 * u),
                      _taskCard(u),
                      SizedBox(height: 25 * u),
                      _parcelCard(u),
                      SizedBox(height: 31 * u),
                      _products(u),
                      SizedBox(height: 109 * u),
                    ],
                  ),
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 0, child: _nav(context, u)),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- 工具

  TextStyle _ts(
    double size,
    double u, {
    Color color = _ink,
    FontWeight weight = FontWeight.normal,
  }) =>
      TextStyle(
        fontSize: size * u,
        color: color,
        fontWeight: weight,
        height: 1.0,
        fontFamily: 'SourceHanSans',
      );

  Widget _img(String asset, double w, double h, double u, {BoxFit fit = BoxFit.fill}) =>
      SecureImage.asset(asset, width: w * u, height: h * u, fit: fit);

  Widget _tap(VoidCallback onTap, Widget child) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      );

  // ---------------------------------------------------------------- 顶部

  Widget _header(BuildContext context, double u, [double extraTop = 0]) {
    return SizedBox(
      height: 485 * u + extraTop,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 蓝色底：原版 0..434（工具白卡压在蓝底上，白卡底边 485 落在灰底）
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 434 * u + extraTop,
            child: Container(color: _blue),
          ),
          Positioned.fill(
            top: extraTop,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 返回：原版箭头墨迹 x37..55 y94..126
                Positioned(
                  left: 24 * u,
                  top: 81 * u,
                  child: _tap(
                    () => Navigator.maybePop(context),
                    SizedBox(
                      width: 70 * u,
                      height: 70 * u,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 10 * u,
                            top: 10 * u,
                            child: _img(RImg.xingtuAliCainiaoBack, 26, 39, u, fit: BoxFit.contain),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 67 * u,
                  top: 99 * u,
                  child: Text('菜鸟',
                      style: _ts(36, u, color: Colors.white, weight: FontWeight.w600)),
                ),
                // 右上「···」+ 相机胶囊：原版 x1041..1175 y85..135
                Positioned(left: 1041 * u, top: 85 * u, child: _cap(u)),
                // 搜索条：原版 x32..1174 y151..209
                Positioned(left: 32 * u, top: 151 * u, child: _searchBar(u)),
                // 三个入口
                _entry(u, 128, RImg.xingtuAliCainiaoEntryTake, '取包裹'),
                _entry(u, 517, RImg.xingtuAliCainiaoEntrySend, '寄包裹'),
                _entry(u, 904, RImg.xingtuAliCainiaoEntryCoupon, '卡券包'),
                // 「1元起」角标（寄包裹上方）
                Positioned(
                  left: 537 * u,
                  top: 208 * u,
                  child: Container(
                    width: 86 * u,
                    height: 40 * u,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFD5C5A),
                      borderRadius: BorderRadius.circular(20 * u),
                    ),
                    child: Text('1元起', style: _ts(24, u, color: Colors.white)),
                  ),
                ),
                // 工具白卡：原版 x24..1181 y347..485
                Positioned(left: 24 * u, top: 347 * u, child: _toolsCard(u)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _entry(double u, double left, String asset, String label) {
    return Positioned(
      left: left * u,
      top: 256 * u,
      child: _tap(
        () {},
        Row(
          children: [
            _img(asset, 57, 46, u, fit: BoxFit.contain),
            SizedBox(width: 18 * u),
            Text(label, style: _ts(34, u, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _cap(double u) {
    return SizedBox(
      width: 134 * u,
      height: 51 * u,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0048B2),
                borderRadius: BorderRadius.circular(25.5 * u),
              ),
            ),
          ),
          Positioned(
            left: 14 * u,
            top: 18 * u,
            child: _img(RImg.xingtuAliCainiaoCapMore, 41, 15, u, fit: BoxFit.contain),
          ),
          Positioned(
            right: 19 * u,
            top: 11 * u,
            child: Container(
              width: 30 * u,
              height: 30 * u,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Center(
                child: Container(
                  width: 14 * u,
                  height: 14 * u,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF0048B2), width: 2.5 * u),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar(double u) {
    return SizedBox(
      width: 1142 * u,
      height: 58 * u,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(29 * u),
              ),
            ),
          ),
          Positioned(
            left: 25 * u,
            top: 16 * u,
            child: _img(RImg.xingtuAliCainiaoSearch, 31, 31, u, fit: BoxFit.contain),
          ),
          Positioned(
            left: 79 * u,
            top: 22 * u,
            child: Text('全网包裹一键查', style: _ts(28, u, color: _gray)),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 109 * u,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _blue,
                borderRadius: BorderRadius.circular(29 * u),
              ),
              child: Text('搜索', style: _ts(28, u, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolsCard(double u) {
    const tools = [
      (RImg.xingtuAliCainiaoToolHappy, '欢乐赢红包'),
      (RImg.xingtuAliCainiaoToolRecycle, '菜鸟回收'),
      (RImg.xingtuAliCainiaoToolPoints, '裹酱积分'),
      (RImg.xingtuAliCainiaoToolLottery, '每日抽奖'),
      (RImg.xingtuAliCainiaoToolPlanet, '包裹星球'),
    ];
    return Container(
      width: 1158 * u,
      height: 138 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26 * u),
      ),
      child: Row(
        children: [
          for (final t in tools)
            Expanded(
              child: _tap(
                () {},
                Column(
                  children: [
                    SizedBox(height: 16 * u),
                    _img(t.$1, 100, 75, u, fit: BoxFit.contain),
                    SizedBox(height: 2 * u),
                    Text(t.$2, style: _ts(28, u)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- 金卡

  Widget _taskCard(double u) {
    return SizedBox(
      height: 289 * u,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24 * u),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20 * u),
          child: _img(RImg.xingtuAliCainiaoTaskCard, 1158, 289, u),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- 包裹白卡

  Widget _parcelCard(double u) {
    return Container(
      width: 1158 * u,
      height: 1136 * u,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20 * u),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 24 * u,
            top: 31 * u,
            child: Text('在途包裹',
                style: _ts(34, u, color: const Color(0xFF111415), weight: FontWeight.w600)),
          ),
          Positioned(
            left: 206 * u,
            top: 33 * u,
            child: Row(
              children: [
                Text('收件', style: _ts(30, u, color: _link)),
                SizedBox(width: 4 * u),
                Text('6', style: _ts(26, u, color: _link)),
                SizedBox(width: 26 * u),
                Text('寄退', style: _ts(30, u, color: const Color(0xFF333333))),
                SizedBox(width: 4 * u),
                Text('0', style: _ts(26, u, color: const Color(0xFF333333))),
              ],
            ),
          ),
          // 添加入口：原版胶囊底 x984..1155 y843..889
          Positioned(right: 26 * u, top: 19 * u, child: _addPill(u)),
          // 四个状态：原版基线带 y929..954
          for (final e in const [
            ('派送中', '0', 23.0),
            ('运输中', '0', 285.0),
            ('未发货', '1', 594.0),
            ('已签收', '5', 879.0),
          ])
            Positioned(
              left: e.$3 * u,
              top: 108 * u,
              child: Row(
                children: [
                  Text(e.$1, style: _ts(28, u, color: _gray)),
                  SizedBox(width: 6 * u),
                  Text(e.$2, style: _ts(28, u, color: _sub)),
                ],
              ),
            ),

          // —— 待领取（营销）行：原版 y1004..1165
          Positioned(
            left: 24 * u,
            top: 180 * u,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12 * u),
              child: _img(RImg.xingtuAliCainiaoPromoThumb, 162, 162, u, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            left: 207 * u,
            top: 209 * u,
            child: Text('你有一个包裹待领取',
                style: _ts(32, u, weight: FontWeight.w600)),
          ),
          Positioned(
            left: 207 * u,
            top: 261 * u,
            child: Text('星图家用气垫纸抽纸巾悬挂式整箱家庭装', style: _ts(27, u, color: _sub)),
          ),
          Positioned(
            left: 207 * u,
            top: 299 * u,
            child: Container(
              height: 34 * u,
              padding: EdgeInsets.symmetric(horizontal: 14 * u),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDF1),
                borderRadius: BorderRadius.circular(8 * u),
              ),
              child: Text('不喜欢，换一个 ›',
                  style: _ts(24, u, color: const Color(0xFFFF3B5C))),
            ),
          ),
          // 免费领取（原版蓝色胶囊 x945..1160 y1103..1168）
          Positioned(
            left: 920 * u,
            top: 271 * u,
            child: _tap(() {}, _img(RImg.xingtuAliCainiaoPromoButton, 219, 108, u, fit: BoxFit.contain)),
          ),
          Positioned(
            left: 1126 * u,
            top: 178 * u,
            child: _tap(() {},
                _img(RImg.xingtuAliCainiaoCapClose, 34, 34, u, fit: BoxFit.contain)),
          ),

          // —— 已下单行：原版 y1215..1347
          Positioned(
            left: 24 * u,
            top: 391 * u,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12 * u),
              child: _img(RImg.xingtuAliCainiaoThumbBox, 132, 132, u, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            left: 178 * u,
            top: 399 * u,
            child: Text('已下单', style: _ts(32, u, weight: FontWeight.w600)),
          ),
          Positioned(
            left: 178 * u,
            top: 442 * u,
            child: Text('星图商城 | 买给【示例用户】的包裹', style: _ts(27, u, color: _sub)),
          ),
          Positioned(
            left: 1108 * u,
            top: 426 * u,
            child: _img(RImg.xingtuAliCainiaoMore, 28, 52, u, fit: BoxFit.contain),
          ),

          // —— 近3日签收
          Positioned(
            left: 27 * u,
            top: 570 * u,
            child: Text('近3日签收', style: _ts(32, u, weight: FontWeight.w600)),
          ),

          // —— 已签收 #1：原版 y1455..1587
          Positioned(
            left: 24 * u,
            top: 631 * u,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12 * u),
              child: _img(RImg.xingtuAliCainiaoThumbJars, 132, 132, u, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            left: 178 * u,
            top: 639 * u,
            child: Text('已签收', style: _ts(32, u, weight: FontWeight.w600)),
          ),
          Positioned(
            left: 178 * u,
            top: 683 * u,
            child: Text('星图商城 | 买给【示例用户】的示例牌芝麻酱组合',
                style: _ts(27, u, color: _sub)),
          ),
          Positioned(
            left: 178 * u,
            top: 727 * u,
            child: Text('星图速递 | XT3100000000001', style: _ts(27, u, color: _sub)),
          ),
          Positioned(
            left: 1108 * u,
            top: 666 * u,
            child: _img(RImg.xingtuAliCainiaoMore, 28, 52, u, fit: BoxFit.contain),
          ),

          // —— 已签收 #2：原版 y1635..1766
          Positioned(
            left: 24 * u,
            top: 811 * u,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12 * u),
              child: _img(RImg.xingtuAliCainiaoThumbSesame, 132, 132, u, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            left: 178 * u,
            top: 819 * u,
            child: Text('已签收', style: _ts(32, u, weight: FontWeight.w600)),
          ),
          Positioned(
            left: 178 * u,
            top: 863 * u,
            child: Text('示例商城 | 买给【示例用户】的包邮 星图芝麻酱',
                style: _ts(27, u, color: _sub)),
          ),
          Positioned(
            left: 178 * u,
            top: 906 * u,
            child: Text('示例速递 | XT7600000000002', style: _ts(27, u, color: _sub)),
          ),
          Positioned(
            left: 1108 * u,
            top: 846 * u,
            child: _img(RImg.xingtuAliCainiaoMore, 28, 52, u, fit: BoxFit.contain),
          ),

          // —— 前往菜鸟App授权
          Positioned(
            right: 26 * u,
            top: 962 * u,
            child: _tap(() {}, Icon(Icons.close, size: 28 * u, color: const Color(0xFFC8C8C8))),
          ),
          Positioned(
            left: 26 * u,
            top: 1003 * u,
            child: Text('前往菜鸟App授权导入示例快递公司包裹', style: _ts(28, u)),
          ),
          Positioned(
            right: 51 * u,
            top: 999 * u,
            child: _tap(
              () {},
              Row(
                children: [
                  Text('去导入', style: _ts(27, u, color: _link)),
                  SizedBox(width: 4 * u),
                  _img(RImg.xingtuAliCainiaoGoArrow, 20, 27, u, fit: BoxFit.contain),
                ],
              ),
            ),
          ),

          // —— 查看全部包裹
          Positioned(
            left: 25 * u,
            top: 1086 * u,
            child: Text('查看全部包裹', style: _ts(28, u, weight: FontWeight.w600)),
          ),
          Positioned(
            right: 30 * u,
            top: 1080 * u,
            child: _tap(() {},
                _img(RImg.xingtuAliCainiaoRowArrow, 19, 27, u, fit: BoxFit.contain)),
          ),
        ],
      ),
    );
  }

  Widget _addPill(double u) {
    return Container(
      height: 46 * u,
      padding: EdgeInsets.symmetric(horizontal: 14 * u),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(23 * u),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _img(RImg.xingtuAliCainiaoAddPlus, 30, 30, u, fit: BoxFit.contain),
          SizedBox(width: 6 * u),
          Text('添加包裹', style: _ts(26, u)),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- 商品图

  Widget _products(double u) {
    return SizedBox(
      height: 521 * u,
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 24 * u),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20 * u),
              child: _img(RImg.xingtuAliCainiaoProductDemoA, 579, 521, u, fit: BoxFit.cover),
            ),
          ),
          SizedBox(width: 18 * u),
          ClipRRect(
            borderRadius: BorderRadius.circular(20 * u),
            child: _img(RImg.xingtuAliCainiaoProductDemoB, 561, 521, u, fit: BoxFit.cover),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- 底部导航

  Widget _nav(BuildContext context, double u) {
    const tabs = [
      (RImg.xingtuAliCainiaoNavHome, '首页', true),
      (RImg.xingtuAliCainiaoNavDiscover, '发现', false),
      (RImg.xingtuAliCainiaoNavTicket, '寄件券', false),
      (RImg.xingtuAliCainiaoNavMe, '我的', false),
    ];
    return Container(
      height: 109 * u,
      color: Colors.white,
      child: Row(
        children: [
          for (final t in tabs)
            Expanded(
              child: _tap(
                // 首页 = 退出菜鸟页返回支付宝首页
                () {
                  if (t.$3) Navigator.maybePop(context);
                },
                Column(
                  children: [
                    SizedBox(height: 17 * u),
                    _img(t.$1, 58, 43, u, fit: BoxFit.contain),
                    SizedBox(height: 11 * u),
                    Text(t.$2,
                        style: _ts(24, u, color: t.$3 ? _link : const Color(0xFF7B8C92))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

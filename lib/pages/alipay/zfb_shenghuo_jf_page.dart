import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 小支首页 → 生活缴费（原版 1080px 截图实测坐标重建）
class ZfbShenghuoJfPage extends StatefulWidget {
  const ZfbShenghuoJfPage({super.key});

  @override
  State<ZfbShenghuoJfPage> createState() => _ZfbShenghuoJfPageState();
}

class _ZfbShenghuoJfPageState extends State<ZfbShenghuoJfPage> {
  int _tab = 1;

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    // 以原版 1080px 截图像素值直接书写，d() 换算到 1206 设计基准
    double d(double px) => px * (1206 / 1080) * u;
    final extraTop = iosTopExtra(context);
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
            // ======== 顶部橙色渐变背景 ========
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: d(540) + extraTop,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFF4A035),
                      Color(0xFFF6B155),
                      Color(0xFFFADFAE),
                      Color(0xFFFDF3E2),
                    ],
                    stops: [0.0, 0.28, 0.68, 1.0],
                  ),
                ),
              ),
            ),

            Positioned.fill(
              top: extraTop,
              child: Stack(
                children: [
            // ======== 标题栏 ========
            Positioned(
              top: d(94),
              left: d(30),
              right: d(28),
              height: d(72),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: d(4),
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Icon(Icons.arrow_back_ios_new_rounded,
                          size: d(38), color: const Color(0xFF1A1A1A)),
                    ),
                  ),
                  Positioned(
                    left: d(80),
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Text('生活缴费',
                          style: TextStyle(
                              fontSize: d(47),
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                  // 能量胶囊
                  Positioned(
                    left: d(326),
                    top: d(5),
                    height: d(62),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '缴电水燃得绿色能量'),
                      child: Container(
                        padding: EdgeInsets.only(
                            left: d(8), right: d(8), top: d(4), bottom: d(4)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7FFDA),
                          borderRadius: BorderRadius.circular(d(31)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SecureImage.asset(RImg.AliUtilitiesEnergyIcon,
                                width: d(50), height: d(50),
                                fit: BoxFit.contain),
                            SizedBox(width: d(6)),
                            Text('缴电水燃得绿色能量',
                                style: TextStyle(
                                    fontSize: d(29),
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2B8F16),
                                    fontFamily: 'SourceHanSans')),
                            SizedBox(width: d(6)),
                            _dualCircle(d(44)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // 右侧更多胶囊
                  Positioned(
                    right: 0,
                    top: d(5),
                    width: d(194),
                    height: d(62),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xF2FFFFFF),
                        borderRadius: BorderRadius.circular(d(31)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Icon(Icons.more_horiz,
                              size: d(42), color: const Color(0xFF1A1A1A)),
                          Container(
                              width: d(2),
                              height: d(28),
                              color: const Color(0xFFDDDDDD)),
                          Icon(Icons.radio_button_checked,
                              size: d(40), color: const Color(0xFF1A1A1A)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ======== 顶部 Banner ========
            Positioned(
              top: d(170),
              left: 0,
              right: 0,
              height: d(352),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '生活缴费得能量'),
                child: SecureImage.asset(RImg.AliUtilitiesBanner, fit: BoxFit.fill),
              ),
            ),

            // ======== 白色圆角面板 ========
            Positioned(
              top: d(525),
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(d(40))),
                child: Container(
                  color: const Color(0xFFF3F6F7),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            children: [
                              // tabs
                              Container(
                                height: d(148),
                                width: double.infinity,
                                color: const Color(0xFFFBFBFB),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    _tabItem(d, 213, '全部', 0),
                                    _tabItem(d, 460, '我家', 1),
                                    _tabItem(d, 713, '房东', 2),
                                    Positioned(
                                      right: d(26),
                                      top: d(44),
                                      child: Icon(Icons.menu,
                                          size: d(46),
                                          color: const Color(0xFF1A1A1A)),
                                    ),
                                  ],
                                ),
                              ),
                              // 积分提示条
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: d(27)),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      height: d(97),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF6F7F8),
                                        borderRadius:
                                            BorderRadius.circular(d(20)),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: d(22)),
                                      child: Row(
                                        children: [
                                          _coinIcon(d),
                                          SizedBox(width: d(16)),
                                          Expanded(
                                            child: Text.rich(
                                              TextSpan(children: [
                                                TextSpan(
                                                    text: '缴电费用支付宝积分，',
                                                    style: TextStyle(
                                                        fontSize: d(34),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: const Color(
                                                            0xFF1A1A1A),
                                                        fontFamily:
                                                            'SourceHanSans')),
                                                TextSpan(
                                                    text: '100积分可抵0.50元',
                                                    style: TextStyle(
                                                        fontSize: d(34),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: const Color(
                                                            0xFFFF2D3A),
                                                        fontFamily:
                                                            'SourceHanSans')),
                                              ]),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          SizedBox(width: d(10)),
                                          Icon(Icons.info_outline,
                                              size: d(36),
                                              color: const Color(0xFF999999)),
                                        ],
                                      ),
                                    ),
                                    Positioned(
                                      right: d(10),
                                      top: 0,
                                      child: Container(
                                        width: d(44),
                                        height: d(44),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFDFE3E6),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.close,
                                            size: d(28),
                                            color: const Color(0xFF7A7F85)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: d(46)),
                              // 4 张缴费卡
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: d(20)),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _billCard(
                                            d,
                                            icon: RImg.AliUtilitiesBolt,
                                            title: '电费',
                                            link: '查看详情',
                                            desc: '*图电力 | *185号',
                                          ),
                                        ),
                                        SizedBox(width: d(23)),
                                        Expanded(
                                          child: _billCard(
                                            d,
                                            icon: RImg.AliUtilitiesDrop,
                                            title: '水费',
                                            link: '查看详情',
                                            desc: '*水公司 | *088号',
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: d(23)),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _billCard(
                                            d,
                                            icon: RImg.AliUtilitiesFlame,
                                            title: '燃气费',
                                            link: '去添加  >',
                                            desc: '',
                                          ),
                                        ),
                                        SizedBox(width: d(23)),
                                        Expanded(
                                          child: _billCard(
                                            d,
                                            icon: RImg.AliUtilitiesPlus,
                                            title: '新增缴费',
                                            link: '',
                                            desc: '电水燃、充电桩、\n有线电视等',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: d(20)),
                              // 工具行
                              Container(
                                margin:
                                    EdgeInsets.symmetric(horizontal: d(20)),
                                height: d(216),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(d(24)),
                                ),
                                child: Row(
                                  children: [
                                    _toolItem(d, RImg.AliUtilitiesToolAccount, '户号管理'),
                                    _toolItem(d, RImg.AliUtilitiesToolRecords, '缴费记录'),
                                    _toolItem(d, RImg.AliUtilitiesToolAuto, '自动缴费'),
                                    _toolItem(d, RImg.AliUtilitiesToolUsage, '用能明细'),
                                  ],
                                ),
                              ),
                              SizedBox(height: d(21)),
                              // 阿宝 banner
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: d(20)),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => showAppToast(context, '缴电费领红包'),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(d(20)),
                                    child: SecureImage.asset(
                                        RImg.AliUtilitiesAbaoBanner,
                                        width: double.infinity,
                                        height: d(257),
                                        fit: BoxFit.fill),
                                  ),
                                ),
                              ),
                              SizedBox(height: d(27)),
                              // 热门服务
                              Container(
                                margin:
                                    EdgeInsets.symmetric(horizontal: d(20)),
                                padding: EdgeInsets.fromLTRB(
                                    d(36), d(38), d(30), d(30)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(d(24)),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('热门服务',
                                            style: TextStyle(
                                                fontSize: d(46),
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF1A1A1A),
                                                fontFamily: 'SourceHanSans')),
                                        Row(
                                          children: [
                                            Text('全部',
                                                style: TextStyle(
                                                    fontSize: d(36),
                                                    color: const Color(
                                                        0xFF8C8C8C),
                                                    fontFamily:
                                                        'SourceHanSans')),
                                            Icon(Icons.chevron_right,
                                                size: d(40),
                                                color: const Color(0xFF8C8C8C)),
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: d(40)),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _hotItem(d, '电费查缴', true),
                                        ),
                                        SizedBox(width: d(20)),
                                        Expanded(
                                          child: _hotItem(d, '电子账单查询', false),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: d(140)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

                ],
              ),
            ),

            // ======== 底部导航 ========
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: d(124),
              child: Container(
                color: Colors.white,
                child: Row(
                  children: [
                    _navItem(d, RImg.AliUtilitiesNavHome, '首页', true),
                    _navItem(d, RImg.AliUtilitiesNavGold, '好家缴费金', false),
                    _navItem(d, RImg.AliUtilitiesNavNews, '生活资讯', false),
                    _navItem(d, RImg.AliUtilitiesNavMe, '我的', false),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dualCircle(double s) {
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: s * 0.05,
            child: Container(
              width: s * 0.52,
              height: s * 0.52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1A1A1A), width: s * 0.1),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: s * 0.05,
            child: Container(
              width: s * 0.52,
              height: s * 0.52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1A1A1A), width: s * 0.1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(double Function(double) d, double cx, String label, int idx) {
    final active = _tab == idx;
    return Positioned(
      left: d(cx - 60),
      top: 0,
      width: d(120),
      height: d(148),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = idx),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: d(10)),
              child: Text(label,
                  style: TextStyle(
                      fontSize: d(40),
                      height: 1.0,
                      fontWeight:
                          active ? FontWeight.w600 : FontWeight.w400,
                      color: active
                          ? const Color(0xFF1A1A1A)
                          : const Color(0xFF555555),
                      fontFamily: 'SourceHanSans')),
            ),
            SizedBox(height: d(16)),
            Container(
              width: d(46),
              height: d(6),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF1677FF) : Colors.transparent,
                borderRadius: BorderRadius.circular(d(3)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coinIcon(double Function(double) d) {
    return Container(
      width: d(48),
      height: d(48),
      decoration: const BoxDecoration(
        color: Color(0xFFF7C948),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text('¥',
          style: TextStyle(
              fontSize: d(28),
              height: 1.0,
              fontWeight: FontWeight.w700,
              color: Colors.white)),
    );
  }

  Widget _billCard(
    double Function(double) d, {
    required String icon,
    required String title,
    required String link,
    required String desc,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, title),
      child: Container(
        height: d(284),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(d(24)),
        ),
        padding: EdgeInsets.fromLTRB(d(44), d(40), d(20), 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SecureImage.asset(icon, width: d(54), height: d(54), fit: BoxFit.contain),
            SizedBox(width: d(32)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: d(2)),
                  Text(title,
                      style: TextStyle(
                          fontSize: d(43),
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                          fontFamily: 'SourceHanSans')),
                  if (link.isNotEmpty) ...[
                    SizedBox(height: d(30)),
                    Text(link,
                        style: TextStyle(
                            fontSize: d(40),
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6E9BFF),
                            fontFamily: 'SourceHanSans')),
                  ],
                  if (desc.isNotEmpty) ...[
                    SizedBox(height: link.isEmpty ? d(34) : d(38)),
                    Text(desc,
                        style: TextStyle(
                            fontSize: d(34),
                            height: 1.45,
                            color: const Color(0xFF9A9A9A),
                            fontFamily: 'SourceHanSans')),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolItem(double Function(double) d, String icon, String label) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, label),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SecureImage.asset(icon, width: d(76), height: d(76), fit: BoxFit.contain),
            SizedBox(height: d(16)),
            Text(label,
                style: TextStyle(
                    fontSize: d(37),
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  Widget _hotItem(double Function(double) d, String label, bool coin) {
    return Container(
      height: d(108),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F8FA),
        borderRadius: BorderRadius.circular(d(20)),
      ),
      padding: EdgeInsets.symmetric(horizontal: d(20)),
      child: Row(
        children: [
          Container(
            width: d(62),
            height: d(62),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF4E9CFF), Color(0xFF1B6EF3)],
              ),
              borderRadius: BorderRadius.circular(d(14)),
            ),
            alignment: Alignment.center,
            child: coin
                ? Text('¥',
                    style: TextStyle(
                        fontSize: d(38),
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Colors.white))
                : Icon(Icons.receipt_long,
                    size: d(38), color: Colors.white),
          ),
          SizedBox(width: d(18)),
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: d(40),
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
      double Function(double) d, String icon, String label, bool active) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SecureImage.asset(icon, width: d(54), height: d(54), fit: BoxFit.contain),
            SizedBox(height: d(8)),
            Text(label,
                style: TextStyle(
                    fontSize: d(34),
                    height: 1.0,
                    fontWeight:
                        active ? FontWeight.w600 : FontWeight.w400,
                    color: active
                        ? const Color(0xFF1677FF)
                        : const Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }
}

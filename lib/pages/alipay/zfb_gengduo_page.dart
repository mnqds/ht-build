import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_chuxing_page.dart';
import 'zfb_mobile_hall_page.dart';
import 'zfb_shenghuo_jf_page.dart';
import '../../res/secure_assets.dart';

const String _gold = 'assets/img/ali_gold_';
const String _g2 = 'assets/img/ali_gold2_';

/// 小支首页 → 更多服务（原版 1080px 截图实测坐标重建）
class ZfbGengduoPage extends StatefulWidget {
  const ZfbGengduoPage({super.key});

  @override
  State<ZfbGengduoPage> createState() => _ZfbGengduoPageState();
}

class _ZfbGengduoPageState extends State<ZfbGengduoPage> {
  int _recentTab = 0;
  int _category = 0;

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    double d(double px) => px * (1206 / 1080) * u;
    final statusTop = MediaQuery.paddingOf(context).top;
    final headerTop = statusTop > d(60) ? statusTop : d(60);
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
            // 顶部米色渐变背景
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: d(900),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFF4ECDF),
                      Color(0xFFEFEEE9),
                      Color(0xFFEFF3F5),
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  // ======== 标题栏 ========
                  SizedBox(
                    height: headerTop + d(116),
                    child: Stack(
                      children: [
                        Positioned(
                          left: d(34),
                          top: headerTop,
                          height: d(116),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.maybePop(context),
                            child: Center(
                              child: Icon(Icons.arrow_back_ios_new_rounded,
                                  size: d(46), color: const Color(0xFF1A1A1A)),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: headerTop,
                          height: d(116),
                          child: Center(
                            child: Text('更多服务',
                                style: TextStyle(
                                    fontSize: d(48),
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1A1A1A),
                                    fontFamily: 'PingFangSC')),
                          ),
                        ),
                        Positioned(
                          right: d(30),
                          top: headerTop,
                          height: d(116),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showAppToast(context, '管理'),
                            child: Center(
                              child: Text('管理',
                                  style: TextStyle(
                                      fontSize: d(43),
                                      height: 1.0,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF1A1A1A),
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ),
                        ),
                        Positioned(
                          right: d(176),
                          top: headerTop,
                          height: d(116),
                          child: Center(
                            child: Icon(Icons.search,
                                size: d(52), color: const Color(0xFF1A1A1A)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ======== 最近使用 / 我的收藏 卡片 ========
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: d(20)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(d(36)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SizedBox(
                          height: d(96),
                          child: Stack(
                            children: [
                              // 右侧未选中 tab 的浅灰底
                              Positioned(
                                left: d(540),
                                top: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECEEF0),
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(d(48)),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(child: _recentTabItem(d, 0, '最近使用')),
                                  Expanded(child: _recentTabItem(d, 1, '我的收藏')),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                              d(16), d(56), d(16), d(44)),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  _appItem(d,
                                      icon: '${_g2}shiminzx.png',
                                      label: '市民中心'),
                                  _appItem(d,
                                      icon: '${_g2}yiliaojk.png',
                                      label: '医疗健康'),
                                  _appItem(d,
                                      icon: '${_g2}shoujiyyt.png',
                                      label: '手机营业厅'),
                                  _appItem(d,
                                      icon: '${_g2}xinyongka.png',
                                      label: '我的信用卡'),
                                  _appItem(d,
                                      icon: RImg.AliMoreServicesCainiao,
                                      label: '菜鸟'),
                                ],
                              ),
                              SizedBox(height: d(67)),
                              Row(
                                children: [
                                  _appItem(d,
                                      icon: RImg.AliMoreServicesDidi,
                                      label: '滴滴出行'),
                                  _appItem(d,
                                      icon: '${_g2}shenghuojf.png',
                                      label: '生活缴费'),
                                  _appItem(d,
                                      icon: '${_g2}shangjiafwzs.png',
                                      label: '商家服务…'),
                                  _appItem(d,
                                      icon: '${_g2}shangjiafw.png',
                                      label: '商家服务'),
                                  _appItem(d,
                                      icon: '${_g2}all.png', label: '全部'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ======== 分类 tabs ========
                  SizedBox(
                    height: d(176),
                    child: Stack(
                      children: [
                        _categoryItem(d, 132, '便民生活', 0),
                        _categoryItem(d, 403, '购物娱乐', 1),
                        _categoryItem(d, 681, '理财管理', 2),
                        _categoryItem(d, 958, '教育公益', 3),
                      ],
                    ),
                  ),

                  // ======== 便民生活 ========
                  _sectionCard(d, '便民生活', [
                    Row(
                      children: [
                        _appItem(d,
                            icon: '${_g2}shoujiyyt.png',
                            label: '手机营业厅',
                            sub: '冲鸭喊你来签到',
                            onTap: () => _push(d, const ZfbMobileHallPage())),
                        _appItem(d,
                            icon: '${_g2}shenghuojf.png',
                            label: '生活缴费',
                            badge: '代',
                            onTap: () => _push(d, const ZfbShenghuoJfPage())),
                        _appItem(d,
                            icon: '${_g2}yiliaojk.png',
                            label: '医疗健康'),
                        _appItem(d,
                            icon: '${_g2}shiminzx.png',
                            label: '市民中心'),
                        _appItem(d,
                            icon: '${_g2}wodekd.png',
                            label: '我的快递'),
                      ],
                    ),
                    SizedBox(height: d(46)),
                    Row(
                      children: [
                        _appItem(d,
                            icon: RImg.AliMoreServicesCainiao, label: '菜鸟'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesHaluo, label: '哈啰出行'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesTielu, label: '铁路12306'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesGaode, label: '高德打车'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesFeizhu, label: '飞猪旅行'),
                      ],
                    ),
                    SizedBox(height: d(46)),
                    Row(
                      children: [
                        _appItem(d,
                            icon: RImg.AliMoreServicesJiaoguan,
                            label: '交管12123'),
                        _appItem(d,
                            icon: '${_g2}cheshenghuo.png',
                            label: '车生活'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesGuojiazw,
                            label: '国家政务…'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesGuowuyuan,
                            label: '国务院客…'),
                        _appItem(d,
                            icon: '${_g2}yibao.png',
                            label: '医保'),
                      ],
                    ),
                    SizedBox(height: d(46)),
                    Row(
                      children: [
                        _appItem(d,
                            icon: '${_g2}jiuye.png',
                            label: '就业'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesDidi, label: '滴滴出行',
                            onTap: () => _push(d, const ZfbChuxingPage())),
                        _appItem(d,
                            icon: RImg.AliMoreServicesShunfengche,
                            label: '顺风车'),
                        _appItem(d,
                            icon: '${_g2}maifang.png',
                            label: '买房租房'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesXuexi, label: '学习强国'),
                      ],
                    ),
                  ]),

                  SizedBox(height: d(22)),

                  // ======== 购物娱乐 ========
                  _sectionCard(d, '购物娱乐', [
                    Row(
                      children: [
                        _appItem(d,
                            icon: RImg.AliMoreServicesShangoujsb,
                            label: '闪购极速版'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesTaopiaopiao,
                            label: '淘票票'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesShenquan, label: '神券'),
                        _appItem(d,
                            icon: RImg.AliMoreServicesMiaosha, label: '天天秒杀'),
                        _appItem(d,
                            icon: '${_gold}huiyuan.png', label: '支付宝会员'),
                      ],
                    ),
                  ]),

                  SizedBox(height: d(80)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(double Function(double) d, Widget page) {
    Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ));
  }

  Widget _recentTabItem(double Function(double) d, int idx, String label) {
    final active = _recentTab == idx;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _recentTab = idx),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: d(43),
                  height: 1.0,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: const Color(0xFF1A1A1A),
                  fontFamily: 'PingFangSC')),
          SizedBox(height: d(13)),
          Container(
            width: d(50),
            height: d(7),
            decoration: BoxDecoration(
              color: active ? const Color(0xFF1A1A1A) : Colors.transparent,
              borderRadius: BorderRadius.circular(d(3.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryItem(
      double Function(double) d, double cx, String label, int idx) {
    final active = _category == idx;
    return Positioned(
      left: d(cx - 110),
      top: d(62),
      width: d(220),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _category = idx),
        child: Column(
          children: [
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: d(42),
                    height: 1.0,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: const Color(0xFF1A1A1A),
                    fontFamily: active ? 'PingFangSC' : 'SourceHanSans')),
            SizedBox(height: d(22)),
            Container(
              width: d(86),
              height: d(9),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF1A1A1A) : Colors.transparent,
                borderRadius: BorderRadius.circular(d(4.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard(
      double Function(double) d, String title, List<Widget> children) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: d(20)),
      padding: EdgeInsets.fromLTRB(d(14), d(38), d(14), d(40)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(d(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: d(26)),
            child: Text(title,
                style: TextStyle(
                    fontSize: d(48),
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                    fontFamily: 'PingFangSC')),
          ),
          SizedBox(height: d(46)),
          ...children,
        ],
      ),
    );
  }

  Widget _appItem(
    double Function(double) d, {
    required String icon,
    required String label,
    String? sub,
    String? badge,
    Color? filterColor,
    bool circle = false,
    VoidCallback? onTap,
  }) {
    Widget img = SecureImage.asset(icon, width: d(108), height: d(108),
        fit: BoxFit.contain);
    if (filterColor != null) {
      img = ColorFiltered(
        colorFilter: ColorFilter.mode(filterColor, BlendMode.color),
        child: img,
      );
    }
    if (circle) img = ClipOval(child: img);
    final col = Column(
      children: [
        SizedBox(
          width: d(112),
          height: d(96),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              img,
              if (badge != null)
                Positioned(
                  right: d(-2),
                  top: d(-8),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: d(17), vertical: d(7)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8542C),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(d(24)),
                        topRight: Radius.circular(d(24)),
                        bottomLeft: Radius.circular(d(24)),
                        bottomRight: Radius.circular(d(8)),
                      ),
                    ),
                    child: Text(badge,
                        style: TextStyle(
                            fontSize: d(36),
                            height: 1.0,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: d(22)),
        Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: d(38),
                height: 1.1,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1A1A1A),
                fontFamily: 'PingFangSC')),
        if (sub != null) ...[
          SizedBox(height: d(4)),
          Text(sub,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: d(27),
                  height: 1.1,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1A1A1A),
                  fontFamily: 'SourceHanSans')),
        ],
      ],
    );
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap ??
            () => showAppToast(context, label.replaceAll('…', '')),
        child: col,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';

/// 黑金支付宝首页 → 生活缴费子页面
/// 原版实测: 和手机充值同一套组件 — 深蓝底 rgb(12,29,68) + 白色状态栏横条 y90..y170
class ZfbShenghuoJfPage extends StatelessWidget {
  const ZfbShenghuoJfPage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF0C1D44),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Stack(
          children: [
            // ======== 深蓝底从 y0 ========
            Positioned(top: 0, left: 0, right: 0, height: 180 * u,
              child: Container(color: const Color(0xFF0C1D44))),

            // ======== 白色状态栏横条 ========
            Positioned(top: 90 * u, left: 0, right: 0, height: 90 * u,
              child: Container(color: Colors.white)),

            // ======== 返回键 ========
            Positioned(
              top: 25 * u, left: 25 * u, width: 80 * u, height: 80 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Image.asset(RImg.AliUtilitiesBackDark, fit: BoxFit.contain),
              ),
            ),

            // ======== 标题 ========
            Positioned(
              top: 25 * u, left: 120 * u, right: 120 * u, height: 60 * u,
              child: const Text('生活缴费', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w600)),
            ),

            // ======== banner ========
            Positioned(
              top: 100 * u, left: 18 * u, right: 18 * u, height: 180 * u,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16 * u),
                child: Image.asset(RImg.AliUtilitiesBanner, fit: BoxFit.cover),
              ),
            ),

            // ======== 热门 4列 ========
            Positioned(
              top: 300 * u, left: 18 * u, right: 18 * u, height: 180 * u,
              child: Container(
                padding: EdgeInsets.all(16 * u),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20 * u)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _grid(u, RImg.AliUtilitiesHotElectric, '电费'),
                    _grid(u, RImg.AliUtilitiesHotEbill, '电子账单'),
                    _grid(u, RImg.AliUtilitiesHotOutlet, 'Outlet'),
                    _grid(u, RImg.AliUtilitiesHotOil, '油费'),
                  ],
                ),
              ),
            ),

            // ======== promo ========
            Positioned(
              top: 500 * u, left: 18 * u, right: 18 * u, height: 200 * u,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16 * u),
                child: Image.asset(RImg.AliUtilitiesPromoInvite, fit: BoxFit.cover),
              ),
            ),

            // ======== 工具 row ========
            Positioned(
              top: 720 * u, left: 18 * u, right: 18 * u, height: 120 * u,
              child: Container(
                padding: EdgeInsets.all(16 * u),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20 * u)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _grid(u, RImg.AliUtilitiesToolAccount, '账户'),
                    _grid(u, RImg.AliUtilitiesToolUsage, '用量'),
                    _grid(u, RImg.AliUtilitiesToolRecords, '记录'),
                    _grid(u, RImg.AliUtilitiesToolAuto, '自动缴'),
                  ],
                ),
              ),
            ),

            // ======== 底部 nav ========
            Positioned(
              bottom: 0, left: 0, right: 0, height: 172 * u,
              child: Container(
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _nav(u, RImg.AliUtilitiesNavHome, '首页'),
                    _nav(u, RImg.AliUtilitiesNavNews, '资讯'),
                    _nav(u, RImg.AliUtilitiesNavGold, '黄金'),
                    _nav(u, RImg.AliUtilitiesNavMe, '我的'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _grid(double u, String icon, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(icon, width: 64 * u, height: 64 * u, fit: BoxFit.contain),
        SizedBox(height: 10 * u),
        Text(label, style: TextStyle(color: const Color(0xFF444444), fontSize: 22 * u)),
      ],
    );
  }

  Widget _nav(double u, String icon, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(icon, width: 48 * u, height: 48 * u, fit: BoxFit.contain),
        SizedBox(height: 6 * u),
        Text(label, style: TextStyle(color: const Color(0xFF999999), fontSize: 22 * u)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';

/// 黑金支付宝首页 → 更多子页面
/// 原版实测: y0 直接蓝 rgb(21,119,253) 常驻 + 白色状态栏条 y169
class ZfbGengduoPage extends StatelessWidget {
  const ZfbGengduoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF1577FD),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Stack(
          children: [
            // ======== 顶部蓝色常驻 y0..y230 ========
            Positioned(top: 0, left: 0, right: 0, height: 230 * u,
              child: Container(color: const Color(0xFF1577FD))),

            // ======== 中间白色状态栏条 y169 ========
            Positioned(top: 169 * u, left: 0, right: 0, height: 60 * u,
              child: Container(color: Colors.white)),

            // ======== 返回键 ========
            Positioned(
              top: 94 * u, left: 25 * u, width: 80 * u, height: 80 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Image.asset(RImg.AliMoreServicesBack, fit: BoxFit.contain),
              ),
            ),

            // ======== 标题 ========
            Positioned(
              top: 94 * u, left: 120 * u, right: 120 * u, height: 32 * u,
              child: const Text('更多', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w600)),
            ),

            // ======== tab 胶囊 ========
            Positioned(
              top: 195 * u, left: 0, right: 0, height: 60 * u,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(RImg.AliMoreServicesTabLeft, height: 50 * u),
                  SizedBox(width: 8 * u),
                  Image.asset(RImg.AliMoreServicesTabRight, height: 50 * u),
                ],
              ),
            ),

            // ======== 搜索框 ========
            Positioned(
              top: 270 * u, left: 30 * u, right: 30 * u, height: 70 * u,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20 * u),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(35 * u)),
                child: Row(
                  children: [
                    Image.asset(RImg.AliMoreServicesSearch, width: 32 * u, height: 32 * u),
                    SizedBox(width: 12 * u),
                    Text('搜索应用', style: TextStyle(color: const Color(0xFF999999), fontSize: 26 * u)),
                  ],
                ),
              ),
            ),

            // ======== 应用网格 ========
            Positioned(
              top: 370 * u, left: 18 * u, right: 18 * u, bottom: 0,
              child: GridView.count(
                crossAxisCount: 4,
                mainAxisSpacing: 20 * u,
                crossAxisSpacing: 20 * u,
                childAspectRatio: 0.85,
                children: [
                  _grid(u, RImg.AliMoreServicesZhuanzhang, '转账'),
                  _grid(u, RImg.AliMoreServicesXinyongka, '信用卡'),
                  _grid(u, RImg.AliMoreServicesYuebao, '余额宝'),
                  _grid(u, RImg.AliMoreServicesHuabei, '花呗'),
                  _grid(u, RImg.AliMoreServicesJijin, '基金'),
                  _grid(u, RImg.AliMoreServicesYulibao, '余利宝'),
                  _grid(u, RImg.AliMoreServicesXinyongkaBill, '信用卡还款'),
                  _grid(u, RImg.AliMoreServicesJiebei, '蚂蚁借呗'),
                  _grid(u, RImg.AliMoreServicesWodekd, '我的快递'),
                  _grid(u, RImg.AliMoreServicesCainiao, '菜鸟裹裹'),
                  _grid(u, RImg.AliMoreServicesDidi, '滴滴出行'),
                  _grid(u, RImg.AliMoreServicesShenghuojf, '生活缴费'),
                  _grid(u, RImg.AliMoreServicesYibao, '医保'),
                  _grid(u, RImg.AliMoreServicesShoujiyyt, '手机充值'),
                  _grid(u, RImg.AliMoreServicesShiminzx, '市民中心'),
                  _grid(u, RImg.AliMoreServicesAll, '全部'),
                ],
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
        Image.asset(icon, width: 72 * u, height: 72 * u, fit: BoxFit.contain),
        SizedBox(height: 8 * u),
        Text(label, style: TextStyle(color: const Color(0xFF333333), fontSize: 22 * u)),
      ],
    );
  }
}

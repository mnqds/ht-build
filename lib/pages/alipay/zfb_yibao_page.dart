import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 黑金支付宝首页 → 医保子页面
/// 原版实测: 全白（从顶部一直白，没有深色渐变）
class ZfbYibaoPage extends StatelessWidget {
  const ZfbYibaoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final extraTop = iosTopExtra(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Stack(
          children: [
            // ======== 全白顶部 ========
            Positioned(top: 0, left: 0, right: 0, height: 230 * u + extraTop,
              child: Container(color: Colors.white)),

            Positioned.fill(
              top: extraTop,
              child: Stack(
                children: [
            // ======== 返回键 ========
            Positioned(
              top: 94 * u, left: 25 * u, width: 80 * u, height: 80 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: SecureImage.asset(RImg.AliMedicalBack, fit: BoxFit.contain),
              ),
            ),

            // ======== 标题 ========
            Positioned(
              top: 94 * u, left: 120 * u, right: 120 * u, height: 32 * u,
              child: const Text('医保', textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF222222), fontSize: 34, fontWeight: FontWeight.w600)),
            ),

            // ======== 搜索框 ========
            Positioned(
              top: 140 * u, left: 30 * u, right: 30 * u, height: 70 * u,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20 * u),
                decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(35 * u)),
                child: Row(
                  children: [
                    SecureImage.asset(RImg.AliMedicalSearch, width: 32 * u, height: 32 * u),
                    SizedBox(width: 12 * u),
                    Text('搜索药品/医生/医院', style: TextStyle(color: const Color(0xFF999999), fontSize: 26 * u)),
                  ],
                ),
              ),
            ),

            // ======== 宫格入口 4列 ========
            Positioned(
              top: 240 * u, left: 18 * u, right: 18 * u, height: 380 * u,
              child: Container(
                padding: EdgeInsets.all(16 * u),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20 * u)),
                child: GridView.count(
                  crossAxisCount: 4,
                  mainAxisSpacing: 16 * u,
                  crossAxisSpacing: 16 * u,
                  children: [
                    _grid(u, RImg.AliMedicalGridAll, '全部'),
                    _grid(u, RImg.AliMedicalGridCode, '医保码'),
                    _grid(u, RImg.AliMedicalGridConsult, '在线问诊'),
                    _grid(u, RImg.AliMedicalGridDrug, '买药'),
                    _grid(u, RImg.AliMedicalGridRegister, '挂号'),
                    _grid(u, RImg.AliMedicalGridCheckup, '体检'),
                    _grid(u, RImg.AliMedicalGridDental, '牙科'),
                    _grid(u, RImg.AliMedicalGridPet, '宠物'),
                  ],
                ),
              ),
            ),

            // ======== banner ========
            Positioned(
              top: 640 * u, left: 18 * u, right: 18 * u, height: 120 * u,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16 * u),
                child: SecureImage.asset(RImg.AliMedicalBannerLeft, fit: BoxFit.cover),
              ),
            ),

            // ======== feed ========
            Positioned(
              top: 780 * u, left: 18 * u, right: 18 * u, bottom: 200 * u,
              child: ListView(
                children: [
                  _feed(u, RImg.AliMedicalFeed1, '医保新政策解读'),
                  _feed(u, RImg.AliMedicalFeed2, '常用药品价格查询'),
                  _feed(u, RImg.AliMedicalFeed3, '在线问诊注意事项'),
                ],
              ),
            ),

                ],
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
                    _nav(u, RImg.AliMedicalNavHome, '首页'),
                    _nav(u, RImg.AliMedicalNavAfu, '大夫'),
                    _nav(u, RImg.AliMedicalNavProtect, '保障'),
                    _nav(u, RImg.AliMedicalNavMe, '我的'),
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
        SecureImage.asset(icon, width: 72 * u, height: 72 * u, fit: BoxFit.contain),
        SizedBox(height: 8 * u),
        Text(label, style: TextStyle(color: const Color(0xFF444444), fontSize: 22 * u)),
      ],
    );
  }

  Widget _feed(double u, String thumb, String title) {
    return Container(
      margin: EdgeInsets.only(bottom: 12 * u),
      padding: EdgeInsets.all(16 * u),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16 * u)),
      child: Row(
        children: [
          SecureImage.asset(thumb, width: 160 * u, height: 100 * u, fit: BoxFit.cover),
          SizedBox(width: 16 * u),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 28, color: Color(0xFF222222)))),
        ],
      ),
    );
  }

  Widget _nav(double u, String icon, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SecureImage.asset(icon, width: 48 * u, height: 48 * u, fit: BoxFit.contain),
        SizedBox(height: 6 * u),
        Text(label, style: TextStyle(color: const Color(0xFF999999), fontSize: 22 * u)),
      ],
    );
  }
}

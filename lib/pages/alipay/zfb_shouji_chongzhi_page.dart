import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 黑金支付宝首页 → 手机充值子页面
/// 原版实测: 深蓝底 rgb(12,29,68) + 白色状态栏横条 y90..y170
class ZfbShoujiChongzhiPage extends StatelessWidget {
  const ZfbShoujiChongzhiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    final extraTop = iosTopExtra(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF0C1D44),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F2EF),
        body: Stack(
          children: [
            // ======== 深蓝底 从 y0 开始 ========
            Positioned(top: 0, left: 0, right: 0, height: 180 * u + extraTop,
              child: Container(color: const Color(0xFF0C1D44))),

            Positioned.fill(
              top: extraTop,
              child: Stack(
                children: [
            // ======== 白色状态栏条 y90..y170 ========
            Positioned(top: 90 * u, left: 0, right: 0, height: 90 * u,
              child: Container(color: Colors.white)),

            // ======== 返回键 ========
            Positioned(
              top: 25 * u, left: 25 * u, width: 80 * u, height: 80 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: SecureImage.asset(RImg.AliMobileBack, fit: BoxFit.contain),
              ),
            ),

            // ======== 标题 ========
            Positioned(
              top: 25 * u, left: 120 * u, right: 120 * u, height: 60 * u,
              child: const Text('手机充值', textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w600)),
            ),

            // ======== 运营商 banner ========
            Positioned(
              top: 100 * u, left: 18 * u, right: 18 * u, height: 100 * u,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24 * u),
                decoration: BoxDecoration(color: const Color(0xFFE8F4FE), borderRadius: BorderRadius.circular(16 * u)),
                child: Row(
                  children: [
                    SecureImage.asset(RImg.AliMobileUnicom, width: 60 * u, height: 60 * u),
                    SizedBox(width: 20 * u),
                    Text('中国联通', style: TextStyle(fontSize: 30 * u, color: const Color(0xFF222222))),
                    const Spacer(),
                    Text('话费充值', style: TextStyle(fontSize: 26 * u, color: const Color(0xFF666666))),
                    SecureImage.asset(RImg.AliMobileRpArrow, width: 20 * u, height: 20 * u),
                  ],
                ),
              ),
            ),

            // ======== 金额网格 ========
            Positioned(
              top: 220 * u, left: 18 * u, right: 18 * u, height: 340 * u,
              child: Container(
                padding: EdgeInsets.all(16 * u),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20 * u)),
                child: GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14 * u,
                  crossAxisSpacing: 14 * u,
                  children: ['50', '100', '200', '500', '1000', '自定义'].map((e) {
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: const Color(0xFFF7F7F7), borderRadius: BorderRadius.circular(12 * u)),
                      child: Text(e, style: const TextStyle(fontSize: 28, color: Color(0xFF333333))),
                    );
                  }).toList(),
                ),
              ),
            ),

            // ======== 自动充值 ========
            Positioned(
              top: 580 * u, left: 18 * u, right: 18 * u, height: 80 * u,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20 * u),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16 * u)),
                child: Row(
                  children: [
                    SecureImage.asset(RImg.AliMobileAutoIcon, width: 48 * u, height: 48 * u),
                    SizedBox(width: 16 * u),
                    Text('自动充值', style: TextStyle(fontSize: 30 * u)),
                    const Spacer(),
                    SecureImage.asset(RImg.AliMobileAutoArrow, width: 20 * u, height: 20 * u),
                  ],
                ),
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
                    _nav(u, RImg.AliMobileNavHall, '营业厅'),
                    _nav(u, RImg.AliMobileNavCharge, '充值'),
                    _nav(u, RImg.AliMobileNavMe, '我的'),
                  ],
                ),
              ),
            ),
          ],
        ),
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

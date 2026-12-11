import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/r_img.dart';
import 'zfb_pay_code_page.dart';

/// 小支首页 → 扫一扫（新版星图实测：纯黑取景 + 底部工具栏）
/// 位置均按 1206px 截图坐标 × u 换算。
class ZfbScanPage extends StatelessWidget {
  const ZfbScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // ======== 扫描光束 y1620..1760 ========
            Positioned(
              top: 1620 * u,
              left: 60 * u,
              width: 1080 * u,
              height: 140 * u,
              child: Image.asset(RImg.AliScanBeam,
                  fit: BoxFit.fill, opacity: const AlwaysStoppedAnimation(0.9)),
            ),

            // ======== 返回 ========
            Positioned(
              top: 96 * u,
              left: 26 * u,
              width: 60 * u,
              height: 60 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 44 * u),
              ),
            ),

            // ======== 右上更多 ========
            Positioned(
              top: 96 * u,
              right: 26 * u,
              width: 60 * u,
              height: 60 * u,
              child: Icon(Icons.more_horiz_rounded,
                  color: Colors.white, size: 44 * u),
            ),

            // ======== 手电筒 ========
            Positioned(
              top: 2098 * u,
              left: 0,
              right: 0,
              height: 70 * u,
              child: Icon(Icons.flashlight_on_outlined,
                  color: Colors.white, size: 64 * u),
            ),
            Positioned(
              top: 2192 * u,
              left: 0,
              right: 0,
              child: Text('轻触照亮',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 28 * u)),
            ),

            // ======== 提示文案 ========
            Positioned(
              top: 2258 * u,
              left: 0,
              right: 0,
              child: Text('扫二维码/条码/小程序码',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 30 * u)),
            ),

            // ======== 支持的二维码示例 ========
            Positioned(
              top: 2348 * u,
              left: 439 * u,
              width: 330 * u,
              height: 94 * u,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(47 * u),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('支｜Alipay',
                            style: TextStyle(
                                color: const Color(0xFF1677FF),
                                fontSize: 24 * u,
                                fontWeight: FontWeight.w700)),
                        SizedBox(width: 26 * u),
                        Text('P', style: TextStyle(
                            color: const Color(0xFFE21B1B),
                            fontSize: 24 * u,
                            fontWeight: FontWeight.w800)),
                        Text(' PayPal',
                            style: TextStyle(
                                color: const Color(0xFF1A1A1A),
                                fontSize: 24 * u,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                    SizedBox(height: 6 * u),
                    Text('支持的二维码示例',
                        style: TextStyle(
                            color: const Color(0xFF9A9A9A), fontSize: 22 * u)),
                  ],
                ),
              ),
            ),

            // ======== 左下 收付款 ========
            Positioned(
              top: 2348 * u,
              left: 44 * u,
              width: 88 * u,
              height: 88 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ZfbPayCodePage())),
                child: Container(
                  decoration: const BoxDecoration(
                      color: Color(0x33FFFFFF), shape: BoxShape.circle),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 34 * u,
                        height: 34 * u,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2.5 * u),
                          borderRadius: BorderRadius.circular(6 * u),
                        ),
                        alignment: Alignment.center,
                        child: Text('¥',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20 * u,
                                height: 1.1,
                                fontWeight: FontWeight.w600)),
                      ),
                      SizedBox(height: 3 * u),
                      Text('收付款',
                          style: TextStyle(color: Colors.white, fontSize: 18 * u)),
                    ],
                  ),
                ),
              ),
            ),

            // ======== 右下 相册 ========
            Positioned(
              top: 2348 * u,
              right: 44 * u,
              width: 88 * u,
              height: 88 * u,
              child: Container(
                decoration: const BoxDecoration(
                    color: Color(0x33FFFFFF), shape: BoxShape.circle),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_outlined,
                        color: Colors.white, size: 30 * u),                    SizedBox(height: 2 * u),
                    Text('相册',
                        style: TextStyle(color: Colors.white, fontSize: 18 * u)),
                  ],
                ),
              ),
            ),

            // ======== 底部 tab ========
            Positioned(
              top: 2538 * u,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 380 * u),
                  Column(
                    children: [
                      Text('扫码',
                          style: TextStyle(
                              color: const Color(0xFF1677FF),
                              fontSize: 30 * u,
                              fontWeight: FontWeight.w600)),
                      SizedBox(height: 10 * u),
                      Container(
                          width: 56 * u,
                          height: 4 * u,
                          color: const Color(0xFF1677FF)),
                    ],
                  ),
                  SizedBox(width: 170 * u),
                  Text('灵光',
                      style: TextStyle(
                          color: const Color(0xFF9A9A9A), fontSize: 30 * u)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import 'zfb_pay_code_page.dart';

/// 小支首页 → 扫一扫（新版星图实测：真实摄像头取景 + 扫描光束 + 底部工具栏）
/// 位置均按原版 1080px 截图实测换算为 1206 基准。
class ZfbScanPage extends StatefulWidget {
  const ZfbScanPage({super.key});

  @override
  State<ZfbScanPage> createState() => _ZfbScanPageState();
}

class _ZfbScanPageState extends State<ZfbScanPage> {
  CameraController? _ctrl;
  bool _ready = false;
  bool _torch = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final st = await Permission.camera.request();
      if (!st.isGranted) return;
      final cams = await availableCameras();
      if (cams.isEmpty) return;
      final back = cams.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cams.first);
      final ctrl = CameraController(back, ResolutionPreset.high,
          enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() {
        _ctrl = ctrl;
        _ready = true;
      });
    } catch (_) {
      // 无摄像头/授权失败时保持黑色取景
    }
  }

  Future<void> _toggleTorch() async {
    final c = _ctrl;
    if (c == null || !_ready) return;
    final next = !_torch;
    try {
      await c.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torch = next);
    } catch (_) {}
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  Widget _preview() {
    final c = _ctrl;
    if (!_ready || c == null) return const ColoredBox(color: Colors.black);
    final size = c.value.previewSize;
    if (size == null) return CameraPreview(c);
    // 竖屏下 previewSize 宽高互换，用 FittedBox cover 铺满全屏
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.height,
          height: size.width,
          child: CameraPreview(c),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = MediaQuery.sizeOf(context).width / 1206;
    // 异形屏安全区高于模拟器状态栏(24dp)时，顶部按钮下移差额，避免压到状态栏
    final extraTop =
        (MediaQuery.paddingOf(context).top - 24.0).clamp(0.0, 999.0);
    // 底部 Home Indicator 安全区：底部 tab 抬高，避免贴底
    final safeBottom = MediaQuery.paddingOf(context).bottom;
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
            // ======== 真实摄像头预览 ========
            Positioned.fill(child: _preview()),

            // ======== 返回 ========
            Positioned(
              top: 112 * u + extraTop,
              left: 40 * u,
              width: 90 * u,
              height: 82 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 50 * u),
              ),
            ),

            // ======== 右上更多 ========
            Positioned(
              top: 112 * u + extraTop,
              right: 26 * u,
              width: 90 * u,
              height: 82 * u,
              child: Icon(Icons.more_horiz_rounded,
                  color: Colors.white, size: 52 * u),
            ),

            // ======== 提示文案 ========
            // 原版实测（1080 截图）：提示文案 ink 位于 1806..1844，无手电筒/示例胶囊
            Positioned(
              top: 2004 * u,
              left: 0,
              right: 0,
              child: Text('扫二维码/条码/小程序码',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 44 * u,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'SourceHanSans')),
            ),

            // ======== 左下 收付款 ========
            Positioned(
              top: 2146 * u,
              left: 71 * u,
              width: 143 * u,
              height: 166 * u,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ZfbPayCodePage())),
                child: Container(
                  decoration: const BoxDecoration(
                      color: Color(0x29FFFFFF), shape: BoxShape.circle),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 54 * u,
                        height: 54 * u,
                        decoration: BoxDecoration(
                          border:
                              Border.all(color: Colors.white, width: 3.5 * u),
                          borderRadius: BorderRadius.circular(10 * u),
                        ),
                        alignment: Alignment.center,
                        child: Text('¥',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 32 * u,
                                height: 1.1,
                                fontWeight: FontWeight.w600)),
                      ),
                      SizedBox(height: 6 * u),
                      Text('收付款',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 28 * u,
                              height: 1.1,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ),
            ),

            // ======== 右下 相册 ========
            Positioned(
              top: 2146 * u,
              right: 116 * u,
              width: 143 * u,
              height: 166 * u,
              child: Container(
                decoration: const BoxDecoration(
                    color: Color(0x29FFFFFF), shape: BoxShape.circle),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_outlined, color: Colors.white, size: 50 * u),
                    SizedBox(height: 4 * u),
                    Text('相册',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 28 * u,
                            height: 1.1,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),

            // ======== 底部 tab ========
            // 原版实测：扫码中心 x≈307px、下划线 57px 宽；灵光中心 x≈772px；ink 顶 2225
            Positioned(
              top: 2483 * u - safeBottom,
              left: 0,
              right: 0,
              height: 100 * u,
              child: Stack(
                children: [
                  Positioned(
                    left: 343 * u - 60 * u,
                    width: 120 * u,
                    child: Column(
                      children: [
                        Text('扫码',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: const Color(0xFF1677FF),
                                fontSize: 46 * u,
                                height: 1.1,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'SourceHanSans')),
                        SizedBox(height: 10 * u),
                        Container(
                            width: 64 * u,
                            height: 7 * u,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1677FF),
                              borderRadius: BorderRadius.circular(4 * u),
                            )),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 862 * u - 60 * u,
                    width: 120 * u,
                    child: Text('灵光',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: const Color(0xFF9A9A9A),
                            fontSize: 46 * u,
                            height: 1.1,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

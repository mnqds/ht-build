// ============================================================
// 全局水印层（防移除升级版）：
//   - 双画布分层叠加：两层不同角度/密度/透明度，删一层仍有另一层
//   - 每层随机起始偏移 + 随机倾斜抖动，定时（60s）换种子刷新位置
//   - 内嵌设备指纹短码，泄露可溯源
//   - 授权水印：IgnorePointer 不挡任何操作
//   - 多登水印（kicked）：全屏拦截触摸 + 居中提示卡 + 代理联系方式，
//     非路由组件（返回键无法关闭），无全局 Key 可一键移除；
//     仅当服务端确认本机恢复唯一在线时自动消失（前端不参与判定）
// ============================================================
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'license_repository.dart';

class WatermarkOverlay extends StatelessWidget {
  const WatermarkOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: licenseRepo,
      builder: (_, __) {
        // 多登冲突优先级最高：全屏不可关闭拦截层
        if (licenseRepo.kickedOn) return const _KickedLayer();
        if (!licenseRepo.watermarkOn) return const SizedBox.shrink();
        return const _Layer();
      },
    );
  }
}

// ============================================================
// 多登保护层：账号已在其他设备登录
//   - AbsorbPointer 吞掉全部触摸（无法操作底层 App）
//   - 非 Dialog / 非 Route：返回键、滑动手势都无法关闭
//   - 双引擎绘制提示文本（CustomPaint + Widget 双份，防 hook 移除单一节点）
//   - 定时换 seed 抖动位置：截图/录屏难以批量遮盖
// ============================================================
class _KickedLayer extends StatefulWidget {
  const _KickedLayer();

  @override
  State<_KickedLayer> createState() => _KickedLayerState();
}

class _KickedLayerState extends State<_KickedLayer> {
  int _seed = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (mounted) setState(() => _seed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final name = licenseRepo.agentName;
    final wechat = licenseRepo.agentWechat;
    final qq = licenseRepo.agentQq;
    final hasAgent = name.isNotEmpty || wechat.isNotEmpty || qq.isNotEmpty;

    return Stack(
      children: [
        // 全屏深色遮罩（吞掉所有触摸：底层 App 完全不可操作；
        // 提示卡片在 Stack 更上层， hit test 优先命中卡片，按钮可点）
        Positioned.fill(
          child: AbsorbPointer(
            absorbing: true,
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.82)),
          ),
        ),
        // 平铺警示水印（防遮盖底层内容识别）
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(size.width, size.height),
                painter: _KickedPaint(seed: _seed),
              ),
            ),
          ),
        ),
        // 居中提示卡（随机微小偏移，防固定位置 hook 覆盖）
        Center(
          child: Transform.translate(
            offset: Offset(
              (Random(_seed * 31 + 7).nextDouble() - 0.5) * 6,
              (Random(_seed * 17 + 3).nextDouble() - 0.5) * 6,
            ),
            child: Container(
              width: size.width * 0.82,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.phonelink_erase_outlined, size: 46, color: Color(0xFFCF1322)),
                  const SizedBox(height: 14),
                  const Text('账号已在其他设备登录',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
                  const SizedBox(height: 10),
                  const Text('当前设备已被强制保护，无法继续使用。\n如需恢复，请在本设备重新登录，\n或联系你的代理协助处理。',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.7)),
                  if (hasAgent) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (name.isNotEmpty)
                            _agentRow('代理', name),
                          if (wechat.isNotEmpty)
                            _agentRow('微信', wechat, selectable: true),
                          if (qq.isNotEmpty)
                            _agentRow('QQ', qq, selectable: true),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  // 逃生入口：清会话回登录页（本设备重新登录即恢复唯一在线）
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () => licenseRepo.kickedRelogin(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1678FC),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: const Text('在本设备重新登录',
                          style: TextStyle(
                              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('设备 ${licenseRepo.deviceIdShort}',
                      style: const TextStyle(fontSize: 11, color: Color(0xFFBBBBBB))),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _agentRow(String k, String v, {bool selectable = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(k, style: const TextStyle(fontSize: 13, color: Color(0xFF888888))),
            ),
            Expanded(
              child: selectable
                  ? SelectableText(v,
                      style: const TextStyle(
                          fontSize: 15, color: Colors.black, fontWeight: FontWeight.w600))
                  : Text(v,
                      style: const TextStyle(
                          fontSize: 15, color: Colors.black, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

/// 多登平铺警示文字（双角度单层即可，主体是遮罩+卡片）
class _KickedPaint extends CustomPainter {
  final int seed;
  _KickedPaint({required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(seed);
    final diag = sqrt(size.width * size.width + size.height * size.height);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.5 + rnd.nextDouble() * 0.12);
    canvas.translate(-diag / 2 - rnd.nextDouble() * 160, -diag / 2 - rnd.nextDouble() * 160);

    final tp = TextPainter(
      text: const TextSpan(
        text: '账号已在其他设备登录',
        style: TextStyle(
          color: Color.fromARGB(0x30, 255, 255, 255),
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final stepX = tp.width + 90;
    final stepY = tp.height + 110;
    final range = diag * 2 + 320;
    for (double y = 0; y < range; y += stepY) {
      final shift = (rnd.nextInt(3) - 1) * stepX / 2;
      for (double x = 0; x < range; x += stepX) {
        tp.paint(canvas, Offset(x + shift, y));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _KickedPaint oldDelegate) => oldDelegate.seed != seed;
}

// ============================================================
// 授权水印（未充值 / 过期 / 封禁 / 风险环境）
// ============================================================
class _Layer extends StatefulWidget {
  const _Layer();

  @override
  State<_Layer> createState() => _LayerState();
}

class _LayerState extends State<_Layer> {
  int _seed = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (mounted) setState(() => _seed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final suffix = licenseRepo.deviceIdShort;
    return IgnorePointer(
      child: Stack(
        children: [
          // RepaintBoundary：水印只画一次缓存为位图，页面滑动时直接复用缓存，
          // 不再每帧重绘/参与重合成 → 消除滑动卡顿
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(size.width, size.height),
                painter: _WMPaint(
                  suffix: suffix,
                  seed: _seed * 2 + 1,
                  angle: -0.62 + _jitter(_seed, 11) * 0.10, // ≈ -35° ± 抖动
                  alpha: 0x38,
                  fontSize: 13,
                  gapX: 150,
                  gapY: 110,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(size.width, size.height),
                painter: _WMPaint(
                  suffix: suffix,
                  seed: _seed * 2 + 2,
                  angle: 0.72 + _jitter(_seed, 29) * 0.08, // ≈ 41° ± 抖动
                  alpha: 0x2C,
                  fontSize: 15,
                  gapX: 190,
                  gapY: 150,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 由 seed 派生 0~1 的伪随机抖动
  static double _jitter(int seed, int salt) {
    final r = Random(seed * 7919 + salt);
    return r.nextDouble();
  }
}

class _WMPaint extends CustomPainter {
  final String suffix;
  final int seed;
  final double angle;
  final int alpha;
  final double fontSize;
  final double gapX;
  final double gapY;

  _WMPaint({
    required this.suffix,
    required this.seed,
    required this.angle,
    required this.alpha,
    required this.fontSize,
    required this.gapX,
    required this.gapY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(seed);
    final diag = sqrt(size.width * size.width + size.height * size.height);

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(angle);
    // 随机起始偏移（每次刷新位置不同，截图难以批量去水印）
    canvas.translate(
      -diag / 2 - rnd.nextDouble() * 200,
      -diag / 2 - rnd.nextDouble() * 200,
    );

    final text = '仅供娱乐 · $suffix';
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Color.fromARGB(alpha, 0, 0, 0),
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          fontFamily: 'SourceHanSans',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final stepX = tp.width + gapX;
    final stepY = tp.height + gapY;
    final range = diag * 2 + 400;

    for (double y = 0; y < range; y += stepY) {
      final rowShift = (rnd.nextInt(3) - 1) * stepX / 2;
      for (double x = 0; x < range; x += stepX) {
        tp.paint(canvas, Offset(x + rowShift, y));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WMPaint oldDelegate) =>
      oldDelegate.seed != seed;
}

/// 阻止用户意外截图（iOS 可行 / 安卓各 ROM 支持度不一）
/// 可选启用；默认不启，避免影响截图工具。留接口供以后打开
class ScreenshotGuard {
  static const _method = MethodChannel('license');
  // ignore: unused_element
  static Future<void> preventScreenCapture(bool on) async {
    try {
      await _method.invokeMethod('preventScreenCapture', on);
    } catch (_) {}
  }
}

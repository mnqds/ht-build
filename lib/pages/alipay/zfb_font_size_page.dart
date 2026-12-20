import 'package:flutter/material.dart';

/// 全局字体缩放状态（小支设置 → 调节字体大小）
class ZfbFontScale {
  static final ValueNotifier<double> scale = ValueNotifier<double>(1.0);
  static final ValueNotifier<bool> bold = ValueNotifier<bool>(false);
}

/// 字体大小页（对照原版 1080×2344 截图：聊天预览 + 85/90/95/100% + 滑块 + 重置）
class ZfbFontSizePage extends StatefulWidget {
  const ZfbFontSizePage({super.key});

  @override
  State<ZfbFontSizePage> createState() => _ZfbFontSizePageState();
}

class _ZfbFontSizePageState extends State<ZfbFontSizePage> {
  static const _green = Color(0xFF07C160);
  double _scale = ZfbFontScale.scale.value;
  bool _bold = ZfbFontScale.bold.value;

  void _apply() {
    ZfbFontScale.scale.value = _scale;
    ZfbFontScale.bold.value = _bold;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final preview = _scale;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Column(
          children: [
            // 顶栏
            Container(
              height: 44,
              color: const Color(0xFFEDEDED),
              child: Stack(
                children: [
                  Positioned(
                    left: 4,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: const SizedBox(
                        width: 40,
                        child: Center(
                          child: Icon(Icons.arrow_back_ios_new_rounded,
                              size: 18, color: Color(0xFF111111)),
                        ),
                      ),
                    ),
                  ),
                  const Center(
                    child: Text('字体大小',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111111))),
                  ),
                  Positioned(
                    right: 14,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _bold = !_bold;
                        _apply();
                      },
                      child: Center(
                        child: Text('字体加粗',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight:
                                    _bold ? FontWeight.w700 : FontWeight.w400,
                                color: Color(0xFF111111))),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 预览区
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                children: [
                  const Center(
                    child: Text('20:57',
                        style: TextStyle(
                            fontSize: 11, color: Color(0xFFB2B2B2))),
                  ),
                  const SizedBox(height: 10),
                  _msg(
                    '可玩性功能太多了，很多页面标题头部点击都有惊喜哦！',
                    preview,
                    bold: _bold,
                  ),
                  const SizedBox(height: 8),
                  _msg('不懂操作就找客服小姐姐，溜咯~', preview, bold: _bold),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                                colors: [Color(0xFF101A3A), Color(0xFF1D3A6E)]),
                          ),
                          child: const Icon(Icons.star,
                              size: 18, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 150,
                          height: 150,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF13265A), Color(0xFF0A1530)]),
                          ),
                          child: const Icon(Icons.nights_stay,
                              size: 70, color: Color(0xFFE8F0FF)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF95EC69),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text('好的，手拿把掐',
                            style: TextStyle(
                                fontSize: 15 * preview,
                                fontWeight:
                                    _bold ? FontWeight.w700 : FontWeight.w400,
                                color: const Color(0xFF111111))),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                            color: Color(0xFF3A4A6A), shape: BoxShape.circle),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 底部设置面板
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('显示大小',
                              style: TextStyle(
                                  fontSize: 15, color: Color(0xFF111111))),
                          SizedBox(height: 4),
                          Text('比真实 App 大时调小',
                              style: TextStyle(
                                  fontSize: 11, color: Color(0xFF999999))),
                        ],
                      ),
                      const Spacer(),
                      for (final p in [85, 90, 95, 100]) ...[
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            _scale = p / 100;
                            _apply();
                          },
                          child: Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: ((_scale * 100).round() == p)
                                  ? _green
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: ((_scale * 100).round() == p)
                                      ? _green
                                      : const Color(0xFFDDDDDD)),
                            ),
                            child: Text('$p%',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: ((_scale * 100).round() == p)
                                        ? Colors.white
                                        : const Color(0xFF333333))),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('A',
                          style: TextStyle(
                              fontSize: 15, color: Color(0xFF333333))),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 2,
                            thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 10),
                            activeTrackColor: _green,
                            inactiveTrackColor: const Color(0xFFDDDDDD),
                            thumbColor: _green,
                            overlayShape: const RoundSliderOverlayShape(
                                overlayRadius: 16),
                          ),
                          child: Slider(
                            min: 0.85,
                            max: 1.15,
                            divisions: 6,
                            value: _scale.clamp(0.85, 1.15),
                            onChanged: (v) {
                              _scale = v;
                              _apply();
                            },
                          ),
                        ),
                      ),
                      const Text('A',
                          style: TextStyle(
                              fontSize: 22, color: Color(0xFF333333))),
                    ],
                  ),
                  const Text('适中',
                      style: TextStyle(
                          fontSize: 15, color: Color(0xFF333333))),
                  const SizedBox(height: 12),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      _scale = 1.0;
                      _bold = false;
                      _apply();
                    },
                    child: Container(
                      height: 44,
                      width: 160,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _green,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Text('重置默认大小',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _msg(String text, double scale, {bool bold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFD8D8D8),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(text,
                style: TextStyle(
                    fontSize: 15 * scale,
                    height: 1.35,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                    color: const Color(0xFF111111))),
          ),
        ),
      ],
    );
  }
}

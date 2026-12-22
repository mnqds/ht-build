import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 替换头像编辑页，对应 home_act_replace_head.xml。
class ReplaceHeadPage extends StatelessWidget {
  const ReplaceHeadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // 头像编辑画布（空白演示）
            Positioned.fill(child: Container(color: Colors.black)),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 15,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF283149),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SecureImage.asset(RImg.icPlay,
                        width: 12, height: 12, fit: BoxFit.contain),
                    const SizedBox(width: 5),
                    const Text('视频教程',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),
            // 缩放 + 方向控件
            Positioned(
              left: 0,
              right: 0,
              top: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _zoomBtn('放大'),
                      const SizedBox(width: 40),
                      _zoomBtn('缩小'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _arrowBtn(Icons.keyboard_arrow_up, const Color(0xFF515151)),
                      const SizedBox(width: 20),
                      _arrowBtn(Icons.chevron_left, Colors.black),
                      const SizedBox(width: 20),
                      _arrowBtn(Icons.chevron_right, const Color(0xFF333333)),
                      const SizedBox(width: 20),
                      _arrowBtn(Icons.keyboard_arrow_down,
                          const Color(0xFF515151)),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              left: 10,
              bottom: 15,
              child: SecureImage.asset(RImg.icClose,
                  width: 40, height: 40, fit: BoxFit.contain),
            ),
            Positioned(
              right: 15,
              bottom: 15,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 7, 20, 7),
                decoration: BoxDecoration(
                  color: const Color(0xFF283149),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('完成',
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _zoomBtn(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFECEDEE),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, color: Color(0xFF222222), fontFamily: 'SourceHanSans')),
    );
  }

  Widget _arrowBtn(IconData icon, Color color) {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

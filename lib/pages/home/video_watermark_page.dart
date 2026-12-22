import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 一键去水印页，对应 home_act_video_watermark.xml。
class VideoWatermarkPage extends StatelessWidget {
  const VideoWatermarkPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(title: '一键去水印'),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SecureImage.asset(RImg.iconVideoWatermark,
                        width: double.infinity, height: 150, fit: BoxFit.fill),
                    Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Row(
                        children: [
                          Container(
                            width: 256,
                            height: 45,
                            margin: const EdgeInsets.only(left: 15),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color: const Color(0xFFF77624), width: 1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text('请粘贴视频地址',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFFC1C1C1),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          const Spacer(),
                          Container(
                            width: 70,
                            height: 36,
                            margin: const EdgeInsets.only(right: 15),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF77624),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text('提取',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                    ),
                    // 视频预览区（空白演示）
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 115,
                          height: 35,
                          margin: const EdgeInsets.only(top: 15, right: 35),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF77624),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('保存到相册',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Container(
                          width: 115,
                          height: 35,
                          margin: const EdgeInsets.only(top: 15),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFFF77624), width: 1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('复制视频链接',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFF77624),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ],
                    ),
                    SecureImage.asset(RImg.iconVideoWatermarkBottom,
                        width: double.infinity, height: 500, fit: BoxFit.fill),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 保存成功页，对应 home_act_replace_head_success.xml。
class ReplaceHeadSuccessPage extends StatelessWidget {
  const ReplaceHeadSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(title: '保存成功'),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 合成结果图（空白演示）
                  Container(
                    width: 144,
                    height: 144,
                    color: const Color(0xFFF7F7F7),
                  ),
                  Container(
                    width: 144,
                    height: 30,
                    margin: const EdgeInsets.only(top: 15),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF19AE57),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text('继续替换',
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                  Container(
                    width: 144,
                    height: 30,
                    margin: const EdgeInsets.only(top: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border:
                          Border.all(color: const Color(0xFF19AE57), width: 1),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: const Text('完成',
                        style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF19AE57),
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

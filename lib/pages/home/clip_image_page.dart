import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 裁剪页，对应 home_act_clip_image.xml。
class ClipImagePage extends StatelessWidget {
  const ClipImagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            // 裁剪画布（空白演示）
            const Expanded(child: SizedBox()),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('取消',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('裁剪',
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.white,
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

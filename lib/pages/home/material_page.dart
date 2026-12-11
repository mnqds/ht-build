import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 发圈素材页，对应 home_act_material.xml。
class MaterialPage extends StatelessWidget {
  const MaterialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(
              title: '发圈素材',
              bg: Colors.transparent,
              rightIcon: RImg.iconWechatInputbarMore,
            ),
            // 素材列表（空白演示）
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 发圈素材（更多）页，对应 home_act_material_more.xml。
class MaterialMorePage extends StatelessWidget {
  const MaterialMorePage({super.key});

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
            ),
            // 素材列表（空白演示）
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 每日文案页，对应 home_act_daily_template.xml。
class DailyTemplatePage extends StatelessWidget {
  const DailyTemplatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(title: '每日文案'),
            // 分类 Tab（空白演示）+ 内容列表（空白演示）
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';
import '../../res/dark_colors.dart';

/// 微信「自动回复」列表页（对应 wei_act_auto_reply_list.xml）
class WxAutoReplyListPage extends StatelessWidget {
  const WxAutoReplyListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: '自动回复',
              rightText: '新增',
              rightColor: dc(0xFF333333),
            ),
            SizedBox(height: 1, child: ColoredBox(color: dc(0xFFE9E9E9))),
            const Expanded(child: SizedBox.expand()),
          ],
        ),
      ),
    );
  }
}

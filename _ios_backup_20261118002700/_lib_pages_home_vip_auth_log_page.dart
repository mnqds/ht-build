import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 授权码记录页，对应 home_act_vip_auth_log.xml。
class VipAuthLogPage extends StatelessWidget {
  const VipAuthLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(
              title: '授权码记录',
              bg: Colors.transparent,
            ),
            Container(
              height: 50,
              color: const Color(0xFFFE7140),
              child: Row(
                children: [
                  Expanded(child: _headCell('领取时间')),
                  Expanded(child: _headCell('授权码')),
                  Expanded(child: _headCell('到期时间')),
                  Expanded(child: _headCell('状态')),
                ],
              ),
            ),
            // 记录列表（空白演示）
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }

  static Widget _headCell(String text) {
    return Center(
      child: Text(text,
          style: const TextStyle(
              fontSize: 14, color: Colors.white, fontFamily: 'SourceHanSans')),
    );
  }
}

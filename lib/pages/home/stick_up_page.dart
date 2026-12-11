import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 置顶会员页，对应 home_act_stick_up.xml。
class StickUpPage extends StatelessWidget {
  const StickUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppTitleBar(
              title: '置顶会员',
              bg: Colors.transparent,
            ),
            Container(height: 8, color: const Color(0xFFFAFAFA)),
            const Padding(
              padding: EdgeInsets.only(left: 9, top: 14),
              child: Text('开通VIP畅想置顶流量特权',
                  style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFFCEA976),
                      fontFamily: 'SourceHanSans')),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(9, 9, 9, 0),
              child: Text(
                  '包含了置顶信息、浏览量、曝光量提升、置顶会员专属标示、让更多客户一眼看到您！做顶流微商！',
                  style: TextStyle(
                      fontSize: 9,
                      color: Color(0xFF9A9898),
                      fontFamily: 'SourceHanSans')),
            ),
            // 套餐列表（空白演示）
            const SizedBox(height: 22),
            Container(
              height: 40,
              margin: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFCDA875),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('立即开通',
                  style: TextStyle(
                      fontSize: 17, color: Colors.white, fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }
}

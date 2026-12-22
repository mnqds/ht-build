import 'package:flutter/material.dart';
import '../../widgets/common/ui.dart';

/// 客服页（外层「我的」页「客服联系方式」入口），对应 home_act_promotion_code.xml。
class PromotionCodePage extends StatelessWidget {
  const PromotionCodePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(title: '客服'),
            Expanded(
              child: Column(
                children: [
                  const SizedBox(height: 80),
                  const Text('客服联系方式',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF191919),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 70),
                  const Text('微信：S480_Work',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3D9AEC),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 50),
                  const Text('QQ：2390425589',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3D9AEC),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

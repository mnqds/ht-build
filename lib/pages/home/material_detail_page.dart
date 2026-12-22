import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 配音页，对应 home_act_material_detail.xml。
class MaterialDetailPage extends StatelessWidget {
  const MaterialDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFF283149),
        body: Column(
          children: [
            const AppTitleBar(title: '配音', rightText: '保存'),
            // 视频区（空白演示）
            Container(
              width: double.infinity,
              height: 230,
              color: const Color(0xFF283149),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _action(RImg.iconMaterialListen, '试听', 38),
                      const SizedBox(width: 62),
                      _action(RImg.iconMaterialBtn, '配音', 50),
                      const SizedBox(width: 62),
                      _action(RImg.iconMaterialDel, '删除', 38),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _action(String icon, String label, double size) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: size, height: size, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(label,
              style: const TextStyle(
                  fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans')),
        ),
      ],
    );
  }
}

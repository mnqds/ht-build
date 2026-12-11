import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信「群发助手」页（对应 wei_act_group_assistant.xml）
class WxGroupAssistantPage extends StatelessWidget {
  const WxGroupAssistantPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFECEDEE),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFECEDEE)),
            _titleBar(context),
            SizedBox(height: 0.5, child: ColoredBox(color: dc(0xFFD2D3D4))),
            const Expanded(child: SizedBox.expand()),
            SizedBox(height: 0.5, child: ColoredBox(color: dc(0xFFD2D3D4))),
            SizedBox(
              height: 52,
              child: Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('静态模拟器暂不支持新建群发',
                          style: TextStyle(fontFamily: 'SourceHanSans')),
                      duration: Duration(milliseconds: 900),
                    ));
                  },
                  child: SizedBox(
                    width: 90,
                    height: 35,
                    child: Center(
                      child: Text('新建群发',
                          style: TextStyle(
                              fontSize: 14,
                              color: dc(0xFF526091),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 35,
                height: 35,
                margin: const EdgeInsets.only(left: 5),
                padding: const EdgeInsets.all(10),
                child: Image.asset(da(RImg.icBack),
                    width: 15, height: 15, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('群发助手',
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(RImg.setting,
                  width: 20, height: 20, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 添加案例页，对应 home_act_add_example.xml。
class AddExamplePage extends StatelessWidget {
  const AddExamplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _titleBar(context),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('标题',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontFamily: 'SourceHanSans')),
                      Container(
                        height: 34,
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7F7F7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('请输入标题',
                            style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFFC1C1C1),
                                fontFamily: 'SourceHanSans')),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 31),
                        child: Text('上传图片',
                            style: TextStyle(
                                fontSize: 15,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                      // 上传图片列表（空白演示）
                      const SizedBox(height: 13),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              height: 58,
              margin: const EdgeInsets.fromLTRB(19, 0, 19, 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFA6659),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('完成',
                  style: TextStyle(
                      fontSize: 19, color: Colors.white, fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF3F17E7), Color(0xFF8E4EEA)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: Column(
        children: [
          const StatusBarSpacer(color: Colors.transparent),
          SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text('添加案例',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: SecureImage.asset(RImg.iconBackWhite,
                          width: 20, height: 20, fit: BoxFit.contain),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

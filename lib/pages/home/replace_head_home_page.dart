import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 替换头像页，对应 home_act_replace_head_home.xml。
class ReplaceHeadHomePage extends StatelessWidget {
  const ReplaceHeadHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const AppTitleBar(
              title: '替换头像',
              bg: Colors.transparent,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    SecureImage.asset(RImg.icAddPic,
                        width: 108, height: 108, fit: BoxFit.contain),
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text('1.选取聊天截图',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontFamily: 'SourceHanSans')),
                    ),
                    Container(
                      height: 1,
                      margin: const EdgeInsets.fromLTRB(15, 15, 15, 0),
                      color: const Color(0xFFE5E5E5),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 15, 20, 0),
                      child: Row(
                        children: [
                          Text('2.原始头像',
                              style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.black,
                                  fontFamily: 'SourceHanSans')),
                          Spacer(),
                          Text('3.新头像',
                              style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.black,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Row(
                        children: [
                          SecureImage.asset(RImg.icPlus,
                              width: 44, height: 44, fit: BoxFit.contain),
                          const Expanded(
                            child: Center(
                              child: Text('替换成 ->',
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: Colors.black,
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ),
                          SecureImage.asset(RImg.icPlus,
                              width: 44, height: 44, fit: BoxFit.contain),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 15),
                      child: Text('*原始头像从聊天截图中截取',
                          style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF999999),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(height: 30),
                    _roundButton('视频教程', marginBottom: 10),
                    _roundButton('人工智能一键合成', marginBottom: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundButton(String text, {double marginBottom = 0}) {
    return Container(
      height: 50,
      margin: EdgeInsets.fromLTRB(18, 0, 18, marginBottom),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF283149),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans')),
    );
  }
}

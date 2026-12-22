import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 九宫格截图页，对应 home_act_sudoku.xml。
class SudokuPage extends StatelessWidget {
  const SudokuPage({super.key});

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
              title: '九宫格截图',
              bg: Colors.transparent,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 35),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 35,
                      margin: const EdgeInsets.only(left: 40, right: 30),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                            image: SecureAssetImage(RImg.btnSudokuBg),
                            fit: BoxFit.fill),
                      ),
                      child: const Text('从相册选择',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 35,
                      margin: const EdgeInsets.only(right: 40),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                            image: SecureAssetImage(RImg.btnSudokuBg),
                            fit: BoxFit.fill),
                      ),
                      child: const Text('相机',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 40, top: 30),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('提示:',
                    style: TextStyle(
                        fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 40, top: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('1.选取图片-> 2.调整截图区域-> 3.开始截图',
                    style: TextStyle(
                        fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

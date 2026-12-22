import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 我的钱包页，对应 home_act_my_wallet.xml。
class MyWalletPage extends StatelessWidget {
  const MyWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SecureImage.asset(RImg.iconMineWalletTop,
                  width: double.infinity, height: 180, fit: BoxFit.fill),
            ),
            Column(
              children: [
                const AppTitleBar(
                  title: '我的钱包',
                  bg: Colors.transparent,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _topCard(),
                        _recordCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _topCard() {
    return Container(
      height: 208,
      margin: const EdgeInsets.fromLTRB(12, 30, 12, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 15),
            child: Text('',
                style: TextStyle(
                    fontSize: 43,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
          const Text('钱包金额(元)',
              style: TextStyle(
                  fontSize: 11, color: Color(0xFF8E8E8E), fontFamily: 'SourceHanSans')),
          Container(
            width: 90,
            height: 32,
            margin: const EdgeInsets.only(top: 19),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF8BABFF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('提现',
                style: TextStyle(
                    fontSize: 17,
                    color: Color(0xFF000511),
                    fontFamily: 'SourceHanSans')),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: const [
                      Text('',
                          style: TextStyle(
                              fontSize: 19,
                              color: Color(0xFF000511),
                              fontFamily: 'SourceHanSans')),
                      Text('累计收益(元)',
                          style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF8E8E8E),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                Container(width: 1, height: 38, color: const Color(0xFFF0F0F0)),
                Expanded(
                  child: Column(
                    children: const [
                      Text('',
                          style: TextStyle(
                              fontSize: 19,
                              color: Color(0xFF000511),
                              fontFamily: 'SourceHanSans')),
                      Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Text('冻结金额(元)',
                            style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF8E8E8E),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 11, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                SecureImage.asset(RImg.iconRectangleMine,
                    width: 2, height: 20, fit: BoxFit.fill),
                const Padding(
                  padding: EdgeInsets.only(left: 5),
                  child: Text('提现记录',
                      style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF000511),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
          // 提现记录列表（空白演示）
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 名片信息页，对应 home_act_connection_info.xml。
class ConnectionInfoPage extends StatelessWidget {
  const ConnectionInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _titleBar(context),
            Container(height: 95, decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF70CCF4), Color(0xFF2D8BEA)],
              ),
            )),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _card(),
                    _infoTitle('基本信息', top: 13),
                    _contactRow(RImg.iconConnectionCardIphone, top: 20),
                    _contactRow(RImg.iconConnectionCardWechat, top: 10),
                    _contactRow(RImg.iconConnectionCardQq, top: 10),
                    Container(height: 9, margin: const EdgeInsets.only(top: 23), color: const Color(0xFFF7F7F7)),
                    _infoTitle('个人简介', top: 9),
                    const SizedBox(height: 60),
                    Container(height: 9, color: const Color(0xFFF7F7F7)),
                    _infoTitle('他的展示', top: 9),
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Row(
                        children: [
                          _showBox(),
                          _showBox(),
                          _showBox(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
          colors: [Color(0xFF70CCF4), Color(0xFF2D8BEA)],
        ),
      ),
      child: Column(
        children: [
          const StatusBarSpacer(color: Colors.transparent),
          SizedBox(
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text('',
                    style: TextStyle(
                        fontSize: 17,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card() {
    return Container(
      height: 180,
      width: double.infinity,
      child: Container(
        height: 177,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          image: DecorationImage(
              image: SecureAssetImage(RImg.iconConnectionCardWhite),
              fit: BoxFit.fill),
        ),
        child: Row(
          children: [
            Container(
              width: 66,
              height: 66,
              margin: const EdgeInsets.fromLTRB(27, 37, 10, 0),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 37),
                    child: Row(
                      children: [
                        const Text('',
                            style: TextStyle(
                                fontSize: 19,
                                color: Color(0xFF060708),
                                fontFamily: 'SourceHanSans')),
                        Container(width: 20, height: 20, margin: const EdgeInsets.only(left: 5)),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Text('',
                        style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF060708),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTitle(String text, {double top = 0}) {
    return Padding(
      padding: EdgeInsets.only(left: 9, top: top),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, color: Color(0xFF060708), fontFamily: 'SourceHanSans')),
    );
  }

  Widget _contactRow(String icon, {double top = 0}) {
    return Padding(
      padding: EdgeInsets.only(left: 9, top: top),
      child: Row(
        children: [
          SecureImage.asset(icon, width: 16, height: 16, fit: BoxFit.contain),
          const Padding(
            padding: EdgeInsets.only(left: 7),
            child: Text('',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF576B95),
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(right: 20),
            child: Text('复制',
                style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF3C9AED),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _showBox() {
    return Container(
      width: 100,
      height: 100,
      margin: const EdgeInsets.only(left: 15),
      color: const Color(0xFFF7F7F7),
    );
  }
}

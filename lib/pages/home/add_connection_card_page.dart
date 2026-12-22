import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 编辑名片页，对应 home_act_add_connection_card.xml。
class AddConnectionCardPage extends StatelessWidget {
  const AddConnectionCardPage({super.key});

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
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('个人昵称'),
                      _input('请输入个人昵称'),
                      _label('公司或团队名称', top: 30),
                      _input('公司/团队/项目'),
                      _label('微信号', top: 30),
                      _input('请输入微信号'),
                      _label('手机号', top: 30),
                      _input('选填'),
                      _label('QQ号', top: 30),
                      _input('选填'),
                      _label('个人简介', top: 30),
                      _input('最多可输入50个字', height: 100, topAlign: true),
                      _label('分类', top: 31),
                      const SizedBox(height: 100),
                      _label('添加头像', top: 31),
                      Container(
                        width: 84,
                        height: 84,
                        margin: const EdgeInsets.only(top: 13),
                        decoration: BoxDecoration(
                          image: DecorationImage(
                              image: SecureAssetImage(RImg.iconAddProductTwo),
                              fit: BoxFit.fill),
                        ),
                      ),
                      _label('商品图片', top: 31),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _photoBox(),
                              _photoBox(),
                              _photoBox(),
                              SecureImage.asset(RImg.iconAddProduct,
                                  width: 84, height: 84, fit: BoxFit.contain),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        height: 58,
                        margin: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4AA7EE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('完成',
                            style: TextStyle(
                                fontSize: 19,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      ),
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
                const Text('编辑名片',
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
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 17,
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

  Widget _label(String text, {double top = 0}) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
    );
  }

  Widget _input(String hint, {double height = 34, bool topAlign = false}) {
    return Container(
      height: height,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: topAlign ? Alignment.topLeft : Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(hint,
          style: const TextStyle(
              fontSize: 15,
              color: Color(0xFFC1C1C1),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _photoBox() {
    return Container(
      width: 84,
      height: 84,
      margin: const EdgeInsets.only(right: 10),
      color: const Color(0xFFF7F7F7),
    );
  }
}

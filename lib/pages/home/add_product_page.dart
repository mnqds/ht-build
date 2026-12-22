import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 添加商品页，对应 home_act_add_product.xml。
class AddProductPage extends StatelessWidget {
  const AddProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _titleBar(context, '添加商品'),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('产品标题'),
                      _input('请输入产品名称'),
                      _label('商品价格', top: 30),
                      _input('请输入商品价格'),
                      _iconLabel('原价', top: 30),
                      _input('请输入原价'),
                      _iconLabel('副标题', top: 30),
                      _input('可输入代理价格，代理模式'),
                      _label('推荐理由', top: 31),
                      _input('请输入推荐理由', height: 100, topAlign: true),
                      _label('商品主图', top: 31),
                      const SizedBox(height: 10),
                      _label('添加商品详情图', top: 31),
                      const SizedBox(height: 10),
                      _label('添加二维码', top: 31),
                      Container(
                        width: 73,
                        height: 73,
                        margin: const EdgeInsets.only(top: 13, left: 23),
                        decoration: BoxDecoration(
                          image: DecorationImage(
                              image: SecureAssetImage(RImg.iconAddProductTwo),
                              fit: BoxFit.fill),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              height: 58,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEA3A3C),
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

  Widget _titleBar(BuildContext context, String title) {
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
                Text(title,
                    style: const TextStyle(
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

  Widget _label(String text, {double top = 0}) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Text(text,
          style: const TextStyle(
              fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
    );
  }

  Widget _iconLabel(String text, {double top = 0}) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        children: [
          Container(width: 15, height: 15, margin: const EdgeInsets.only(left: 5)),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(text,
                style: const TextStyle(
                    fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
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
}

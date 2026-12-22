import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 商品详情页，对应 home_act_business_product_detail.xml。
class BusinessProductDetailPage extends StatelessWidget {
  const BusinessProductDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _banner(context),
                    _priceBar(),
                    const Padding(
                      padding: EdgeInsets.only(top: 21, left: 22),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 22, top: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('推荐理由',
                            style: TextStyle(
                                fontSize: 13,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                    _reasonRow(),
                    Container(
                        height: 8,
                        margin: const EdgeInsets.only(top: 50),
                        color: const Color(0xFFF9F9FE)),
                    const Padding(
                      padding: EdgeInsets.only(top: 57),
                      child: Text('详情介绍',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontFamily: 'SourceHanSans')),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 5, bottom: 30),
                      child: Text('Details',
                          style: TextStyle(
                              fontSize: 8,
                              color: Colors.black,
                              fontFamily: 'SourceHanSans')),
                    ),
                    // 详情图片列表（空白演示）
                  ],
                ),
              ),
            ),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _banner(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 360,
          color: const Color(0xFFF7F7F7),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 11,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: SecureImage.asset(RImg.iconBusinessLeft,
                width: 30, height: 30, fit: BoxFit.contain),
          ),
        ),
      ],
    );
  }

  Widget _priceBar() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFF485E),
      padding: const EdgeInsets.fromLTRB(22, 19, 15, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
          Row(
            children: [
              SecureImage.asset(RImg.bgWhiteProductDetailBottom,
                  width: 4, height: 5, fit: BoxFit.fill),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Text('',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
              const Spacer(),
              Container(width: 28, height: 28),
              const Text('',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reasonRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 5, left: 22, right: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              height: 104,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                image: DecorationImage(
                    image: SecureAssetImage(RImg.iconBusinesscardDescriptionBg),
                    fit: BoxFit.fill),
              ),
              child: const Align(
                alignment: Alignment.topLeft,
                child: Text('',
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          Container(
            width: 99,
            height: 99,
            margin: const EdgeInsets.only(left: 13),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.only(bottom: 15, top: 10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 49,
              margin: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF16C3FE), width: 1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('删除',
                  style: TextStyle(
                      fontSize: 21,
                      color: Color(0xFF16C3FE),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Expanded(
            child: Container(
              height: 49,
              margin: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF16C3FE),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('编辑',
                  style: TextStyle(
                      fontSize: 21,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }
}

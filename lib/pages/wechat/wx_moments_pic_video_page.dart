import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「朋友圈图片/视频查看」页（对应 wei_act_moments_pic_video.xml）
class WxMomentsPicVideoPage extends StatelessWidget {
  const WxMomentsPicVideoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Column(
          children: [
            const StatusBarSpacer(color: Color(0xFF242424)),
            _titleBar(context),
            const Expanded(child: SizedBox.expand()),
            _commentBar(),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      height: 50,
      color: const Color(0xFF242424),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 30,
                height: 35,
                padding: const EdgeInsets.all(5),
                child: SecureImage.asset(RImg.iconBackWhite,
                    width: 20, height: 25, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('time',
                style: TextStyle(
                    fontSize: 17,
                    color: Color(0xFFCFCFCF),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: SecureImage.asset(RImg.iconPointWhite,
                  width: 17, height: 4, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _commentBar() {
    return Container(
      width: double.infinity,
      height: 90,
      padding: const EdgeInsets.fromLTRB(18, 0, 50, 12),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: SecureAssetImage(RImg.iconMomentShowBigTextBg),
          fit: BoxFit.fill,
        ),
      ),
      alignment: Alignment.bottomLeft,
      child: const Text('',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _bottomBar() {
    return Container(
      height: 50,
      color: const Color(0xFF333333),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: SecureImage.asset(RImg.iconMomentPraise,
                width: 15, height: 15, fit: BoxFit.contain),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 10),
            child: Text('赞',
                style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: SecureImage.asset(RImg.iconMomentComment,
                width: 15, height: 15, fit: BoxFit.contain),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 10),
            child: Text('评论',
                style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          const Text('详情',
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
          Padding(
            padding: const EdgeInsets.only(left: 5, right: 12),
            child: SecureImage.asset(RImg.iconAlipayMineBackWhite,
                width: 8, height: 12, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}

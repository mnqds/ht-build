import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信搜索页，对应 wei_act_wechat_search.xml（空白态：搜索栏 + AI搜索 + 页面设置）。
class WxSearchPage extends StatelessWidget {
  const WxSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StatusBarSpacer(color: dc(0xFFEDEDED)),
            const SizedBox(height: 12),
            _searchBarRow(context),
            const SizedBox(height: 43),
            _aiSearchPill(),
            const Spacer(),
            const Center(
              child: Text('页面设置',
                  style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF5B6A91),
                      fontFamily: 'SourceHanSans')),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _searchBarRow(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Stack(
        children: [
          Positioned(
            left: 11,
            right: 52,
            top: 0,
            bottom: 0,
            child: _searchBar(),
          ),
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: const Text('取消',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF5B6A91),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(width: 7),
          SecureImage.asset(da(RImg.iconBottomSearch), width: 16, height: 16, fit: BoxFit.contain),
          const SizedBox(width: 7),
          Expanded(
            child: Text('搜索',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFFA7A7A7),
                    fontFamily: 'SourceHanSans')),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SecureImage.asset(RImg.iconWechatSearchVoiceBg,
                width: 17, height: 17, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _aiSearchPill() {
    return Center(
      child: Container(
        width: 72,
        height: 33,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(16.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('AI搜索',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF7C7C7C),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(width: 6),
            SecureImage.asset(RImg.icBillRight, width: 7, height: 10, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }
}

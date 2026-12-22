import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「搜索」列表页（对应 wei_act_wechat_search_list.xml）
class WxWechatSearchListPage extends StatelessWidget {
  const WxWechatSearchListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcPageBg,
        body: Column(
          children: [
            StatusBarSpacer(color: dcPageBg),
            SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 28,
                        margin: const EdgeInsets.only(left: 11),
                        padding: const EdgeInsets.only(left: 7),
                        decoration: BoxDecoration(
                          color: dcCard,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            SecureImage.asset(da(RImg.iconBottomSearch),
                                width: 16, height: 16, fit: BoxFit.contain),
                            const SizedBox(width: 7),
                            Text('搜索',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFFA7A7A7),
                                    fontFamily: 'SourceHanSans')),
                            const Spacer(),
                            Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: SecureImage.asset(da(RImg.iconWechatSearchCloseTipBg),
                                  width: 17, height: 17, fit: BoxFit.contain),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 11, right: 12),
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF5B6A91),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ),
              ),
            ),
            const Expanded(child: SizedBox.expand()),
          ],
        ),
      ),
    );
  }
}

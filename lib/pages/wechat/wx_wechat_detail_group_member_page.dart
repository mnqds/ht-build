import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「群成员」页（对应 wei_act_wechat_detail_group_member.xml）
class WxWechatDetailGroupMemberPage extends StatelessWidget {
  const WxWechatDetailGroupMemberPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEFEFEF)),
            SizedBox(
              height: 50,
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 40,
                        height: 30,
                        margin: const EdgeInsets.only(left: 10),
                        padding: const EdgeInsets.all(5),
                        child: SecureImage.asset(da(RImg.icBack),
                            width: 20, height: 20, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(left: 55),
                      child: Text('群成员',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: dc(0xFF171717),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 44,
              color: dcCard,
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  SecureImage.asset(RImg.iconGroupMemberSearch,
                      width: 17, height: 17, fit: BoxFit.contain),
                  const SizedBox(width: 9),
                  Text('搜索',
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFFB1B2B3),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
            SizedBox(height: 1, child: ColoredBox(color: dc(0xFFD7D8D9))),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 24),
                        _memberItem(RImg.icPeopleAdd, '通讯录添加'),
                        const SizedBox(width: 22),
                        _memberItem(RImg.icPeopleAdd, '自动获取'),
                        const SizedBox(width: 22),
                        _memberItem(RImg.icPeopleDel, '删除成员'),
                      ],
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

  Widget _memberItem(String icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: 40, height: 40, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
        ),
      ],
    );
  }
}

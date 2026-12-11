import 'package:flutter/material.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信-身份信息（对标 wei_act_identity_information.xml）
class WxIdentityInformationPage extends StatelessWidget {
  const WxIdentityInformationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        body: Column(
          children: [
            _titleBar(context),
            // 实名认证状态卡片
            Container(
              height: 168,
              color: dcCard,
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: Text('实名认证状态',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF222222),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        const Spacer(),
                        Padding(
                          padding: EdgeInsets.only(right: 15),
                          child: Text('已认证(**)',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF666666),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ],
                    ),
                  ),
                  Container(
                      height: 0.5,
                      margin: const EdgeInsets.only(left: 16),
                      color: dc(0xFFE6E6E6)),
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: Text('个人信息',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF222222),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        const Spacer(),
                        Padding(
                          padding: EdgeInsets.only(right: 35),
                          child: Text('已完善',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF666666),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 18),
                          child: Image.asset(RImg.iconArrawRight,
                              width: 6, height: 12, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                  Container(
                      height: 0.5,
                      margin: const EdgeInsets.only(left: 16),
                      color: dc(0xFFE6E6E6)),
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 16),
                          child: Text('证件照片',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF222222),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        const Spacer(),
                        Padding(
                          padding: EdgeInsets.only(right: 15),
                          child: Text('已上传',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF666666),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 更新实名
            Container(
              height: 56,
              margin: const EdgeInsets.only(top: 8),
              color: dcCard,
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text('更新实名',
                        style: TextStyle(
                            fontSize: 16,
                            color: dc(0xFF222222),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 18),
                    child: Image.asset(RImg.iconArrawRight,
                        width: 6, height: 12, fit: BoxFit.contain),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Column(
              children: [
                Text('常见问题',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF576B95),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 5),
                Text('本服务由财付通提供',
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF7F7F7F),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEFEFEF)),
        SizedBox(
          height: 50,
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 40,
                  height: 50,
                  padding: const EdgeInsets.all(10),
                  alignment: Alignment.centerLeft,
                  child: Image.asset(da(RImg.icBack),
                      height: 18, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 6),
              Text('身份信息',
                  style: TextStyle(
                      fontSize: 16,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ),
      ],
    );
  }
}

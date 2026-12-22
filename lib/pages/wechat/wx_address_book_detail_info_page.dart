import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信"通讯录详情信息"页（对应 wei_act_address_book_detail_info.xml）
class WxAddressBookDetailInfoPage extends StatelessWidget {
  const WxAddressBookDetailInfoPage({super.key});

  static Color get _line => dc(0xFFE4E5E6);

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            WxNavBar(
              title: '朋友资料',
              showBack: true,
              color: dc(0xFFEDEDED),
              height: 50,
              titleSize: 16,
              showBottomLine: true,
              lineColor: _line,
              lineHeight: 1,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const _SectionTitle('备注'),
                  _infoRow(context, '备注名', '', isHint: true),
                  _infoRow(context, '电话', ''),
                  _infoRow(context, '标签', ''),
                  _infoRow(context, '备忘', ''),
                  _infoRow(context, '照片', '', showArrowOnly: true),
                  const _SectionTitle('朋友权限'),
                  Container(
                    color: dcCard,
                    constraints: const BoxConstraints(minHeight: 50),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 14),
                          child: Text('权限',
                              style: TextStyle(
                                  fontSize: 15.33,
                                  color: dc(0xFF000000),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Expanded(
                          child: Text('',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                  fontSize: 15.33,
                                  color: dc(0xFF7F7F7F),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        const SizedBox(width: 14),
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: SecureImage.asset(RImg.iconArrawRight,
                              width: 6, height: 12, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                  const _SectionTitle('更多信息'),
                  _infoRow(context, '我和他的共同群聊', '0个'),
                  _infoRow(context, '签名', '', showArrow: false),
                  _infoRow(context, '来源', '通过扫一扫添加', showArrow: false),
                  _infoRow(context, '添加时间', '未添加时间', showArrow: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value,
      {bool isHint = false, bool showArrow = true, bool showArrowOnly = false}) {
    return Container(
      height: 50,
      color: dcCard,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 15.33,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: showArrow ? 32 : 14),
              child: Text(value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15.33,
                      color: dc(0xFF7F7F7F),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          if (showArrow || showArrowOnly)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: SecureImage.asset(RImg.iconArrawRight,
                    width: 6, height: 12, fit: BoxFit.contain),
              ),
            ),
          Positioned(
            left: 14, right: 0, bottom: 0,
            child: Container(height: 1, color: _line),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 39,
      padding: const EdgeInsets.only(left: 14, bottom: 3),
      alignment: Alignment.bottomLeft,
      child: Text(text,
          style: TextStyle(
              fontSize: 13.33,
              color: dc(0xFF7F7F7F),
              fontFamily: 'SourceHanSans')),
    );
  }
}

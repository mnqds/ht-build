import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信-个人信息（对标 wei_act_identity_info_edit.xml）
class WxIdentityInfoEditPage extends StatelessWidget {
  const WxIdentityInfoEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            _topBar(context),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 50),
                    Text('个人信息',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(height: 60),
                    const _SectionLabel('其他信息'),
                    const SizedBox(height: 10),
                    _divider(),
                    _row('姓名', '**岳', valueColor: dc(0xFF808080)),
                    _divider(),
                    _row('性别', '男'),
                    _divider(),
                    _row('国籍', '中国', valueColor: dc(0xFF808080)),
                    _divider(),
                    _row('证件类型', '居民身份证',
                        valueColor: dc(0xFF808080)),
                    _divider(),
                    _row('证件号', '3****************5',
                        valueColor: dc(0xFF808080)),
                    _divider(),
                    _row('证件有效期\n开始', '2016-07-06', arrow: true),
                    _divider(),
                    _row('证件有效期\n结束', '2016-07-06', arrow: true),
                    _divider(),
                    const SizedBox(height: 24),
                    const _SectionLabel('其他信息'),
                    const SizedBox(height: 10),
                    _divider(),
                    _row('职业类别', '专业人员和研究人员', arrow: true),
                    _divider(),
                    _row('地址', '', arrow: true),
                    _divider(),
                    _row('手机号', '189******03', arrow: true),
                    _divider(),
                    _row('人脸识别', '已完善', arrow: true),
                    _divider(),
                    const SizedBox(height: 35),
                    Text('更新实名',
                        style: TextStyle(
                            fontSize: 12,
                            color: dc(0xFF616B88),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(height: 26),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: 28),
        color: dc(0xFFE8E8E8));
  }

  Widget _row(String label, String value,
      {Color? valueColor, bool arrow = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 28),
          SizedBox(
            width: 112,
            child: Text(label,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF1D1D1D),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 65),
              child: Text(value,
                  style: TextStyle(
                      fontSize: 15,
                      color: valueColor ?? dc(0xFF1D1D1D),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          if (arrow)
            Padding(
              padding: const EdgeInsets.only(right: 30),
              child: SecureImage.asset(RImg.iconArrawRight,
                  width: 7, height: 12, fit: BoxFit.contain),
            ),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Column(
      children: [
        StatusBarSpacer(color: dcCard),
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
                  padding: const EdgeInsets.all(2),
                  alignment: Alignment.centerLeft,
                  child: SecureImage.asset(RImg.iconWechatClose,
                      width: 24, height: 24, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 28),
        child: Text(text,
            style: TextStyle(
                fontSize: 12,
                color: dc(0xFF828282),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }
}

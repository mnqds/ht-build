import 'package:flutter/material.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「设置」页（对应 wei_act_wei_setting.xml）
class WxWeiSettingPage extends StatelessWidget {
  const WxWeiSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            _switchRow('隐藏app首页'),
            _switchRow('隐藏微信聊天列表操作弹窗'),
            _switchRow('隐藏微信通讯录操作弹窗'),
            _switchRow('隐藏账单创建弹窗'),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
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
          Center(
            child: Text('设置',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _switchRow(String text) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Text(text,
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: false,
              onChanged: (_) {},
              activeTrackColor: C.wxGreen,
              activeColor: Colors.white,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: dc(0xFFE5E5E5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}

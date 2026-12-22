import 'package:flutter/material.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「群聊详情」页（对应 wei_act_wechat_detail_group_setting.xml）
class WxWechatDetailGroupSettingPage extends StatelessWidget {
  const WxWechatDetailGroupSettingPage({super.key});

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
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _memberRow(),
                    Padding(
                      padding: EdgeInsets.only(top: 5, bottom: 10),
                      child: Center(
                        child: Text('查看全部成员',
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFF576B95),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                    SizedBox(height: 5, child: ColoredBox(color: dc(0xFFF6F6F6))),
                    _editRow('群聊名称', ''),
                    _editRow('群聊显示数量', ''),
                    _switchRow('置顶聊天'),
                    _switchRow('消息免打扰'),
                    _switchRow('使用听筒播放'),
                    _switchRow('是否为企业号'),
                    _switchRow('显示群成员昵称'),
                    SizedBox(height: 5, child: ColoredBox(color: dc(0xFFF6F6F6))),
                    _plainRow('设置聊天背景', showArrow: true),
                    _plainRow('清除聊天背景'),
                    _plainRow('清空聊天内容', showArrow: true),
                  ],
                ),
              ),
            ),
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
            child: Text('编辑群组',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 60,
              height: 30,
              margin: const EdgeInsets.only(right: 20),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: SecureAssetImage(RImg.iconButtonBgYellow),
                  fit: BoxFit.fill,
                ),
              ),
              child: const Text('完成',
                  style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _memberRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const SizedBox(width: 24),
          _memberItem(RImg.icPeopleAdd, '通讯录添加'),
          const SizedBox(width: 22),
          _memberItem(RImg.icPeopleAdd, '自动获取'),
          const SizedBox(width: 22),
          _memberItem(RImg.icPeopleDel, '删除成员'),
        ],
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

  Widget _editRow(String label, String value) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(label,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 15),
        ],
      ),
    );
  }

  Widget _switchRow(String text) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(text,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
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
          const SizedBox(width: 5),
        ],
      ),
    );
  }

  Widget _plainRow(String text, {bool showArrow = false}) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Text(text,
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          if (showArrow)
            Padding(
              padding: const EdgeInsets.only(right: 13),
              child: SecureImage.asset(RImg.iconArrawRight,
                  width: 6, height: 12, fit: BoxFit.contain),
            ),
        ],
      ),
    );
  }
}

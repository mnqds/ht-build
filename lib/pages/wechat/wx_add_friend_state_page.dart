import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「好友的状态」页（对应 wei_act_add_friend_state.xml）
class WxAddFriendStatePage extends StatelessWidget {
  const WxAddFriendStatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const StatusBarSpacer(color: Colors.white),
            _titleBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 18),
                      child: Text('状态选择',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF2E2E2E),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(height: 10),
                    // recycle_view 表情网格（5 列，28 项，对应 hc2.a/d + getData 的 emojiPos 顺序）
                    GridView.count(
                      crossAxisCount: 5,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      childAspectRatio: 0.9,
                      children: _emoji
                          .map((e) => _emojiItem(e.$1, e.$2))
                          .toList(),
                    ),
                    Container(
                      height: 100,
                      margin: const EdgeInsets.symmetric(horizontal: 18),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      alignment: Alignment.topLeft,
                      child: const Text('说点什么…',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFFA7A7A7),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Container(
                      margin: const EdgeInsets.fromLTRB(18, 13, 18, 0),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          SecureImage.asset(RImg.iconLocationState,
                              width: 17, height: 21, fit: BoxFit.contain),
                          const Padding(
                            padding: EdgeInsets.only(left: 18),
                            child: Text('添加位置',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFFAAAAAA),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 13, 18, 0),
                      child: Row(
                        children: [
                          SecureImage.asset(RImg.iconPhotographState,
                              width: 22, height:18, fit: BoxFit.contain),
                          const SizedBox(width: 20),
                          Container(
                            width: 50,
                            height: 50,
                            color: const Color(0xFFEDEDED),
                          ),
                        ],
                      ),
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

  static const _emoji = <(String, String)>[
    (RImg.filled1045, '美滋滋'),
    (RImg.filled1022, '裂开'),
    (RImg.filled1050, '哈哈哈'),
    (RImg.filled1023, '胡思乱想'),
    (RImg.filled1024, '发呆'),
    (RImg.filled1046, '数羊'),
    (RImg.filled1025, '搬砖'),
    (RImg.filled1026, '沉迷学习'),
    (RImg.filled1027, '忙'),
    (RImg.filled1047, '摸鱼'),
    (RImg.filled1028, '开会'),
    (RImg.filled1048, '出差'),
    (RImg.filled1036, '浪'),
    (RImg.filled1029, '打卡'),
    (RImg.filled1031, '运动'),
    (RImg.filled1049, '喝咖啡'),
    (RImg.filled1032, '喝酒'),
    (RImg.filled1033, '喝奶茶'),
    (RImg.filled1051, '干饭'),
    (RImg.filled1035, '带娃'),
    (RImg.filled1052, '拯救世界'),
    (RImg.filled1037, '听歌'),
    (RImg.filled1038, '追剧'),
    (RImg.filled1039, '吃瓜'),
    (RImg.filled1040, '玩游戏'),
    (RImg.filled1042, '宅'),
    (RImg.filled1043, '睡觉'),
    (RImg.filled1044, '(未知)'),
  ];

  Widget _emojiItem(String icon, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SecureImage.asset(icon, width: 30, height: 30, fit: BoxFit.contain),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF333333),
                fontFamily: 'SourceHanSans')),
      ],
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
                width: 48,
                height: 36,
                margin: const EdgeInsets.only(left: 12),
                padding: const EdgeInsets.all(5),
                child: SecureImage.asset(RImg.iconStateLeft,
                    width: 26, height: 26, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('好友的状态',
                style: TextStyle(
                    fontSize: 17,
                    color: Color(0xFF171717),
                    fontWeight: FontWeight.bold,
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
              child: const Text('保存',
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
}

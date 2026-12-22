import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 通讯录黑名单（原版星图实测 2026-12-19）：
/// 导航「通讯录黑名单」18sp Medium，整体 #EDEDED；空态「暂无黑名单好友」16sp #666，
/// 墨迹顶部 y=326.3dp 居中；有数据时白底 55.7dp 行（头像 40 左 16 + 名称 17 Medium）。
class WxBlacklistPage extends StatelessWidget {
  const WxBlacklistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEDEDED)),
            SizedBox(
              height: 50,
              child: Stack(
                children: [
                  Center(
                    child: Text('通讯录黑名单',
                        style: TextStyle(
                            fontSize: 18,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 52,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        child: SecureImage.asset(da(RImg.wxNavBack),
                            width: 17, height: 17, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: WxChatStore.instance,
                builder: (context, _) {
                  final list = WxChatStore.instance.blacklist;
                  if (list.isEmpty) {
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 249.3),
                        child: Text('暂无黑名单好友',
                            style: TextStyle(
                                fontSize: 16,
                                height: 1.2,
                                color: dc(0xFF666666),
                                fontFamily: 'SourceHanSans')),
                      ),
                    );
                  }
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [for (final c in list) _row(c)],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Contact c) {
    return Container(
      height: 55.7,
      color: dcCard,
      child: Row(
        children: [
          const SizedBox(width: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: avatarImage(c.avatar, width: 40, height: 40, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16.3),
          Expanded(
            child: Text(c.displayName,
                style: TextStyle(
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    color: dc(0xFF191919),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }
}

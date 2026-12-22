import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import '../../data/wx_chat_store.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'tabs/wx_chat_list_page.dart';
import 'tabs/wx_contacts_page.dart';
import 'tabs/wx_discover_page.dart';
import 'tabs/wx_mine_page.dart';
import '../../res/secure_assets.dart';

class WxMainPage extends StatefulWidget {
  const WxMainPage({super.key});

  @override
  State<WxMainPage> createState() => _WxMainPageState();
}

class _WxMainPageState extends State<WxMainPage> {
  int _index = 0;
  late final PageController _page;

  // 原版 WeChat 8.0.77 包内 tab 图标（未选=outlined 黑，选中=filled 绿 07C160）
  static const _tabs = [
    (RImg.wxTabChats, RImg.wxTabChatsOn, '微信'),
    (RImg.wxTabContacts, RImg.wxTabContactsOn, '通讯录'),
    (RImg.wxTabDiscover, RImg.wxTabDiscoverOn, '发现'),
    (RImg.wxTabMe, RImg.wxTabMeOn, '我'),
  ];

  @override
  void initState() {
    super.initState();
    _page = PageController();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _switchTab(int i) {
    setState(() => _index = i);
    _page.jumpToPage(i);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _page,
                physics: const ClampingScrollPhysics(),
                onPageChanged: (i) => setState(() => _index = i),
                children: const [
                  WxChatListPage(),
                  WxContactsPage(),
                  WxDiscoverPage(),
                  WxMinePage(),
                ],
              ),
            ),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dc(0xFFF7F7F7),
        border: Border(
          top: BorderSide(color: dc(0xFFE2E2E2), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
          height: 61.7,
          // 对标 qb2：tab 角标随未读数重算（1-9 小红圈 / 10-99 大圈 / 100+ 胶囊）
          child: ListenableBuilder(
            listenable: WxChatStore.instance,
            builder: (context, _) {
              final store = WxChatStore.instance;
              final badgeChat = store.totalChatUnread;
              final badgeAddress = store.addressUnread;
              final momentsDot = store.momentsRedOn;
              return Row(
                children: [
                  for (var i = 0; i < _tabs.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _switchTab(i),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 原 v_space1
                            const SizedBox(height: 1.3),
                            // 原 iv_img centerInside（+ tab 未读角标）
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SizedBox(
                                  width: 27,
                                  height: 27,
                                  child: SecureImage.asset(
                                    da(_index == i
                                        ? _tabs[i].$2
                                        : _tabs[i].$1),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                if (i == 0)
                                  Positioned(
                                      right: -9, top: -6, child: _numBadge(badgeChat)),
                                if (i == 1)
                                  Positioned(
                                      right: -9,
                                      top: -6,
                                      child: _numBadge(badgeAddress)),
                                if (i == 2 && momentsDot)
                                  Positioned(
                                    right: -6,
                                    top: -3,
                                    child: Container(
                                      width: 15,
                                      height: 15,
                                      decoration: const BoxDecoration(
                                        color: C.wxRed,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            // 原 v_space2 4dp
                            const SizedBox(height: 4),
                            Text(
                              _tabs[i].$3,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.0,
                                color: _index == i
                                    ? const Color(0xFF07C160)
                                    : dc(0xFF000000),
                                fontFamily: 'WeChatSans',
                                fontFamilyFallback: const ['SourceHanSans'],
                              ),
                            ),
                            // 原 v_space3 8dp
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
            ),
            // iOS 底部横条：整栏略抬一点，避免图标/文字贴着屏幕底部
            if (Platform.isIOS) const SizedBox(height: 11),
          ],
        ),
      ),
    );
  }

  /// 对标 qb2：1-9 小红圈数字、10-99 大圈数字、100+ 红色胶囊（不显示数字）
  Widget _numBadge(int n) {
    if (n <= 0) return const SizedBox.shrink();
    if (n >= 100) {
      return Container(
        width: 22,
        height: 14,
        decoration: BoxDecoration(
          color: C.wxRed,
          borderRadius: BorderRadius.circular(7),
        ),
      );
    }
    final big = n >= 10;
    return Container(
      width: big ? 22 : 16,
      height: big ? 22 : 16,
      decoration: const BoxDecoration(color: C.wxRed, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text('$n',
          style: TextStyle(
              color: Colors.white,
              fontSize: big ? 11 : 10,
              height: 1.0,
              fontWeight: FontWeight.w500,
              fontFamily: 'WeChatSans',
              fontFamilyFallback: const ['SourceHanSans'])),
    );
  }
}

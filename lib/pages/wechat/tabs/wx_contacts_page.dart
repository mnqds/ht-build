import 'dart:io';
import '../../../data/ios_preview_flag.dart';

import 'package:flutter/material.dart';
import '../../../data/wx_chat_store.dart';
import '../../../data/wx_data.dart';
import '../../../models/chat.dart';
import '../../../res/colors.dart';
import '../../../res/dark_assets.dart';
import '../../../res/dark_colors.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../wx_add_friend_page.dart';
import '../wx_friend_profile_page.dart';
import '../wx_search_page.dart';

class WxContactsPage extends StatefulWidget {
  const WxContactsPage({super.key});

  @override
  State<WxContactsPage> createState() => _WxContactsPageState();
}

class _WxContactsPageState extends State<WxContactsPage> {
  final ScrollController _scroll = ScrollController();
  String _hintLetter = '';
  bool _showHint = false;

  static const double _topItemH = 52; // 36 图标 + 8*2
  static const double _sectionH = 27;

  static const List<String> _indexItems = [
    '↑', '☆',
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
    '#',
  ];

  void _onIndex(String letter) {
    if (letter == '↑') {
      if (_scroll.hasClients) {
        _scroll.animateTo(0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut);
      }
      setState(() => _showHint = false);
      return;
    }
    if (letter == '☆' || letter == '#') {
      setState(() => _showHint = false);
      return;
    }
    setState(() {
      _hintLetter = letter;
      _showHint = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Column(
        children: [
          Container(
            color: dc(0xFFEFEFEF),
            child: Column(
              children: [
                StatusBarSpacer(color: dc(0xFFEFEFEF)),
                SizedBox(
                  // 原IPA标题行36pt，安卓43dp
                  height: (Platform.isIOS || kIosPreview) ? 32 : 43,
                  child: Stack(
                    children: [
                      Center(
                        child: Text('通讯录',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF171717),
                                fontFamily: 'WeChatSans',
                                fontFamilyFallback: const ['SourceHanSans'])),
                      ),
                      Positioned(
                        right: 13,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          children: [
                            // 原IPA：去除搜索/加号图标，仅保留人形加号
                            if (!(Platform.isIOS || kIosPreview))
                              GestureDetector(
                                child: Container(
                                  width: 27,
                                  height: 27,
                                  padding: const EdgeInsets.all(5),
                                  margin: const EdgeInsets.only(right: 10),
                                  child: Image.asset(da(RImg.iconSearch),
                                      fit: BoxFit.contain),
                                ),
                              ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                AppPageRoute(
                                    builder: (_) => const WxAddFriendPage()),
                              ),
                              child: Container(
                                width: 27,
                                height: 27,
                                padding: EdgeInsets.all(
                                    Platform.isIOS || kIosPreview ? 4 : 5),
                                child: Image.asset(
                                    Platform.isIOS || kIosPreview
                                        ? RImg.iconWechatContactsAddIos
                                        : RImg.iconAdd,
                                    fit: BoxFit.contain),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 原IPA：导航栏下方独立搜索框（仅iOS端）
          if (Platform.isIOS || kIosPreview)
            wxIosSearchBar(
              onTap: () => Navigator.of(context).push(
                AppPageRoute(builder: (_) => const WxSearchPage()),
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  color: dcPageBg,
                  child: ListenableBuilder(
                    listenable: WxChatStore.instance,
                    builder: (context, _) => ListView(
                      controller: _scroll,
                      padding: EdgeInsets.zero,
                      children: [
                        for (final e in WxData.addressTopEntries)
                          _topRow(e.key, e.value),
                        _sectionTip('我的企业及企业联系人'),
                        _linkmanRow(),
                        for (final c in WxChatStore.instance.friends)
                          _friendRow(c),
                        _friendsCountRow(),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: _sideBar(),
                    ),
                  ),
                ),
                if (_showHint) _hintBubble(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 顶部入口图标→文字间距（原 wei_fm_address_book.xml 各 marginLeft 逐项不同）
  double _topGap(String title) {
    switch (title) {
      case '新的朋友':
        return 16;
      case '公众号':
      case '服务号':
        return 14;
      default:
        return 15;
    }
  }

  Widget _topRow(String title, String icon) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (title == '新的朋友') {
          Navigator.of(context).push(
            AppPageRoute(builder: (_) => const WxAddFriendPage()),
          );
        }
      },
      child: Container(
        height: _topItemH,
        color: dcCard,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Stack(
          // 原版 tv_name 约束 parent 上下（整行 52dp 垂直居中）、v_line_bottom
          // 约束 parent 底部：Stack 在 padding 内 → Clip.none + bottom:-8 贴真实底部
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                Image.asset(icon, width: 36, height: 36, fit: BoxFit.contain),
                SizedBox(width: _topGap(title)),
                Text(title,
                    style: TextStyle(
                        fontSize: 17,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            Positioned(
              left: 66,
              right: 0,
              bottom: -8,
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
            // 「新的朋友」行复用通讯录红点 no1.a.n（与通讯录 tab 一致）
            if (title == '新的朋友')
              Positioned(
                right: 15,
                top: 0,
                bottom: 0,
                child: Center(child: _addressBadge()),
              ),
          ],
        ),
      ),
    );
  }

  /// 对标通讯录红点：1-9 小红圈、10-99 大圈、100+ 胶囊
  Widget _addressBadge() {
    final n = WxChatStore.instance.addressUnread;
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

  Widget _sectionTip(String text) {
    return Container(
      height: _sectionH,
      padding: const EdgeInsets.only(left: 15),
      color: dcPageBg,
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: TextStyle(
              fontSize: 11,
              color: dc(0xFF7B7B7B),
              fontFamily: 'WeChatSans',
              fontFamilyFallback: ['SourceHanSans'])),
    );
  }

  Widget _linkmanRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        height: _topItemH,
        color: dcCard,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Stack(
          // 同 _topRow：分割线贴 52dp 真实底部
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                Image.asset(RImg.iconWechatLinkman,
                    width: 36, height: 36, fit: BoxFit.contain),
                const SizedBox(width: 15),
                Text('企业微信联系人',
                    style: TextStyle(
                        fontSize: 17,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            Positioned(
              left: 66,
              right: 0,
              bottom: -8,
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _friendRow(Contact c) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // 原 App：通讯录点已添加好友 → 进入「通讯录详情」页（AddressBookDetailActivity）
      onTap: () => Navigator.of(context).push(
        AppPageRoute(builder: (_) => WxFriendProfilePage(contact: c)),
      ),
      child: Container(
        height: _topItemH,
        color: dcCard,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Stack(
          // 同 _topRow：分割线贴 52dp 真实底部
          clipBehavior: Clip.none,
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: avatarImage(c.avatar,
                      width: 36, height: 36, fit: BoxFit.cover),
                ),
                const SizedBox(width: 15),
                Text(c.displayName,
                    style: TextStyle(
                        fontSize: 17,
                        color: dc(0xFF000000),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
            Positioned(
              left: 66,
              right: 0,
              bottom: -8,
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _friendsCountRow() {
    return Container(
      height: 50,
      alignment: Alignment.center,
      color: dcCard,
      child: Text('${WxChatStore.instance.friendsCount}个朋友',
          style: TextStyle(
              fontSize: 17,
              color: dc(0xFF7B7B7B),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _sideBar() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragDown: (d) => _hit(d.localPosition),
      onVerticalDragUpdate: (d) => _hit(d.localPosition),
      onVerticalDragEnd: (_) =>
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) setState(() => _showHint = false);
          }),
      onTapUp: (_) =>
          Future.delayed(const Duration(milliseconds: 400), () {
            if (mounted) setState(() => _showHint = false);
          }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final l in _indexItems)
              SizedBox(
                height: 15,
                child: Center(
                  child: Text(l,
                      style: TextStyle(
                          fontSize: 10,
                          color: dc(0xFF484848),
                          fontWeight: FontWeight.w400,
                          height: 1.0,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _hit(Offset local) {
    const itemH = 15.0;
    final i = (local.dy / itemH).floor().clamp(0, _indexItems.length - 1);
    final l = _indexItems[i];
    if (l != _hintLetter || !_showHint || l == '↑' || l == '☆' || l == '#') {
      _onIndex(l);
    }
  }

  Widget _hintBubble() {
    return IgnorePointer(
      child: Center(
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0x99000000),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(_hintLetter,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'SourceHanSans')),
        ),
      ),
    );
  }
}

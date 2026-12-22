import 'package:flutter/material.dart';

import '../../data/zfb_data.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../wechat/wx_create_dialogs.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'tabs/zfb_black_messages_page.dart';
import 'zfb_friend_search_page.dart';
import 'zfb_scale.dart';
import 'zfb_select_address_book_page.dart' show zfbPinyinFirstLetter;
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 通讯录（zfb_act_address_book.xml + ZfbAddressBookActivity）：
/// 标题栏「朋友」→ BottomMenuDialog（添加朋友/批量添加朋友）；
/// 好友列表 = 黑金消息仓 friends（IS_ADD=1）按拼音首字母 A-Z 分组；
/// 点好友 → 查/建会话 → 聊天详情；长按 → NormalDialog 删除该好友；
/// 计数「{n}个朋友」；右侧 SideBar（↑☆A-Z#，14sp #484848）。
class ZfbAddressBookPage extends StatefulWidget {
  const ZfbAddressBookPage({super.key});

  @override
  State<ZfbAddressBookPage> createState() => _ZfbAddressBookPageState();
}

class _ZfbAddressBookPageState extends State<ZfbAddressBookPage> {
  /// initSideBar：↑ ☆ A-Z（26）#，共 29 项
  static const List<String> _sideBarItems = [
    '↑', '☆', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '#',
  ];

  final _store = ZfbBlackMsgStore.instance;
  final Map<String, GlobalKey> _sectionKeys = {};
  final GlobalKey _topKey = GlobalKey();

  /// getData：zfb_member_info IS_MYSELF=0 AND IS_ADD=1
  List<Contact> get _friends =>
      _store.friends.where((c) => c.isAdded).toList();

  /// 分组：昵称拼音首字母（nickName 优先），字母升序，'#' 恒排最后
  List<MapEntry<String, List<Contact>>> _buildSections() {
    final map = <String, List<Contact>>{};
    for (final c in _friends) {
      final name = (c.nickName?.isNotEmpty ?? false) ? c.nickName! : c.name;
      map.putIfAbsent(zfbPinyinFirstLetter(name), () => []).add(c);
    }
    final keys = map.keys.toList()
      ..sort((a, b) {
        if (a == '#') return 1;
        if (b == '#') return -1;
        return a.compareTo(b);
      });
    return [for (final k in keys) MapEntry(k, map[k]!)];
  }

  // ------------------------------------------------------------ 交互

  /// 「朋友」→ BottomMenuDialog['添加朋友','批量添加朋友']
  void _onFriendsTap() {
    showWxBottomMenu(context, items: const ['添加朋友', '批量添加朋友'],
        onSelected: (i) {
      if (i == 0) {
        // 添加朋友：随机用户 → vn2 弹窗（isShowNew(0)，隐藏陌生人开关）
        final u = buildRandomUsers(1, idPrefix: 'zfb_ab_r').first;
        showZfbBlackCreateSingleDialog(context,
            head: u.avatar,
            name: u.name,
            showStrangerSwitch: false,
            onSave: (avatar, name, _) {
          zfbBlackAddFriend(avatar, name);
          if (mounted) setState(() {});
        });
      } else if (i == 1) {
        // 批量添加朋友：EditNameDialog「批量好友个数:」（type=1 数字键盘）
        showZfbEditDialog(context,
                title: '批量好友个数:',
                hint: '请输入好友个数',
                appendColon: false,
                keyboardType: TextInputType.number,
                confirmValidator: (t) => int.tryParse(t.trim()) != null)
            .then((v) {
          if (v == null) return;
          final n = int.tryParse(v.trim());
          if (n == null || n <= 0) return;
          final ts = DateTime.now().millisecondsSinceEpoch;
          final users = buildRandomUsers(n, idPrefix: 'zfb_ab_b_$ts');
          for (final u in users) {
            zfbBlackAddFriend(u.avatar, u.name);
          }
          if (mounted) setState(() {});
        });
      }
    });
  }

  /// OnItemUserClick → userChatJump：查/建会话 → 聊天详情
  void _onFriendTap(Contact c) {
    final s = _store.openOrCreateSession(c);
    pushZfbBlackChatDetail(context, s);
  }

  /// OnItemLongClick → NormalDialog「删除该好友{name}?」取消 / 删除
  void _onFriendLongPress(Contact c) {
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 29, 15, 0),
              child: Text('删除该好友${c.name}?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF00161F),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(
              height: 76,
              margin: const EdgeInsets.only(top: 20),
              padding: const EdgeInsets.only(left: 18, right: 18, bottom: 22),
              child: Row(
                children: [
                  Expanded(
                    child: _normalBtn(
                        '取消', const Color(0xFF7B7B7B), () => Navigator.pop(ctx)),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _normalBtn('删除', const Color(0xFFEB4839), () {
                      Navigator.pop(ctx);
                      setState(() {
                        _store.friends.removeWhere((e) => e.id == c.id);
                        ZfbData.runtimeContacts
                            .removeWhere((e) => e.id == c.id);
                      });
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _normalBtn(String text, Color fg, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 17, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ------------------------------------------------------------ 布局

  @override
  Widget build(BuildContext context) {
    final sections = _buildSections();
    final friendCount = _friends.length;
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Column(
                children: [
                  const StatusBarSpacer(color: Colors.white),
                  _titleBar(context),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _searchBar(),
                          _topRow(RImg.iconAlipayAddressBookTop0, '新的朋友'),
                          _line(),
                          _topRow(RImg.iconAlipayAddressBookTop1, '群聊'),
                          _line(),
                          _topRow(RImg.iconAlipayAddressBookTop2, '生活号'),
                          _line(),
                          _topRow(RImg.iconAlipayAddressBookTop3, '生活圈'),
                          _line(),
                          _topRow(RImg.iconAlipayAddressBookTop4, '转账名片夹'),
                          for (final s in sections) ...[
                            _sectionHeader(s.key),
                            for (final c in s.value) _friendRow(c),
                          ],
                          const SizedBox(height: 28),
                          SizedBox(
                            height: 22,
                            child: Text('$friendCount个朋友',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 17,
                                    color: Color(0xFFA5A4A9),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          const SizedBox(height: 7),
                          const SizedBox(
                            height: 22,
                            child: Text('使用与帮助',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 17,
                                    color: Color(0xFF1A8EE9),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              // SideBar：约束 parent 顶→底（全高），文字垂直居中
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: _sideBar(sections),
              ),
            ],
          ),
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
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(RImg.iconAlipayTitlebarBackBtnBlue,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          // 「朋友」→ BottomMenuDialog
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _onFriendsTap,
              child: const Padding(
                padding: EdgeInsets.only(left: 40, top: 15, bottom: 15),
                child: Text('朋友',
                    style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF408CE2),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          const Center(
            child: Text('通讯录',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        AppPageRoute(builder: (_) => const ZfbFriendSearchPage()),
      ),
      child: Container(
        key: _topKey,
        height: 28,
        margin: const EdgeInsets.fromLTRB(9, 8, 9, 0),
        padding: const EdgeInsets.only(left: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F3),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          children: [
            SecureImage.asset(RImg.iconAlipayAddressBookSearch,
                width: 12, height: 12, fit: BoxFit.contain),
            const SizedBox(width: 7),
            const Text('搜索',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF868686),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  Widget _topRow(String icon, String title) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          const SizedBox(width: 10),
          SecureImage.asset(icon, width: 36, height: 36, fit: BoxFit.contain),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _line() {
    return Container(
      height: 0.33,
      margin: const EdgeInsets.only(left: 11),
      color: const Color(0xFFE5E5E5),
    );
  }

  /// item_zfb_address_book_info_title.xml：25dp #F1F1F6，10sp #A5A5A5
  Widget _sectionHeader(String letter) {
    final k = _sectionKeys.putIfAbsent(letter, GlobalKey.new);
    return Container(
      key: k,
      height: 25,
      color: const Color(0xFFF1F1F6),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 15),
      child: Text(letter,
          style: const TextStyle(
              fontSize: 10,
              color: Color(0xFFA5A5A5),
              fontFamily: 'SourceHanSans')),
    );
  }

  /// item_zfb_address_book_info.xml（setEdit 未调用 → iv_selector gone）：
  /// 头像 36×36 r4 ml15 + 名字 16sp ml15
  Widget _friendRow(Contact c) {
    final name = (c.nickName?.isNotEmpty ?? false) ? c.nickName! : c.name;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onFriendTap(c),
      onLongPress: () => _onFriendLongPress(c),
      child: Container(
        height: 50,
        color: Colors.white,
        child: Row(
          children: [
            const SizedBox(width: 15),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(c.avatar, width: 36, height: 36),
            ),
            const SizedBox(width: 15),
            Text(name,
                style: const TextStyle(
                    fontSize: 17,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  /// SideBar 14sp #484848：点击滚动到对应分组，↑ 回顶部，无分组字母无动作
  Widget _sideBar(List<MapEntry<String, List<Contact>>> sections) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: (_) {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7),
        color: Colors.transparent,
        alignment: Alignment.center,
        // 键盘弹起等矮空间场景防止 Column 溢出：可滚动兜底（正常高度下不会滚动）
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in _sideBarItems)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    final ctx = (item == '↑'
                        ? _topKey.currentContext
                        : _sectionKeys[item]?.currentContext);
                    if (ctx != null && ctx.mounted) {
                      Scrollable.ensureVisible(ctx,
                          duration: const Duration(milliseconds: 200));
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 0.5),
                    child: Text(item,
                        style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF484848),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

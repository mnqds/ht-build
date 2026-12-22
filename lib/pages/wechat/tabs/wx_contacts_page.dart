import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/wx_chat_store.dart';
import '../../../models/chat.dart';
import '../../../res/app_transitions.dart';
import '../../../res/colors.dart';
import '../../../res/dark_colors.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../../widgets/common/wx_new_edit_dialog.dart';
import '../wx_add_friend_form_page.dart';
import '../wx_add_friend_page.dart';
import '../wx_blacklist_page.dart';
import '../wx_create_dialogs.dart';
import '../wx_contacts_sub_pages.dart';
import '../wx_friend_profile_page.dart';
import '../wx_pay_qrcode_page.dart';
import '../wx_pay_sub_pages.dart';
import '../wx_search_page.dart';
import '../../../res/secure_assets.dart';

/// 通讯录（原版星图 MuMu 实测 2026-12-19，逐像素量取）：
/// - 顶部：状态栏+导航栏底色 #EAEAEA，标题「通讯录」18sp Medium #111 居中，
///   右上 ⊕ 18.7dp 墨迹（右 16.7）；导航高 50dp；
/// - 搜索区：#EAEAEA，白胶囊 x 7.33、上 5、高 37.7、圆角 6；放大镜 15dp + 搜索 15sp #B2B2B2；
/// - 功能行：新的朋友 52.3dp，群聊/标签/公众号/服务号各 55.7dp；图标 40dp 左 16，
///   文字 17sp Medium #191919 左 72.3；分割线左 71.7 右 0 颜色 #E5E5E5；
/// - 星标朋友：分组条高 32.3、底色 #EDEDED、文字 13sp #666 左 16；
/// - 字母分组条：高 32、底色 #EDEDED、字母 12sp #999 左 16；
/// - 好友行：高 55.7，头像 40dp 左 16 圆角 4，名称 17sp Medium #191919 左 72.3；
/// - 底部「N个朋友」：高 56 白底，居中 12sp #B2B2B2；
/// - 右侧索引：28 项（☆+A-Z+#），首项 y=231.7dp（相对内容区 157.7），每项高 17.77、宽 23.3，
///   文字 11sp #666。
class WxContactsPage extends StatefulWidget {
  const WxContactsPage({super.key});

  @override
  State<WxContactsPage> createState() => _WxContactsPageState();
}

class _WxContactsPageState extends State<WxContactsPage> {
  final ScrollController _scroll = ScrollController();
  String _hintLetter = '';
  bool _showHint = false;

  static const double _hNew = 52.3;
  static const double _hRow = 55.7;
  static const double _hStarHdr = 32.3;
  static const double _hLetterHdr = 32;
  static const double _hCount = 56;
  static const double _sideTop = 157.7;
  static const double _sideItem = 17.77;

  static const List<String> _indexItems = [
    '☆',
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
    'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
    '#',
  ];

  // 常用汉字拼音首字母（用于分组；未知归 #）
  static const Map<String, String> _py = {
    '阿': 'A', '爱': 'A',
    '白': 'B', '宝': 'B', '北': 'B',
    '陈': 'C', '测': 'C', '春': 'C',
    '大': 'D', '东': 'D',
    '二': 'E',
    '发': 'F', '方': 'F', '芳': 'F',
    '高': 'G', '郭': 'G', '光': 'G',
    '花': 'H', '红': 'H', '黄': 'H', '胡': 'H', '何': 'H', '海': 'H', '好': 'H', '欢': 'H',
    '杰': 'J', '江': 'J', '金': 'J',
    '可': 'K', '快': 'K',
    '老': 'L', '李': 'L', '林': 'L', '刘': 'L', '罗': 'L', '龙': 'L', '乐': 'L',
    '马': 'M', '美': 'M', '明': 'M', '慢': 'M', '梦': 'M', '木': 'M',
    '你': 'N', '南': 'N', '宁': 'N',
    '朋': 'P', '平': 'P', '潘': 'P',
    '群': 'Q', '青': 'Q', '钱': 'Q',
    '人': 'R', '日': 'R',
    '示': 'S', '孙': 'S', '苏': 'S', '沈': 'S', '山': 'S', '水': 'S',
    '天': 'T', '田': 'T', '唐': 'T',
    '王': 'W', '微': 'W', '吴': 'W', '文': 'W', '我': 'W', '晚': 'W', '五': 'W',
    '小': 'X', '星': 'X', '徐': 'X', '新': 'X', '夏': 'X', '许': 'X',
    '杨': 'Y', '娱': 'Y', '一': 'Y', '云': 'Y', '月': 'Y', '雨': 'Y', '叶': 'Y',
    '张': 'Z', '周': 'Z', '朱': 'Z', '郑': 'Z', '赵': 'Z', '中': 'Z', '子': 'Z',
  };

  String _letterOf(String name) {
    if (name.isEmpty) return '#';
    final first = name[0];
    final up = first.toUpperCase();
    if (up.codeUnitAt(0) >= 65 && up.codeUnitAt(0) <= 90) return up;
    return _py[first] ?? '#';
  }

  void _onIndex(String letter) {
    setState(() {
      _hintLetter = letter;
      _showHint = true;
    });
    if (letter == '☆' || letter == '#' || letter == '↑') {
      if (letter == '↑' && _scroll.hasClients) _scroll.jumpTo(0);
      return;
    }
    final off = _offsetOf(letter);
    if (off != null && _scroll.hasClients) {
      final max = _scroll.position.maxScrollExtent;
      _scroll.animateTo(off.clamp(0, max),
          duration: const Duration(milliseconds: 150), curve: Curves.easeOut);
    }
  }

  double? _offsetOf(String letter) {
    final friends = WxChatStore.instance.friends;
    final starred = friends.where((c) => c.isStar).toList();
    double y = _hNew + _hRow * 4;
    if (WxChatStore.instance.corpContactsVisible) {
      y += _hStarHdr + _hRow * 3;
    }
    if (starred.isNotEmpty) y += _hStarHdr + _hRow * starred.length;
    final map = _grouped(friends);
    for (final l in map.keys) {
      if (l == letter) return y;
      y += _hLetterHdr + _hRow * map[l]!.length;
    }
    return null;
  }

  Map<String, List<Contact>> _grouped(List<Contact> friends) {
    final map = <String, List<Contact>>{};
    for (final c in friends) {
      map.putIfAbsent(_letterOf(c.displayName), () => []).add(c);
    }
    final keys = map.keys.toList()
      ..sort((a, b) {
        if (a == '#') return 1;
        if (b == '#') return -1;
        return a.compareTo(b);
      });
    return {for (final k in keys) k: map[k]!};
  }

  Future<void> _open(Widget page) async {
    HapticFeedback.selectionClick();
    await Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: ColoredBox(
        color: dc(0xFFEDEDED),
        child: Column(
          children: [
            // 状态栏 + 导航栏（#EAEAEA）
            ColoredBox(
              color: dc(0xFFEAEAEA),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEAEAEA)),
                  SizedBox(
                    height: 53.6,
                    child: Stack(
                      children: [
                        Center(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onLongPress: _showManageFriendsSheet,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 8),
                              child: Text('通讯录',
                                  style: TextStyle(
                                      fontSize: 17,
                                      height: 1.0,
                                      fontWeight: FontWeight.w500,
                                      color: dc(0xFF111111),
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 14.7,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _showPlusMenu,
                              child: SizedBox(
                                width: 34,
                                height: 44,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: SecureImage.asset(RImg.wxCtAdd,
                                      width: 22.4,
                                      height: 22.4,
                                      fit: BoxFit.contain),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    children: [
                      // 搜索区（#EAEAEA）
                      ColoredBox(
                        color: dc(0xFFEAEAEA),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(7.33, 5, 7.33, 7.3),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _open(const WxSearchPage()),
                            child: Container(
                              height: 37.7,
                              decoration: BoxDecoration(
                                color: dcCard,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                        dc(0xFFB2B2B2), BlendMode.srcIn),
                                    child: SecureImage.asset(RImg.wxCtSearch,
                                        width: 15,
                                        height: 15,
                                        fit: BoxFit.contain),
                                  ),
                                  const SizedBox(width: 6),
                                  Text('搜索',
                                      style: TextStyle(
                                          fontSize: 15,
                                          height: 1.0,
                                          color: dc(0xFFB2B2B2),
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListenableBuilder(
                          listenable: WxChatStore.instance,
                          builder: (context, _) => _list(),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    right: 0,
                    top: _sideTop,
                    child: _sideBar(),
                  ),
                  if (_showHint) _hintBubble(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list() {
    final store = WxChatStore.instance;
    final friends = store.friends;
    final starred = friends.where((c) => c.isStar).toList();
    final grouped = _grouped(friends);
    return ListView(
      controller: _scroll,
      padding: EdgeInsets.zero,
      children: [
        _topRow('新的朋友', RImg.wxCtNewFriend, _hNew, () {
          _open(const WxAddFriendPage());
        }, showNewBadge: true),
        _topRow('群聊', RImg.wxCtGroup, _hRow, () {
          _open(const WxContactsSubPage(kind: WxContactsSubKind.group));
        }),
        _topRow('标签', RImg.wxCtLabel, _hRow, () {
          _open(const WxContactsSubPage(kind: WxContactsSubKind.label));
        }),
        _topRow('公众号', RImg.wxCtPublic, _hRow, () {
          _open(const WxContactsSubPage(
              kind: WxContactsSubKind.publicAccount));
        }),
        _topRow('服务号', RImg.wxCtService, _hRow, () {
          _open(const WxContactsSubPage(kind: WxContactsSubKind.service));
        }),
        if (store.corpContactsVisible) ...[
          _sectionHeader('我的企业及企业联系人', _hStarHdr),
          for (final c in store.corpContacts) _friendRow(c),
        ],
        if (starred.isNotEmpty) ...[
          _sectionHeader('星标朋友', _hStarHdr),
          for (final c in starred) _friendRow(c),
        ],
        for (final e in grouped.entries) ...[
          _letterHeader(e.key),
          for (final c in e.value) _friendRow(c),
        ],
        Container(
          height: _hCount,
          color: dcCard,
          alignment: Alignment.center,
          child: Text('${store.displayFriendCount}个朋友',
              style: TextStyle(
                  fontSize: 12,
                  height: 1.0,
                  color: dc(0xFFB2B2B2),
                  fontFamily: 'SourceHanSans')),
        ),
      ],
    );
  }

  Widget _topRow(String title, String icon, double height, VoidCallback onTap,
      {bool showNewBadge = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        color: dcCard,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  SecureImage.asset(icon, width: 40, height: 40, fit: BoxFit.contain),
                  const SizedBox(width: 16.3),
                  Text(title,
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF191919),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
            if (showNewBadge)
              Positioned(
                right: 15,
                top: 0,
                bottom: 0,
                child: Center(child: _addressBadge()),
              ),
            Positioned(
              left: 71.7,
              right: 0,
              bottom: 0,
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
          ],
        ),
      ),
    );
  }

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

  Widget _sectionHeader(String text, double height) {
    return Container(
      height: height,
      color: dc(0xFFEDEDED),
      padding: const EdgeInsets.only(left: 16),
      alignment: Alignment.centerLeft,
      child: Text(text,
          style: TextStyle(
              fontSize: 13,
              height: 1.0,
              color: dc(0xFF666666),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _letterHeader(String letter) {
    return Container(
      height: _hLetterHdr,
      color: dc(0xFFEDEDED),
      padding: const EdgeInsets.only(left: 16),
      alignment: Alignment.centerLeft,
      child: Text(letter,
          style: TextStyle(
              fontSize: 12,
              height: 1.0,
              color: dc(0xFF999999),
              fontFamily: 'WeChatSans',
              fontFamilyFallback: const ['SourceHanSans'])),
    );
  }

  Widget _friendRow(Contact c) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(WxFriendProfilePage(contact: c)),
      child: Container(
        height: _hRow,
        color: dcCard,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: avatarImage(c.avatar,
                        width: 40, height: 40, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 16.3),
                  Expanded(
                    child: Text(c.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 71.7,
              right: 0,
              bottom: 0,
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
          ],
        ),
      ),
    );
  }

  /// 长按标题「通讯录」→ 原版「管理好友」底部弹层（2026-12-19 实测）：
  /// 标题行 57dp + 三条 57.7dp 操作行（修改好友数量带 12sp 灰色副标题，行高 70.3）
  /// + 7dp #E9E9E9 间隔 + 57.7dp「取消」，分割线 0.5 #E7E7E7，字 18sp Medium #111。
  /// ⊕ 气泡菜单（原版星图实测 2026-12-19）：深灰 #424242 面板 x 右 7.7 / 宽 172 /
  /// 顶部 76.3dp（含 5.3dp 小三角指向 ⊕），4 行各 56.3dp；图标 32dp 提取自原版、
  /// 起点 13.7dp；文字 17sp Medium 白色起于 54.7dp：发起群聊 / 添加朋友 / 扫一扫 / 收付款。
  void _showPlusMenu() {
    HapticFeedback.selectionClick();
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'menu',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 100),
      pageBuilder: (ctx, _, __) {
        Widget row(String icon, String text, VoidCallback onTap, {double? top}) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Navigator.of(ctx).pop();
              onTap();
            },
            child: SizedBox(
              height: 56.3,
              child: Stack(
                children: [
                  Positioned(
                    left: 13.7,
                    top: 0,
                    bottom: 0,
                    child: Center(
                        child: SecureImage.asset(icon,
                            width: 32, height: 32, fit: BoxFit.contain)),
                  ),
                  Positioned(
                    left: 54.7,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Text(text,
                          style: const TextStyle(
                              fontSize: 17,
                              height: 1.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Material(
          type: MaterialType.transparency,
          child: Stack(
          children: [
            Positioned(
              top: 71,
              right: 7.7,
              width: 172,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 5.3,
                    width: 172,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 147.3,
                          child: CustomPaint(
                            size: const Size(16, 5.3),
                            painter: _PlusCaretPainter(dc(0xFF424242)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 225.3,
                    decoration: BoxDecoration(
                      color: dc(0xFF424242),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        row(RImg.wxPlusGroup, '发起群聊', () {
                          showCreateGroupDialog(context);
                        }),
                        row(RImg.wxPlusAddFriend, '添加朋友', () {
                          _open(const WxAddFriendFormPage());
                        }),
                        row(RImg.wxPlusScan, '扫一扫', () {
                          Navigator.of(context).push(AppPageRoute(
                              builder: (_) => const WxScanPage()));
                        }),
                        row(RImg.wxPlusPay, '收付款', () {
                          Navigator.of(context).push(AppPageRoute(
                              builder: (_) => const WxPayQrcodePage()));
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        );
      },
    );
  }

  Future<void> _showManageFriendsSheet() async {
    HapticFeedback.selectionClick();
    final store = WxChatStore.instance;
    final sep = Container(height: 0.5, color: dc(0xFFE7E7E7));
    final style = TextStyle(
        fontSize: 18,
        height: 1.2,
        fontWeight: FontWeight.w500,
        color: dc(0xFF111111),
        fontFamily: 'SourceHanSans');
    final action = await showAppDialog<String>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 57,
                  child: Center(child: Text('管理好友', style: style)),
                ),
                sep,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop('blacklist'),
                  child: SizedBox(
                      height: 57.7,
                      child: Center(child: Text('通讯录黑名单', style: style))),
                ),
                sep,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop('toggleCorp'),
                  child: SizedBox(
                      height: 57.7,
                      child: Center(
                          child: Text(
                              store.corpContactsVisible
                                  ? '隐藏企业微信联系人'
                                  : '显示企业微信联系人',
                              style: style))),
                ),
                sep,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop('count'),
                  child: SizedBox(
                    height: 70.3,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('修改好友数量', style: style),
                        const SizedBox(height: 2),
                        Text('只是模拟显示数量，不代表真实好友',
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.2,
                                color: dc(0xFF999999),
                                fontFamily: 'SourceHanSans')),
                      ],
                    ),
                  ),
                ),
                Container(height: 7, color: dc(0xFFE9E9E9)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: SizedBox(
                      height: 57.7,
                      child: Center(child: Text('取消', style: style))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'blacklist') {
      _open(const WxBlacklistPage());
    } else if (action == 'toggleCorp') {
      store.setCorpContactsVisible(!store.corpContactsVisible);
    } else if (action == 'count') {
      final v = await showWxSimpleEditDialog(
        context,
        title: '修改好友数量',
        initial: '${store.displayFriendCount}',
        keyboardType: TextInputType.number,
        maxLength: 6,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (t) => int.tryParse(t.trim()) != null,
      );
      if (v != null) {
        store.setFriendCountOverride(int.tryParse(v.trim()));
      }
    }
  }

  Widget _sideBar() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragDown: (d) => _hit(d.localPosition),
      onVerticalDragUpdate: (d) => _hit(d.localPosition),
      onTapUp: (d) => _hit(d.localPosition),
      onVerticalDragEnd: (_) => _clearHintLater(),
      onTapCancel: _clearHintLater,
      onVerticalDragCancel: _clearHintLater,
      child: SizedBox(
        width: 23.3,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final l in _indexItems)
              SizedBox(
                height: _sideItem,
                child: Center(
                  child: Text(l,
                      style: TextStyle(
                          fontSize: 11,
                          height: 1.0,
                          color: dc(0xFF666666),
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: const ['SourceHanSans'])),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _hit(Offset local) {
    final i = (local.dy / _sideItem).floor().clamp(0, _indexItems.length - 1);
    final l = _indexItems[i];
    if (l != _hintLetter || !_showHint) _onIndex(l);
  }

  void _clearHintLater() {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _showHint = false);
    });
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

class _PlusCaretPainter extends CustomPainter {
  final Color color;
  _PlusCaretPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _PlusCaretPainter oldDelegate) =>
      oldDelegate.color != color;
}

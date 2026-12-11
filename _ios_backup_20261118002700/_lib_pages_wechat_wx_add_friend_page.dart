import 'package:flutter/material.dart';
import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_create_dialogs.dart';

/// 微信"新的朋友"页（对标 wei_act_add_friend.xml + AddFriendActivity）
class WxAddFriendPage extends StatelessWidget {
  const WxAddFriendPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcPageBg,
        body: Column(
          children: [
            StatusBarSpacer(color: dcPageBg),
            _titleBar(context),
            Expanded(
              child: ListenableBuilder(
                listenable: WxChatStore.instance,
                builder: (context, _) {
                  final inList = WxChatStore.instance.newFriendsIn;
                  final outList = WxChatStore.instance.newFriendsOut;
                  return ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _searchBox(),
                      _phoneRow(context),
                      if (inList.isNotEmpty) const _SectionTitle('近三天'),
                      for (final c in inList) _FriendRow(contact: c),
                      if (outList.isNotEmpty) const _SectionTitle('三天前'),
                      for (final c in outList) _FriendRow(contact: c),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      height: 50,
      color: dcPageBg,
      child: Stack(
        children: [
          Center(
            child: Text('新的朋友',
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF171717),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SourceHanSans')),
          ),
          Positioned(
            left: 5,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(10),
                child: Image.asset(da(RImg.icBack),
                    width: 24, height: 24, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _showAddMenu(context),
              child: Container(
                height: 50,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                alignment: Alignment.center,
                child: Text('添加朋友',
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(height: 1, color: dc(0xFFECECEC)),
          ),
        ],
      ),
    );
  }

  Widget _searchBox() {
    return Container(
      height: 29,
      margin: const EdgeInsets.fromLTRB(12, 5, 12, 0),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(RImg.iconWechatAddFriendFind,
              width: 15, height: 15, fit: BoxFit.contain),
          const SizedBox(width: 8),
          Text('搜索 账号/手机号',
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFFA7A7A7),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _phoneRow(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _todo(context, '添加手机联系人'),
      child: Container(
        height: 46,
        margin: const EdgeInsets.only(top: 6),
        color: dcCard,
        child: Row(
          children: [
            const SizedBox(width: 15),
            Image.asset(RImg.iconWechatAddFriendAd,
                width: 18, height: 18, fit: BoxFit.contain),
            const SizedBox(width: 17),
            Expanded(
              child: Text('添加手机联系人',
                  style: TextStyle(
                      fontSize: 16,
                      color: dc(0xFF222222),
                      fontFamily: 'SourceHanSans')),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Image.asset(RImg.iconArrawRight,
                  width: 6, height: 12, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  /// 对标 rb2：居中 dialog（dialog_wechat_add_friend.xml），两组各 5 行
  void _showAddMenu(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (dialogCtx) => Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _menuDialogTitle('近三天', top: 20),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog1, '新建别人添加我的新朋友',
                () => showAddFriendSingleDialog(context, inThreeDay: true)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog1, '新建我主动添加的新朋友',
                () => showAddFriendSingleDialog(context, inThreeDay: true, isMeAdd: true)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog7, '批量新建新朋友',
                () => showBatchFriendDialog(context, inThreeDay: true)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog9, '清空列表',
                () => WxChatStore.instance.clearNewFriends(inThreeDay: true)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog13, '刷新列表',
                () => WxChatStore.instance.refreshNewFriends()),
            _menuDialogTitle('三天前', top: 10),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog1, '新建别人添加我的新朋友',
                () => showAddFriendSingleDialog(context, inThreeDay: false)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog1, '新建我主动添加的新朋友',
                () => showAddFriendSingleDialog(context, inThreeDay: false, isMeAdd: true)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog7, '批量新建新朋友',
                () => showBatchFriendDialog(context, inThreeDay: false)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog9, '清空列表',
                () => WxChatStore.instance.clearNewFriends(inThreeDay: false)),
            _menuDialogItem(dialogCtx, RImg.iconWechatDialog13, '刷新列表',
                () => WxChatStore.instance.refreshNewFriends(), bottom: 40),
          ],
        ),
      ),
    );
  }

  Widget _menuDialogTitle(String t, {required double top}) {
    return Padding(
      padding: EdgeInsets.only(left: 12, top: top),
      child: Text(t,
          style: TextStyle(
              fontSize: 12,
              color: dc(0xFFAAAAAA),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _menuDialogItem(
      BuildContext dialogCtx, String icon, String title, VoidCallback onTap,
      {double bottom = 0}) {
    return InkWell(
      onTap: () {
        Navigator.pop(dialogCtx);
        onTap();
      },
      child: Container(
        height: 50,
        padding: EdgeInsets.only(left: 16, right: 16, bottom: bottom),
        child: Row(
          children: [
            Image.asset(icon, width: 24, height: 24, fit: BoxFit.contain),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title,
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 14,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  void _todo(BuildContext context, String t) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(t,
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 15),
      child: Text(text,
          style: TextStyle(
              fontSize: 14,
              color: dc(0xFF333333),
              fontFamily: 'SourceHanSans')),
    );
  }
}

/// 新的朋友列表项（对标 item_add_friend.xml / v1.java）
class _FriendRow extends StatelessWidget {
  final Contact contact;
  const _FriendRow({required this.contact});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _confirmDelete(context),
      child: Container(
        color: dcCard,
        height: 64,
        child: Stack(
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: avatarImage(contact.avatar,
                      width: 36, height: 36, fit: BoxFit.cover),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF000000),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 3),
                      _ApplyLine(contact.applyNote),
                    ],
                  ),
                ),
                _status(),
                const SizedBox(width: 25),
              ],
            ),
            Positioned(
              left: 51,
              right: 0,
              bottom: 0,
              child: SizedBox(
                  height: 1, child: ColoredBox(color: dc(0xFFE5E5E5))),
            ),
          ],
        ),
      ),
    );
  }

  /// 右侧状态：查看（接受）/ 已添加 / 等待验证（+我主动小图标）
  Widget _status() {
    if (contact.isAdded) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (contact.isMeAdd)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Image.asset(RImg.iconWechatAddFriendByMeBg,
                  width: 12, height: 12, fit: BoxFit.contain),
            ),
          Text('已添加',
              style: TextStyle(
                  fontSize: 14,
                  color: dc(0xFF7F7F7F),
                  fontFamily: 'SourceHanSans')),
        ],
      );
    }
    if (contact.isMeAdd) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Image.asset(RImg.iconWechatAddFriendByMeBg,
                width: 12, height: 12, fit: BoxFit.contain),
          ),
          Text('等待验证',
              style: TextStyle(
                  fontSize: 14,
                  color: dc(0xFF7F7F7F),
                  fontFamily: 'SourceHanSans')),
        ],
      );
    }
    // 未添加且非我主动：「查看」按钮（#444 字 / #ededed 底 / 7 圆角），点击=接受
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => WxChatStore.instance.acceptNewFriend(contact.id),
      child: Container(
        margin: const EdgeInsets.only(right: 20),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        decoration: BoxDecoration(
          color: dc(0xFFEDEDED),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text('查看',
            style: TextStyle(
                fontSize: 14,
                color: dc(0xFF444444),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  /// 长按：NormalDialog「确认删除该条用户信息？」
  void _confirmDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (dialogCtx) => Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Text('确认删除该条用户信息？',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(height: 0.5, color: dc(0xFFEEEEEE)),
            SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(dialogCtx),
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 15,
                                color: dc(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(width: 0.5, color: dc(0xFFEEEEEE)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        WxChatStore.instance.deleteNewFriend(contact.id);
                        Navigator.pop(dialogCtx);
                      },
                      child: Center(
                        child: Text('删除',
                            style: TextStyle(
                                fontSize: 15,
                                color: dc(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 申请语行（13sp #7f7f7f，宽 140 单行，超出显示「展开」）
class _ApplyLine extends StatefulWidget {
  final String? note;
  const _ApplyLine(this.note);

  @override
  State<_ApplyLine> createState() => _ApplyLineState();
}

class _ApplyLineState extends State<_ApplyLine> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = (widget.note == null || widget.note!.isEmpty)
        ? '请求添加你为朋友'
        : widget.note!;
    final overflow =
        _expanded ? TextOverflow.visible : TextOverflow.ellipsis;
    return Row(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: _expanded ? 240 : 140),
          child: Text(text,
              maxLines: _expanded ? null : 1,
              overflow: overflow,
              style: TextStyle(
                  fontSize: 13,
                  color: dc(0xFF7F7F7F),
                  fontFamily: 'SourceHanSans')),
        ),
        if (!_expanded)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = true),
            child: const Padding(
              padding: EdgeInsets.only(left: 5),
              child: Text('展开',
                  style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF5B6A91),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
      ],
    );
  }
}

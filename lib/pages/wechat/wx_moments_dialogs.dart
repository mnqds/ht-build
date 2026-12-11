import 'package:flutter/material.dart';

import '../../data/wx_chat_store.dart';
import '../../data/wx_moments_store.dart';
import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'wx_friends_comments_page.dart';
import 'wx_create_dialogs.dart';
import 'wx_moments_detail_page.dart';
import 'wx_moments_edit_page.dart';
import 'wx_select_address_book_page.dart';
import '../../res/app_transitions.dart';

/// 按昵称取头像：自己 → 我的头像；好友 → 好友头像；否则默认头像
String avatarForName(String name) {
  if (name == WxProfileStore.instance.name) {
    return WxProfileStore.instance.avatar;
  }
  for (final f in WxChatStore.instance.friends) {
    if (f.displayName == name) return f.avatar;
  }
  return RImg.iconWechatDefaultHeadImage;
}

/// 朋友圈「⋯」编辑菜单（对标 dialog_wechat_moments_edit.xml + kc2）：
/// 编辑/新建评论/添加点赞/一键点赞/清空点赞/删除此条/进入详情；
/// 详情页（isDetail=true）隐藏「删除此条」「进入详情」；列表页仅本人动态显示「进入详情」。
Future<void> showMomentsEditMenu(
  BuildContext context, {
  required MomentItem moment,
  bool isDetail = false,
}) {
  return showAppDialog(
    context: context,
    barrierColor: const Color(0x66000000),
    builder: (dctx) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 50),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _menuItem(dctx, context, '编辑', () {
              Navigator.of(dctx).pop();
              Navigator.of(context).push(AppPageRoute(
                  builder: (_) => WxMomentsEditPage(existing: moment)));
            }),
            _menuItem(dctx, context, '新建评论', () {
              Navigator.of(dctx).pop();
              _createComment(context, moment);
            }),
            _menuItem(dctx, context, '添加点赞', () {
              Navigator.of(dctx).pop();
              _showAddLikesDialog(context, moment: moment);
            }),
            _menuItem(dctx, context, '一键点赞', () {
              Navigator.of(dctx).pop();
              _oneKeyLike(context, moment: moment);
            }),
            _menuItem(dctx, context, '清空点赞', () {
              Navigator.of(dctx).pop();
              WxMomentsStore.instance.clearLikes(moment.id);
            }),
            if (!isDetail)
              _menuItem(dctx, context, '删除此条', () {
                Navigator.of(dctx).pop();
                _confirmDeleteMoment(context, moment: moment);
              }),
            if (!isDetail && moment.isMine)
              _menuItem(dctx, context, '进入详情', () {
                Navigator.of(dctx).pop();
                final latest =
                    WxMomentsStore.instance.byId(moment.id) ?? moment;
                Navigator.of(context).push(AppPageRoute(
                    builder: (_) => WxMomentsDetailPage(moment: latest)));
              }),
          ],
        ),
      ),
    ),
  );
}

/// menu item：40dip 高、13sp 黑字居中（tv_edit 系列）
Widget _menuItem(BuildContext dctx, BuildContext pageCtx, String text,
    VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 40,
      child: Center(
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                color: dc(0xFF000000),
                fontFamily: 'SourceHanSans')),
      ),
    ),
  );
}

/// 新建评论 → FriendsCommentsActivity（新建评论页）
Future<void> _createComment(BuildContext context, MomentItem moment) async {
  final res = await Navigator.of(context).push<FriendsCommentResult>(
    AppPageRoute(builder: (_) => const WxFriendsCommentsPage()),
  );
  if (res == null || res.content.isEmpty) return;
  WxMomentsStore.instance.addCommentEx(moment.id,
      sender: res.sender, replyTo: res.replyTo, content: res.content);
}

/// 添加点赞 → lc2 弹窗（dialog_wechat_moments_edit_likes.xml）：预览 + 赞的人 + 选择成员
Future<void> _showAddLikesDialog(BuildContext context,
    {required MomentItem moment}) {
  return showAppDialog<List<String>>(
    context: context,
    barrierColor: const Color(0x66000000),
    builder: (dctx) {
      List<Contact> picked = [];
      String preview() =>
          picked.map((c) => c.displayName).join('、');
      return StatefulBuilder(builder: (dctx, setDState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              color: dcCard,
              borderRadius: BorderRadius.circular(3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text('预览:',
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF000000),
                          fontFamily: 'SourceHanSans')),
                ),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(20),
                  padding:
                      const EdgeInsets.fromLTRB(7, 9, 13, 8),
                  decoration:
                      BoxDecoration(color: dc(0xFFF7F7F7)),
                  child: Text(preview(),
                      style: TextStyle(
                          fontSize: 9,
                          color: dc(0xFF576B95),
                          fontFamily: 'SourceHanSans')),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 9, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
                          constraints:
                              const BoxConstraints(minHeight: 33),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: dc(0xFF707070)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.centerLeft,
                          child: Text(preview(),
                              style: TextStyle(
                                  fontSize: 11,
                                  color: dc(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () async {
                          final res =
                              await Navigator.of(context)
                                  .push<List<Contact>>(
                            AppPageRoute(
                                builder: (_) =>
                                    const WxSelectAddressBookPage(
                                        multiSelect: true)),
                          );
                          if (res != null) setDState(() => picked = res);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            color: dc(0xFF283149),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('选择成员',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 35,
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.of(dctx).pop(),
                          child: Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: dc(0xFF888888),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      Container(
                          width: 0.33,
                          height: 32.65,
                          color: dc(0xFFEEEEEE)),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            if (picked.isEmpty) {
                              showAppToast(context, '请选择成员');
                              return;
                            }
                            Navigator.of(dctx).pop(
                                picked.map((c) => c.displayName).toList());
                          },
                          child: Center(
                            child: Text('确定',
                                style: TextStyle(
                                    fontSize: 11,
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
      });
    },
  ).then((names) {
    if (names != null && names.isNotEmpty) {
      WxMomentsStore.instance.setLikes(moment.id, names,
          selfName: WxProfileStore.instance.name);
    }
  });
}

/// 一键点赞 → EditNameDialog「个数」→ 随机 N 个好友点赞替换（对标 getRandomUsers + oneKeyDeal）
Future<void> _oneKeyLike(BuildContext context, {required MomentItem moment}) async {
  final input = await showWxEditTextDialog(
    context,
    title: '个数',
    hint: '请输入点赞人数',
  );
  if (input == null) return;
  final n = int.tryParse(input.trim());
  if (n == null || n <= 0) return;
  // 对标原APK getRandomUsers：点赞人始终从随机用户库取名，
  // 不受自建好友影响（避免点赞名全部重复同一好友）
  final names = <String>[];
  await ensureNicknamesLoaded();
  for (final u in buildRandomUsers(n, idPrefix: 'ok_like')) {
    names.add(u.name);
  }
  WxMomentsStore.instance.setLikes(moment.id, names,
      selfName: WxProfileStore.instance.name);
}

/// 删除此条 → NormalDialog「提示 / 确认要删除该朋友圈动态吗？ / 取消 / 删除」
void _confirmDeleteMoment(BuildContext context, {required MomentItem moment}) {
  showAppDialog(
    context: context,
    builder: (dctx) => Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text('提示',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Text('确认要删除该朋友圈动态吗？',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          Divider(height: 0.5, thickness: 0.5, color: dc(0xFFEEEEEE)),
          SizedBox(
            height: 42,
            child: Row(children: [
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.pop(dctx),
                  child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'SourceHanSans',
                              color: dc(0xFF888888)))),
                ),
              ),
              Container(width: 0.5, color: dc(0xFFEEEEEE)),
              Expanded(
                child: InkWell(
                  onTap: () {
                    WxMomentsStore.instance.deleteMoment(moment.id);
                    Navigator.pop(dctx);
                  },
                  child: Center(
                      child: Text('删除',
                          style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'SourceHanSans',
                              color: dc(0xFF333333)))),
                ),
              ),
            ]),
          ),
        ],
      ),
    ),
  );
}

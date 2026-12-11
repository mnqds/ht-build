import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_moments_store.dart';
import '../../data/wx_state_data.dart';
import '../../models/chat.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_chat_detail_page.dart';
import 'wx_create_dialogs.dart';
import 'wx_friend_state_page.dart';
import 'wx_moments_list_page.dart';
import '../../res/app_transitions.dart';

/// 好友主页（对标原 APK 通讯录好友详情页 AddressBookDetailActivity：
/// 头像/名字/性别/微信号/地区 + 好友状态条 + 朋友资料 + 朋友圈 + 发消息/音视频通话
/// + ⋯菜单（设置状态/结束状态））
class WxFriendProfilePage extends StatefulWidget {
  final Contact contact;
  const WxFriendProfilePage({super.key, required this.contact});

  @override
  State<WxFriendProfilePage> createState() => _WxFriendProfilePageState();
}

class _WxFriendProfilePageState extends State<WxFriendProfilePage> {
  /// 随机状态背景（对标 initState：hc2.f1800c[new Random().nextInt(9)]，每次进入随机）
  late final String _bgAsset =
      kStateBgAssets[Random().nextInt(kStateBgAssets.length)];

  /// 实时联系人（对标原版 getData() 重新查询：状态保存/清除后刷新显示）。
  /// 先查好友表，未命中（如系统号/群聊/新入通讯录仅在 contacts 表）再查通讯录表，
  /// 确保修改数据弹窗 updateFriend 后本页一定读到新对象而非 widget 旧对象。
  Contact get _contact {
    final store = WxChatStore.instance;
    for (final f in store.friends) {
      if (f.id == widget.contact.id) return f;
    }
    final c = store.contactOf(widget.contact.id);
    if (c.id == widget.contact.id) return c;
    return widget.contact;
  }

  // ⋯菜单（对标 BottomMenuDialog + dialog_bottom_menu.xml：
  // 列表白底 8 圆角，项 18sp #FF0076FF 居中 paddingV12 + 底线 1dp #DEDEDE；
  // 「取消」18sp #FF0076FF paddingV12 marginTop10 marginBottom10 白底 8 圆角）
  void _showMoreMenu() {
    HapticFeedback.selectionClick();
    showAppSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: dcCard,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _menuRow('设置状态', () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(AppPageRoute(
                        builder: (_) =>
                            WxFriendStatePage(contact: _contact)));
                  }),
                  Container(height: 1, color: dc(0xFFDEDEDE)),
                  _menuRow('结束状态', () {
                    Navigator.pop(ctx);
                    // 对标 clearState：HAS_STATE=0,STATE_PIC=0 + 同步会话
                    WxChatStore.instance.clearFriendState(_contact.id);
                  }),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Material(
              color: dcCard,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  child: const Text('取消',
                      style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF0076FF),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        child: Text(label,
            style: const TextStyle(
                fontSize: 18,
                color: Color(0xFF0076FF),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  /// 发消息（对标 AddressBookDetailActivity：无会话则新建单聊会话，再进聊天页）
  void _openChat(BuildContext context) {
    HapticFeedback.selectionClick();
    final store = WxChatStore.instance;
    ChatSession? session;
    for (final s in store.sessions) {
      if (s.contactId == widget.contact.id) {
        session = s;
        break;
      }
    }
    session ??= ChatSession(
      id: 'gen_single_${DateTime.now().millisecondsSinceEpoch}',
      contactId: widget.contact.id,
      timeText: '刚刚',
      chatType: ChatType.single,
      lastDigest: '',
    );
    if (session.id.startsWith('gen_single_') &&
        !store.sessions.contains(session)) {
      store.addSession(session);
    }
    // 进入聊天页即清掉该会话未读
    store.markRead(session.id);
    Navigator.of(context).push(
      AppPageRoute(builder: (_) => WxChatDetailPage(session: session!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 监听 store：状态保存/清除后即时刷新（对标原版 getData() 重新查询刷新）
    return PageAnnotated(
      child: AnimatedBuilder(
        animation: WxChatStore.instance,
        builder: (context, _) => _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final c = _contact;
    final hasState = c.hasState;
    // 顶部区块（状态栏占位+标题栏+信息块+状态条）：有状态时透明，露出 img_state_bg
    final topWhite = hasState ? Colors.transparent : dcCard;
    final titleColor = hasState ? Colors.white : dc(0xFF000000);
    final subColor = hasState ? Colors.white : dc(0xFF7F7F7F);
    // 分割线以下整体不透明底色：wei_act_address_book_detail.xml 第47行 LinearLayout
    // background=@color/we_chat_top(#FFEFEFEF)，把 img_state_bg 挡在顶部 rl_top_bg 内
    final belowBg = dcPageBg;
    // 分割线以下各内容块底色：第48/68/73/85行 background=@color/we_chat_mine_frame(白)
    final belowBlockBg = dcCard;
    // 分割线以下分隔线：第49/65/71/78行 gray_horizontal，沿用原无状态线色 #E5E5E5
    final belowLine = dc(0xFFECECEC);
    // 分割线以下文字固定色（下方已不透明，不再随状态变白）
    final belowTitle = dc(0xFF000000);
    final belowSub = dc(0xFF7F7F7F);
    return PageAnnotated(
      child: Scaffold(
        backgroundColor:
            hasState ? dcCard : dc(0xFFEFEFEF),
        body: Stack(
          children: [
            // 有状态时全屏背景图（原 img_state_bg fill_parent centerCrop：
            // 优先相册自定义图，否则随机 icon_wechat_state_bg_1..9）
            if (hasState)
              Positioned.fill(
                child: c.stateBackground.isNotEmpty
                    ? Image.file(File(c.stateBackground), fit: BoxFit.cover)
                    : Image.asset(_bgAsset, fit: BoxFit.cover),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatusBarSpacer(color: topWhite),
                _titleBar(context, topWhite),
                // 头部（对标原版截图：左边距16、头像64×64、与文字列间距30、
                // 名字20sp粗体、昵称/微信号/地区13sp #7F7F7F、行距约22pt）
                Container(
                  color: topWhite,
                  padding: const EdgeInsets.fromLTRB(16, 27, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 点头像 → 修改好友信息（对标参考图：好友主页头像点击弹出资料编辑弹窗）
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              showEditContactInfoDialog(context, contact: c);
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: avatarImage(c.avatar,
                                  width: 60, height: 60),
                            ),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        c.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: dc(0xFF191919),
                                            fontFamily: 'SourceHanSans'),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    // 性别图标 13dp（sex==1→icon_woman，否则 icon_man）
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(top: 6),
                                      child: Image.asset(
                                        c.sex == 1
                                            ? RImg.iconWoman
                                            : RImg.iconMan,
                                        width: 13,
                                        height: 13,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                // 昵称行（对标原版：有备注名且原昵称非空才显示，否则整行不显示）
                                if (c.nickName != null &&
                                    c.nickName!.isNotEmpty &&
                                    c.name.isNotEmpty) ...[
                                  Text('昵称：${c.name}',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: subColor,
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(height: 4),
                                ],
                                Text('微信号：${c.wxId ?? ''}',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: subColor,
                                        fontFamily: 'SourceHanSans')),
                                const SizedBox(height: 4),
                                Text('地区：${c.region ?? ''}',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: subColor,
                                        fontFamily: 'SourceHanSans')),
                              ],
                            ),
                          ),
                        ],
                      ),
                      // 好友状态条（原 rl_state：顶部 1px #33FFFFFF 线，
                      // 内容 14sp 白 marginTop15、位置 12sp #99FFFFFF marginTop8、
                      // 白 emoji 22×22 marginLeft2 + 白心 17×15）
                      if (hasState) _stateBar(c),
                    ],
                  ),
                ),
                // 分割线以下：整块不透明底色 we_chat_top(#FFEFEFEF)，
                // 把状态背景图挡在分割线以上
                Container(
                  color: belowBg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 头部与朋友资料之间的内嵌 1px 线（marginLeft16）
                      Container(
                          height: 1,
                          margin: const EdgeInsets.only(left: 16),
                          color: belowLine),
                // 朋友资料（对标截图：上下 18、左右 16，标题 14sp 中黑，
                // tip 12sp #A7A7A7 两行，底部通栏 1px 线）
                Container(
                  decoration: BoxDecoration(
                    color: belowBlockBg,
                    border: Border(
                        bottom:
                            BorderSide(color: belowLine, width: 1)),
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      showEditContactInfoDialog(context, contact: c);
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text('朋友资料',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: belowTitle,
                                        fontFamily: 'SourceHanSans')),
                              ),
                              Image.asset(RImg.iconArrawRight,
                                  width: 6, height: 12, fit: BoxFit.contain),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '添加朋友的备注名、电话、标签、备忘、照片等，并设置朋友权限。',
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.3,
                                color: dc(0xFFA7A7A7),
                                fontFamily: 'SourceHanSans'),
                          ),
                          // 电话行（原 ll_phone：标签14sp #737373 + 值14sp #576B95 marginStart50）
                          if (c.phone != null && c.phone!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Row(
                                children: [
                                  Text('电话',
                                      style: TextStyle(
                                          fontSize: 15,
                                          color: dc(0xFF737373),
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(width: 50),
                                  Text(c.phone!,
                                      style: TextStyle(
                                          fontSize: 15,
                                          color: dc(0xFF576B95),
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
                          // 标签行（原 ll_tag：标签13sp #7F7F7F + 值13sp 黑 marginStart50）
                          if (c.tag != null && c.tag!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Row(
                                children: [
                                  Text('标签',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: belowSub,
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(width: 50),
                                  Text(c.tag!,
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: belowTitle,
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // 朋友圈（对标截图：行高55，标题13sp粗体，通栏上下1px线，缩略图43×43）
                Container(
                  decoration: BoxDecoration(
                    color: belowBlockBg,
                    border: Border.symmetric(
                        horizontal:
                            BorderSide(color: belowLine, width: 1)),
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).push(AppPageRoute(
                      builder: (_) => WxMomentsListPage(
                          ownerName: c.displayName,
                          ownerAvatar: c.avatar,
                          ownerContact: c),
                    )),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        height: 60,
                        child: Row(
                          children: [
                            // 对标截图：标题 14sp、颜色淡一些 #868686
                            Text('朋友圈',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFF868686),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(width: 12),
                            // 缩略图从左边开始（紧跟标题）
                            ListenableBuilder(
                              // 发布/删除动态后好友主页缩略图即时刷新
                              listenable: WxMomentsStore.instance,
                              builder: (context, _) {
                                // 好友相簿预览（对标 wechat_moment where SEND_USER_ID=?
                                // and POST_TYPE!=2，最多 4 张，43×43、间距7）
                                final thumbs = <String>[];
                                for (final m in WxMomentsStore.instance
                                    .moments) {
                                  if (!m.isMine &&
                                      (m.avatar == c.avatar ||
                                          m.name == c.displayName)) {
                                    for (final img in m.images) {
                                      if (thumbs.length >= 4) break;
                                      thumbs.add(img);
                                    }
                                  }
                                  if (thumbs.length >= 4) break;
                                }
                                if (thumbs.isEmpty) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(right: 7),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (int i = 0; i < thumbs.length; i++)
                                        Padding(
                                          padding: EdgeInsets.only(
                                              left: i == 0 ? 0 : 7),
                                          child: thumbs[i].startsWith('assets/')
                                              ? Image.asset(thumbs[i],
                                                  width: 43,
                                                  height: 43,
                                                  fit: BoxFit.cover)
                                              : Image.file(File(thumbs[i]),
                                                  width: 43,
                                                  height: 43,
                                                  fit: BoxFit.cover),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const Spacer(),
                            Image.asset(RImg.iconArrawRight,
                                width: 6, height: 12, fit: BoxFit.contain),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // 发消息 / 音视频通话（对标截图：行高55、通栏上下线、
                // 发消息图标18×18、音视频图标18×17 只比15sp字体大一点、间距10）
                Container(
                  decoration: BoxDecoration(
                    color: belowBlockBg,
                    border: Border.symmetric(
                        horizontal:
                            BorderSide(color: belowLine, width: 1)),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 55,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openChat(context),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(RImg.iconSendMessage,
                                  width: 18, height: 18, fit: BoxFit.contain),
                              const SizedBox(width: 10),
                              Text('发消息',
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: dc(0xFF576B95),
                                      fontFamily: 'SourceHanSans')),
                            ],
                          ),
                        ),
                      ),
                      Container(height: 1, color: belowLine),
                      // 音视频通话（对标原版 ll_video 与发消息行为相同：查/建会话进聊天页）
                      SizedBox(
                        height: 55,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openChat(context),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(RImg.icWechatProfileAudioVideo,
                                  width: 18, height: 17, fit: BoxFit.contain),
                              const SizedBox(width: 10),
                              Text('音视频通话',
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: dc(0xFF576B95),
                                      fontFamily: 'SourceHanSans')),
                            ],
                          ),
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
          ],
        ),
      ),
    );
  }

  Widget _stateBar(Contact c) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(minHeight: 65),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: const Color(0x33FFFFFF)),
          Padding(
            padding: const EdgeInsets.only(top: 15),
            child: Text(c.stateContent,
                style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          if (c.stateAddress.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(c.stateAddress,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0x99FFFFFF),
                      fontFamily: 'SourceHanSans')),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 15, left: 2),
            child: Row(
              children: [
                Image.asset(kStateWhiteEmojiAssets[c.statePic.clamp(0, 30)],
                    width: 22, height: 22, fit: BoxFit.contain),
                const Spacer(),
                Image.asset(RImg.iconStateLoveWhite,
                    width: 17, height: 15, fit: BoxFit.contain),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _titleBar(BuildContext context, Color bg) {
    return Container(
      color: bg,
      child: SizedBox(
        height: 44,
        child: Stack(
          children: [
            // 返回箭头（对标截图：箭头≈9×16，左边距17）
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.only(left: 17),
                  alignment: Alignment.centerLeft,
                  child: Image.asset(da(RImg.icBack),
                      width: 10, height: 16, fit: BoxFit.contain),
                ),
              ),
            ),
            // 右上：状态笔图标（≈21×20）+ ⋯（右间距20）
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).push(AppPageRoute(
                          builder: (_) =>
                              WxFriendStatePage(contact: _contact)));
                    },
                    child: Container(
                      width: 40,
                      height: 44,
                      alignment: Alignment.center,
                      child: Image.asset(RImg.icProfileStatePen,
                          width: 21, height: 20, fit: BoxFit.contain),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _showMoreMenu,
                    child: Container(
                      width: 48,
                      height: 44,
                      padding: const EdgeInsets.only(right: 20),
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          3,
                          (_) => Container(
                            width: 3.4,
                            height: 3.4,
                            margin:
                                const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                                color: dc(0xFF181818),
                                shape: BoxShape.circle),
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
    );
  }
}

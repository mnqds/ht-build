import 'dart:io';
import '../../../data/ios_preview_flag.dart';

import 'package:flutter/material.dart';
import '../../../data/pay_verify_store.dart';
import '../../../data/wx_chat_store.dart';
import '../../../data/wx_state_data.dart';
import '../../../models/chat.dart';
import '../../../res/colors.dart';
import '../../../res/dark_assets.dart';
import '../../../res/dark_colors.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../../widgets/common/wx_dialogs.dart';
import '../../../widgets/common/wx_nine_grid_avatar.dart';
import '../wx_chat_detail_page.dart';
import '../wx_search_page.dart';
import '../wx_auto_reply_list_page.dart';
import '../wx_group_assistant_page.dart';
import '../wx_trans_helper_manage_page.dart';
import '../wx_set_background_page.dart';
import '../wx_wechat_pay_page.dart';
import '../wx_create_dialogs.dart';
import '../wx_plus_menu.dart';
import '../../../res/app_transitions.dart';

class WxChatListPage extends StatelessWidget {
  const WxChatListPage({super.key});

  static Color get _pinnedBg => dc(0xFFEDEDED);

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Column(
        children: [
          // ===== 导航栏 =====
          Container(
            color: dc(0xFFEAEAEA),
            child: Column(
              children: [
                StatusBarSpacer(color: dc(0xFFEAEAEA)),
                SizedBox(
                  // 原版安卓标题行 50dp（标题中心 146px）
                  height: (Platform.isIOS || kIosPreview) ? 32 : 50,
                  child: Stack(
                    children: [
                      Center(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _showAddMenu(context),
                          child: ListenableBuilder(
                            listenable: WxChatStore.instance,
                            builder: (_, __) {
                              final totalUnread = WxChatStore
                                  .instance.sessions
                                  .fold<int>(0, (s, e) => s + e.unread);
                              return Text(
                                totalUnread > 0 ? '微信($totalUnread)' : '微信',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: dc(0xFF111111),
                                  fontFamily: 'SourceHanSans',
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          children: [
                            // 原版星图导航栏：搜索放大镜（墨迹 16.7dp）+ 圆圈加号（外径 18.7dp）
                            if (!(Platform.isIOS || kIosPreview))
                              _topIcon(context, RImg.wxNavSearch, 7.8,
                                  () => Navigator.of(context).push(
                                      AppPageRoute(
                                          builder: (_) =>
                                              const WxSearchPage()))),
                            _topIcon(context, 'plus', 11,
                                () => showWxPlusMenu(context)),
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
          // ===== 登录状态条 + 会话列表（原 rl_state + recy_chat） =====
          Expanded(
            child: ListenableBuilder(
              listenable: WxChatStore.instance,
              builder: (context, _) {
                final sessions = WxChatStore.instance.sessions;
                // 对标 WeChatFragment 查询：IS_TOP=1 order by UPDATE_TIME desc 优先，
                // 其后 IS_TOP=0 —— 置顶会话稳定排到列表最前
                final pinnedFirst = <ChatSession>[];
                final rest = <ChatSession>[];
                for (final s in sessions) {
                  (s.pinned ? pinnedFirst : rest).add(s);
                }
                final ordered = [...pinnedFirst, ...rest];
                return Column(
                  children: [
                    _loginStateBar(WxChatStore.instance.loginState),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: ordered.length + (ordered.isEmpty ? 0 : 1),
                        itemBuilder: (ctx, i) {
                          if (i == ordered.length) {
                            return const _BatchAddHint();
                          }
                          return _SessionRow(
                            session: ordered[i],
                            bg: ordered[i].pinned ? _pinnedBg : dcCard,
                            onTap: () => _openDetail(context, ordered[i]),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// 原版星图顶栏图标：搜索放大镜 + 圆圈加号（细黑线 22dp），右间距约 12dp
  Widget _topIcon(BuildContext context, String img, double right,
      VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        margin: EdgeInsets.only(right: right),
        alignment: Alignment.center,
        child: img == RImg.wxNavSearch
            ? Image.asset(RImg.wxNavSearch, width: 21.3, height: 21.3)
            : shrunkcirclePlus(dc(0xFF111111), 19),
      ),
    );
  }

  Widget shrunkcirclePlus(Color color, double size) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CirclePlusPainter(color)),
    );
  }

  /// 原 rl_state：仅当非「手机登陆」时显示
  Widget _loginStateBar(int state) {
    const texts = {
      2: 'Mac 微信已登录',
      3: 'Windows 微信已登录',
      4: 'Mac 微信已登录，手机通知已关闭',
      5: 'Windows 微信已登录，手机通知已关闭',
    };
    final text = texts[state];
    if (text == null) return const SizedBox.shrink();
    // 原版星图实测：高 51.3dp，底色 #EAEAEA，图标+文案整体左 31dp，#666666 16sp
    return Container(
      height: 50.0,
      color: dc(0xFFEAEAEA),
      child: Row(
        children: [
          const SizedBox(width: 31),
          Image.asset(RImg.iconComputer, width: 19.7, height: 19.7),
          const SizedBox(width: 22),
          Text(
            text,
            style: TextStyle(
              fontSize: 15.2,
              fontWeight: FontWeight.w400,
              color: dc(0xFF888888),
              fontFamily: 'SourceHanSans',
            ),
          ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, ChatSession s) {
    // 进入会话即清掉该会话未读角标（对标微信：点进聊天页未读数消失）
    WxChatStore.instance.markRead(s.id);
    // 对标 WeChatFragment 会话点击：
    // type2 公众号→重开编辑弹窗；type3 微信支付→支付页；type4 转账助手→聊天页；
    // type5 群发助手→群发助手页；type6 文件传输助手/其余→聊天页
    switch (s.chatType) {
      case ChatType.official:
        showCreateOffcialAccountDialog(context, existing: s);
        return;
      case ChatType.wechatPay:
        Navigator.of(context).push(
          AppPageRoute(builder: (_) => const WxWechatPayPage()),
        );
        return;
      case ChatType.groupAssistant:
        Navigator.of(context).push(
          AppPageRoute(builder: (_) => const WxGroupAssistantPage()),
        );
        return;
      case ChatType.transferHelper:
        // 转账助手会话 → 管理页（对标竞品：收款日报等卡片页）
        Navigator.of(context).push(
          AppPageRoute(builder: (_) => const WxTransHelperManagePage()),
        );
        return;
      default:
        Navigator.of(context).push(
          AppPageRoute(builder: (_) => WxChatDetailPage(session: s)),
        );
    }
  }

  void _showAddMenu(BuildContext context) {
    showAppDialog(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (_) => _AddMenuDialog(hostContext: context),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final ChatSession session;
  final Color bg;
  final VoidCallback onTap;
  const _SessionRow(
      {required this.session, required this.bg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Contact c = WxChatStore.instance.contactOf(session.contactId);
    // 群聊取前 9 位成员头像（原 fc2 查 wechat_group_members 取前 9 人）
    final avatars = session.isGroup && c.memberIds.isNotEmpty
        ? [
            for (final id in c.memberIds.take(9))
              WxChatStore.instance.contactOf(id).avatar
          ]
        : const <String>[];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: () => _showLongMenu(context),
      // 原版星图实测：条目高 72.3dp，头像 47dp 左 16dp 垂直居中，
      // 头像与文字间距 12dp，分割线自文字左缘（75dp）起
      child: Container(
        color: bg,
        padding: const EdgeInsets.symmetric(vertical: 11.83),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 14.3),
                // 头像 + 角标（48.7dp）
                SizedBox(
                  width: 48.7,
                  height: 48.7,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: session.isGroup && avatars.length > 1
                              ? WxNineGridAvatar(avatars: avatars, size: 48.7)
                              : avatarImage(c.avatar, fit: BoxFit.cover),
                        ),
                      ),
                      // 角标：头像右上角（原版 16dp 红圆 / 22dp 大数 / 免打扰红点）
                      if (session.unread > 0 || session.digestRedDot)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: _badge(session.unread,
                              muted: session.muted,
                              redDot: session.digestRedDot),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 11.5),
                // 文本列（约束到头像上下缘垂直居中）
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ll_name：tv_name 15sp + img_state 16×16 marginStart4；
                      // tv_time 11sp 独立约束右上（marginEnd14）→ Row+Spacer 在
                      // 部分机型上未贴右，改 Stack+Positioned 物理钉死右对齐
                      Padding(
                        padding: const EdgeInsets.only(top: 2.4),
                        child: Stack(
                        children: [
                          // 名字区右侧预留 80 避让时间文字
                          Padding(
                            padding: const EdgeInsets.only(right: 80),
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    c.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 18,
                                      height: 1.2,
                                      fontWeight: FontWeight.w500,
                                      color: dc(0xFF111111),
                                      fontFamily: 'WeChatSans',
                                      fontFamilyFallback: const [
                                        'SourceHanSans'
                                      ],
                                    ),
                                  ),
                                ),
                                // 好友状态 emoji（原 item_wechat_group.xml img_state：
                                // 16×16 marginStart4，单聊会话 HAS_STATE=1 时显示彩色图 hc2.a）
                                if (session.chatType == ChatType.single &&
                                    session.hasState) ...[
                                  const SizedBox(width: 4),
                                  Image.asset(
                                    kStateEmojiAssets[
                                        session.statePic.clamp(0, 30)],
                                    width: 16,
                                    height: 16,
                                    fit: BoxFit.contain,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Positioned(
                            right: 14,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: Text(
                                // 发送/修改消息后 lastUpdate 刷新 → 时间实时变化
                                // （对标原版 UPDATE_TIME → k12.wechatListTime）
                                session.lastUpdate != null
                                    ? wxListTime(context, session.lastUpdate!)
                                    : session.timeText,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: dc(0xFFB0B0B0),
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: const ['SourceHanSans'],
                                ),
                              ),
                            ),
                          ),
                        ],
                        ),
                      ),
                      const SizedBox(height: 7.0),
                      // tv_content：12sp marginEnd20 singleLine；
                      // 转账摘要「[转账]」前缀为红色（对标原版列表）
                      Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: _digestText(session),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // 底部分割线（line：1px marginStart8 自头像右缘起 = 12+43+8=63，
            // 约束条目真实底部 → bottom:-10 补回 padding 偏移）
            Positioned(
              left: 73.7,
              right: 0,
              bottom: -11.83,
              child: SizedBox(height: 0.5, child: ColoredBox(color: dc(0xFFF0F0F0))),
            ),
          ],
        ),
      ),
    );
  }

  /// 摘要：草稿红色；转账「[转账]」红色前缀 + 状态文案灰色（对标原版列表）
  Widget _digestText(ChatSession session) {
    final textStyle = TextStyle(
      fontSize: 14,
      height: 1.2,
      color: dc(0xFF9A9A9A),
      fontFamily: 'WeChatSans',
      fontFamilyFallback: const ['SourceHanSans'],
    );
    if (session.draft.isNotEmpty) {
      return Text('草稿：${session.draft}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle.copyWith(color: C.wxRed));
    }
    final digest = session.lastDigest;
    if (digest.startsWith('[转账]')) {
      return Text.rich(
        TextSpan(children: [
          TextSpan(
              text: '[转账]',
              style: textStyle.copyWith(color: C.wxRed)),
          TextSpan(text: digest.substring(4), style: textStyle),
        ]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Text(digest,
        maxLines: 1, overflow: TextOverflow.ellipsis, style: textStyle);
  }

  /// 会话未读角标（fc2.java L548-594 三档 + 免打扰红点）
  Widget _badge(int unread, {required bool muted, required bool redDot}) {
    if (unread > 0 && muted) {
      // 免打扰 + 有未读：v_redpoint 9×9
      return Container(
        width: 9,
        height: 9,
        decoration: const BoxDecoration(color: C.wxRed, shape: BoxShape.circle),
      );
    }
    if (unread >= 100) {
      // tv_bandage_hundred：22×22 icon_point_red_package
      return _numBadge('99+', RImg.iconPointRedPackage, 22);
    }
    if (unread >= 10) {
      // tv_bandage_num：22×22 icon_point_red
      return _numBadge('$unread', RImg.iconPointRed, 22);
    }
    if (unread > 0) {
      // tv_bandage：16×16 红圆
      return _numBadge('$unread', null, 16);
    }
    if (redDot) {
      // v_redpoint 单独红点：6×6
      return Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(color: C.wxRed, shape: BoxShape.circle),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _numBadge(String text, String? img, double size) {
    return Container(
      width: size,
      height: size,
      decoration: img != null
          ? BoxDecoration(
              image: DecorationImage(
                  image: AssetImage(img), fit: BoxFit.fill),
            )
          : const BoxDecoration(color: C.wxRed, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(text,
          style: TextStyle(
              color: Colors.white,
              fontSize: size >= 22 ? 11 : 10,
              height: 1.0,
              fontWeight: FontWeight.w500,
              fontFamily: 'WeChatSans',
              fontFamilyFallback: const ['SourceHanSans'])),
    );
  }

  void _showLongMenu(BuildContext context) {
    showAppDialog(
      context: context,
      barrierColor: const Color(0x33000000),
      builder: (_) => _LongPressSheet(
        pinned: session.pinned,
        sessionId: session.id,
      ),
    );
  }
}

/// 「+」弹窗首行：面容支付验证开关。
/// 开启后转账/红包确认时唤起系统 FaceID/指纹；关闭维持模拟密码流程。
/// 与其他行不同：点击不关闭弹窗，仅切换开关。
class _FaceIdRow extends StatefulWidget {
  const _FaceIdRow();

  @override
  State<_FaceIdRow> createState() => _FaceIdRowState();
}

class _FaceIdRowState extends State<_FaceIdRow> {
  @override
  void initState() {
    super.initState();
    PayVerifyStore.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => PayVerifyStore.instance
          .setUseFaceId(!PayVerifyStore.instance.useFaceId),
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Image.asset(RImg.iconWechatDialog18,
                width: 30, height: 30, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Expanded(
              child: Text('面容支付验证',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
            ListenableBuilder(
              listenable: PayVerifyStore.instance,
              builder: (_, __) => SizedBox(
                height: 30,
                child: Switch(
                  value: PayVerifyStore.instance.useFaceId,
                  activeColor: const Color(0xFF07C160),
                  onChanged: (v) => PayVerifyStore.instance.setUseFaceId(v),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 右上角 + 弹出菜单
class _AddMenuDialog extends StatelessWidget {
  final BuildContext hostContext;
  const _AddMenuDialog({required this.hostContext});

  static const _red = Color(0xFFFF4343);

  @override
  Widget build(BuildContext context) {
    final items = <_HomeOp>[
      _HomeOp(RImg.iconWechatDialog18, '设置自动回复', right: 'New'),
      _HomeOp(RImg.iconWechatDialog1, '创建单聊'),
      _HomeOp(RImg.iconWechatDialog2, '创建群聊'),
      _HomeOp(RImg.iconWechatDialog12, '在线状态切换'),
      _HomeOp(RImg.iconWechatDialog3, '添加群发助手'),
      _HomeOp(RImg.iconWechatDialog4, '创建微信支付'),
      _HomeOp(RImg.iconWechatDialog5, '添加文件传输助手'),
      _HomeOp(RImg.iconWechatDialog6, '添加转账助手'),
      _HomeOp(RImg.iconWechatDialog19, '添加公众号'),
      _HomeOp(RImg.iconWechatDialog7, '聊天/通讯录/朋友圈 红点数设置'),
      _HomeOp(RImg.iconWechatDialog8, '设置全局聊天背景'),
      _HomeOp(RImg.iconWechatDialog9, '清空聊天列表', red: true),
      _HomeOp(RImg.iconReset, '重置小微', red: true),
      _HomeOp(RImg.iconWechatDialog10, '退出小微', red: true),
    ];

    return Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 34,
            alignment: Alignment.center,
            child: Text('选择操作',
                style: TextStyle(
                    fontSize: 11,
                    color: dc(0xFFAAAAAA),
                    fontFamily: 'SourceHanSans')),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const _FaceIdRow(),
                  _fontSizeRow(context),
                  for (final op in items) _row(context, op),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 「字体大小」行（位于面容支付验证下方）：点击关闭菜单并打开调节弹窗
  Widget _fontSizeRow(BuildContext dialogCtx) {
    return InkWell(
      onTap: () {
        Navigator.pop(dialogCtx);
        showWxFontSizeDialog(hostContext);
      },
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF07C160),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('Aa',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text('字体大小',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext dialogCtx, _HomeOp op) {
    return InkWell(
      onTap: () {
        Navigator.pop(dialogCtx);
        _onTap(op);
      },
      child: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Image.asset(op.icon, width: 30, height: 30, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Expanded(
              child: Text(op.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      color: op.red ? _red : dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
            if (op.right != null)
              Text(op.right!,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFF04848),
                      fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  void _onTap(_HomeOp op) {
    switch (op.label) {
      case '清空聊天列表':
        WxChatStore.instance.clearAllSessions();
        showAppToast(hostContext, '已清空聊天列表');
        return;
      case '重置小微':
        WxChatStore.instance.reset();
        showAppToast(hostContext, '已重置小微');
        return;
      case '退出小微':
        Navigator.of(hostContext).popUntil((r) => r.isFirst);
        return;
      case '创建单聊':
        showCreateSingleChatDialog(hostContext);
        return;
      case '创建群聊':
        showCreateGroupDialog(hostContext);
        return;
      case '添加文件传输助手':
        // 原 addAssistant(6)：已存在也走回调，进聊天页
        WxChatStore.instance.ensureAssistant(ChatType.fileTransfer);
        _openDetailBySession(
            WxChatStore.instance.sessionByChatType(ChatType.fileTransfer)!);
        return;
      case '添加转账助手':
        // 原 addAssistant(4)：仅确保会话存在，不跳转（点会话也无反应）
        WxChatStore.instance.ensureAssistant(ChatType.transferHelper);
        return;
      case '添加群发助手':
        // 原 addAssistant(5)：已存在也走回调，进群发助手页
        WxChatStore.instance.ensureAssistant(ChatType.groupAssistant);
        Navigator.of(hostContext)
            .push(AppPageRoute(builder: (_) => const WxGroupAssistantPage()));
        return;
      case '创建微信支付':
        // 原 addAssistant(3)：已存在也走回调，进微信支付页
        WxChatStore.instance.ensureAssistant(ChatType.wechatPay);
        Navigator.of(hostContext)
            .push(AppPageRoute(builder: (_) => const WxWechatPayPage()));
        return;
      case '在线状态切换':
        _showLoginStateMenu();
        return;
      case '添加公众号':
        showCreateOffcialAccountDialog(hostContext);
        return;
      case '聊天/通讯录/朋友圈 红点数设置':
        showWxUnreadCountDialog(hostContext,
            onConfirm: (chat, address, moments) {
          WxChatStore.instance.setUnreadCounts(
              chat: chat, address: address, moments: moments);
        });
        return;
    }
    final page = _pageOf(op.label);
    if (page != null) {
      Navigator.of(hostContext).push(AppPageRoute(builder: (_) => page));
    }
  }

  void _openDetailBySession(ChatSession s) {
    // 进入会话即清掉该会话未读角标
    WxChatStore.instance.markRead(s.id);
    Navigator.of(hostContext).push(
      AppPageRoute(builder: (_) => WxChatDetailPage(session: s)),
    );
  }

  /// 原 changeLoginState()：底部菜单 5 项，写 wei_wechat_login_state
  void _showLoginStateMenu() {
    const items = [
      '手机登陆',
      'Mac微信已登陆',
      'Windows微信已登陆',
      'Mac微信已登陆，手机通知已关闭',
      'Windows微信已登陆，手机通知已关闭',
    ];
    showAppSheet(
      context: hostContext,
      backgroundColor: dcCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++)
              InkWell(
                onTap: () {
                  WxChatStore.instance.setLoginState(i + 1);
                  Navigator.pop(ctx);
                },
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  child: Text(items[i],
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget? _pageOf(String label) {
    switch (label) {
      case '设置自动回复':
        return const WxAutoReplyListPage();
      case '设置全局聊天背景':
        return const WxSetBackgroundPage();
    }
    return null;
  }
}

class _HomeOp {
  final String icon;
  final String label;
  final bool red;
  final String? right;
  _HomeOp(this.icon, this.label, {this.red = false, this.right});
}

/// 长按会话菜单（对标 dialog_wechat_group_list.xml：
/// 居中 150dp 宽、padding 5、5 项各 40 高、13sp 黑字居中）
class _LongPressSheet extends StatelessWidget {
  final bool pinned;
  final String sessionId;
  const _LongPressSheet({
    required this.pinned,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context) {
    final store = WxChatStore.instance;
    final items = <(String, VoidCallback)>[
      (pinned ? '取消置顶' : '置顶', () => store.togglePin(sessionId)),
      ('仅标为未读', () => store.setUnread(sessionId, 1)),
      ('设置未读个数', () => _setUnreadCount(context)),
      ('删除此聊天', () => store.deleteSession(sessionId)),
      ('修改时间', () => _changeTime(context)),
    ];
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 150,
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: dcCard,
            borderRadius: BorderRadius.circular(3),
            boxShadow: const [
              BoxShadow(color: Color(0x60EEEEEE), blurRadius: 2),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final it in items)
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    it.$2();
                  },
                  child: Container(
                    height: 40,
                    alignment: Alignment.center,
                    child: Text(it.$1,
                        style: TextStyle(
                            color: dc(0xFF000000),
                            fontSize: 13,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 设置未读个数：单输入弹窗
  void _setUnreadCount(BuildContext context) {
    final ctrl = TextEditingController();
    showAppDialog(
      context: context,
      builder: (ctx) => _MiniInputDialog(
        hint: '未读个数',
        controller: ctrl,
        number: true,
        onConfirm: () {
          final n = int.tryParse(ctrl.text.trim()) ?? 0;
          WxChatStore.instance.setUnread(sessionId, n);
        },
      ),
    );
  }

  /// 修改时间：单输入弹窗
  void _changeTime(BuildContext context) {
    final ctrl = TextEditingController();
    showAppDialog(
      context: context,
      builder: (ctx) => _MiniInputDialog(
        hint: '时间',
        controller: ctrl,
        onConfirm: () {
          final t = ctrl.text.trim();
          if (t.isNotEmpty) WxChatStore.instance.setTimeText(sessionId, t);
        },
      ),
    );
  }
}

/// 单输入小弹窗（骨架同 _baseDialog：白底圆角 + 取消/确定）
class _MiniInputDialog extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final bool number;
  final VoidCallback onConfirm;
  const _MiniInputDialog({
    required this.hint,
    required this.controller,
    required this.onConfirm,
    this.number = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: Container(
                height: 33,
                decoration: BoxDecoration(
                  border: Border.all(color: dc(0xFF707070)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: TextField(
                  controller: controller,
                  keyboardType:
                      number ? TextInputType.number : TextInputType.text,
                  style: TextStyle(
                      fontSize: 11,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans'),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                    hintText: hint,
                    hintStyle: TextStyle(
                        fontSize: 11,
                        color: dc(0xFF333333),
                        fontFamily: 'SourceHanSans'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Divider(height: 0.5, thickness: 0.5, color: dc(0xFFEEEEEE)),
            SizedBox(
              height: 42,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 11,
                                color: dc(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(width: 0.5, color: dc(0xFFEEEEEE)),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        onConfirm();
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
  }
}

/// 顶栏圆圈加号图标（细黑线）
class _CirclePlusPainter extends CustomPainter {
  final Color color;
  _CirclePlusPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 1;
    canvas.drawCircle(c, r, stroke);
    final arm = size.width * 0.24;
    canvas.drawLine(c.translate(-arm, 0), c.translate(arm, 0), stroke);
    canvas.drawLine(c.translate(0, -arm), c.translate(0, arm), stroke);
  }

  @override
  bool shouldRepaint(covariant _CirclePlusPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// 会话列表底部提示胶囊（原版：点击页面头部可批量添加聊天，可点 × 关闭）
class _BatchAddHint extends StatefulWidget {
  const _BatchAddHint();

  @override
  State<_BatchAddHint> createState() => _BatchAddHintState();
}

class _BatchAddHintState extends State<_BatchAddHint> {
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    if (_closed) return const SizedBox.shrink();
    const green = Color(0xFF07A653);
    return Padding(
      padding: const EdgeInsets.only(top: 17, bottom: 12),
      child: Center(
        child: Container(
          height: 29.7,
          padding: const EdgeInsets.only(left: 14, right: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFDFF5E7),
            borderRadius: BorderRadius.circular(14.85),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('点击页面头部可批量添加聊天',
                  style: TextStyle(
                    fontSize: 13.6,
                    height: 1.1,
                    fontWeight: FontWeight.w500,
                    color: green,
                    fontFamily: 'SourceHanSans',
                  )),
              const SizedBox(width: 5),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _closed = true),
                child: const Padding(
                  padding: EdgeInsets.all(3),
                  child: Icon(Icons.close, size: 15, color: green),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_data.dart';
import '../../models/chat.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_chat_detail_page.dart';
import '../../res/secure_assets.dart';

class WxProfilePage extends StatelessWidget {
  final Contact contact;
  const WxProfilePage({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcPageBg,
        body: Column(
          children: [
            // 头部卡
            Container(
              color: dcCard,
              child: Column(
                children: [
                  StatusBarSpacer(color: dcCard),
                  SizedBox(
                    height: 44,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 5,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => Navigator.maybePop(context),
                            child: Container(
                              width: 44,
                              padding:
                                  const EdgeInsets.only(left: 6, right: 14),
                              alignment: Alignment.centerLeft,
                              child: SecureImage.asset(da(RImg.icBack),
                                  height: 18, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 10,
                          top: 0,
                          bottom: 0,
                          child: Row(
                            children: List.generate(
                              3,
                              (_) => Container(
                                width: 3.5,
                                height: 3.5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1.7),
                                decoration: BoxDecoration(
                                    color: dc(0xFF1A1A1A),
                                    shape: BoxShape.circle),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 16, 22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: avatarImage(contact.avatar,
                              width: 64, height: 64, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(contact.displayName,
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      color: dc(0xFF000000),
                                      fontFamily: 'SourceHanSans')),
                              const SizedBox(height: 10),
                              if (contact.wxId != null)
                                Text('微信号：${contact.wxId}',
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: dc(0xFF888888),
                                        fontFamily: 'SourceHanSans')),
                              if (contact.region != null) ...[
                                const SizedBox(height: 4),
                                Text('地区：${contact.region}',
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: dc(0xFF888888),
                                        fontFamily: 'SourceHanSans')),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              color: dcCard,
              child: Column(
                children: const [
                  _ProfileRow(title: '设置备注和标签'),
                  _ProfileRow(title: '朋友权限'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              color: dcCard,
              child: const _ProfileRow(title: '朋友圈'),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _openChat(context),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: C.wxGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('发消息',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: C.wxGreen,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('音视频通话',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _openChat(BuildContext context) {
    final existing = WxData.sessions
        .where((s) => s.contactId == contact.id)
        .cast<ChatSession?>()
        .firstWhere((_) => true, orElse: () => null);
    final session = existing ??
        ChatSession(
          id: 'tmp_${contact.id}',
          contactId: contact.id,
          timeText: '',
          isGroup: contact.isGroup,
        );
    // 进入聊天页即清掉该会话未读（tmp 会话不在列表中则自动跳过）
    WxChatStore.instance.markRead(session.id);
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        builder: (_) => WxChatDetailPage(session: session),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final String title;
  const _ProfileRow({required this.title});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 17,
                          color: dc(0xFF1A1A1A),
                          fontFamily: 'SourceHanSans')),
                ),
                SecureImage.asset(RImg.iconArrawRight,
                    width: 6, height: 12, fit: BoxFit.contain),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 0,
            bottom: 0,
            child: SizedBox(
                height: 0.5, child: ColoredBox(color: dc(0xFFEFEFEF))),
          ),
        ],
      ),
    );
  }
}

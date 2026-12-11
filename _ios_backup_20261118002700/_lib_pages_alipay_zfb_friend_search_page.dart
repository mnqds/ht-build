import 'package:flutter/material.dart';

import '../../models/chat.dart';
import '../../widgets/common/ui.dart';
import 'tabs/zfb_black_messages_page.dart';

/// 支付宝朋友页搜索：点击通讯录顶部「搜索」进入，进入即聚焦弹键盘。
/// 实时按昵称/姓名过滤好友，点结果直接进入聊天详情。
class ZfbFriendSearchPage extends StatefulWidget {
  const ZfbFriendSearchPage({super.key});

  @override
  State<ZfbFriendSearchPage> createState() => _ZfbFriendSearchPageState();
}

class _ZfbFriendSearchPageState extends State<ZfbFriendSearchPage> {
  final _ctrl = TextEditingController();
  final _store = ZfbBlackMsgStore.instance;
  String _kw = '';

  List<Contact> get _results {
    if (_kw.isEmpty) return const [];
    return _store.friends.where((c) {
      if (!c.isAdded) return false;
      final name = (c.nickName?.isNotEmpty ?? false) ? c.nickName! : c.name;
      return name.toLowerCase().contains(_kw.toLowerCase());
    }).toList();
  }

  void _openChat(Contact c) {
    final s = _store.openOrCreateSession(c);
    pushZfbBlackChatDetail(context, s);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _results;
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StatusBarSpacer(color: Colors.white),
            _topBar(),
            const Divider(height: 0.5, thickness: 0.5, color: Color(0xFFE5E5E5)),
            Expanded(
              child: _kw.isEmpty
                  ? const SizedBox.shrink()
                  : list.isEmpty
                      ? const Center(
                          child: Text('未找到相关联系人',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF999999),
                                  fontFamily: 'SourceHanSans')))
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: list.length,
                          itemBuilder: (_, i) => _row(list[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 19, color: Color(0xFF999999)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      autofocus: true,
                      style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans'),
                      decoration: const InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: '搜索',
                        hintStyle: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF999999),
                            fontFamily: 'SourceHanSans'),
                      ),
                      onChanged: (v) => setState(() => _kw = v.trim()),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _ctrl,
                    builder: (_, v, __) {
                      if (v.text.isEmpty) return const SizedBox.shrink();
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          _ctrl.clear();
                          setState(() => _kw = '');
                        },
                        child: const Icon(Icons.cancel,
                            size: 18, color: Color(0xFFC2C2C2)),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('取消',
                  style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(Contact c) {
    final name = (c.nickName?.isNotEmpty ?? false) ? c.nickName! : c.name;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openChat(c),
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
                    fontSize: 16,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }
}

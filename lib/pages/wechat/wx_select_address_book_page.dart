import 'package:flutter/material.dart';
import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 微信「选择好友」页（对应 wei_act_select_address_book.xml）
/// 原 SelectAddressBookActivity：
///  - type=1（单选）：点选好友后 setResult 返回 selectUsers，这里点击某一行即 Navigator.pop(contact)
///  - type=2（多选，添加点赞/评论选人）：点选切换选中，右上「选择 N」确认后 pop(List<Contact>)
class WxSelectAddressBookPage extends StatefulWidget {
  final bool multiSelect;

  const WxSelectAddressBookPage({super.key, this.multiSelect = false});

  @override
  State<WxSelectAddressBookPage> createState() =>
      _WxSelectAddressBookPageState();
}

class _WxSelectAddressBookPageState extends State<WxSelectAddressBookPage> {
  final Set<String> _selected = {};

  static const List<String> _index = [
    '↑', '☆', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L',
    'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z', '#'
  ];

  @override
  Widget build(BuildContext context) {
    final friends = WxChatStore.instance.friends;
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Stack(
          children: [
            Column(
              children: [
                StatusBarSpacer(color: dcCard),
                _titleBar(context),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: friends.length,
                    itemBuilder: (_, i) => _friendRow(context, friends[i],
                        showDivider: i != friends.length - 1),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 7,
              top: 50,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final l in _index)
                    SizedBox(
                      height: 15,
                      child: Center(
                        child: Text(l,
                            style: TextStyle(
                                fontSize: 10,
                                color: dc(0xFF484848),
                                height: 1.0,
                                fontFamily: 'SourceHanSans')),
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

  Widget _friendRow(BuildContext context, Contact c, {bool showDivider = true}) {
    final checked = _selected.contains(c.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!widget.multiSelect) {
          Navigator.of(context).pop(c);
          return;
        }
        setState(() {
          checked ? _selected.remove(c.id) : _selected.add(c.id);
        });
      },
      child: Container(
        color: dcCard,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: avatarImage(c.avatar, width: 36, height: 36),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(c.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17,
                            color: dc(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                  ),
                  if (widget.multiSelect)
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            checked ? const Color(0xFF07C160) : dcCard,
                        border: Border.all(
                            color: checked
                                ? const Color(0xFF07C160)
                                : dc(0xFFCCCCCC)),
                      ),
                      child: checked
                          ? const Icon(Icons.check,
                              size: 13, color: Colors.white)
                          : null,
                    ),
                ],
              ),
            ),
            if (showDivider)
              Container(
                height: 0.5,
                margin: const EdgeInsets.only(left: 58),
                color: dc(0xFFE5E5E5),
              ),
          ],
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
              child: Container(
                width: 35,
                height: 50,
                margin: const EdgeInsets.only(left: 5),
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(da(RImg.icBack),
                    width: 15, height: 30, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('选择好友',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: widget.multiSelect
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (_selected.isEmpty) return;
                        final friends = WxChatStore.instance.friends;
                        final picked = friends
                            .where((f) => _selected.contains(f.id))
                            .toList();
                        Navigator.of(context).pop(picked);
                      },
                      child: Text('选择 ${_selected.length} ',
                          style: const TextStyle(
                              fontSize: 17,
                              color: Color(0xFF3484FF),
                              fontFamily: 'SourceHanSans')),
                    )
                  : const Text('选择 ',
                      style: TextStyle(
                          fontSize: 17,
                          color: Color(0xFF3484FF),
                          fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }
}

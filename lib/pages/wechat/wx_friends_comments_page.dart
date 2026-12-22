import 'package:flutter/material.dart';

import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_select_address_book_page.dart';
import '../../res/secure_assets.dart';

/// 新建评论返回结果
class FriendsCommentResult {
  final String sender;
  final String replyTo;
  final String content;
  const FriendsCommentResult(
      {required this.sender, required this.replyTo, required this.content});
}

/// 微信「新建评论」页（对应 wei_act_friends_comments.xml + FriendsCommentsActivity）：
/// 预览 + 评论人（默认自己）/ 被评论（可选）/ 评论 / 时间，右上「发表」
class WxFriendsCommentsPage extends StatefulWidget {
  const WxFriendsCommentsPage({super.key});

  @override
  State<WxFriendsCommentsPage> createState() => _WxFriendsCommentsPageState();
}

class _WxFriendsCommentsPageState extends State<WxFriendsCommentsPage> {
  final TextEditingController _senderCtrl =
      TextEditingController(); // edt_0 评论人，默认为空（即自己）
  final TextEditingController _replyCtrl = TextEditingController(); // edt_1 被评论
  final TextEditingController _commentCtrl = TextEditingController(); // edt_2 评论
  DateTime _time = DateTime.now(); // tv_time

  static String _p2(int v) => v.toString().padLeft(2, '0');

  String get _timeText =>
      '${_time.year}-${_p2(_time.month)}-${_p2(_time.day)} ${_p2(_time.hour)}:${_p2(_time.minute)}:${_p2(_time.second)}';

  String get _preview {
    final sender =
        _senderCtrl.text.trim().isEmpty ? '' : _senderCtrl.text.trim();
    final reply = _replyCtrl.text.trim();
    final content = _commentCtrl.text;
    if (content.isEmpty && sender.isEmpty && reply.isEmpty) return '';
    final s = sender.isEmpty ? '' : sender;
    if (reply.isEmpty) return '$s：$content';
    return '$s回复$reply：$content';
  }

  /// 选择成员（单选）
  Future<void> _pickMember(TextEditingController ctrl) async {
    final c = await Navigator.of(context).push<Contact>(
      AppPageRoute(builder: (_) => const WxSelectAddressBookPage()),
    );
    if (c != null) setState(() => ctrl.text = c.displayName);
  }

  /// 发表（标题栏右侧）
  void _publish() {
    if (_commentCtrl.text.trim().isEmpty) return;
    Navigator.of(context).pop(FriendsCommentResult(
      sender: _senderCtrl.text.trim().isEmpty
          ? WxProfileStore.instance.name
          : _senderCtrl.text.trim(),
      replyTo: _replyCtrl.text.trim(),
      content: _commentCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: '新建评论',
              rightText: '发表',
              rightColor: const Color(0xFFFA9D3B),
              onRight: _publish,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20, top: 20),
                      child: Text('预览:',
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF000000),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      padding: const EdgeInsets.fromLTRB(7, 9, 13, 8),
                      decoration:
                          BoxDecoration(color: dc(0xFFF7F7F7)),
                      child: Text(_preview,
                          style: TextStyle(
                              fontSize: 9,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                    const SizedBox(height: 30),
                    _memberRow(
                      label: '评论人:',
                      ctrl: _senderCtrl,
                      hint: '（默认是你自己）',
                    ),
                    const SizedBox(height: 10),
                    _memberRow(
                      label: '被评论:',
                      ctrl: _replyCtrl,
                      hint: '(可选)',
                    ),
                    const SizedBox(height: 10),
                    // ll_comment + img_emoji
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: _strokeBox(_input(_commentCtrl))),
                          Container(
                            width: 30,
                            height: 30,
                            padding: const EdgeInsets.all(5),
                            margin: const EdgeInsets.only(left: 5),
                            child: SecureImage.asset(RImg.iconWechatInputbarFaces,
                                fit: BoxFit.contain),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // ll_time
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          showWxTimeSelect(
                            context,
                            title: '时间',
                            initial: _time,
                            onSelected: (t) =>
                                setState(() => _time = t),
                          );
                        },
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 33),
                          padding:
                              const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            border:
                                Border.all(color: dc(0xFF707070)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Text('时间:',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: dc(0xFF333333),
                                      fontFamily: 'SourceHanSans')),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(_timeText,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: dc(0xFF333333),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ll_member_*：边框输入 + 「选择成员」按钮
  Widget _memberRow({
    required String label,
    required TextEditingController ctrl,
    required String hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: _strokeBox(_input(ctrl, hint: hint, label: label))),
          const SizedBox(width: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _pickMember(ctrl),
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
    );
  }

  Widget _strokeBox(Widget child) {
    return Container(
      constraints: const BoxConstraints(minHeight: 33),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070)),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.centerLeft,
      child: child,
    );
  }

  Widget _input(TextEditingController ctrl, {String? hint, String? label}) {
    return Row(
      children: [
        if (label != null) ...[
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: TextField(
            controller: ctrl,
            onChanged: (_) => setState(() {}),
            style: TextStyle(
                fontSize: 11,
                color: dc(0xFF333333),
                fontFamily: 'SourceHanSans'),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: TextStyle(
                  fontSize: 11,
                  color: dc(0xFFBBBBBB),
                  fontFamily: 'SourceHanSans'),
              contentPadding: const EdgeInsets.symmetric(vertical: 9),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/dark_colors.dart';
import '../../widgets/common/ui.dart';

/// 系统消息模板（对标 SystemMessageBean）
class _Template {
  final String text; // 含 <font color='#566B95'>...</font> HTML
  final bool needUser1;
  final bool editText;
  final bool needUser2;
  const _Template(this.text, {this.needUser1 = false, this.editText = false, this.needUser2 = false});
}

/// 添加系统消息页，对标 WeChatSystemMessageActivity.initMessage()
class WxSystemMessagePage extends StatefulWidget {
  /// 0=单聊 1=群聊
  final int chatType;
  /// 单聊时替换「用户名」的对方昵称
  final String peerName;
  const WxSystemMessagePage({
    super.key,
    this.chatType = 0,
    this.peerName = '',
  });

  @override
  State<WxSystemMessagePage> createState() => _WxSystemMessagePageState();
}

class _WxSystemMessagePageState extends State<WxSystemMessagePage> {
  List<_Template> _templates = [];
  int _selected = -1;
  String _previewText = '';
  final _editCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _templates = _initMessage();
  }

  @override
  void dispose() {
    _editCtrl.dispose();
    super.dispose();
  }

  /// 对标 WeChatSystemMessageActivity.initMessage()
  String _html(String s) => "<font color='#566B95'>$s</font>";

  List<_Template> _initMessage() {
    if (widget.chatType == 0) {
      // 单聊 9 条
      return [
        _Template('以上是打招呼的内容'),
        _Template('你已添加了用户名，现在可以开始聊天了。', needUser1: true),
        _Template('如果陌生人主动加你好友，请谨慎核实对方身份。'),
        _Template('消息已发出，但被对方拒收了。'),
        _Template('用户名开启了朋友验证，你还不是他（她）朋友。请先发送朋友验证请求，对方通过后才能聊天。${_html('发送朋友验证')}', needUser1: true),
        _Template('“${_html('用户名')}”撤回一条消息', needUser1: true),
        _Template('你撤回了一条消息 ${_html('重新编辑')}'),
        _Template('你撤回了一条消息'),
        _Template('你有一笔待接收的${_html('转账')}'),
      ];
    }
    // 群聊 19 条
    return [
      _Template('“${_html('用户名')}”撤回一条消息', needUser1: true, editText: true),
      _Template('你撤回了一条消息'),
      _Template('你撤回了一条消息 ${_html('重新编辑')}'),
      _Template('${_html('用户名')}发起了语音通话', needUser1: true),
      _Template('语音通话已经结束'),
      _Template('“${_html('用户名')}”修改群名为“群名称”', needUser1: true, editText: true),
      _Template('你将“${_html('用户名')}”移除了群聊', needUser1: true),
      _Template('你被“${_html('用户名')}”移除了群聊', needUser1: true),
      _Template('“${_html('用户名1')}”邀请“${_html('用户名2')}”加入了群聊', needUser1: true, needUser2: true),
      _Template('你邀请“${_html('用户名1')}”、“${_html('用户名2')}”加入了群聊 撤销', needUser1: true, needUser2: true),
      _Template('“${_html('用户名1')}”邀请你和“${_html('用户名2')}”加入了群聊', needUser1: true, needUser2: true),
      _Template('你邀请“${_html('用户名')}”加入了群聊 撤销', needUser1: true),
      _Template('“${_html('用户名')}”通过扫描你分享的二维码加入了群聊 撤销', needUser1: true),
      _Template('“${_html('用户名1')}”通过扫描“${_html('用户名2')}”分享的二维码加入了群聊', needUser1: true, needUser2: true),
      _Template('群主已开启“群邀请确认”，群成员需群主确认才能邀请朋友进群'),
      _Template('群主已恢复默认进群方式'),
      _Template('群聊邀请已经发送给群主，请等待群主确认'),
      _Template('“${_html('用户名')}”已成为新群主', needUser1: true),
      _Template('当前群聊人数较多，已显示群成员昵称，你可以在聊天信息中将其关闭'),
    ];
  }

  /// 替换模板中的占位符（对标 e.onItemPosition + b.afterTextChanged）
  String _replacePlaceholders(_Template t) {
    String text = t.text;
    final userName = widget.chatType == 0 ? widget.peerName : '我';
    final userName2 = widget.chatType == 0 ? widget.peerName : '对方';
    // 替换用户名
    if (t.needUser2) {
      text = text.replaceAll('用户名1', userName);
      text = text.replaceAll('用户名2', userName2);
    } else if (t.needUser1) {
      text = text.replaceAll('用户名', userName);
    }
    // 替换群名称
    if (t.editText) {
      final groupName = _editCtrl.text.trim().isEmpty ? '群名称' : _editCtrl.text.trim();
      text = text.replaceAll('群名称', groupName);
    }
    return text;
  }

  void _onSelect(int i) {
    setState(() {
      _selected = i;
      _editCtrl.clear();
      _previewText = _replacePlaceholders(_templates[i]);
    });
  }

  void _onEditChanged() {
    if (_selected >= 0) {
      setState(() {
        _previewText = _replacePlaceholders(_templates[_selected]);
      });
    }
  }

  void _finish() {
    if (_previewText.isEmpty) return;
    Navigator.of(context).pop(_previewText);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WxNavBar(
              title: '添加系统消息',
              showBack: true,
              color: dc(0xFFEFEFEF),
              height: 44,
              actions: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _finish,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: Text('完成',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF3484FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
            _reviewCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: Text('选择快捷消息添加系统消息',
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF222222),
                      fontFamily: 'SourceHanSans')),
            ),
            Expanded(child: _templateList()),
          ],
        ),
      ),
    );
  }

  Widget _reviewCard() {
    return Container(
      color: dcCard,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('预览消息',
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF222222),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            decoration: BoxDecoration(
              color: dc(0xFFCECECE),
              borderRadius: BorderRadius.circular(4),
            ),
            child: _previewText.isEmpty
                ? const SizedBox(height: 18)
                : _previewWidget(_previewText),
          ),
          if (_selected >= 0 && _templates[_selected].editText) ...[
            const SizedBox(height: 8),
            _editGroupNameRow(),
          ],
        ],
      ),
    );
  }

  /// 群名称编辑行（对标 ni2.L EditText + ni2.M 提示文字「群名称」）
  Widget _editGroupNameRow() {
    _editCtrl.removeListener(_onEditChanged);
    _editCtrl.addListener(_onEditChanged);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070), width: 0.4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text('群名称:',
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: _editCtrl,
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                hintText: '请输入群名称',
                hintStyle: TextStyle(
                    fontSize: 11,
                    color: dc(0xFF999999),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _templateList() {
    return Container(
      color: dcCard,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: _templates.length,
        itemBuilder: (_, i) {
          final selected = i == _selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onSelect(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                      color: selected ? const Color(0xFF3484FF) : dc(0xFFEDEDED),
                      width: selected ? 1.5 : 0.5),
                ),
              ),
              child: _previewWidget(_templates[i].text),
            ),
          );
        },
      ),
    );
  }

  /// 解析 <font color='#566B95'>...</font> 并渲染
  Widget _previewWidget(String text) {
    final baseStyle = TextStyle(
      fontSize: 15,
      color: dc(0xFF000000),
      fontFamily: 'SourceHanSans',
    );
    final blueStyle = TextStyle(color: dc(0xFF566B95));
    final pattern = RegExp(r"<font color='#566B95'>(.*?)</font>");
    final matches = pattern.allMatches(text);
    if (matches.isEmpty) {
      return Text(text, style: baseStyle);
    }
    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final m in matches) {
      if (m.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, m.start)));
      }
      spans.add(TextSpan(text: m.group(1), style: blueStyle));
      lastEnd = m.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }
    return Text.rich(
      TextSpan(children: spans, style: baseStyle),
    );
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/app_persist.dart';
import '../../../data/zfb_data.dart';
import '../../../models/chat.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../../widgets/common/wx_dialogs.dart';
import '../../../widgets/common/wx_edit_dialog.dart';
import '../../wechat/wx_create_dialogs.dart';
import '../zfb_address_book_page.dart';
import '../zfb_chat_detail_page.dart';

/// 支付宝消息页：black=true 黑金版（zfb_fm_zfb_main_3_black.xml + ZfbMain3BlackFragment）
/// black=false 正常版（zfb_fm_zfb_main_3.xml + ZfbMain3Fragment）
class ZfbBlackMessagesPage extends StatefulWidget {
  const ZfbBlackMessagesPage({super.key, this.black = true});

  /// true=黑金版；false=正常蓝色版
  final bool black;

  @override
  State<ZfbBlackMessagesPage> createState() => _ZfbBlackMessagesPageState();
}

const String kZfbBlackWelcome = '我通过了你的朋友验证请求，现在我们可以开始聊天了';
const String kZfbBlackStrangerMsg = '保存名片，转账更方便';

/// vo2.I / vo2.J：创建好友时 REAL_NAME 随机池
const List<String> _vo2I = [
  '赵', '钱', '孙', '李', '周', '吴', '郑', '王', '冯', '陈',
  '褚', '卫', '蒋', '沈', '韩', '杨', '朱', '秦', '尤', '许',
];
const List<String> _vo2J = [
  '俊', '明', '鸿', '斌', '彬', '琳', '丁', '琴', '墨', '童',
  '栋', '东', '农', '琪', '璐', '旺', '诞', '航', '岚', '国',
  '丽', '黎', '俪', '康', '萌', '刚', '仁', '恒', '毅', '季',
  '慧', '贵', '桂', '梅', '雷', '磊', '蕾', '强', '莹', '宇',
];

/// 随机真实姓名（vo2.I + vo2.J）
String zfbBlackRandomRealName([Random? rng]) {
  final r = rng ?? Random();
  return _vo2I[r.nextInt(_vo2I.length)] + _vo2J[r.nextInt(_vo2J.length)];
}

int _zfbBlackUidSeq = 0;

/// 新建好友（对标 ZfbAddressBookActivity k.saveInfo / saveMembers：
/// 仅入 zfb_member_info，不建会话；地址=中国大陆，真实姓名随机）
Contact zfbBlackAddFriend(String avatar, String name, {bool stranger = false}) {
  final contact = Contact(
    id: 'zfb_black_u_${DateTime.now().millisecondsSinceEpoch}_${_zfbBlackUidSeq++}',
    name: name,
    avatar: avatar,
    wxId: genRandomWxId(),
    region: '中国大陆',
    realName: zfbBlackRandomRealName(),
    isAdded: !stranger,
  );
  ZfbBlackMsgStore.instance.friends.add(contact);
  ZfbData.runtimeContacts.add(contact);
  AppPersist.instance.saveZfbBlackMsgSoon();
  AppPersist.instance.saveZfbDataSoon();
  return contact;
}

/// 对标 ZfbAddressBookActivity.userChatJump / 消息页 _openDetail：
/// 确保 runtimeContacts、初始化首屏消息（已有记录不重置）、进入聊天详情
Future<void> pushZfbBlackChatDetail(BuildContext context, ZfbBlackSession s) {
  if (!ZfbData.runtimeContacts.any((c) => c.id == s.contact.id)) {
    ZfbData.runtimeContacts.add(s.contact);
  }
  if (!ZfbData.runtimeMessages.containsKey(s.id)) {
    String p2(int v) => v.toString().padLeft(2, '0');
    ZfbData.runtimeMessages[s.id] = [
      ChatMessage(
        id: '${s.id}_time',
        type: MsgType.timeTip,
        text: '${p2(s.updateTime.hour)}:${p2(s.updateTime.minute)}',
      ),
      if (s.stranger)
        ChatMessage(
            id: '${s.id}_sys',
            type: MsgType.system,
            text: kZfbBlackStrangerMsg)
      else
        ChatMessage(
            id: '${s.id}_welcome',
            senderId: s.contact.id,
            text: kZfbBlackWelcome),
    ];
  }
  AppPersist.instance.saveZfbDataSoon();
  return Navigator.of(context).push(AppPageRoute(
    builder: (_) => ZfbChatDetailPage(
      session: ChatSession(
        id: s.id,
        contactId: s.contact.id,
        timeText: zfbBlackListTime(context, s.updateTime),
        lastDigest: s.message,
      ),
    ),
  ));
}

/// k12.wechatListTime：会话列表时间（今天 h:mm/上午下午 / 昨天 / M月d日 / yyyy年M月d日）
String zfbBlackListTime(BuildContext context, DateTime t) {
  final now = DateTime.now();
  final use24 = MediaQuery.of(context).alwaysUse24HourFormat;
  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  if (sameDay(now, t)) {
    if (use24) {
      return '${t.hour}:${t.minute.toString().padLeft(2, '0')}';
    }
    final hm =
        '${t.hour % 12 == 0 ? 12 : t.hour % 12}:${t.minute.toString().padLeft(2, '0')}';
    final h = t.hour;
    if (h >= 0 && h <= 6) return '凌晨 $hm';
    if (h > 6 && h <= 12) return '上午 $hm';
    if (h > 12 && h <= 18) return '下午 $hm';
    return '晚上 $hm';
  }
  final yesterday = now.subtract(const Duration(days: 1));
  if (sameDay(yesterday, t)) return '昨天';
  String p2(int v) => v.toString().padLeft(2, '0');
  if (now.year == t.year) return '${t.month}月${p2(t.day)}日';
  return '${t.year}年${t.month}月${p2(t.day)}日';
}

/// vn2 创建单聊弹窗（dialog_zfb_create_single_member.xml）。
/// [showStrangerSwitch]=false 对标 vn2.isShowNew(0)：通讯录「添加朋友」隐藏
/// 「是否为陌生人」行；[onSave] 对标 vn2.e.saveInfo（确定校验：先头像后昵称）。
Future<void> showZfbBlackCreateSingleDialog(
  BuildContext context, {
  required String head,
  required String name,
  required bool showStrangerSwitch,
  required void Function(String avatar, String name, bool stranger) onSave,
}) async {
  final nameCtrl = TextEditingController(text: name);
  var avatar = head;
  var stranger = true; // SlideButton 默认 checked=true
  await showDialog<void>(
    context: context,
    barrierDismissible: false, // setCancelable(false) + setCanceledOnTouchOutside(false)
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 头像区：img_net marginTop20 / img_icon 80×80 marginTop16 / img_local marginTop20
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _pickAction(
                        RImg.iconWechatCreateSingleNetImage, '自动获取', 9, () {
                      // getNetInfo：随机用户 head + name 一起回填
                      final u =
                          buildRandomUsers(1, idPrefix: 'zfb_black_n').first;
                      setD(() {
                        avatar = u.avatar;
                        nameCtrl.text = u.name;
                      });
                    }),
                  ),
                  const SizedBox(width: 24),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: avatarImage(avatar, width: 80, height: 80),
                  ),
                  const SizedBox(width: 24),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _pickAction(
                        RImg.iconWechatCreateSingleLocalImage, '从相册选择', 10,
                        () async {
                      try {
                        final picked = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 512,
                            maxHeight: 512);
                        if (picked == null) return;
                        setD(() => avatar = picked.path);
                      } catch (_) {}
                    }),
                  ),
                ],
              ),
            ),
            // 昵称行（marginTop100 相对顶部 = 头像底 +4）
            const SizedBox(height: 4),
            Container(
              height: 33,
              margin: const EdgeInsets.symmetric(horizontal: 50),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF707070), width: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 4),
                  const Text('昵称:',
                      style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: TextField(
                        controller: nameCtrl,
                        style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF333333),
                            fontFamily: 'SourceHanSans'),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 是否为陌生人（SlideButton 40×21 默认选中）；isShowNew(0) 时整行 GONE
            if (showStrangerSwitch) ...[
              const SizedBox(height: 9),
              Container(
                height: 33,
                margin: const EdgeInsets.symmetric(horizontal: 50),
                decoration: BoxDecoration(
                  border:
                      Border.all(color: const Color(0xFF707070), width: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    const Expanded(
                      child: Text('是否为陌生人',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Transform.scale(
                      scale: 0.68,
                      child: Switch(
                        value: stranger,
                        onChanged: (v) => setD(() => stranger = v),
                        activeTrackColor: const Color(0xFF283149),
                        inactiveTrackColor: const Color(0xFFDDDDDD),
                        activeColor: Colors.white,
                        inactiveThumbColor: Colors.white,
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 9),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(
                height: 0.33,
                thickness: 0.33,
                indent: 9,
                endIndent: 9,
                color: Color(0xFFEEEEEE)),
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: _vn2Btn('取消', const Color(0xFF888888),
                        () => Navigator.pop(ctx)),
                  ),
                  Container(
                      width: 0.33,
                      height: 32.65,
                      color: const Color(0xFFEEEEEE)),
                  Expanded(
                    child: _vn2Btn('确定', const Color(0xFF333333), () {
                      // vn2.b：先校验头像，再校验昵称
                      if (avatar.isEmpty) {
                        showAppToast(ctx, '请选择头像');
                        return;
                      }
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) {
                        showAppToast(ctx, '请输入昵称');
                        return;
                      }
                      Navigator.pop(ctx);
                      onSave(avatar, name, stranger);
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _pickAction(
    String icon, String label, double fontSize, VoidCallback onTap) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Column(
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Image.asset(icon, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                fontSize: fontSize,
                color: const Color(0xFF666666),
                fontFamily: 'SourceHanSans')),
      ],
    ),
  );
}

Widget _vn2Btn(String text, Color fg, VoidCallback onTap) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      alignment: Alignment.center,
      child: Text(text,
          style: TextStyle(
              fontSize: 11, color: fg, fontFamily: 'SourceHanSans')),
    ),
  );
}

/// 会话（对标 zfb_chatlist 表字段）
class ZfbBlackSession {
  final String id;
  Contact contact; // zfb_member_info 行（聊天详情页可改，同步刷新列表）
  String message; // MESSAGE 列表摘要
  DateTime updateTime; // UPDATE_TIME
  int unread; // UNREAD_NUM
  final bool stranger; // IS_UNFRIEND==1 → 「陌生人」tag
  final bool fontBlue; // IS_FONT_BLUE==1 → 名字 #5B6A91
  bool isTop; // IS_TOP 置顶聊天
  bool isMessageImmunity; // IS_MESSAGE_IMMUNITY 消息免打扰
  bool isEarpiecePlay; // IS_EARPIECE_PLAY 使用听筒播放
  ZfbBlackSession({
    required this.id,
    required this.contact,
    required this.message,
    required this.updateTime,
    this.unread = 0,
    this.stranger = false,
    this.fontBlue = false,
    this.isTop = false,
    this.isMessageImmunity = false,
    this.isEarpiecePlay = false,
  });
}

/// 黑金消息内存仓库（对标 zfb_chatlist / zfb_member_info 两张表）
class ZfbBlackMsgStore {
  ZfbBlackMsgStore._();
  static final ZfbBlackMsgStore instance = ZfbBlackMsgStore._();

  final List<Contact> friends = []; // zfb_member_info（IS_MYSELF=0）
  final List<ZfbBlackSession> sessions = []; // zfb_chatlist（UPDATE_TIME desc）
  int tabUnread = 0; // no1.d.i（原 setReadCount 为空方法，无可见消费点）

  /// IS_TOP 优先，其余 UPDATE_TIME desc
  void sortSessions() => sessions.sort((a, b) {
        if (a.isTop != b.isTop) return a.isTop ? -1 : 1;
        return b.updateTime.compareTo(a.updateTime);
      });

  /// 对标 ZfbAddressBookActivity.userChatJump：按好友查会话，无则插
  /// （chatType=0，无 MESSAGE 摘要，UPDATE_TIME=now）
  ZfbBlackSession openOrCreateSession(Contact c) {
    for (final s in sessions) {
      if (s.contact.id == c.id) return s;
    }
    final s = ZfbBlackSession(
      id: 'zfb_black_s_${DateTime.now().millisecondsSinceEpoch}',
      contact: c,
      message: '',
      updateTime: DateTime.now(),
    );
    sessions.add(s);
    sortSessions();
    AppPersist.instance.saveZfbBlackMsgSoon();
    return s;
  }
}

class _ZfbBlackMessagesPageState extends State<ZfbBlackMessagesPage> {
  static const Color _blue = Color(0xFF1678FD);

  final _store = ZfbBlackMsgStore.instance;

  // ------------------------------------------------------------ 交互

  void _openDetail(ZfbBlackSession s) async {
    // 正常版 OnItemClick：有未读时先清该会话未读并扣减 tab 未读
    if (!widget.black && s.unread > 0) {
      _store.tabUnread = max(0, _store.tabUnread - s.unread);
      s.unread = 0;
    }
    await pushZfbBlackChatDetail(context, s);
    // 返回刷新：聊天详情页可能改了好友资料/置顶/清空内容
    if (!mounted) return;
    _store.sortSessions();
    setState(() {});
    AppPersist.instance.saveZfbBlackMsgSoon();
  }

  void _onItemLong(ZfbBlackSession s) {
    // 黑金 BottomMenuDialog['删除','修改时间']；正常版多「设置未读个数」
    final items = widget.black
        ? const ['删除', '修改时间']
        : const ['删除', '修改时间', '设置未读个数'];
    showWxBottomMenu(context, items: items, onSelected: (i) {
      if (i == 0) {
        _confirmDelete(s);
      } else if (i == 1) {
        // TimeSelectDialog setType(1) title「聊天时间」
        showWxTimeSelect(context,
            title: '聊天时间',
            mode: 'all',
            initial: s.updateTime, onSelected: (dt) {
          setState(() {
            s.updateTime = dt;
            _store.sortSessions();
          });
        });
      } else if (i == 2) {
        _setUnread(s);
      }
    });
  }

  /// 正常版 EditNameDialog「未读个数: 」：写该会话未读并同步 tab 未读
  void _setUnread(ZfbBlackSession s) {
    showWxEditTextDialog(context,
        title: '未读个数',
        hint: '请输入未读个数',
        emptyToast: '文本不能为空',
        keyboardType: TextInputType.number,
        confirmValidator: (t) => int.tryParse(t.trim()) != null)
        .then((v) {
      if (v == null) return;
      final n = int.tryParse(v.trim());
      if (n == null) return;
      setState(() {
        _store.tabUnread = _store.tabUnread - s.unread + n;
        s.unread = n;
      });
    });
  }

  /// 正常版 img_left_second：tab 未读清零 + 所有会话未读清零（updateUnreadNum(0)）
  void _clearAllUnread() {
    setState(() {
      _store.tabUnread = 0;
      for (final s in _store.sessions) {
        s.unread = 0;
      }
    });
  }

  /// NormalDialog「确认删除该条聊天信息吗？」取消 / 删除（dialog_normal.xml）
  void _confirmDelete(ZfbBlackSession s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(15, 29, 15, 0),
              child: Text('确认删除该条聊天信息吗？',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF00161F),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(
              height: 76,
              margin: const EdgeInsets.only(top: 20),
              padding: const EdgeInsets.only(left: 18, right: 18, bottom: 22),
              child: Row(
                children: [
                  Expanded(
                    child: _normalBtn('取消', const Color(0xFF7B7B7B),
                        () => Navigator.pop(ctx)),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _normalBtn('删除', const Color(0xFFEB4839), () {
                      Navigator.pop(ctx);
                      setState(() {
                        _store.sessions.removeWhere((e) => e.id == s.id);
                        ZfbData.runtimeMessages.remove(s.id);
                      });
                      AppPersist.instance.saveZfbBlackMsgSoon();
                      AppPersist.instance.saveZfbDataSoon();
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _normalBtn(String text, Color fg, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 16, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ------------------------------------------------------------ 操作弹窗（dialog_zfb_chat_list_operations.xml / tn2）

  void _showOperations() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFF707070), width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const Text('选择操作',
                  style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFFAAAAAA),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 26),
              _opRow(ctx, RImg.iconWechatDialog1, '创建单聊',
                  const Color(0xFF000000), () => _onOp(ctx, 0)),
              _opRow(ctx, RImg.iconWechatDialog2, '批量创建单聊',
                  const Color(0xFF000000), () => _onOp(ctx, 1)),
              _opRow(ctx, RImg.iconWechatDialog7, '红点数设置',
                  const Color(0xFF000000), () => _onOp(ctx, 2)),
              _opRow(ctx, RImg.iconWechatDialog9, '清空聊天列表',
                  const Color(0xFFFF4343), () => _onOp(ctx, 3)),
              _opRow(ctx, RImg.iconWechatDialog9, '清空好友列表',
                  const Color(0xFFFF4343), () => _onOp(ctx, 4)),
              _opRow(ctx, RImg.iconWechatDialog10, '退出小支',
                  const Color(0xFF000000), () => _onOp(ctx, 5)),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opRow(BuildContext ctx, String icon, String text, Color fg,
      VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        color: Colors.white,
        child: Row(
          children: [
            const SizedBox(width: 20),
            Image.asset(icon, width: 30, height: 30, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Text(text,
                style: TextStyle(
                    fontSize: 11, color: fg, fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  void _onOp(BuildContext ctx, int i) {
    Navigator.pop(ctx);
    switch (i) {
      case 0: // 创建单聊：先取随机用户，再弹 vn2
        final u = buildRandomUsers(1, idPrefix: 'zfb_black_r').first;
        showZfbBlackCreateSingleDialog(context,
            head: u.avatar, name: u.name, showStrangerSwitch: true,
            onSave: _saveSingle);
        break;
      case 1: // 批量创建单聊
        showWxEditTextDialog(context,
            title: '批量创建单聊',
            hint: '请输入单聊个数',
            appendColon: false,
            emptyToast: '文本不能为空',
            keyboardType: TextInputType.number,
            confirmValidator: (t) => int.tryParse(t.trim()) != null)
            .then((v) {
          if (v == null) return;
          final n = int.tryParse(v.trim());
          if (n == null || n <= 0) return;
          _batchCreate(n);
        });
        break;
      case 2: // 红点数设置（黑金仅写 no1.d.i；正常版额外随机分配到各会话）
        showWxEditTextDialog(context,
            title: '设置消息未读个数',
            hint: '请输入消息未读个数',
            appendColon: false,
            emptyToast: '文本不能为空',
            keyboardType: TextInputType.number,
            confirmValidator: (t) => int.tryParse(t.trim()) != null)
            .then((v) {
          if (v == null) return;
          final n = int.tryParse(v.trim()) ?? 0;
          setState(() {
            _store.tabUnread = n;
            if (!widget.black) _distributeUnread(n);
          });
        });
        break;
      case 3: // 清空聊天列表
        setState(() => _store.sessions.clear());
        break;
      case 4: // 清空好友列表（连带清空聊天列表）
        setState(() {
          _store.friends.clear();
          _store.sessions.clear();
          ZfbData.runtimeContacts.clear();
          ZfbData.runtimeMessages.clear();
          AppPersist.instance.saveZfbDataSoon();
          AppPersist.instance.saveZfbBlackMsgSoon();
        });
        break;
      case 5: // 退出小支（finish）
        Navigator.of(context).pop();
        break;
    }
  }

  /// 批量创建单聊（saveMembers：非陌生人，直接入库不弹窗）
  void _batchCreate(int n) {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final users = buildRandomUsers(n, idPrefix: 'zfb_black_b_$ts');
    setState(() {
      for (final u in users) {
        final contact = zfbBlackAddFriend(u.avatar, u.name);
        final sid = 'zfb_black_s_${ts}_${_store.sessions.length}';
        _store.sessions.add(ZfbBlackSession(
          id: sid,
          contact: contact,
          message: kZfbBlackWelcome,
          updateTime: DateTime.now(),
        ));
      }
      _store.sortSessions();
    });
    AppPersist.instance.saveZfbBlackMsgSoon();
    AppPersist.instance.saveZfbDataSoon();
  }

  /// vn2.saveInfo：插好友 + 插会话（陌生人/已验证两种文案）
  void _saveSingle(String avatar, String name, bool stranger) {
    final contact = zfbBlackAddFriend(avatar, name, stranger: stranger);
    final sid = 'zfb_black_s_${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      _store.sessions.add(ZfbBlackSession(
        id: sid,
        contact: contact,
        message: stranger ? kZfbBlackStrangerMsg : kZfbBlackWelcome,
        updateTime: DateTime.now(),
        stranger: stranger,
      ));
      _store.sortSessions();
    });
    AppPersist.instance.saveZfbBlackMsgSoon();
    AppPersist.instance.saveZfbDataSoon();
  }

  /// 正常版 updateChatUnreadNum：把未读总数随机分配到各会话
  /// （UPDATE_TIME desc 顺序，末位会话得剩余全部；n=0 全清零）
  void _distributeUnread(int n) {
    final list = List<ZfbBlackSession>.from(_store.sessions)
      ..sort((a, b) => b.updateTime.compareTo(a.updateTime));
    if (list.isEmpty) return;
    final rng = Random();
    var rest = n;
    for (var i = 0; i < list.length; i++) {
      if (n == 0) {
        list[i].unread = 0;
      } else if (rest > 0) {
        if (i < list.length - 1) {
          final v = rng.nextInt(rest + 1);
          list[i].unread = v;
          rest -= v;
        } else {
          list[i].unread = rest;
        }
      } else {
        list[i].unread = 0;
      }
    }
    AppPersist.instance.saveZfbBlackMsgSoon();
  }


  // ------------------------------------------------------------ 布局（zfb_fm_zfb_main_3_black.xml）

  @override
  Widget build(BuildContext context) =>
      widget.black ? _buildBlack() : _buildNormal();

  Widget _buildBlack() {
    return Column(
      children: [
        // iv_top 80dp（延伸状态栏下）+ status_bar + cl_title 50dp
        SizedBox(
          height: 80,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              Image.asset(RImg.iconAlipayBlackMessageTop1Bg, fit: BoxFit.fill),
              Positioned(
                left: 0,
                right: 0,
                top: MediaQuery.paddingOf(context).top,
                child: _titleBar(),
              ),
            ],
          ),
        ),
        // NestedScrollView（marginBottom 50，fillViewport，蓝底）
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 50),
            child: Container(
              color: _blue,
              child: LayoutBuilder(
                builder: (ctx, cons) => SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(minHeight: cons.maxHeight),
                    child: Stack(
                      children: [
                        // top2_bg 按原始比例 158（图内含「兴趣社区/全部」圆圈与文字，禁止纵向拉伸）
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          child: Image.asset(
                              RImg.iconAlipayBlackMessageTop2Bg,
                              width: double.infinity,
                              height: 158,
                              fit: BoxFit.fill),
                        ),
                        // 白卡上移压在蓝色背景上，使「全部会话」行位于灰底之上；
                        // 灰底从原图渐变结束处开始（局部132 = 卡顶86+46）
                        Padding(
                          padding: const EdgeInsets.only(top: 86),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight:
                                    (cons.maxHeight - 86).clamp(0.0, double.infinity)),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 46,
                                  bottom: 0,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF3F4F5),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _msgTopBar(),
                                        _serviceRow(),
                                        for (final s in _store.sessions)
                                          _chatItem(s),
                                      ],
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
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ 布局（zfb_fm_zfb_main_3.xml 正常版）

  Widget _buildNormal() {
    return Column(
      children: [
        const StatusBarSpacer(color: _blue), // status_bar setBackColor #1678FD
        _titleBarNormal(),
        // NestedScrollView（marginBottom 50，fillViewport，蓝底）
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 50),
            child: Container(
              color: _blue,
              child: LayoutBuilder(
                builder: (ctx, cons) => SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: cons.maxHeight),
                    child: Column(
                      children: [
                        _searchBarNormal(),
                        // radius_f5f5f5_16_top 灰圆角区（直接接搜索栏下）
                        Container(
                          width: double.infinity,
                          constraints: BoxConstraints(
                              minHeight: cons.maxHeight - 58),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(16)),
                          ),
                          // radius_white_16 白卡 margin8
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              margin: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _serviceRow(),
                                  for (final s in _store.sessions)
                                    _chatItem(s),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// cl_title 50dp 蓝底：tv_left「消息(n)」+ img_left_second 清未读
  /// + img_center 地址簿 + img_right 操作弹窗
  Widget _titleBarNormal() {
    final n = _store.tabUnread;
    final title = n <= 0 ? '消息' : (n > 99 ? '消息(99)' : '消息($n)');
    return Container(
      height: 50,
      color: _blue,
      child: Stack(
        children: [
          // tv_left wrap_content marginStart15 + img_left_second 35×35 padding6 marginLeft4
          Positioned(
            left: 15,
            top: 0,
            bottom: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _clearAllUnread,
                  child: Container(
                    width: 35,
                    height: 35,
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.all(6),
                    child: Image.asset(RImg.iconAlipayFriendClear2,
                        fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
          // img_center 35×50 paddingStart13 marginEnd50 → 地址簿
          Positioned(
            right: 50,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Navigator.of(context).push(AppPageRoute(
                        builder: (_) => const ZfbAddressBookPage()))
                    .then((_) {
                  if (mounted) setState(() {});
                });
              },
              child: SizedBox(
                width: 35,
                height: 50,
                child: Padding(
                  padding: const EdgeInsets.only(left: 13),
                  child: Image.asset(RImg.iconAlipayFriendFrends,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          // img_right 50×50 padding15 贴右 → 操作弹窗
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showOperations,
              child: Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(15),
                child: Image.asset(RImg.iconAlipayFriendAdd,
                    fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 58dp 蓝底搜索栏（bg_wechat_chat_rect_6_ffffff 36dp margin12，无点击）
  Widget _searchBarNormal() {
    return Container(
      height: 58,
      color: _blue,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Center(
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Image.asset(RImg.iconSearchAli,
                  width: 13, height: 13, fit: BoxFit.contain),
              const SizedBox(width: 9),
              const Expanded(
                child: Text('搜索你的好友、最近转账联系人等',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF979995),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// cl_title 50dp：三个隐藏点击区（无 src，仅响应点击）
  Widget _titleBar() {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          // tv_left 50×50 marginStart15（空文本，无点击）
          const Positioned(left: 15, top: 0, bottom: 0, child: SizedBox(width: 50)),
          // img_left_second 35×35 padding6 marginLeft4 → 清未读
          Positioned(
            left: 69,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _store.tabUnread = 0, // setReadCount 空方法
              child: const SizedBox(width: 35, height: 35),
            ),
          ),
          // img_center 35×50 marginEnd50 → 地址簿
          Positioned(
            right: 50,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                Navigator.of(context).push(AppPageRoute(
                        builder: (_) => const ZfbAddressBookPage()))
                    .then((_) {
                  if (mounted) setState(() {}); // 地址簿内建会话/删好友后刷新列表
                });
              },
              child: const SizedBox(width: 35, height: 50),
            ),
          ),
          // img_right 50×50 padding15 → 操作弹窗
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showOperations,
              child: const SizedBox(width: 50, height: 50),
            ),
          ),
        ],
      ),
    );
  }

  /// 白色卡片顶行：全部会话 + @ 红包 ¥ 🎁 四个图标（对标原IPA截图抠图 PNG）
  Widget _msgTopBar() {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Text('全部会话',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans',
                  fontWeight: FontWeight.w500)),
          const Spacer(),
          _topIconPng(RImg.iconAlipayMsgMention),
          const SizedBox(width: 19),
          _topIconPng(RImg.iconAlipayMsgAddFriend),
          const SizedBox(width: 19),
          _topIconPng(RImg.iconAlipayMsgMoney),
          const SizedBox(width: 19),
          _topIconPng(RImg.iconAlipayMsgGift),
          const SizedBox(width: 17),
        ],
      ),
    );
  }

  Widget _topIconPng(String asset) => Image.asset(
        asset,
        width: 15,
        height: 15,
        fit: BoxFit.contain,
      );

  /// cl_top 72dp 服务提醒
  Widget _serviceRow() {
    return SizedBox(
      height: 72,
      child: Stack(
        children: [
          // v_top_line 1dp #F5F5F5 marginLeft77
          const Positioned(
              left: 77,
              right: 0,
              top: 0,
              child: SizedBox(
                  height: 1,
                  child: ColoredBox(color: Color(0xFFF5F5F5)))),
          Positioned(
            left: 14,
            top: 13,
            child: Image.asset(RImg.iconMessageAliTopRound,
                width: 46, height: 46, fit: BoxFit.cover),
          ),
          const Positioned(
            left: 72,
            top: 15,
            child: Text('服务提醒',
                style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          const Positioned(
            left: 72,
            bottom: 12,
            child: Text('你有新的绿色能量代收取',
                style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  /// item_zfb_chat_list.xml 72dp
  Widget _chatItem(ZfbBlackSession s) {
    final nameColor =
        s.fontBlue ? const Color(0xFF5B6A91) : const Color(0xFF000000);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDetail(s),
      onLongPress: () => _onItemLong(s),
      child: SizedBox(
        height: 72,
        child: Stack(
          children: [
            // img_icon 46×46 marginLeft12（circleCrop）
            Positioned(
              left: 12,
              top: 13,
              child: ClipOval(
                child: avatarImage(s.contact.avatar, width: 46, height: 46),
              ),
            ),
            // tv_name marginLeft12 marginTop14 + tv_stranger marginLeft8
            Positioned(
              left: 70,
              top: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(s.contact.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 16,
                            color: nameColor,
                            fontFamily: 'SourceHanSans')),
                  ),
                  if (s.stranger)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFF4181AF), width: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Text('陌生人',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF0A90F1),
                              fontFamily: 'SourceHanSans')),
                    ),
                ],
              ),
            ),
            // tv_content marginStart12 marginEnd20 marginBottom12 单行
            Positioned(
              left: 70,
              right: 58,
              bottom: 12,
              child: _digestText(s.message),
            ),
            // tv_time 12sp #999 marginTop16 marginRight20
            Positioned(
              right: 20,
              top: 16,
              child: Text(zfbBlackListTime(context, s.updateTime),
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
            ),
            // ll_num（未读角标：≥10 → 9+；1-9 → 数字圆点）
            if (s.unread > 0)
              Positioned(
                right: 20,
                bottom: 14,
                child: s.unread >= 10
                    ? Container(
                        width: 18,
                        height: 14,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFE421C),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Text('9+',
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      )
                    : Container(
                        width: 14,
                        height: 14,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF411B),
                          shape: BoxShape.circle,
                        ),
                        child: Text('${s.unread}',
                            style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  /// 摘要：「[转账]请收款」→ [转账] 红 #D94C49 前缀
  Widget _digestText(String msg) {
    if (msg == '[转账]请收款') {
      return const Text.rich(
        TextSpan(children: [
          TextSpan(
              text: '[转账]',
              style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFFD94C49),
                  fontFamily: 'SourceHanSans')),
          TextSpan(
              text: '请收款',
              style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF999999),
                  fontFamily: 'SourceHanSans')),
        ]),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Text(msg,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF999999),
            fontFamily: 'SourceHanSans'));
  }
}

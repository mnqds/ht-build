import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/app_persist.dart';
import '../../../data/zfb_bill_store.dart';
import '../../../data/zfb_data.dart';
import '../../../models/chat.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../../widgets/common/wx_dialogs.dart';
import '../../../widgets/common/wx_edit_dialog.dart';
import '../../wechat/wx_create_dialogs.dart';
import '../zfb_address_book_page.dart';
import '../zfb_chat_detail_page.dart';
import '../zfb_black_service_msg_page.dart';
import '../zfb_chat_red_packet_create_page.dart';
import '../zfb_create_trans_money_1_page.dart';
import '../../../res/app_transitions.dart';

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
      black: true,
      session: ChatSession(
        id: s.id,
        contactId: s.contact.id,
        timeText: zfbBlackListTime(context, s.updateTime),
        lastDigest: s.message,
      ),
    ),
  ));
}

/// 推荐/资料对象的展示名：备注优先
String zfbBlackRecName(ZfbBlackRecommend r) {
  final m = r.remark?.trim() ?? '';
  return m.isEmpty ? r.name : m;
}

bool _isZfbSystemContact(Contact c) =>
    c.id == 'zfb_black_box' ||
    c.id == 'zfb_black_follow' ||
    c.id == 'zfb_black_life' ||
    c.id == 'zfb_black_ent';

/// 按 id / 名字在所有数据源里定位联系人
Contact? zfbBlackFindContact(ZfbBlackRecommend r) {
  final st = ZfbBlackMsgStore.instance;
  final names = <String>{r.name, zfbBlackRecName(r)};
  if (r.contactId != null) {
    for (final f in st.friends) {
      if (f.id == r.contactId) return f;
    }
    for (final s in st.sessions) {
      if (s.contact.id == r.contactId) return s.contact;
    }
    for (final c in ZfbData.runtimeContacts) {
      if (c.id == r.contactId) return c;
    }
  }
  for (final f in st.friends) {
    if (names.contains(f.name) || names.contains(f.displayName)) return f;
  }
  for (final s in st.sessions) {
    if (_isZfbSystemContact(s.contact)) continue;
    if (names.contains(s.contact.name) ||
        names.contains(s.contact.displayName)) {
      return s.contact;
    }
  }
  for (final c in ZfbData.runtimeContacts) {
    if (names.contains(c.name) || names.contains(c.displayName)) return c;
  }
  return null;
}

/// 把资料页/列表里的改名、备注、头像同步到会话列表、聊天页、通讯录与推荐列表
void zfbBlackSyncProfileEdit(
  ZfbBlackRecommend r, {
  required Set<String> oldNames,
  String? newName,
  String? newRemark,
  bool clearRemark = false,
  String? newAvatar,
}) {
  final st = ZfbBlackMsgStore.instance;
  final ids = <String>{};
  if (r.contactId != null) ids.add(r.contactId!);
  final targetNames = <String>{
    ...oldNames,
    r.name,
    zfbBlackRecName(r),
    if (newName != null) newName,
  };
  bool match(Contact c) {
    if (ids.contains(c.id)) return true;
    if (_isZfbSystemContact(c)) return false;
    if (c.id.startsWith('zfb_black_rec_')) return false;
    return targetNames.contains(c.name) || targetNames.contains(c.displayName);
  }

  Contact patch(Contact c) {
    if (!match(c)) return c;
    ids.add(c.id);
    final remarkTrim = newRemark?.trim();
    final shouldClear =
        clearRemark || (remarkTrim != null && remarkTrim.isEmpty);
    return c.copyWith(
      name: newName ?? c.name,
      avatar: newAvatar ?? c.avatar,
      nickName: (remarkTrim != null && remarkTrim.isNotEmpty)
          ? remarkTrim
          : null,
      clearNickName: shouldClear,
    );
  }

  for (var i = 0; i < st.friends.length; i++) {
    st.friends[i] = patch(st.friends[i]);
  }
  for (var i = 0; i < st.sessions.length; i++) {
    final s = st.sessions[i];
    final p = patch(s.contact);
    if (!identical(p, s.contact)) s.contact = p;
  }
  for (var i = 0; i < ZfbData.runtimeContacts.length; i++) {
    ZfbData.runtimeContacts[i] = patch(ZfbData.runtimeContacts[i]);
  }
  for (final o in st.recommends) {
    if (identical(o, r)) continue;
    final hit = (o.contactId != null && ids.contains(o.contactId)) ||
        targetNames.contains(o.name) ||
        targetNames.contains(zfbBlackRecName(o));
    if (!hit) continue;
    if (newName != null) o.name = newName;
    if (newAvatar != null) o.avatar = newAvatar;
    if (clearRemark) {
      o.remark = null;
    } else if (newRemark != null) {
      final t = newRemark.trim();
      o.remark = t.isEmpty ? null : t;
    }
    if (o.contactId == null && ids.isNotEmpty) o.contactId = ids.first;
  }
  if (r.contactId == null && ids.isNotEmpty) r.contactId = ids.first;
  AppPersist.instance.saveZfbBlackMsgSoon();
  AppPersist.instance.saveZfbDataSoon();
}

/// 编辑好友备注（同步到所有页面）
Future<bool> zfbBlackEditFriendRemark(
    BuildContext context, ZfbBlackRecommend r) async {
  final v = await _blackRemarkDialog(context, zfbBlackRecName(r));
  if (v == null || !context.mounted) return false;
  final trimmed = v.trim();
  final oldNames = <String>{r.name, zfbBlackRecName(r)};
  r.remark = trimmed.isEmpty ? null : trimmed;
  zfbBlackSyncProfileEdit(
    r,
    oldNames: oldNames,
    newRemark: trimmed,
    clearRemark: trimmed.isEmpty,
  );
  showAppToast(context, '已保存');
  return true;
}

/// 会话菜单/资料页改名：同步写回好友、运行时联系人、会话引用与推荐条目
void zfbBlackSyncContactRename(Contact base, String newName) {
  final st = ZfbBlackMsgStore.instance;
  final oldNames = <String>{base.name, base.displayName};
  Contact patch(Contact c) =>
      c.id == base.id ? c.copyWith(name: newName) : c;
  for (var i = 0; i < st.friends.length; i++) {
    st.friends[i] = patch(st.friends[i]);
  }
  for (var i = 0; i < st.sessions.length; i++) {
    final s = st.sessions[i];
    final p = patch(s.contact);
    if (!identical(p, s.contact)) s.contact = p;
  }
  for (var i = 0; i < ZfbData.runtimeContacts.length; i++) {
    ZfbData.runtimeContacts[i] = patch(ZfbData.runtimeContacts[i]);
  }
  for (final r in st.recommends) {
    if (r.contactId == base.id ||
        oldNames.contains(r.name) ||
        oldNames.contains(zfbBlackRecName(r))) {
      r.name = newName;
      r.contactId ??= base.id;
    }
  }
  AppPersist.instance.saveZfbBlackMsgSoon();
  AppPersist.instance.saveZfbDataSoon();
}

/// 聊天页「查看好友资料」→ 好友资料页
Future<void> pushZfbBlackFriendProfile(BuildContext context, Contact c,
    {bool certified = true}) {
  // 复用「可能认识的人」里同名条目，保留性别/认证/开关等状态
  ZfbBlackRecommend? rec;
  for (final it in ZfbBlackMsgStore.instance.recommends) {
    if (it.contactId == c.id ||
        it.name == c.name ||
        zfbBlackRecName(it) == c.displayName) {
      rec = it;
      break;
    }
  }
  final recommend = rec ??
      ZfbBlackRecommend(
        name: c.name,
        remark: c.nickName,
        contactId: c.id,
        avatar: c.avatar,
        certified: certified,
        sex: c.sex,
      );
  recommend.contactId ??= c.id;
  return Navigator.of(context).push(AppPageRoute(
    builder: (_) => _ZfbBlackProfilePage(recommend: recommend),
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
  await showAppDialog<void>(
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
  bool hasChevron; // 右侧「>」（消息盒子）
  bool twoLine; // 摘要两行显示
  bool showTime; // 是否显示时间
  String? timeText; // 修改显示时间后的自定义文本（null=按 updateTime 计算）
  bool dotOnly; // 未读只显示红点不显示数字
  String line2Tag; // 第二行前缀（默认「[需关注]」，蓝字）
  String line2Text; // 第二行正文
  bool hideLine2; // 隐藏需关注这一行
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
    this.hasChevron = false,
    this.twoLine = false,
    this.showTime = true,
    this.timeText,
    this.dotOnly = false,
    this.line2Tag = '[需关注]',
    this.line2Text = '',
    this.hideLine2 = false,
  });
}

/// 「可能认识的人」行（对标原版推荐好友列表：名字/头像/说明/认证标签/加好友）
class ZfbBlackRecommend {
  String name;
  String? remark; // 好友备注（空则显示 name）
  String? contactId; // 关联的 Contact.id（用于备注/改名同步）
  String avatar;
  String alipayAccount; // 支付宝账号（原版资料页展示完整手机号）
  String desc; // 说明文字（默认「最近收过款」）
  bool certified; // 是否显示认证标签
  String certText; // 认证标签文字（默认「已认证」）
  int sex; // 0=男 1=女（标签前的性别图标）
  String applied; // 加好友按钮状态：'' / '已申请'
  // 资料设置（原版「···」页开关，仅本地状态）
  bool showAddFriend;
  bool starred;
  bool hideRealName;
  bool hideMyMoments;
  bool hideHerMoments;
  bool blocked;
  // 「更多资料」页展示字段
  String realName;
  String region;
  String signature;
  ZfbBlackRecommend({
    required this.name,
    this.remark,
    this.contactId,
    required this.avatar,
    this.alipayAccount = '18888888888',
    this.desc = '最近收过款',
    this.certified = true,
    this.certText = '已认证',
    this.sex = 0,
    this.applied = '',
    this.showAddFriend = false,
    this.starred = false,
    this.hideRealName = false,
    this.hideMyMoments = false,
    this.hideHerMoments = false,
    this.blocked = false,
    this.realName = '赵小思',
    this.region = '广东 深圳',
    this.signature = '热爱生活~',
  });
}

/// 黑金消息内存仓库（对标 zfb_chatlist / zfb_member_info 两张表）
class ZfbBlackMsgStore {
  ZfbBlackMsgStore._();
  static final ZfbBlackMsgStore instance = ZfbBlackMsgStore._();

  final List<Contact> friends = []; // zfb_member_info（IS_MYSELF=0）
  final List<ZfbBlackSession> sessions = []; // zfb_chatlist（UPDATE_TIME desc）
  int tabUnread = 0; // no1.d.i（原 setReadCount 为空方法，无可见消费点）

  /// 可能认识的人（原版默认两条：示例好友2 / 示例好友1）
  final List<ZfbBlackRecommend> recommends = [];

  /// 设置面板状态（重启后保持）
  bool hideTopEntry = false; // 隐藏顶部快捷入口
  bool hidePossible = false; // 隐藏可能认识的人
  bool hideFollow = false; // 隐藏关注动态
  bool hideLife = false; // 隐藏生活号
  int vipLevel = 3; // 修改财富黑卡等级（当前等级: V3）
  String entryLeftName = '理财盘助手'; // 修改快捷入口名称
  String entryRightName = '全部';

  /// 首次启动写入原版默认数据（有持久化数据时不再写入）
  bool seeded = false;

  void seedIfNeeded() {
    if (seeded) return;
    seeded = true;
    if (sessions.isNotEmpty || recommends.isNotEmpty) return;
    final now = DateTime.now();

    Contact mk(String id, String name, String avatar) => Contact(
          id: id,
          name: name,
          avatar: avatar,
          wxId: 'zfb_$id',
          region: '中国大陆',
          realName: '示例',
        );

    // 1 消息盒子（两行摘要 + 右侧箭头）
    sessions.add(ZfbBlackSession(
      id: 'zfb_black_box',
      contact: mk('zfb_black_box', '通知消息', 'assets/img/zfb_msg_box_avatar.png'),
      message: '支付宝商家服务 | 今日第1笔收入，共计¥200.00',
      updateTime: now.subtract(const Duration(minutes: 5)),
      hasChevron: true,
      twoLine: true,
      line2Tag: '[需关注]',
      line2Text: '你的红包待使用',
      timeText: '周五',
      showTime: true,
    ));
    // 2 关注动态
    sessions.add(ZfbBlackSession(
      id: 'zfb_black_follow',
      contact: mk('zfb_black_follow', '关注动态', 'assets/img/zfb_msg_follow.png'),
      message: '支付宝市民中心：你关注的生活号有新动态',
      updateTime: now.subtract(const Duration(minutes: 10)),
      showTime: false,
      dotOnly: true, // 只显示红点，不显示数字
    ));
    // 3 生活号
    sessions.add(ZfbBlackSession(
      id: 'zfb_black_life',
      contact: mk('zfb_black_life', '生活号', 'assets/img/zfb_msg_life.png'),
      message: '申卡邀请通知',
      updateTime: now.subtract(const Duration(hours: 1)),
      showTime: false,
    ));
    // 4 示例好友1（未读 1）
    sessions.add(ZfbBlackSession(
      id: 'zfb_black_f1',
      contact: mk('zfb_black_f1', '示例好友1', 'assets/img/zfb_msg_av_friend.png'),
      message: '好的~',
      updateTime: now.subtract(const Duration(hours: 2)),
      unread: 1,
      timeText: '周五',
      showTime: true,
    ));
    // 5 娱乐神器（未读 1）
    sessions.add(ZfbBlackSession(
      id: 'zfb_black_ent',
      contact: mk('zfb_black_ent', '娱乐神器', 'assets/img/zfb_msg_av_ent.png'),
      message: '支持发文字、语音、图片、红包等10多种消息类型，快快体验吧~',
      updateTime: now.subtract(const Duration(hours: 3)),
      unread: 1,
      timeText: '周五',
      showTime: true,
    ));
    tabUnread = 2;
    recommends.add(ZfbBlackRecommend(
      name: '示例好友2',
      avatar: 'assets/img/zfb_msg_av_rec1.png',
      certified: false,
      sex: 0,
    ));
    recommends.add(ZfbBlackRecommend(
      name: '示例好友1',
      avatar: 'assets/img/zfb_msg_av_rec2.png',
      sex: 1,
    ));
    sortSessions();
  }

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
    // 原版：消息盒子 → 服务消息 / 支付消息聚合页
    if (s.id == 'zfb_black_box') {
      await Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbBlackServiceMsgPage()));
      return;
    }
    // 原版：关注动态 / 生活号 为伪会话，单击弹出编辑菜单
    if (s.id == 'zfb_black_follow' || s.id == 'zfb_black_life') {
      await _showSessionEdit(s);
      return;
    }
    // 原版：进入会话即清该会话未读并扣减总未读（黑金版同样清零，标题变「消息」）
    if (s.unread > 0) {
      _store.tabUnread = max(0, _store.tabUnread - s.unread);
      s.unread = 0;
      AppPersist.instance.saveZfbBlackMsgSoon();
    }
    await pushZfbBlackChatDetail(context, s);
    // 返回刷新：聊天详情页可能改了好友资料/置顶/清空内容
    if (!mounted) return;
    _store.sortSessions();
    setState(() {});
    AppPersist.instance.saveZfbBlackMsgSoon();
  }

  void _onItemLong(ZfbBlackSession s) {
    if (widget.black) {
      _showChatMenu(s);
      return;
    }
    // 正常版 BottomMenuDialog['删除','修改时间','设置未读个数']
    const items = ['删除', '修改时间', '设置未读个数'];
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
    showZfbEditDialog(context,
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
    showAppDialog<void>(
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
                fontSize: 17, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ------------------------------------------------------------ 原版底部菜单 / 编辑弹窗

  static const Color _sheetBg = Color(0xFFF7F7F7);
  static const Color _txt = Color(0xFF333333);
  static const Color _red = Color(0xFFFF3B30);

  /// 底部菜单（原版 BottomMenuDialog）：灰色标题条 + 白色条目 + 取消
  Future<int?> _blackSheet({
    String? title,
    required List<String> items,
    Map<int, String> subs = const {},
    Set<int> red = const {},
    Set<int> blue = const {},
    Map<int, String> blueTail = const {},
  }) {
    return showGeneralDialog<int>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'sheet',
      barrierColor: Colors.black.withOpacity(0.32),
      transitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (ctx, _, __) => _BlackScale(
        child: Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(ctx),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(
                  width: double.infinity,
                decoration: const BoxDecoration(
                  color: _sheetBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (title != null)
                      Container(
                        height: 44,
                        alignment: Alignment.center,
                        child: Text(title,
                            style: const TextStyle(
                                fontSize: 18,
                                color: Color(0xFF7A7A7A),
                                fontFamily: 'SourceHanSans')),
                      ),
                    for (var i = 0; i < items.length; i++) ...[
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx, i),
                        child: Container(
                          height: 57.9,
                          alignment: Alignment.center,
                          color: Colors.white,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (blueTail[i] != null)
                                Text.rich(TextSpan(children: [
                                  TextSpan(
                                      text: items[i].replaceAll(
                                          blueTail[i]!, ''),
                                      style: const TextStyle(
                                          fontSize: 21.4,
                                          color: _txt,
                                          fontFamily: 'SourceHanSans')),
                                  TextSpan(
                                      text: blueTail[i]!,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF1677FF),
                                          fontFamily: 'SourceHanSans')),
                                ]))
                              else
                                Text(items[i],
                                    style: TextStyle(
                                        fontSize: 21.4,
                                        color: red.contains(i)
                                            ? _red
                                            : (blue.contains(i)
                                                ? const Color(0xFF1677FF)
                                                : _txt),
                                        fontFamily: 'SourceHanSans')),
                              if (subs[i] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(subs[i]!,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFFB4B4B4),
                                          fontFamily: 'SourceHanSans')),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        height: 57.9,
                        alignment: Alignment.center,
                        color: Colors.white,
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 21.4,
                                color: _txt,
                                fontFamily: 'SourceHanSans')),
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
    );
  }

  /// 居中编辑弹窗（原版 EditNameDialog：标题 + 输入框 + 取消/确认）
  Future<String?> _blackEdit({
    required String title,
    String value = '',
    bool number = false,
  }) {
    final ctrl = TextEditingController(text: value);
    return showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'edit',
      barrierColor: Colors.black.withOpacity(0.32),
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (ctx, _, __) => _BlackScale(
        child: Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(ctx),
            child: Center(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  width: 334,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
                        child: Text(title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 16,
                                color: _txt,
                                fontFamily: 'SourceHanSans')),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 34, 18, 37),
                        child: Container(
                          height: 51,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: TextField(
                            controller: ctrl,
                            autofocus: true,
                            keyboardType: number
                                ? TextInputType.number
                                : TextInputType.text,
                            style: const TextStyle(
                                fontSize: 17,
                                color: _txt,
                                fontFamily: 'SourceHanSans'),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                          height: 0.5,
                          child: ColoredBox(color: Color(0xFFEDEDED))),
                      SizedBox(
                        height: 49,
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.pop(ctx),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: const Text('取消',
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: _txt,
                                          fontFamily: 'SourceHanSans')),
                                ),
                              ),
                            ),
                            const SizedBox(
                                width: 0.5,
                                child: ColoredBox(color: Color(0xFFEDEDED))),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.pop(ctx, ctrl.text),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: const Text('确认',
                                      style: TextStyle(
                                          fontSize: 16,
                                          color: Color(0xFF1677FF),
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 保存提示（原版保存后屏幕中央「已保存」）
  void _saved() {
    setState(() {});
    AppPersist.instance.saveZfbBlackMsgSoon();
    showAppToast(context, '已保存');
  }

  /// 伪会话（消息盒子 / 关注动态 / 生活号）编辑菜单（原版 5 项）
  Future<void> _showSessionEdit(ZfbBlackSession s) async {
    final showDot = s.dotOnly && s.unread == 0;
    final items = <String>[
      '修改名称',
      '修改消息摘要',
      '修改显示时间',
      if (showDot) '去掉红点',
      '不显示该会话',
    ];
    final hideIdx = items.length - 1;
    final i = await _blackSheet(
      title: s.contact.displayName,
      items: items,
      subs: {hideIdx: '可在“消息”标题菜单里重新显示'},
    );
    if (i == null || !mounted) return;
    switch (i) {
      case 0:
        final v =
            await _blackEdit(title: '修改名称', value: s.contact.displayName);
        if (v == null) return;
        final nv = v.trim().isEmpty ? s.contact.name : v.trim();
        setState(() {
          s.contact = s.contact.copyWith(name: nv);
          zfbBlackSyncContactRename(s.contact, nv);
        });
        _saved();
        break;
      case 1:
        final v = await _blackEdit(title: '修改消息摘要', value: s.message);
        if (v == null) return;
        setState(() => s.message = v);
        _saved();
        break;
      case 2:
        final v = await _blackEdit(
            title: '修改显示时间',
            value: s.timeText ?? zfbBlackListTime(context, s.updateTime));
        if (v == null) return;
        setState(() {
          s.timeText = v.trim();
          s.showTime = true;
        });
        _saved();
        break;
      default:
        if (showDot && i == 3) {
          setState(() => s.dotOnly = false);
          _saved();
        } else {
          setState(() {
            if (s.id == 'zfb_black_follow') {
              _store.hideFollow = true;
            } else if (s.id == 'zfb_black_life') {
              _store.hideLife = true;
            } else {
              _store.sessions.removeWhere((e) => e.id == s.id);
            }
          });
          _saved();
        }
        break;
    }
  }

  /// 会话长按菜单（原版 10 项，消息盒子额外 3 项 + 取消）
  Future<void> _showChatMenu(ZfbBlackSession s) async {
    // 原版：消息盒子长按为伪会话菜单（5 项）
    if (s.id == 'zfb_black_box') {
      await _showSessionEdit(s);
      return;
    }
    // 原版长按菜单固定 10 项（o_longpress 实测），不区分两行会话
    final items = <String>[
      '修改会话名称',
      '修改消息摘要',
      '修改显示时间',
      '修改未读数',
      '标为未读',
      s.isTop ? '取消置顶' : '置顶该聊天',
      '设置为陌生人好友',
      '修改时间排序',
      '不显示该聊天',
      '删除该聊天',
    ];
    final i = await _blackSheet(
      title: s.contact.displayName,
      items: items,
      red: {items.length - 1},
    );
    if (i == null || !mounted) return;
    final k = i;
    switch (k) {
      case 0:
        final v = await _blackEdit(
            title: '修改会话名称', value: s.contact.displayName);
        if (v == null) return;
        final nv = v.trim().isEmpty ? s.contact.name : v.trim();
        setState(() {
          s.contact = s.contact.copyWith(name: nv);
          zfbBlackSyncContactRename(s.contact, nv);
        });
        _saved();
        break;
      case 1:
        final v = await _blackEdit(title: '修改消息摘要', value: s.message);
        if (v == null) return;
        setState(() => s.message = v);
        _saved();
        break;
      case 2:
        final v = await _blackEdit(
            title: '修改显示时间',
            value: s.timeText ?? zfbBlackListTime(context, s.updateTime));
        if (v == null) return;
        setState(() {
          s.timeText = v.trim();
          s.showTime = true;
        });
        _saved();
        break;
      case 3:
        final v = await _blackEdit(
            title: '修改未读数', value: '${s.unread}', number: true);
        if (v == null) return;
        final n = int.tryParse(v.trim()) ?? 0;
        setState(() {
          _store.tabUnread = _store.tabUnread - s.unread + n;
          if (_store.tabUnread < 0) _store.tabUnread = 0;
          s.unread = n;
          s.dotOnly = false;
        });
        _saved();
        break;
      case 4:
        setState(() {
          if (s.unread == 0) {
            s.unread = 1;
            _store.tabUnread += 1;
          }
          s.dotOnly = false;
        });
        _saved();
        break;
      case 5:
        setState(() {
          s.isTop = !s.isTop;
          _store.sortSessions();
        });
        _saved();
        break;
      case 6:
        setState(() {
          s.contact = s.contact.copyWith(isAdded: false);
        });
        _saved();
        break;
      case 7:
        showWxTimeSelect(context,
            title: '聊天时间',
            mode: 'all',
            initial: s.updateTime, onSelected: (dt) {
          setState(() {
            s.updateTime = dt;
            s.timeText = null;
            _store.sortSessions();
          });
          _saved();
        });
        break;
      case 8:
        setState(() {
          _store.sessions.removeWhere((e) => e.id == s.id);
        });
        _saved();
        break;
      case 9:
        // 原版删除会话即时生效，无二次确认
        setState(() {
          _store.sessions.removeWhere((e) => e.id == s.id);
        });
        _saved();
        break;
    }
  }

  /// 标题左清扫图标 → 消息设置面板（原版 9 项）
  Future<void> _showMsgSettings() async {
    final i = await _blackSheet(items: [
      '调节字体大小',
      _store.hideTopEntry ? '显示顶部快捷入口' : '隐藏顶部快捷入口',
      '修改快捷入口名称',
      _store.hideFollow ? '显示关注动态' : '隐藏关注动态',
      _store.hideLife ? '显示生活号' : '隐藏生活号',
      _store.hidePossible ? '显示可能认识的人' : '隐藏可能认识的人',
      '修改财富黑卡等级',
      '不懂操作? 联系客服',
    ], subs: {
      6: '当前等级：V${_store.vipLevel}'
    }, blueTail: {
      7: '联系客服'
    });
    if (i == null || !mounted) return;
    switch (i) {
      case 1:
        setState(() => _store.hideTopEntry = !_store.hideTopEntry);
        _saved();
        break;
      case 2:
        final v =
            await _blackEdit(title: '修改快捷入口名称', value: _store.entryLeftName);
        if (v == null) return;
        setState(() => _store.entryLeftName = v.trim());
        _saved();
        break;
      case 3:
        setState(() => _store.hideFollow = !_store.hideFollow);
        _saved();
        break;
      case 4:
        setState(() => _store.hideLife = !_store.hideLife);
        _saved();
        break;
      case 5:
        setState(() => _store.hidePossible = !_store.hidePossible);
        _saved();
        break;
      case 6:
        final v = await _blackEdit(
            title: '修改财富黑卡等级',
            value: '${_store.vipLevel}',
            number: true);
        if (v == null) return;
        setState(() => _store.vipLevel = int.tryParse(v.trim()) ?? _store.vipLevel);
        _saved();
        break;
    }
  }

  /// 长按顶部圆入口（原版 3 项）
  Future<void> _showEntryMenu() async {
    final i = await _blackSheet(items: [
      '修改入口名称',
      '隐藏顶部快捷入口',
    ], subs: {
      0: '当前: ${_store.entryLeftName}'
    });
    if (i == null || !mounted) return;
    if (i == 0) {
      final v =
          await _blackEdit(title: '修改入口名称', value: _store.entryLeftName);
      if (v == null) return;
      setState(() => _store.entryLeftName = v.trim());
      _saved();
    } else if (i == 1) {
      setState(() => _store.hideTopEntry = true);
      _saved();
    }
  }

  /// 「+」深色菜单（原版 4 项：发起群聊 / 添加朋友 / 扫一扫 / 消息设置）
  void _showPlusMenu() {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'plus',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, _, __) => _BlackScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(ctx),
          child: Stack(
            children: [
              Positioned(
                top: 95,
                right: 10,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: 136,
                    decoration: BoxDecoration(
                      color: const Color(0xE6323232),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 4; i++)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              Navigator.pop(ctx);
                              _onPlus(i);
                            },
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.only(left: 14),
                              child: Row(
                                children: [
                                  Image.asset(
                                      [
                                        'assets/img/zfb_msg_menu_group.png',
                                        'assets/img/zfb_msg_menu_add.png',
                                        'assets/img/zfb_msg_menu_scan.png',
                                        'assets/img/zfb_msg_menu_setting.png',
                                      ][i],
                                      width: 18,
                                      height: 18,
                                      fit: BoxFit.contain),
                                  const SizedBox(width: 10),
                                  Text(
                                      ['发起群聊', '添加朋友', '扫一扫', '消息设置'][i],
                                      style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          fontFamily: 'SourceHanSans')),
                                ],
                              ),
                            ),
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
    );
  }

  void _onPlus(int i) {
    switch (i) {
      case 0: // 发起群聊
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const ZfbAddressBookPage()))
            .then((_) {
          if (mounted) setState(() {});
        });
        break;
      case 1: // 添加朋友
        Navigator.of(context)
            .push(AppPageRoute(builder: (_) => const _ZfbBlackAddFriendPage()))
            .then((_) {
          if (mounted) setState(() {});
        });
        break;
      case 2: // 扫一扫
        showAppToast(context, '扫一扫');
        break;
      default:
        // 消息设置（原版仅收起）
        break;
    }
  }

  /// 「可能认识的人」长按菜单（原版 11 项）
  Future<void> _showRecommendMenu(ZfbBlackRecommend r) async {
    final i = await _blackSheet(
      title: zfbBlackRecName(r),
      items: [
        '查看好友资料',
        '修改名字',
        '更换头像',
        '修改说明文字',
        '切换性别',
        r.certified ? '隐藏认证标签' : '显示认证标签',
        '修改认证标签文字',
        '更换关联好友',
        '恢复为好友的名字和头像',
        '删除此人',
      ],
      subs: {
        4: '当前: ${r.sex == 1 ? '女' : '男'}',
        7: '点头像打开该好友资料',
      },
      red: {9},
    );
    if (i == null || !mounted) return;
    switch (i) {
      case 0:
        _openRecommendProfile(r);
        break;
      case 1:
        final oldNames = <String>{r.name, zfbBlackRecName(r)};
        final v = await _blackEdit(title: '修改名字', value: r.name);
        if (v == null) return;
        final nv = v.trim().isEmpty ? r.name : v.trim();
        setState(() => r.name = nv);
        zfbBlackSyncProfileEdit(r, oldNames: oldNames, newName: nv);
        _saved();
        break;
      case 2:
        final oldNames = <String>{r.name, zfbBlackRecName(r)};
        final v = buildRandomUsers(1, idPrefix: 'zfb_black_av').first;
        setState(() => r.avatar = v.avatar);
        zfbBlackSyncProfileEdit(r, oldNames: oldNames, newAvatar: v.avatar);
        _saved();
        break;
      case 3:
        final v = await _blackEdit(title: '修改说明文字', value: r.desc);
        if (v == null) return;
        setState(() => r.desc = v);
        _saved();
        break;
      case 4:
        setState(() => r.sex = r.sex == 1 ? 0 : 1);
        _saved();
        break;
      case 5:
        setState(() => r.certified = !r.certified);
        _saved();
        break;
      case 6:
        final v = await _blackEdit(title: '修改认证标签文字', value: r.certText);
        if (v == null) return;
        setState(() => r.certText = v.trim().isEmpty ? r.certText : v.trim());
        _saved();
        break;
      case 7:
        _pickLinkedFriend(r);
        break;
      case 8:
        final oldNames = <String>{r.name, zfbBlackRecName(r)};
        setState(() {
          r.name = '示例好友1';
          r.remark = null;
          r.avatar = 'assets/img/zfb_msg_av_rec2.png';
        });
        zfbBlackSyncProfileEdit(r,
            oldNames: oldNames,
            newName: '示例好友1',
            clearRemark: true,
            newAvatar: 'assets/img/zfb_msg_av_rec2.png');
        _saved();
        break;
      case 9:
        setState(() => _store.recommends.remove(r));
        _saved();
        break;
    }
  }

  /// 更换关联好友：底部列表（点头像打开该好友资料）
  Future<void> _pickLinkedFriend(ZfbBlackRecommend r) async {
    final list = _store.friends;
    if (list.isEmpty) {
      showAppToast(context, '暂无可选好友');
      return;
    }
    final i = await _blackSheet(
      title: '选择点头像打开的好友资料',
      items: list.map((e) => e.name).toList(),
    );
    if (i == null || !mounted) return;
    final oldNames = <String>{r.name, zfbBlackRecName(r)};
    setState(() {
      r.name = list[i].name;
      r.avatar = list[i].avatar;
      r.contactId = list[i].id;
    });
    zfbBlackSyncProfileEdit(r,
        oldNames: oldNames,
        newName: list[i].name,
        newAvatar: list[i].avatar);
    _saved();
  }

  /// 推荐好友资料页
  Future<void> _openRecommendProfile(ZfbBlackRecommend r) async {
    await Navigator.of(context).push(AppPageRoute(
      builder: (_) => _ZfbBlackProfilePage(
        recommend: r,
        onDeleted: () {
          if (!mounted) return;
          setState(() => _store.recommends.remove(r));
          _saved();
        },
      ),
    ));
    if (mounted) setState(() {});
  }

  void _showOperations() {
    showAppDialog<void>(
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
        showZfbEditDialog(context,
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
        showZfbEditDialog(context,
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
    _store.seedIfNeeded();
    // iOS 异形屏：安全区比 Android 状态栏高出的部分整体下移头图/入口圆，
    // 避免标题栏与下方圆入口重叠
    final padTop = MediaQuery.paddingOf(context).top;
    final extraTop = padTop > 26.9 ? padTop - 26.9 : 0.0;
    final headerH = 146.7 + extraTop;
    return LayoutBuilder(
      builder: (ctx, cons) => SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Stack(
          children: [
            // 原版头图：assets/images/alipay/message/heika/beijing.jpg（1170x400），
            // 下方多铺 13.3dp，供灰色面板顶部圆角透出
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  SizedBox(
                    height: headerH,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/alipay/message/heika/beijing.jpg',
                      fit: BoxFit.fill,
                    ),
                  ),
                  Container(
                    height: 13.3,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF0C2254),
                          Color(0xFF0A1D45),
                          Color(0xFF081633),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                _blackHeader(extraTop), // 标题栏 + 两个圆入口
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                      minHeight: (cons.maxHeight - 160 - extraTop)
                          .clamp(0.0, double.infinity)),
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 40),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF4F4F4),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(13.3)),
                  ),
                  child: Column(
                    children: [
                      _blackCard(),
                      if (!_store.hidePossible &&
                          _store.recommends.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _possibleCard(),
                      ],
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

  /// 顶部深色区：146.7dp + iOS 额外安全区（标题栏 50dp + 入口区），背景由原版头图提供
  Widget _blackHeader(double extraTop) {
    return SizedBox(
      height: 146.7 + extraTop,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (!_store.hideTopEntry) ...[
            Positioned(
                top: 76.5 + extraTop, left: 15.5, child: _entryCircle(0)),
            Positioned(
                top: 76.5 + extraTop, left: 89.2, child: _entryCircle(1)),
          ],
          Positioned(
            left: 0,
            right: 0,
            top: _blackTopInset(context) - 5.3,
            child: _titleBar(),
          ),
        ],
      ),
    );
  }

  /// 圆入口：46.3dp 圆图 + 下方白色名称（长按改名称/隐藏）
  Widget _entryCircle(int i) {
    final name = i == 0 ? _store.entryLeftName : _store.entryRightName;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showEntryMenu,
      onLongPress: _showEntryMenu,
      child: SizedBox(
        width: 60,
        child: Column(
          children: [
            Image.asset(
                i == 0
                    ? 'assets/img/zfb_msg_entry_left.png'
                    : 'assets/img/zfb_msg_entry_right.png',
                width: i == 0 ? 41.3 : 43.8,
                height: i == 0 ? 41.3 : 43.8,
                fit: BoxFit.contain),
            const SizedBox(height: 8),
            Text(name,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12.2,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  /// 白卡：全部会话头 + 会话列表
  Widget _blackCard() {
    final list = _store.sessions
        .where((s) => !(_store.hideFollow && s.id == 'zfb_black_follow'))
        .where((s) => !(_store.hideLife && s.id == 'zfb_black_life'))
        .toList();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13.3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _msgTopBar(),
          for (final s in list) _chatItem(s),
        ],
      ),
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
            padding: EdgeInsets.only(
                bottom: 50 + MediaQuery.paddingOf(context).bottom),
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
                        fontSize: 17,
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
                    child: Image.asset('assets/img/zfb_msg_clear.png',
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
                  child: Image.asset('assets/img/zfb_msg_contacts.png',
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
                child: Image.asset('assets/img/zfb_msg_plus.png',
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
              Image.asset('assets/img/zfb_msg_search.png',
                  width: 13, height: 13, fit: BoxFit.contain),
              const SizedBox(width: 9),
              const Expanded(
                child: Text('搜索你的好友、最近转账联系人等',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF979995),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// cl_title 50dp：「消息(n)」+ 清扫图标 + 搜索框 + 通讯录 + 「+」
  Widget _titleBar() {
    final unread = _store.tabUnread;
    final title = unread <= 0 ? '消息' : (unread > 99 ? '消息(99)' : '消息($unread)');
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          // tv_left 「消息」11dp 起，原版实测文字略低于几何中心 1.3dp
          Positioned(
            left: 10.3,
            top: 1.3,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _showMsgSettings,
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16.5,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          // 清扫圆形按钮：原版点击区 x189..310px(63..103.3dp) y72..207px，
          // 可见圆 63×64px(21.3dp)，扫把图形 40×43px(13.4×14.3dp)
          Positioned(
            left: 63,
            top: 0,
            bottom: 0,
            width: 40.3,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showMsgSettings,
              child: Center(
                child: Container(
                  width: 21.3,
                  height: 21.3,
                  decoration: const BoxDecoration(
                      color: Color(0xFF37476A), shape: BoxShape.circle),
                  child: Center(
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                          Color(0xFFE6ECF7), BlendMode.srcIn),
                      child: Image.asset('assets/img/zfb_msg_clear.png',
                          width: 13.4, height: 14.3, fit: BoxFit.contain),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 搜索框（原版 bounds x310..856px = 103.3..285.3dp，y92..187px）
          Positioned(
            left: 103.3,
            top: 9.5,
            width: 182,
            height: 31,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openSearch,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15.5),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 15.5),
                    ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                          Color(0xFFBFBFBF), BlendMode.srcIn),
                      child: Image.asset('assets/img/zfb_msg_search.png',
                          width: 13.5, height: 13.5, fit: BoxFit.contain),
                    ),
                    const SizedBox(width: 4.5),
                    const Text('搜索好友等',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF8E8E8E),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),
          ),
          // 通讯录（原版点击区 x856..964px = 285.3..321.3dp）
          Positioned(
            right: 38.7,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openSearch,
              child: SizedBox(
                width: 36,
                height: 50,
                child: Center(
                  child: Image.asset('assets/img/zfb_msg_contacts.png',
                      width: 29,
                      height: 30,
                      fit: BoxFit.contain,
                      color: const Color(0xFFE9F0FA),
                      colorBlendMode: BlendMode.srcIn),
                ),
              ),
            ),
          ),
          // 「+」深色菜单（原版点击区 x964..1072px = 321.3..357.3dp）
          Positioned(
            right: 2.7,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showPlusMenu,
              child: SizedBox(
                width: 36,
                height: 50,
                child: Center(
                  child: Image.asset('assets/img/zfb_msg_plus.png',
                      width: 30,
                      height: 30,
                      fit: BoxFit.contain,
                      color: const Color(0xFFE9F0FA),
                      colorBlendMode: BlendMode.srcIn),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  /// 白色卡片顶行：全部会话 + @ 卡 ¥ 礼物 四个图标
  Widget _msgTopBar() {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const SizedBox(width: 12.6),
          const Text('全部会话',
              style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          _topIconPng(RImg.iconAlipayMsgMention),
          const SizedBox(width: 16),
          _topIconPng(RImg.iconAlipayMsgAddFriend),
          const SizedBox(width: 16),
          _topIconPng(RImg.iconAlipayMsgMoney),
          const SizedBox(width: 16),
          _topIconPng(RImg.iconAlipayMsgGift),
          const SizedBox(width: 20),
        ],
      ),
    );
  }

  Widget _topIconPng(String asset) => Image.asset(
        asset,
        width: 20,
        height: 20,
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
                    fontSize: 17,
                    color: Color(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          const Positioned(
            left: 72,
            bottom: 12,
            child: Text('你有新的绿色能量代收取',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF999999),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  /// 会话行：单行 72dp，两行摘要 92.6dp
  Widget _chatItem(ZfbBlackSession s) {
    final nameColor =
        s.fontBlue ? const Color(0xFF5B6A91) : const Color(0xFF333333);
    final h = s.twoLine ? 89.0 : 73.1;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDetail(s),
      onLongPress: () => _onItemLong(s),
      child: SizedBox(
        height: h,
        child: Stack(
          children: [
            // 头像 48dp，左边距 11.4
            Positioned(
              left: 11.4,
              top: 13.3,
              child: avatarImage(s.contact.avatar, width: 48, height: 48),
            ),
            // 名称 16sp + 陌生人标签（原版实测文字视觉顶部约 18.4dp）
            Positioned(
              left: 74.3,
              top: 13.8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(s.contact.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: nameColor,
                            fontFamily: 'SourceHanSans')),
                  ),
                  if (s.stranger)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 3, vertical: 1),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: const Color(0xFF4181AF), width: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const Text('陌生人',
                          style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF0A90F1),
                              fontFamily: 'SourceHanSans')),
                    ),
                ],
              ),
            ),
            // 摘要（原版实测：距行顶 37.6dp，视觉上与名称留出约 8.5dp 间距）
            Positioned(
              left: 74.3,
              right: s.hasChevron ? 20 : 24,
              top: 35.5,
              child: _digestText(s),
            ),
            // 时间
            if (s.showTime)
              Positioned(
                right: 12.3,
                top: 17.3,
                child: Text(
                    s.timeText ?? zfbBlackListTime(context, s.updateTime),
                    style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9A9A9A),
                        fontFamily: 'SourceHanSans')),
              ),
            // 右侧箭头（消息盒子）
            if (s.hasChevron)
              Positioned(
                right: 6.7,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Image.asset('assets/img/zfb_msg_chevron.png',
                      width: 9, height: 16),
                ),
              ),
            // 未读：红点 / 数字角标
            if (s.unread > 0)
              Positioned(
                right: 11.7,
                top: s.dotOnly ? 35 : null,
                bottom: s.dotOnly ? null : 17,
                child: s.dotOnly
                    ? Container(
                        width: 10.3,
                        height: 10.3,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFD3240),
                          shape: BoxShape.circle,
                        ),
                      )
                    : Container(
                        constraints: const BoxConstraints(minWidth: 16),
                        height: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFD3240),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${s.unread}',
                            style: const TextStyle(
                                fontSize: 11,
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
  Widget _digestText(ZfbBlackSession s) {
    final msg = s.message;
    // 两行摘要：第二行为蓝字标签 + 需关注内容（可单独隐藏）
    if (s.twoLine) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(msg,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 11.6,
                  height: 1.75,
                  color: Color(0xFF999999),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 2),
          if (!s.hideLine2)
            Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: s.line2Tag,
                    style: const TextStyle(
                        fontSize: 11.6,
                        height: 1.75,
                        color: Color(0xFF1677FF),
                        fontFamily: 'SourceHanSans')),
                TextSpan(
                    text: s.line2Text,
                    style: const TextStyle(
                        fontSize: 11.6,
                        height: 1.75,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      );
    }
    if (msg == '[转账]请收款') {
      return const Text.rich(
        TextSpan(children: [
          TextSpan(
              text: '[转账]',
              style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFFD94C49),
                  fontFamily: 'SourceHanSans')),
          TextSpan(
              text: '请收款',
              style: TextStyle(
                  fontSize: 12.5,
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
            fontSize: 11.8,
            height: 1.7,
            color: Color(0xFF999999),
            fontFamily: 'SourceHanSans'));
  }

  // ------------------------------------------------------------ 可能认识的人

  /// 「可能认识的人」白卡
  Widget _possibleCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13.3),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 43.3,
            child: Stack(
              children: [
                const Positioned(
                  left: 14,
                  top: 10.7,
                  child: Text('可能认识的人',
                      style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
                Positioned(
                  right: 25,
                  top: 7.7,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() => _store.hidePossible = true);
                      _saved();
                    },
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: Image.asset('assets/img/zfb_msg_close.png',
                            width: 15, height: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final r in _store.recommends) _recommendRow(r),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              // 原版：查看更多 → 添加朋友页
              Navigator.of(context)
                  .push(AppPageRoute(
                      builder: (_) => const _ZfbBlackAddFriendPage()))
                  .then((_) {
                if (mounted) setState(() {});
              });
            },
            child: SizedBox(
              height: 42,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ..._moreAvatars(),
                  const SizedBox(width: 8),
                  const Text('查看更多可能认识的人',
                      style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                  const Padding(
                    padding: EdgeInsets.only(left: 2),
                    child: Icon(Icons.chevron_right,
                        size: 14, color: Color(0xFF999999)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  /// 底部叠放的 3 个小头像
  List<Widget> _moreAvatars() {
    final list = <String>[
      'assets/img/zfb_msg_av_friend.png',
      'assets/img/zfb_msg_av_ent.png',
      'assets/img/zfb_msg_av_rec2.png',
    ];
    return [
      SizedBox(
        width: 13.3 + 7.3 * (list.length - 1),
        height: 13.3,
        child: Stack(
          children: [
            for (var i = 0; i < list.length; i++)
              Positioned(
                left: 7.3 * i,
                top: 0,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 0.5),
                  ),
                  child: ClipOval(
                    child: Image.asset(list[i], width: 13.3, height: 13.3),
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  /// 推荐好友行（73.1dp）
  Widget _recommendRow(ZfbBlackRecommend r) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openRecommendProfile(r),
      onLongPress: () => _showRecommendMenu(r),
      child: SizedBox(
        height: 73.1,
        child: Stack(
          children: [
            Positioned(
              left: 16.3,
              top: 13.3,
              child: avatarImage(r.avatar, width: 47.7, height: 47.7),
            ),
            Positioned(
              left: 74.3,
              top: 15.5,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(zfbBlackRecName(r),
                      style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                  if (r.certified) ...[
                    const SizedBox(width: 5),
                    _certBadge(r),
                  ],
                ],
              ),
            ),
            Positioned(
              left: 74.3,
              top: 37.7,
              child: Text(r.desc,
                  style: const TextStyle(
                      fontSize: 13.7,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
            ),
            Positioned(
              right: 12.7,
              top: 19.7,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (r.applied.isNotEmpty) return;
                  setState(() => r.applied = '已申请');
                  _saved();
                  showAppToast(context, '已发送好友申请（模拟）');
                },
                child: Container(
                  width: 73,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: r.applied.isEmpty
                        ? const Color(0xFFE5F1FD)
                        : const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(r.applied.isEmpty ? '加好友' : r.applied,
                      style: TextStyle(
                          fontSize: 14,
                          color: r.applied.isEmpty
                              ? const Color(0xFF1677FF)
                              : const Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 认证标签（性别图标 + 文字）
  Widget _certBadge(ZfbBlackRecommend r) {
    return Container(
      height: 17.3,
      padding: const EdgeInsets.only(left: 2, right: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FF),
        borderRadius: BorderRadius.circular(8.7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
              r.sex == 1
                  ? 'assets/img/zfb_msg_female.png'
                  : 'assets/img/zfb_msg_male.png',
              width: 11,
              height: 11),
          const SizedBox(width: 2),
          Text(r.certText,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF1677FF),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  /// 搜索页（原版：返回 + 输入框 + 取消，只列会话好友）
  void _openSearch() {
    Navigator.of(context).push(AppPageRoute(
        builder: (_) => _ZfbBlackSearchPage(
              sessions: _store.sessions
                  .where((s) =>
                      s.id != 'zfb_black_follow' && s.id != 'zfb_black_life')
                  .toList(),
              onOpen: (s) {
                Navigator.pop(context);
                _openDetail(s);
              },
            )));
  }
}

/// 原版黑金页按「617 设计宽」画布渲染（1dp≈1.75px），
/// 复刻层画布为 360 宽，这里统一缩回原版像素尺度。
class _BlackScale extends StatelessWidget {
  const _BlackScale({required this.child});

  final Widget child;

  /// 360 / 617.14
  static const double k = 0.58333;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, c) {
      final w = c.maxWidth / k;
      final h = c.maxHeight / k;
      final mq = MediaQuery.of(ctx);
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: w,
          maxWidth: w,
          minHeight: h,
          maxHeight: h,
          child: Transform.scale(
            scale: k,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: w,
              height: h,
              child: MediaQuery(
                data: mq.copyWith(
                  size: Size(w, h),
                  padding: mq.padding / k,
                  viewPadding: mq.viewPadding / k,
                  viewInsets: EdgeInsets.zero,
                ),
                child: child,
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// 搜索页
class _ZfbBlackSearchPage extends StatefulWidget {
  const _ZfbBlackSearchPage({required this.sessions, required this.onOpen});

  final List<ZfbBlackSession> sessions;
  final ValueChanged<ZfbBlackSession> onOpen;

  @override
  State<_ZfbBlackSearchPage> createState() => _ZfbBlackSearchPageState();
}

class _ZfbBlackSearchPageState extends State<_ZfbBlackSearchPage> {
  final _ctrl = TextEditingController();
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = _q.trim().isEmpty
        ? widget.sessions
        : widget.sessions
            .where((s) =>
                s.contact.displayName.contains(_q.trim()) ||
                s.message.contains(_q.trim()))
            .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: _BlackScale(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              height: 73.7 + MediaQuery.paddingOf(context).top,
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: const SizedBox(
                      width: 77,
                      height: 73.7,
                      child: Center(
                          child: Icon(Icons.arrow_back_ios_new,
                              size: 26, color: Color(0xFF333333))),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Image.asset('assets/img/zfb_msg_search.png',
                              width: 24, height: 24),
                          const SizedBox(width: 14),
                          Expanded(
                            child: TextField(
                              controller: _ctrl,
                              autofocus: true,
                              onChanged: (v) => setState(() => _q = v),
                              style: const TextStyle(
                                  fontSize: 25,
                                  color: Color(0xFF333333),
                                  fontFamily: 'SourceHanSans'),
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: '搜索好友等',
                                hintStyle: TextStyle(
                                    fontSize: 25,
                                    color: Color(0xFF999999),
                                    fontFamily: 'SourceHanSans'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(context),
                    child: const SizedBox(
                      width: 142,
                      height: 73.7,
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 26,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    color: Colors.white,
                    child: Column(
                      children: [
                        for (final s in list)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => widget.onOpen(s),
                            child: SizedBox(
                              height: 135,
                              child: Row(
                                children: [
                                  const SizedBox(width: 20),
                                  avatarImage(s.contact.avatar,
                                      width: 82, height: 82),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(s.contact.displayName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 29,
                                                color: Color(0xFF333333),
                                                fontFamily: 'SourceHanSans')),
                                        const SizedBox(height: 5),
                                        Text(s.message,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 22,
                                                color: Color(0xFF999999),
                                                fontFamily: 'SourceHanSans')),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 20),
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
      ),
    );
  }
}

/// 首页「+」菜单 → 添加朋友页
void pushZfbBlackAddFriendPage(BuildContext context) {
  Navigator.of(context)
      .push(AppPageRoute(builder: (_) => const _ZfbBlackAddFriendPage()));
}

/// 添加朋友页
class _ZfbBlackAddFriendPage extends StatefulWidget {
  const _ZfbBlackAddFriendPage();

  @override
  State<_ZfbBlackAddFriendPage> createState() =>
      _ZfbBlackAddFriendPageState();
}

class _ZfbBlackAddFriendPageState extends State<_ZfbBlackAddFriendPage> {
  @override
  Widget build(BuildContext context) {
    final store = ZfbBlackMsgStore.instance;
    final padTop = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F4),
      body: _BlackScale(
        child: Column(
          children: [
            SizedBox(height: padTop),
            SizedBox(
              height: 69.1,
              child: Stack(
                children: [
                  const Center(
                    child: Text('添加朋友',
                        style: TextStyle(
                            fontSize: 31,
                            color: Color(0xFF222222),
                            fontWeight: FontWeight.w500,
                            fontFamily: 'SourceHanSans')),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(context),
                      child: const SizedBox(
                        width: 60,
                        child: Center(
                            child: Icon(Icons.arrow_back_ios_new,
                                size: 22, color: Color(0xFF222222))),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10.3),
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17.7),
              ),
              child: Row(
                children: [
                  Image.asset('assets/img/zfb_msg_search.png',
                      width: 20, height: 20),
                  const SizedBox(width: 9),
                  const Text('搜索',
                      style: TextStyle(
                          fontSize: 23,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
            SizedBox(
              height: 52.5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('我的支付宝账户：13800000000',
                      style: TextStyle(
                          fontSize: 23,
                          color: Color(0xFF666666),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 12),
                  Image.asset('assets/img/zfb_af_qrcode.png',
                      width: 33, height: 33),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _addFriendEntry('assets/img/zfb_af_contacts.png', '添加手机联系人',
                      '从手机通讯录中的朋友'),
                  _addFriendEntry('assets/img/zfb_af_kouling.png', '使用吱口令添加好友',
                      '使用吱口令，分享到微信、QQ等添加好友'),
                  _addFriendEntry('assets/img/zfb_af_scan.png', '扫一扫', '扫描二维码添加朋友'),
                  _addFriendEntry('assets/img/zfb_af_group.png', '面对面建群',
                      '与身边的朋友进入同一个群聊',
                      last: true),
                ],
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 30,
              child: Row(
                children: [
                  const SizedBox(width: 22.9),
                  const Text('可能认识的人',
                      style: TextStyle(
                          fontSize: 18.2,
                          color: Color(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '去管理'),
                    child: Row(
                      children: [
                        const Text('去管理',
                            style: TextStyle(
                                fontSize: 17,
                                color: Color(0xFF999999),
                                fontFamily: 'SourceHanSans')),
                        const SizedBox(width: 2),
                        Icon(Icons.chevron_right,
                            size: 16, color: const Color(0xFFBBBBBB)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
            const SizedBox(height: 5.8),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < store.recommends.length; i++)
                    _recommendRow(store.recommends[i], pill: i > 0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recommendRow(ZfbBlackRecommend r, {required bool pill}) {
    final isMale = r.sex == 0;
    final tone = isMale ? const Color(0xFF1677FF) : const Color(0xFFFF4D4F);
    final toneBg =
        isMale ? const Color(0xFFEAF3FF) : const Color(0xFFFFEDED);
    return SizedBox(
      height: 70.3,
      child: Row(
        children: [
          const SizedBox(width: 22.9),
          avatarImage(r.avatar, width: 50, height: 50),
          const SizedBox(width: 7.1),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(zfbBlackRecName(r),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 21,
                              color: Color(0xFF222222),
                              fontFamily: 'SourceHanSans')),
                    ),
                    if (r.certified) ...[
                      const SizedBox(width: 6),
                      Container(
                        height: 17,
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          color: toneBg,
                          borderRadius: BorderRadius.circular(8.5),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                                isMale
                                    ? 'assets/img/zfb_af_male.png'
                                    : 'assets/img/zfb_af_female.png',
                                width: 11,
                                height: 11),
                            const SizedBox(width: 2),
                            Text(r.certText,
                                style: TextStyle(
                                    fontSize: 14,
                                    color: tone,
                                    fontFamily: 'SourceHanSans')),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(r.desc,
                    style: const TextStyle(
                        fontSize: 18.2,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (r.applied.isEmpty) {
                setState(() => r.applied = '已申请');
                showAppToast(context, '好友已发送好友申请（模拟）');
              }
            },
            child: r.applied.isNotEmpty
                ? Text(r.applied,
                    style: const TextStyle(
                        fontSize: 19,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans'))
                : pill
                    ? Container(
                        height: 28.6,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FF),
                          borderRadius: BorderRadius.circular(14.3),
                        ),
                        child: const Text('加好友',
                            style: TextStyle(
                                fontSize: 19,
                                color: Color(0xFF1677FF),
                                fontFamily: 'SourceHanSans')),
                      )
                    : const Text('添加',
                        style: TextStyle(
                            fontSize: 19,
                            color: Color(0xFF1677FF),
                            fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _addFriendEntry(String asset, String title, String sub,
      {bool last = false}) {
    return SizedBox(
      height: 56.6,
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                const SizedBox(width: 22.9),
                Image.asset(asset, width: 39, height: 39),
                const SizedBox(width: 12.3),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 27,
                              height: 1.0,
                              color: Color(0xFF222222),
                              fontFamily: 'SourceHanSans')),
                      const SizedBox(height: 4),
                      Text(sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16,
                              height: 1.0,
                              color: Color(0xFF999999),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    size: 18, color: Color(0xFFBBBBBB)),
                const SizedBox(width: 12),
              ],
            ),
          ),
          if (!last)
            Padding(
              padding: const EdgeInsets.only(left: 74),
              child: SizedBox(
                  height: 0.5, child: ColoredBox(color: Color(0xFFF2F2F2))),
            ),
        ],
      ),
    );
  }
}

/// 黑金页状态栏高度（原版 47px ≈ 26.9 设计 dp，复刻端全屏时 padding 为 0）
double _blackTopInset(BuildContext context) {
  final v = MediaQuery.paddingOf(context).top;
  return v < 26.9 ? 26.9 : v;
}

/// 资料相关子页头部：白底约 67.3dp（含状态栏，原版实测 202px），
/// 返回箭头/标题 ink 中心约 46dp（原版标题加粗）
Widget _blackPageHeader(BuildContext context, String title,
    {bool center = false}) {
  final padTop = _blackTopInset(context);
  return Container(
    height: padTop + 40.4,
    color: Colors.white,
    child: Stack(
      children: [
        Positioned(
          left: 12.5,
          top: padTop + 6.6,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              width: 26,
              height: 24,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Icon(Icons.arrow_back_ios_new,
                    size: 20, color: Color(0xFF1A1A1A)),
              ),
            ),
          ),
        ),
        Positioned(
          left: center ? 0 : 42.1,
          right: center ? 0 : null,
          top: padTop + 6.6,
          height: 24,
          child: Align(
            alignment: center ? Alignment.center : Alignment.centerLeft,
            child: Text(title,
                style: const TextStyle(
                    fontSize: 19,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
          ),
        ),
      ],
    ),
  );
}

/// 好友资料页（推荐好友点击进入）
class _ZfbBlackProfilePage extends StatefulWidget {
  const _ZfbBlackProfilePage({required this.recommend, this.onDeleted});

  final ZfbBlackRecommend recommend;
  final VoidCallback? onDeleted;

  @override
  State<_ZfbBlackProfilePage> createState() => _ZfbBlackProfilePageState();
}

class _ZfbBlackProfilePageState extends State<_ZfbBlackProfilePage> {
  ZfbBlackRecommend get r => widget.recommend;

  @override
  Widget build(BuildContext context) {
    final padTop = _blackTopInset(context);
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 原版同机实测：底部按钮下沿距屏幕底部 22px（7.3dp）
    final btnBottom = safeBottom + 7.3;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F5F4),
        body: Stack(
          children: [
            // 原版实测：顶部 #C4DCFA 竖向渐变，约 23% 屏高后落到页面底色 #F2F5F4
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.23],
                    colors: [Color(0xFFC4DCFA), Color(0xFFF2F5F4)],
                  ),
                ),
              ),
            ),
            // 主面板：上沿被渐变淡化，故用 透明→#F8F8F8 的竖向渐变
            Positioned(
              left: 7.2,
              right: 7.2,
              top: 101.7,
              height: 126.3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.28, 1],
                    colors: [
                      Color(0x00F8F8F8),
                      Color(0xFFF8F8F8),
                      Color(0xFFF8F8F8)
                    ],
                  ),
                ),
              ),
            ),
            // 原版同机实测：头像 57dp、left 19.1、top 68
            Positioned(
              left: 19.1,
              top: 68,
              child: ClipOval(
                child: avatarImage(r.avatar, width: 57.1, height: 57.1),
              ),
            ),
            // 姓名（ink 中心 134.6dp），有备注优先显示备注
            Positioned(
              left: 90.5,
              top: 98.2,
              height: 16,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(zfbBlackRecName(r),
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.0,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF222222),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            // 支付宝账户（ink 中心 177dp）
            Positioned(
              left: 19.4,
              top: 140.3,
              height: 16,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('支付宝账户:${r.alipayAccount}',
                    style: const TextStyle(
                        fontSize: 11,
                        height: 1.0,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            // 真实姓名 + 性别 + 已认证（ink 中心 191.4dp）
            Positioned(
              left: 19.4,
              top: 158.2,
              height: 16,
              child: Row(
                children: [
                  const Text('真实姓名:***',
                      style: TextStyle(
                          fontSize: 11,
                          height: 1.0,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                  if (r.certText.isNotEmpty) ...[
                    const SizedBox(width: 6.5),
                    Container(
                      height: 14.3,
                      padding: const EdgeInsets.symmetric(horizontal: 4.3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F2FF),
                        borderRadius: BorderRadius.circular(7.15),
                      ),
                      child: Text(r.certText,
                          style: const TextStyle(
                              fontSize: 10,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ],
              ),
            ),
            // 三行位置与高度均按原版同机语义边界换算
            Positioned(
              left: 7.2,
              right: 7.2,
              top: 180.7,
              height: 48.3,
              child: _moreRow(),
            ),
            Positioned(
              left: 7.2,
              right: 7.2,
              top: 236,
              height: 48.3,
              child: _rowCard('动态', onTap: _openMoments, chevron: true),
            ),
            Positioned(
              left: 7.2,
              right: 7.2,
              top: 291.3,
              height: 48.3,
              child: _rowCard('资金往来记录',
                  onTap: _openTransferRecords, chevron: true),
            ),
            _topBar(context, padTop),
            Positioned(
              left: 0,
              right: 0,
              bottom: btnBottom,
              child: _bottomBar(),
            ),
          ],
        ),
      ),
    );
  }

  /// 顶栏：返回箭头 / 编辑备注胶囊 / ···（原版 ink 中心 77dp）
  Widget _topBar(BuildContext context, double padTop) {
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: padTop + 90,
      child: Stack(
        children: [
          Positioned(
            left: 14.9,
            top: padTop + 5.3,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context),
              child: const SizedBox(
                width: 28,
                height: 26,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.arrow_back_ios_new,
                      size: 20, color: Color(0xFF222222)),
                ),
              ),
            ),
          ),
          Positioned(
            right: 47.9,
            top: padTop + 9.1,
            width: 67.7,
            height: 19,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _editRemark,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0x7AFFFFFF),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Text('编辑备注',
                    style: TextStyle(
                        fontSize: 10.7,
                        height: 1.0,
                        color: Color(0xFF666666),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          Positioned(
            right: 15,
            top: padTop + 14.1,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openSettings,
              child: const SizedBox(
                width: 18,
                height: 9,
                child: Align(
                  alignment: Alignment.center,
                  child: Icon(Icons.more_horiz,
                      size: 18, color: Color(0xFF222222)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 面板内「更多资料」行（无独立卡片，跟随主面板底色）
  Widget _moreRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openMoreInfo,
      child: Padding(
        padding: const EdgeInsets.only(left: 12.2, right: 12.5),
        child: Row(
          children: [
            const Text('更多资料',
                style: TextStyle(
                    fontSize: 13.5,
                    height: 1.0,
                    color: Color(0xFF222222),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            Image.asset('assets/img/icon_alipay_black_chevron.png',
                width: 8.4, height: 14, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  /// 圆角行卡片（动态 / 资金往来记录）
  Widget _rowCard(String title,
      {required VoidCallback onTap, bool chevron = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(9),
        ),
        padding: const EdgeInsets.only(left: 12.2, right: 12.5),
        child: Row(
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.0,
                    color: Color(0xFF222222),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            if (chevron)
              Image.asset('assets/img/icon_alipay_black_chevron.png',
                  width: 8.4, height: 14, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  /// 底部固定栏：白 113 / 白 105.7 / 蓝 105.7，高 43，间距 9.6，左右 8.4
  Widget _bottomBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.4),
      child: SizedBox(
        height: 43,
        child: Row(
          children: [
            Expanded(
                flex: 378,
                child: _barBtn(
                    r.showAddFriend ? '加好友' : '发消息',
                    iconAsset: r.showAddFriend
                        ? null
                        : 'assets/img/icon_alipay_black_msg.png',
                    onTap: r.showAddFriend ? _addFriend : _openChat)),
            const SizedBox(width: 9.6),
            Expanded(
                flex: 354,
                child: _barBtn('发红包',
                    iconAsset: 'assets/img/icon_alipay_black_redpacket.png',
                    onTap: _openRedPacket)),
            const SizedBox(width: 9.6),
            Expanded(
                flex: 354,
                child: _barBtn('去转账', blue: true, onTap: _openTransfer)),
          ],
        ),
      ),
    );
  }

  Widget _barBtn(String text,
      {String? iconAsset, bool blue = false, VoidCallback? onTap}) {
    final fg = blue ? Colors.white : const Color(0xFF222222);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: blue ? const Color(0xFF4984F6) : Colors.white,
          borderRadius: BorderRadius.circular(21.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconAsset != null) ...[
              Image.asset(iconAsset,
                  width: 16, height: 16, fit: BoxFit.contain),
              const SizedBox(width: 5),
            ],
            if (blue) ...[
              Text('¥',
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      color: fg,
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 3),
            ],
            Text(text,
                style: TextStyle(
                    fontSize: 14,
                    height: 1.0,
                    color: fg,
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  /// 资料页联系人（已加好友时复用通讯录里的同名好友）
  Contact get _contact {
    final found = zfbBlackFindContact(r);
    if (found != null) return found;
    return Contact(
      id: r.contactId ?? 'zfb_black_rec_${r.name}',
      name: r.name,
      nickName: r.remark,
      avatar: r.avatar,
      wxId: '138******01',
      sign: '热爱生活~',
      region: '广东 深圳',
      realName: '林小华',
      phone: '138******01',
      sex: r.sex,
    );
  }

  /// 原版：底部「发消息」→ 聊天详情（不存在会话时新建）
  Future<void> _openChat() async {
    final contact = _contact;
    final store = ZfbBlackMsgStore.instance;
    ZfbBlackSession? s;
    for (final e in store.sessions) {
      if (e.contact.id == contact.id) {
        s = e;
        break;
      }
    }
    if (s == null) {
      s = ZfbBlackSession(
        id: 'zfb_black_chat_${contact.id}',
        contact: contact,
        message: kZfbBlackWelcome,
        updateTime: DateTime.now(),
      );
      store.sessions.insert(0, s);
      AppPersist.instance.saveZfbBlackMsgSoon();
    }
    await pushZfbBlackChatDetail(context, s);
  }

  /// 原版：底部「加好友」→ 加为好友后按钮恢复「发消息」
  void _addFriend() {
    final contact = _contact;
    if (!ZfbBlackMsgStore.instance.friends.any((c) => c.id == contact.id)) {
      ZfbBlackMsgStore.instance.friends.add(contact);
      ZfbData.runtimeContacts.add(contact);
    }
    setState(() => r.showAddFriend = false);
    AppPersist.instance.saveZfbBlackMsgSoon();
    AppPersist.instance.saveZfbDataSoon();
  }

  Future<void> _openRedPacket() async {
    final res = await Navigator.of(context).push<Map>(
      AppPageRoute(builder: (_) => ZfbChatRedPacketCreatePage(otherUser: _contact)),
    );
    if (res == null) return;
    await _openChat();
  }

  Future<void> _openTransfer() async {
    final res = await Navigator.of(context).push<Map>(
      AppPageRoute(builder: (_) => ZfbCreateTransMoney1Page(peer: _contact)),
    );
    if (res == null) return;
    await _openChat();
  }

  void _openMoreInfo() {
    Navigator.of(context).push(AppPageRoute(
        builder: (_) => _ZfbBlackMoreInfoPage(recommend: r)));
  }

  void _openMoments() {
    Navigator.of(context).push(AppPageRoute(
        builder: (_) => _ZfbBlackMomentsPage(recommend: r)));
  }

  void _openTransferRecords() {
    Navigator.of(context).push(AppPageRoute(
        builder: (_) => _ZfbBlackTransferRecordsPage(recommend: r)));
  }

  /// 顶栏「编辑备注」（修改好友备注弹窗）
  Future<void> _editRemark() async {
    final ok = await zfbBlackEditFriendRemark(context, r);
    if (ok && mounted) setState(() {});
  }

  /// 右上「···」→ 资料设置页
  Future<void> _openSettings() async {
    final del = await Navigator.of(context).push<bool>(AppPageRoute(
      builder: (_) => _ZfbBlackProfileSettingsPage(recommend: r),
    ));
    if (del == true) {
      widget.onDeleted?.call();
      if (mounted) Navigator.pop(context);
      return;
    }
    if (mounted) setState(() {});
  }
}

/// 资料设置页（原版：资料页右上「···」）
class _ZfbBlackProfileSettingsPage extends StatefulWidget {
  const _ZfbBlackProfileSettingsPage({required this.recommend});

  final ZfbBlackRecommend recommend;

  @override
  State<_ZfbBlackProfileSettingsPage> createState() =>
      _ZfbBlackProfileSettingsPageState();
}

class _ZfbBlackProfileSettingsPageState
    extends State<_ZfbBlackProfileSettingsPage> {
  ZfbBlackRecommend get r => widget.recommend;

  String get _ta => r.sex == 1 ? '她' : '他';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F4),
      body: Column(
        children: [
          _blackPageHeader(context, '资料设置'),
          const SizedBox(height: 15.5),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _group([
                  _row('备注$_ta的信息', onTap: _editRemark),
                ]),
                const SizedBox(height: 15.8),
                _group([
                  _row('分享$_ta的名片', onTap: _openShare),
                ]),
                const SizedBox(height: 15.8),
                _group([
                  _row('资金往来记录', onTap: _openRecords),
                ]),
                const SizedBox(height: 15.8),
                _group([
                  _row('资料页底部显示"加好友"',
                      switchValue: r.showAddFriend,
                      onSwitch: (v) => setState(() => r.showAddFriend = v)),
                ]),
                const SizedBox(height: 15.8),
                _group([
                  _row('设为星标朋友',
                      switchValue: r.starred,
                      onSwitch: (v) => setState(() => r.starred = v)),
                  _row('不让$_ta看我的真实姓名',
                      switchValue: r.hideRealName,
                      onSwitch: (v) => setState(() => r.hideRealName = v)),
                ]),
                const SizedBox(height: 15.8),
                _group([
                  _row('不让$_ta看我的动态',
                      switchValue: r.hideMyMoments,
                      onSwitch: (v) => setState(() => r.hideMyMoments = v)),
                  _row('不看$_ta的动态',
                      switchValue: r.hideHerMoments,
                      onSwitch: (v) => setState(() => r.hideHerMoments = v)),
                ]),
                const SizedBox(height: 15.8),
                _group([
                  _row('加入黑名单',
                      switchValue: r.blocked,
                      onSwitch: (v) => setState(() => r.blocked = v)),
                  _row('投诉', onTap: () => showAppToast(context, '待完善')),
                ]),
                // 原版实测：删除盒上间距 21.5dp、盒高 37.6dp、1px #D5D5D5 边框
                const SizedBox(height: 21.5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.1),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                          color: const Color(0xFFD5D5D5), width: 0.9),
                    ),
                    child: _row('删除',
                        red: true, height: 37.6, onTap: _confirmDelete),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(List<Widget> rows) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const SizedBox(
                  height: 0.6, child: ColoredBox(color: Color(0xFFEFEFEF))),
            rows[i],
          ],
        ],
      ),
    );
  }

  /// 通用行：高 39.7dp、左 14.9dp、字号 16.1dp，右侧小箭头 / 开关
  Widget _row(String title,
      {VoidCallback? onTap,
      bool? switchValue,
      ValueChanged<bool>? onSwitch,
      bool red = false,
      double height = 39.7}) {
    final txt = Text(title,
        style: TextStyle(
            fontSize: 16.1,
            height: 1.0,
            color: red ? const Color(0xFFE8453C) : const Color(0xFF333333),
            fontFamily: 'SourceHanSans'));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: red
            ? Center(child: txt)
            : Padding(
                padding: const EdgeInsets.only(left: 14.9, right: 14.6),
                child: Row(
                  children: [
                    Expanded(child: txt),
                    if (onSwitch != null)
                      _switch(switchValue ?? false, onSwitch)
                    else
                      Image.asset('assets/img/icon_alipay_black_chevron.png',
                          width: 4.4, height: 6, fit: BoxFit.contain),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _switch(bool value, ValueChanged<bool> onChanged) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        onChanged(!value);
        AppPersist.instance.saveZfbBlackMsgSoon();
      },
      child: Container(
        // 原版实测：开关 153×93px（45.7×27.8dp）、滑块直径 24dp
        width: 45.7,
        height: 27.8,
        decoration: BoxDecoration(
          color: value ? const Color(0xFF1677FF) : const Color(0xFFE9E9EB),
          borderRadius: BorderRadius.circular(13.9),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 120),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(1.9),
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }

  /// 原版：分享名片 → 「选择好友」
  void _openShare() {
    Navigator.of(context).push(AppPageRoute(
        builder: (_) => _ZfbBlackSharePickPage(recommend: r)));
  }

  /// 原版：资金往来记录 → 「转账记录」页
  void _openRecords() {
    Navigator.of(context).push(AppPageRoute(
        builder: (_) => _ZfbBlackTransferRecordsPage(recommend: r)));
  }

  Future<void> _editRemark() async {
    final ok = await zfbBlackEditFriendRemark(context, r);
    if (ok && mounted) setState(() {});
  }

  Future<void> _confirmDelete() async {
    final ok = await _blackConfirmDialog(
      context,
      title: '删除好友',
      message: '将从通讯录移除此好友并隐藏其会话，\n本地历史记录保留。',
      confirmText: '确认',
    );
    if (ok == true && mounted) Navigator.pop(context, true);
  }
}

/// 修改好友备注弹窗（原版：居中白卡 273×167dp r12，标题加粗，
/// 描边输入框，取消/确认双按钮，确认蓝色）
Future<String?> _blackRemarkDialog(BuildContext context, String initial) {
  final ctrl = TextEditingController(text: initial);
  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'remark',
    barrierColor: const Color(0x80000000),
    transitionDuration: const Duration(milliseconds: 150),
    transitionBuilder: (ctx, animation, secondary, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (ctx, _, __) => _BlackScale(
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: Container(
            width: 273,
            height: 167,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const SizedBox(height: 19),
                const Text('修改好友备注',
                    style: TextStyle(
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 17),
                Container(
                  height: 34,
                  margin: const EdgeInsets.symmetric(horizontal: 17),
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: const Color(0xFFDDDDDD), width: 0.7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: TextField(
                    controller: ctrl,
                    autofocus: true,
                    maxLength: 20,
                    style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontFamily: 'SourceHanSans'),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      counterText: '',
                    ),
                  ),
                ),
                const Spacer(),
                const Divider(
                    height: 0.7,
                    thickness: 0.7,
                    color: Color(0xFFE5E5E5)),
                SizedBox(
                  height: 49,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            alignment: Alignment.center,
                            child: const Text('取消',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      Container(
                          width: 0.7, color: const Color(0xFFE5E5E5)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx, ctrl.text),
                          child: Container(
                            alignment: Alignment.center,
                            child: const Text('确认',
                                style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1677FF),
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
        ),
      ),
    ),
  );
}

/// 通用双按钮行（取消 / 确认）
Widget _dialogButtons(BuildContext ctx, {String confirmText = '确认'}) {
  return Row(
    children: [
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(ctx),
          child: Container(
            alignment: Alignment.center,
            child: const Text('取消',
                style: TextStyle(
                    fontSize: 18.5,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ),
      ),
      const SizedBox(
          width: 0.5, child: ColoredBox(color: Color(0xFFEDEDED))),
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(ctx, true),
          child: Container(
            alignment: Alignment.center,
            child: Text(confirmText,
                style: const TextStyle(
                    fontSize: 18.5,
                    color: Color(0xFF1677FF),
                    fontFamily: 'SourceHanSans')),
          ),
        ),
      ),
    ],
  );
}

/// 删除好友确认弹窗（原版：标题 + 两行说明 + 取消/确认）
Future<bool?> _blackConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = '确认',
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'confirm',
    barrierColor: Colors.black.withOpacity(0.32),
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (ctx, _, __) => _BlackScale(
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(ctx),
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: Container(
                width: 329,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(21.1, 31.1, 21.1, 22.3),
                      child: Column(
                        children: [
                          Text(title,
                              style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.0,
                                  color: Color(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                          const SizedBox(height: 19.7),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(message,
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.5,
                                    color: Color(0xFF666666),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                        height: 0.5,
                        child: ColoredBox(color: Color(0xFFEDEDED))),
                    SizedBox(
                      height: 48,
                      child: _dialogButtons(ctx, confirmText: confirmText),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

// ===================== 资料相关子页面（均按原版实测还原） =====================

/// 原版通用子页头部：白底 216px（123.4dp）、标题 36、返回箭头 36
Widget _blackSubHeader(BuildContext context, String title, {bool center = false}) {
  final padTop = _blackTopInset(context);
  final t = Text(title,
      style: const TextStyle(
          fontSize: 36,
          height: 1.0,
          color: Color(0xFF333333),
          fontFamily: 'SourceHanSans'));
  return Container(
    height: padTop + 96.5,
    color: Colors.white,
    padding: EdgeInsets.only(top: padTop + 16.7),
    child: Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(context),
          child: const SizedBox(
            width: 76.6,
            height: 79.8,
            child: Center(
              child: Icon(Icons.arrow_back_ios_new,
                  size: 36, color: Color(0xFF333333)),
            ),
          ),
        ),
        const SizedBox(width: 4),
        if (center) Expanded(child: Center(child: t)) else t,
        if (center) const SizedBox(width: 80),
      ],
    ),
  );
}

/// 更多资料（原版「示例好友2的个人资料」）
class _ZfbBlackMoreInfoPage extends StatelessWidget {
  const _ZfbBlackMoreInfoPage({required this.recommend});

  final ZfbBlackRecommend recommend;

  @override
  Widget build(BuildContext context) {
    final r = recommend;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F4),
      body: Column(
        children: [
          _blackPageHeader(context, '${zfbBlackRecName(r)}的个人资料'),
          const SizedBox(height: 7.2),
          _group([
            _kv('支付宝账户', r.alipayAccount),
            _kv('个性签名', r.signature),
            _realNameRow(),
          ]),
          const SizedBox(height: 7.8),
          _group([
            _kv('地区', r.region),
          ]),
        ],
      ),
    );
  }

  Widget _group(List<Widget> rows) => Container(
        color: Colors.white,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const SizedBox(
                    height: 0.6, child: ColoredBox(color: Color(0xFFF3F3F3))),
              rows[i],
            ],
          ],
        ),
      );

  /// 键值行：高 39.7dp，键 17.3dp #1A1A1A / 值 15.5dp #888
  Widget _kv(String k, String v) => SizedBox(
        height: 39.7,
        child: Padding(
          padding: const EdgeInsets.only(left: 15.2, right: 14.9),
          child: Row(
            children: [
              Text(k,
                  style: const TextStyle(
                      fontSize: 17.3,
                      height: 1.0,
                      color: Color(0xFF1A1A1A),
                      fontFamily: 'SourceHanSans')),
              const Spacer(),
              Text(v,
                  style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.0,
                      color: Color(0xFF888888),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ),
      );

  /// 真实姓名行：真实姓名 + 性别图标 + 「已认证」浅蓝胶囊（原版实测 173×43px）
  Widget _realNameRow() {
    final female = recommend.sex == 1;
    return SizedBox(
      height: 39.7,
      child: Padding(
        padding: const EdgeInsets.only(left: 15.2, right: 14.9),
        child: Row(
          children: [
            const Text('真实姓名',
                style: TextStyle(
                    fontSize: 17.3,
                    height: 1.0,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            Text(recommend.realName,
                style: const TextStyle(
                    fontSize: 15.5,
                    height: 1.0,
                    color: Color(0xFF888888),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(width: 7),
            Container(
              height: 14.3,
              padding: const EdgeInsets.symmetric(horizontal: 3.5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEDF4FF),
                borderRadius: BorderRadius.circular(7.15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(female ? '♀' : '♂',
                      style: TextStyle(
                          fontSize: 11,
                          height: 1.0,
                          fontWeight: FontWeight.w900,
                          color: female
                              ? const Color(0xFFC22BFF)
                              : const Color(0xFF2B7BFF),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 2.2),
                  Text(recommend.certText,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 动态页（空态：标题「动态」+ 返回按钮 + 空态图 + 文字「暂无动态」）
class _ZfbBlackMomentsPage extends StatelessWidget {
  const _ZfbBlackMomentsPage({required this.recommend});

  final ZfbBlackRecommend recommend;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F4),
      body: Column(
        children: [
          _blackPageHeader(context, '动态'),
          const Spacer(flex: 1),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 原版实测：60dp 圆角方框 + 三条横杠（前两条长、第三条短），灰色 #C8C8C8
              const SizedBox(
                width: 60,
                height: 60,
                child: CustomPaint(painter: _MomentsDocPainter()),
              ),
              const SizedBox(height: 29.5),
              const Text('暂无动态',
                  style: TextStyle(
                      fontSize: 15.5,
                      height: 1.0,
                      color: Color(0xFF8E8E8E),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
          const Spacer(flex: 1),
        ],
      ),
    );
  }
}

/// 原版「暂无动态」图标：圆角方框（线宽 6dp）+ 三条圆角横杠
class _MomentsDocPainter extends CustomPainter {
  const _MomentsDocPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 60.0;
    const grey = Color(0xFFC8C8C8);
    final stroke = Paint()
      ..color = grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6 * s
      ..strokeJoin = StrokeJoin.round;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(3 * s, 3 * s, 54 * s, 54 * s),
      Radius.circular(9 * s),
    );
    canvas.drawRRect(rect, stroke);

    final bar = Paint()
      ..color = grey
      ..style = PaintingStyle.fill;
    RRect b(double x, double y, double w) => RRect.fromRectAndRadius(
          Rect.fromLTWH(x * s, y * s, w * s, 5.4 * s),
          Radius.circular(2 * s),
        );
    canvas.drawRRect(b(13, 17.5, 34.5), bar);
    canvas.drawRRect(b(13, 30.8, 34.5), bar);
    canvas.drawRRect(b(13, 44.0, 23.5), bar);
  }

  @override
  bool shouldRepaint(_MomentsDocPainter oldDelegate) => false;
}

/// 资金往来记录（原版「转账记录」页）
class _ZfbBlackTransferRecordsPage extends StatefulWidget {
  const _ZfbBlackTransferRecordsPage({required this.recommend});

  final ZfbBlackRecommend recommend;

  @override
  State<_ZfbBlackTransferRecordsPage> createState() =>
      _ZfbBlackTransferRecordsPageState();
}

class _ZfbBlackTransferRecordsPageState
    extends State<_ZfbBlackTransferRecordsPage> {
  static const _chips = ['全部', '转入', '转出', '转账到卡'];
  int _filter = 0;

  ZfbBlackRecommend get r => widget.recommend;

  Contact get _contact => Contact(
        id: 'zfb_black_rec_${r.name}',
        name: r.name,
        avatar: r.avatar,
        wxId: r.alipayAccount,
        sex: r.sex,
      );

  /// 与本人相关的账单（原版按 billTitle 过滤）
  List<ZfbBill> get _bills {
    final all =
        ZfbBillStore.instance.bills.where((b) => b.title == r.name).toList();
    switch (_filter) {
      case 1:
        return all.where((b) => b.changeType == 1).toList();
      case 2:
        return all.where((b) => b.changeType == 0).toList();
      case 3:
        return all
            .where((b) => b.type == 2 && b.payNote.contains('卡'))
            .toList();
      default:
        return all;
    }
  }

  static String _money(int fen) {
    final s = (fen / 100).toStringAsFixed(2);
    return s;
  }

  static String _fmtTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String p(int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}';
  }

  static String _title(ZfbBill b) {
    switch (b.type) {
      case 1:
        return '红包-${b.title}';
      case 2:
        return '转账-${b.title}';
      default:
        return ZfbBillStore.listTitle(b);
    }
  }

  static String _sub(ZfbBill b) {
    final tail = b.type == 1 ? '红包' : (b.type == 2 ? '转账到户' : '');
    return tail.isEmpty ? b.payNote : '${b.payNote}-$tail';
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 原版「向TA转账」距屏底 41.5dp
    final btnBottom = safeBottom + 7.6 < 41.5 ? 41.5 : safeBottom + 7.6;
    final bills = _bills;
    final out = bills
        .where((b) => b.changeType == 0)
        .fold<int>(0, (s, b) => s + b.money);
    final income = bills
        .where((b) => b.changeType == 1)
        .fold<int>(0, (s, b) => s + b.money);
    final months = <int>[];
    for (final b in bills) {
      final m = DateTime.fromMillisecondsSinceEpoch(b.transferTime).month;
      if (!months.contains(m)) months.add(m);
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _blackPageHeader(context, '转账记录', center: true),
          // 筛选行：原版实测胶囊 57.3×26.9、间距 14、首胶囊左 15.8、字号 11.8
          Padding(
            padding: const EdgeInsets.only(top: 19.1, bottom: 18.7),
            child: SizedBox(
              height: 26.9,
              child: Row(
                children: [
                  const SizedBox(width: 15.8),
                  for (var i = 0; i < _chips.length; i++) ...[
                    if (i > 0) const SizedBox(width: 14),
                    _chip(_chips[i], i),
                  ],
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '筛选'),
                    child: const Row(
                      children: [
                        Text('筛选',
                            style: TextStyle(
                                fontSize: 11.8,
                                height: 1.0,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                        SizedBox(width: 2),
                        Icon(Icons.arrow_drop_down,
                            size: 12, color: Color(0xFF333333)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 23.9),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bills.isEmpty)
                        const SizedBox(
                          height: 150,
                          child: Center(
                            child: Text('没有找到相关转账记录',
                                style: TextStyle(
                                    fontSize: 13,
                                    height: 1.0,
                                    color: Color(0xFF999999),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        )
                      else
                        for (var i = 0; i < months.length; i++) ...[
                          _monthHeader(months[i], out, income),
                          for (final b in bills.where((b) =>
                              DateTime.fromMillisecondsSinceEpoch(
                                      b.transferTime)
                                  .month ==
                              months[i]))
                            _recordRow(b),
                        ],
                    ],
                  ),
                ),
                // 「查看更早的账单」在卡片外
                Padding(
                  padding: const EdgeInsets.only(top: 22.1),
                  child: Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '没有更早的账单了'),
                      child: const Text('查看更早的账单',
                          style: TextStyle(
                              fontSize: 13.2,
                              height: 1.0,
                              color: Color(0xFF1677FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            // 原版实测：距屏幕左右各 36px，即 12dp
            padding: EdgeInsets.fromLTRB(12, 0, 12, btnBottom),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openTransfer,
              child: Container(
                height: 43,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF1677FF),
                  borderRadius: BorderRadius.circular(21.5),
                ),
                child: const Text('向TA转账',
                    style: TextStyle(
                        fontSize: 14,
                        height: 1.0,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 筛选胶囊：原版实测 57.3×26.9、圆角 13.4、白底无描边；
  /// 选中仅蓝字(#1468DD)，无下划线；未选中 #333333
  Widget _chip(String label, int index) {
    final active = _filter == index;
    const blue = Color(0xFF1468DD);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _filter = index),
      child: Container(
        width: 57.3,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13.4),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11.8,
                height: 1.0,
                fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                color: active ? blue : const Color(0xFF333333),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _monthHeader(int month, int out, int income) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 14.3, top: 18),
          child: Text('$month月',
              style: const TextStyle(
                  fontSize: 19.3,
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 14, top: 13),
          child: Row(
            children: [
              Text('支出 ¥${_money(out)}',
                  style: const TextStyle(
                      fontSize: 10.2,
                      height: 1.0,
                      color: Color(0xFF666666),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 16),
              Text('收入 ¥${_money(income)}',
                  style: const TextStyle(
                      fontSize: 10.2,
                      height: 1.0,
                      color: Color(0xFF666666),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ),
        // 原版：首条记录距「支出/收入」行 13.3dp
        const SizedBox(height: 13.3),
      ],
    );
  }

  Widget _recordRow(ZfbBill b) {
    final negative = b.changeType == 0;
    return SizedBox(
      height: 69,
      // 原版实测三行：标题 ink 中心 +18.8、副标题 +40.5、时间 +54.1（相对条目顶部）
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 13.4),
          Padding(
            padding: const EdgeInsets.only(top: 9.6),
            child: ClipOval(
              child: avatarImage(b.head.isEmpty ? r.avatar : b.head,
                  width: 28.7, height: 28.7),
            ),
          ),
          const SizedBox(width: 9.6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12.2, right: 14.3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(_title(b),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13.2,
                                height: 1.0,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                      const SizedBox(width: 8),
                      Text('${negative ? '-' : '+'}${_money(b.money)}',
                          style: const TextStyle(
                              fontSize: 13.2,
                              height: 1.0,
                              color: Color(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(_sub(b),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 10.2,
                          height: 1.0,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 3.3),
                  Text(_fmtTime(b.transferTime),
                      maxLines: 1,
                      style: const TextStyle(
                          fontSize: 10.2,
                          height: 1.0,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openTransfer() {
    Navigator.of(context).push(
      AppPageRoute(builder: (_) => ZfbCreateTransMoney1Page(peer: _contact)),
    );
  }
}

/// 分享名片 → 选择好友（原版「选择好友」）
class _ZfbBlackSharePickPage extends StatelessWidget {
  const _ZfbBlackSharePickPage({required this.recommend});

  final ZfbBlackRecommend recommend;

  @override
  Widget build(BuildContext context) {
    final friends = ZfbBlackMsgStore.instance.friends;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F4),
      body: _BlackScale(
        child: Column(
          children: [
            _blackSubHeader(context, '选择好友'),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 33),
              child: Text(
                  '选择好友，将${recommend.name}的模拟名片发送到和TA的聊天',
                  style: const TextStyle(
                      fontSize: 23,
                      height: 1.4,
                      color: Color(0xFF999999),
                      fontFamily: 'SourceHanSans')),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: friends.length,
                itemBuilder: (_, i) {
                  final c = friends[i];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Navigator.pop(context);
                      showAppToast(context, '已发送名片');
                    },
                    child: Container(
                      color: Colors.white,
                      height: 115,
                      padding: const EdgeInsets.symmetric(horizontal: 28.6),
                      child: Row(
                        children: [
                          avatarImage(c.avatar, width: 73, height: 73),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(c.name,
                                style: const TextStyle(
                                    fontSize: 32.5,
                                    height: 1.0,
                                    color: Color(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          Image.asset('assets/img/zfb_msg_chevron.png',
                              width: 12, height: 12, fit: BoxFit.contain),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

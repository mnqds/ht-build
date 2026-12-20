import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_official_icon_page.dart';
import '../../res/app_transitions.dart';

/// 原 App 的「创建单聊 / 创建群聊 / 批量新建好友」弹窗。
/// 对标 dialog_wechat_create_single_chat.xml / create_group.xml / create_friend_num.xml。

TextStyle get _labelStyle => TextStyle(fontSize: 11, color: dc(0xFF333333), fontFamily: 'SourceHanSans');

/// 预设头像（原 App「自动获取」循环切换；静态模拟器随机用户池也用这组头像）
const List<String> _presetAvatars = [
  RImg.iconWechatDefaultHeadImage,
  RImg.iconHeadPortrait,
  RImg.icMoreHeadPortrait,
];

final Random _random = Random();

/// 随机头像池：晒一晒 APK 的 300 张头像（assets/images/avatar/random/1.jpg ~ 300.jpg）
/// 首次调用时延迟加载，之后缓存。
List<String>? _randomAvatars;
List<String> get randomAvatars {
  if (_randomAvatars != null) return _randomAvatars!;
  _randomAvatars = List.generate(300, (i) => 'assets/images/avatar/random/${i + 1}.jpg');
  return _randomAvatars!;
}

/// 昵称库 / 真实姓名库 / 地址库（晒一晒 APK 文本资源，延迟加载）
List<String>? _nicknames;
List<String> get nicknames {
  if (_nicknames != null) return _nicknames!;
  rootBundle.loadString('assets/text/nickname.txt').then((s) {
    _nicknames = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  return _nicknames ?? [];
}

List<String>? _realNames;
List<String> get realNames {
  if (_realNames != null) return _realNames!;
  rootBundle.loadString('assets/text/realname.txt').then((s) {
    _realNames = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  return _realNames ?? [];
}

List<String>? _addresses;
List<String> get addresses {
  if (_addresses != null) return _addresses!;
  rootBundle.loadString('assets/text/address.txt').then((s) {
    _addresses = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  return _addresses ?? [];
}

/// 备注库（原版随机填充的备注名，如：老爸）
List<String>? _remarks;
List<String> get remarks {
  if (_remarks != null) return _remarks!;
  rootBundle.loadString('assets/text/remark.txt').then((s) {
    _remarks = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  return _remarks ?? [];
}

/// 在 app 启动时预加载文本资源（main() 调用）
void preloadTextAssets() {
  // 异步触发加载，不阻塞 UI
  rootBundle.loadString('assets/text/nickname.txt').then((s) {
    _nicknames = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  rootBundle.loadString('assets/text/realname.txt').then((s) {
    _realNames = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  rootBundle.loadString('assets/text/address.txt').then((s) {
    _addresses = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
  rootBundle.loadString('assets/text/remark.txt').then((s) {
    _remarks = s.split('\n').where((e) => e.trim().isNotEmpty).toList();
  });
}

/// 确保昵称库已加载完毕（一键点赞等同步消费方需先 await，
/// 避免首次使用时异步加载未完成而回落到姓名拼接）
Future<void> ensureNicknamesLoaded() async {
  _nicknames ??= await rootBundle
      .loadString('assets/text/nickname.txt')
      .then((s) => s.split('\n').where((e) => e.trim().isNotEmpty).toList());
}

/// 首次启动随机初始化「我」的资料：头像从晒一晒头像库随机、
/// 昵称从昵称库随机、微信号按原规则随机生成。
/// 已设置过（含持久化恢复）的字段不覆盖。main() 在 loadAll 之后调用。
Future<void> ensureRandomWxProfile() async {
  await ensureNicknamesLoaded();
  final p = WxProfileStore.instance;
  var changed = false;
  if (p.avatar.isEmpty || p.avatar == RImg.iconWechatDefaultHeadImage) {
    p.avatar = randomAvatars[_random.nextInt(randomAvatars.length)];
    changed = true;
  }
  if (p.name.trim().isEmpty) {
    final nicks = nicknames;
    if (nicks.isNotEmpty) {
      p.name = nicks[_random.nextInt(nicks.length)].trim();
      changed = true;
    }
  }
  if (p.wxId.trim().isEmpty) {
    p.wxId = genRandomWxId();
    changed = true;
  }
  if (changed) p.notifyListeners(); // 触发一次持久化 + 页面刷新
}

/// 微信号随机生成（严格对标原 AddFriendActivity.saveMembers：
/// "wxid_" + 14 位循环，每位取随机数 >2（70%）拼小写字母 a-z，否则（30%）拼数字 0-9）
String genRandomWxId() {
  final sb = StringBuffer('wxid_');
  for (var i = 0; i < 14; i++) {
    if (_random.nextInt(10) > 2) {
      sb.write(String.fromCharCode(97 + _random.nextInt(26)));
    } else {
      sb.write(_random.nextInt(10));
    }
  }
  return sb.toString();
}

const List<String> _surnames = [
  '王', '李', '张', '刘', '陈', '杨', '赵', '黄', '周', '吴',
  '徐', '孙', '胡', '朱', '高', '林', '何', '郭', '马', '罗',
  '梁', '宋', '郑', '谢', '韩', '唐', '冯', '于', '董', '萧',
];

const List<String> _givenNames = [
  '伟', '芳', '娜', '敏', '静', '丽', '强', '磊', '军', '洋',
  '勇', '艳', '杰', '娟', '涛', '明', '超', '霞', '平', '刚',
  '文', '辉', '建华', '建国', '玉兰', '晓东', '海燕', '子涵', '欣怡',
  '梓萱', '浩然', '雨泽', '思琪', '梦洁', '雪婷', '鹏飞', '佳琪', '若曦',
];

/// 生成 [n] 个不重名的随机用户（静态模拟 getRandomUsers 联网返回）
/// 头像和昵称来自晒一晒 APK 的随机头像库（300 张）和昵称库（5000 条）。
/// 若昵称库尚未加载完成，回退到内置姓氏+名字组合。
List<Contact> buildRandomUsers(int n, {required String idPrefix}) {
  final used = <String>{};
  final list = <Contact>[];
  final avatars = randomAvatars;
  final nicks = nicknames;
  final addrs = addresses;
  var guard = 0;
  while (list.length < n && guard < n * 50) {
    guard++;
    String name;
    if (nicks.isNotEmpty) {
      name = nicks[_random.nextInt(nicks.length)].trim();
    } else {
      name =
          _surnames[_random.nextInt(_surnames.length)] +
          _givenNames[_random.nextInt(_givenNames.length)];
    }
    if (!used.add(name)) continue;
    final avatar = avatars[_random.nextInt(avatars.length)];
    list.add(Contact(
      id: '${idPrefix}_${DateTime.now().millisecondsSinceEpoch}_${list.length}',
      name: name,
      avatar: avatar,
      wxId: genRandomWxId(),
      region: addrs.isNotEmpty
          ? addrs[_random.nextInt(addrs.length)].trim()
          : '中国大陆',
      sign: 'To be or not to be,that is the question',
    ));
  }
  return list;
}

// ---------------- 创建单聊（是否新好友） ----------------
Future<void> showCreateSingleChatDialog(BuildContext context) async {
  // 昵称从昵称库随机一个预填，用户可直接使用或修改
  await ensureNicknamesLoaded();
  final nicks = nicknames;
  final nameCtrl = TextEditingController(
    text: nicks.isNotEmpty ? nicks[_random.nextInt(nicks.length)].trim() : '',
  );
  var isNew = true;
  // 头像自动从晒一晒头像库随机选一个，不需要用户手动点（仍可点开更换）
  var avatar = randomAvatars[_random.nextInt(randomAvatars.length)];
  final ok = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => _baseDialog(
      ctx,
      fields: [
        _AvatarPicker(
          initial: avatar,
          onChanged: (v) => avatar = v,
        ),
        _fieldRow('昵称:', nameCtrl),
        _switchRow('是否为新好友', isNew, (v) => isNew = v),
      ],
      confirmText: '确定',
      onConfirm: () {
        if (avatar.isEmpty) {
          showAppToast(ctx, '请选择头像');
          return;
        }
        if (nameCtrl.text.trim().isEmpty) {
          showAppToast(ctx, '请输入昵称');
          return;
        }
        Navigator.pop(ctx, true);
      },
    ),
  );
  if (ok != true) return;
  final name = nameCtrl.text.trim();
  if (name.isEmpty) return;
  final id = 'gen_single_${DateTime.now().millisecondsSinceEpoch}';
  // 原 a.java saveInfo：插 wechat_member_info（中国大陆 / 固定签名）
  final contact = Contact(
    id: id,
    name: name,
    avatar: avatar,
    wxId: genRandomWxId(),
    region: '中国大陆',
    sign: 'To be or not to be,that is the question',
  );
  final store = WxChatStore.instance;
  store.addContact(contact);
  store.addFriends([contact]); // 桌面创建的单聊同步进通讯录
  // isNew=true：欢迎语 + 时间条 + UNREAD_NUM=1
  const welcome = '我通过了你的朋友验证请求，现在我们可以开始聊天了';
  final messages = isNew
      ? <ChatMessage>[
          ChatMessage(
            id: '${id}_time',
            type: MsgType.timeTip,
            text: weChatTimeFormat2(DateTime.now()),
          ),
          ChatMessage(id: '${id}_welcome', senderId: id, text: welcome),
        ]
      : <ChatMessage>[];
  store.addSession(ChatSession(
    id: id,
    contactId: id,
    timeText: '刚刚',
    chatType: ChatType.single,
    unread: isNew ? 1 : 0,
    lastDigest: isNew ? welcome : '',
    messages: messages,
  ));
}

// ---------------- 创建群聊（群昵称 + 真实人数 + 显示人数） ----------------
Future<void> showCreateGroupDialog(BuildContext context) async {
  final nameCtrl = TextEditingController(text: '小微群聊');
  final memberCtrl = TextEditingController(text: '10');
  final showCtrl = TextEditingController(text: '10');
  final ok = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => _baseDialog(
      ctx,
      fields: [
        _fieldRow('群昵称:', nameCtrl, hint: '（可选）'),
        _fieldRow('群人数(真实数量不包括自己):', memberCtrl, number: true),
        _fieldRow('群人数(显示数量):', showCtrl, number: true),
      ],
      confirmText: '创建群聊',
      cancelText: '取消创建',
      onConfirm: () => Navigator.pop(ctx, true),
    ),
  );
  if (ok != true) return;
  final name = nameCtrl.text.trim();
  if (name.isEmpty) return;
  final realNum = int.tryParse(memberCtrl.text.trim()) ?? 0;
  final showNum = int.tryParse(showCtrl.text.trim()) ?? 0;
  if (realNum <= 0) return;
  final id = 'gen_group_${DateTime.now().millisecondsSinceEpoch}';
  // 原 c/d.java：getRandomUsers(2, 真实人数)，群成员入 wechat_group_members
  final members = buildRandomUsers(realNum, idPrefix: '${id}_m');
  final group = Contact(
    id: id,
    name: name,
    isGroup: true,
    memberIds: [for (final m in members) m.id],
    showMemberNum: showNum,
  );
  final store = WxChatStore.instance;
  for (final m in members) {
    store.addContact(m);
  }
  store.addContact(group);
  store.addSession(ChatSession(
    id: id,
    contactId: id,
    timeText: '刚刚',
    isGroup: true,
    chatType: ChatType.group,
    showMemberNum: showNum,
    lastDigest: '',
  ));
}

// ---------------- 批量新建好友（近三天/三天前） ----------------
Future<void> showBatchFriendDialog(BuildContext context,
    {bool inThreeDay = true}) async {
  final numCtrl = TextEditingController();
  final ok = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => _baseDialog(
      ctx,
      fields: [
        _fieldRow('批量好友个数:', numCtrl, number: true),
      ],
      confirmText: '确定',
      onConfirm: () {
        final n = int.tryParse(numCtrl.text.trim()) ?? 0;
        if (n <= 0) {
          showAppToast(ctx, '请输入合法的人数个数~');
          return;
        }
        Navigator.pop(ctx, true);
      },
    ),
  );
  if (ok != true) return;
  final n = int.tryParse(numCtrl.text.trim()) ?? 0;
  if (n <= 0) return;
  // 原 saveMembers：批量插入固定 isAdd=0 / applyNote=我是name
  final ts = DateTime.now().millisecondsSinceEpoch;
  final users = buildRandomUsers(n, idPrefix: 'gen_newfriend_$ts');
  final records = [
    for (final u in users)
      u.copyWith(
        isAdded: false,
        inThreeDay: inThreeDay,
        outThreeDay: !inThreeDay,
        applyNote: '我是${u.name}',
        region: '中国大陆',
        sign: 'To be or not to be,that is the question',
      ),
  ];
  WxChatStore.instance.addNewFriends(records);
}

// ---------------- 创建公众号（常用图标 + 消息内容 + 蓝色/免打扰/置顶） ----------------
Future<void> showCreateOffcialAccountDialog(BuildContext context,
    {ChatSession? existing}) async {
  final store = WxChatStore.instance;
  final existingContact =
      existing == null ? null : store.contactOf(existing.contactId);
  final nameCtrl = TextEditingController(text: existingContact?.name ?? '');
  final contentCtrl = TextEditingController(text: existing?.lastDigest ?? '');
  var blue = existingContact?.blueName ?? false;
  var noDisturb = existing?.muted ?? false;
  var top = existing?.pinned ?? false;
  // 原校验：无头像 failToast「请选择头像」；编辑态头像已存在
  var avatar = existingContact?.avatar ?? '';
  final ok = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => _baseDialog(
      ctx,
      fields: [
        _AvatarPicker(
          initial: avatar.isEmpty ? RImg.iconWechatDefaultHeadImage : avatar,
          netLabel: '常用图标',
          onPickedTitle: (t) => nameCtrl.text = t,
          onChanged: (v) => avatar = v,
          onNetPick: () async {
            final picked = await Navigator.of(ctx).push<(String, String)>(
              AppPageRoute(builder: (_) => const WxOfficialIconPage()),
            );
            if (picked == null) return null;
            return (path: picked.$1, title: picked.$2);
          },
        ),
        _fieldRow('昵称:', nameCtrl),
        _fieldRow('消息内容:', contentCtrl),
        _switchRow('设为蓝色字体', blue, (v) => blue = v),
        _switchRow('免打扰', noDisturb, (v) => noDisturb = v),
        _switchRow('是否置顶', top, (v) => top = v),
      ],
      confirmText: '确定',
      onConfirm: () {
        if (avatar.isEmpty) {
          showAppToast(ctx, '请选择头像');
          return;
        }
        if (nameCtrl.text.trim().isEmpty) {
          showAppToast(ctx, '请输入名称');
          return;
        }
        Navigator.pop(ctx, true);
      },
    ),
  );
  if (ok != true) return;
  store.upsertOfficialAccount(
    existingId: existing?.id,
    name: nameCtrl.text.trim(),
    avatar: avatar,
    digest: contentCtrl.text.trim(),
    blueFont: blue,
    muted: noDisturb,
    pinned: top,
  );
}

// ---------------- 修改/添加单个新朋友（备注 + 是否已添加） ----------------
Future<void> showAddFriendSingleDialog(
  BuildContext context, {
  Contact? contact,
  bool inThreeDay = true,
  bool isMeAdd = false,
}) async {
  final nameCtrl = TextEditingController(text: contact?.name ?? '');
  final remarkCtrl = TextEditingController(text: contact?.nickName ?? '');
  var added = true; // sb2 slideButton 默认 checked=true
  var avatar = contact?.avatar ?? ''; // 未选择（i==null → 请选择头像）
  final ok = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => _baseDialog(
      ctx,
      fields: [
        _AvatarPicker(
          initial:
              avatar.isEmpty ? RImg.iconWechatDefaultHeadImage : avatar,
          onChanged: (v) => avatar = v,
        ),
        _fieldRow('昵称:', nameCtrl),
        _fieldRow('备注:', remarkCtrl),
        _switchRow('是否已添加', added, (v) => added = v,
            activeTrackColor: const Color(0xFFFAD956)),
      ],
      confirmText: '确定',
      onConfirm: () {
        if (avatar.isEmpty) {
          showAppToast(ctx, '请选择头像');
          return;
        }
        if (nameCtrl.text.trim().isEmpty) {
          showAppToast(ctx, '请输入昵称');
          return;
        }
        Navigator.pop(ctx, true);
      },
    ),
  );
  if (ok != true) return;
  final name = nameCtrl.text.trim();
  if (name.isEmpty) return;
  final remark = remarkCtrl.text.trim();
  if (contact != null) {
    // 以原对象为基准 copyWith，保证 isAdded/hasState/state* 等字段零丢失
    WxChatStore.instance.updateFriend(
      contact.id,
      contact.copyWith(
        name: name,
        avatar: avatar,
        nickName: remark.isEmpty ? null : remark,
        clearNickName: remark.isEmpty,
        isAdded: added,
      ),
    );
  } else {
    final id = 'gen_newfriend_${DateTime.now().millisecondsSinceEpoch}';
    final c = Contact(
      id: id,
      name: name,
      avatar: avatar,
      wxId: genRandomWxId(),
      nickName: remark.isEmpty ? null : remark,
      region: '中国大陆',
      sign: 'To be or not to be,that is the question',
      applyNote: '我是$name',
      isAdded: added,
      isMeAdd: isMeAdd,
      inThreeDay: inThreeDay,
      outThreeDay: !inThreeDay,
    );
    WxChatStore.instance.addNewFriend(c);
  }
}

// ---------------- 修改联系人资料（对标 dialog_wechat_address_book_detail_info.xml / tb2） ----------------
Future<void> showEditContactInfoDialog(
  BuildContext context, {
  required Contact contact,
}) async {
  final nameCtrl = TextEditingController(text: contact.name);
  final remarkCtrl = TextEditingController(text: contact.nickName ?? '');
  final phoneCtrl = TextEditingController(text: contact.phone ?? '');
  final wxIdCtrl = TextEditingController(text: contact.wxId ?? '');
  final applyCtrl = TextEditingController(text: contact.applyNote ?? '');
  final areaCtrl = TextEditingController(text: contact.region ?? '');
  final signCtrl = TextEditingController(text: contact.sign ?? '');
  final videoNameCtrl =
      TextEditingController(text: contact.videoAccountName ?? '');
  var avatar = contact.avatar;
  var sex = contact.sex; // 0=男 1=女
  // 参考图字段：朋友圈显示（默认开）/ 视频号显示（默认关）
  var showMoment = contact.showMoment;
  var showVideoAccount = contact.showVideoAccount;

  final ok = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => _baseDialog(
      ctx,
      fields: [
        _AvatarPicker(initial: avatar, onChanged: (v) => avatar = v),
        _sexRow(sex, (v) => sex = v),
        _fieldRow('昵称:', nameCtrl),
        _fieldRow('备注:', remarkCtrl),
        _fieldRow('手机号:', phoneCtrl, number: true),
        _fieldRow('微信号:', wxIdCtrl),
        _fieldRow('申请:', applyCtrl),
        _fieldRow('地区:', areaCtrl),
        _fieldRow('签名:', signCtrl),
        // 参考图（iOS）：签名之后是 朋友圈显示 / 视频号显示 两个开关 + 视频号名称
        _switchRow('朋友圈显示', showMoment, (v) => showMoment = v,
            afterLabel: true, activeTrackColor: const Color(0xFF07C160)),
        _switchRow('视频号显示', showVideoAccount, (v) => showVideoAccount = v,
            afterLabel: true, activeTrackColor: const Color(0xFF07C160)),
        _fieldRow('视频号名称:', videoNameCtrl),
      ],
      confirmText: '确定',
      onConfirm: () {
        // 原 tb2$b：昵称空 → failToastShort「请输入昵称」，不保存不关闭
        if (nameCtrl.text.trim().isEmpty) {
          showAppToast(ctx, '请输入昵称');
          return;
        }
        Navigator.pop(ctx, true);
      },
    ),
  );
  if (ok != true) return;

  final name = nameCtrl.text.trim();
  final remark = remarkCtrl.text.trim();
  final phone = phoneCtrl.text.trim();
  final wxId = wxIdCtrl.text.trim();
  final apply = applyCtrl.text.trim();
  final area = areaCtrl.text.trim();
  final sign = signCtrl.text.trim();
  final videoName = videoNameCtrl.text.trim();

  // 原两条 update SQL：wechat_group_members / wechat_member_info 字段全覆盖。
  // 全字段显式构造：未编辑字段（isAdded/hasState/state* 等）原样透传，
  // 被清空的字段（sign/region/phone/applyNote）真正置 null。
  WxChatStore.instance.updateFriend(
    contact.id,
    Contact(
      id: contact.id,
      name: name,
      avatar: avatar,
      wxId: wxId.isEmpty ? null : wxId,
      sign: sign.isEmpty ? null : sign,
      region: area.isEmpty ? null : area,
      isGroup: contact.isGroup,
      memberIds: contact.memberIds,
      blueName: contact.blueName,
      // 原备注空则 setNickName(null)
      nickName: remark.isEmpty ? null : remark,
      realName: contact.realName,
      phone: phone.isEmpty ? null : phone,
      applyNote: apply.isEmpty ? null : apply,
      sex: sex,
      // 星标字段不在本弹窗内编辑，保持原值透传
      isStar: contact.isStar,
      showMemberNum: contact.showMemberNum,
      isAdded: contact.isAdded,
      isMeAdd: contact.isMeAdd,
      inThreeDay: contact.inThreeDay,
      outThreeDay: contact.outThreeDay,
      hasState: contact.hasState,
      statePic: contact.statePic,
      stateContent: contact.stateContent,
      stateAddress: contact.stateAddress,
      stateBackground: contact.stateBackground,
      // 参考图新增字段：朋友圈显示 / 视频号显示 / 视频号名称
      showMoment: showMoment,
      showVideoAccount: showVideoAccount,
      videoAccountName: videoName.isEmpty ? null : videoName,
    ),
  );
}

/// 性别单选（原 dialog 的 RadioGroup：男默认选中 / 女 marginStart 50，
/// RadioButton tint 取应用主题 colorAccent #F9C052）
Widget _sexRow(int sex, ValueChanged<int> onChanged) {
  return StatefulBuilder(
    builder: (context, setState) => Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _sexItem('男', sex == 0, () {
            setState(() => sex = 0);
            onChanged(0);
          }),
          const SizedBox(width: 50),
          _sexItem('女', sex == 1, () {
            setState(() => sex = 1);
            onChanged(1);
          }),
        ],
      ),
    ),
  );
}

Widget _sexItem(String label, bool selected, VoidCallback onTap) {
  const accent = Color(0xFFF9C052); // 原 colorAccent
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Material RadioButton：18 外环 + 10 内圆点
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.transparent,
            border: Border.all(
              color: selected ? accent : dc(0xFFB0B0B0),
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? accent : Colors.transparent,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: dc(0xFF333333),
                fontFamily: 'SourceHanSans')),
      ],
    ),
  );
}

// ---------------- 通用弹窗骨架 ----------------
Widget _baseDialog(
  BuildContext ctx, {
  required List<Widget> fields,
  required String confirmText,
  String cancelText = '取消',
  required VoidCallback onConfirm,
}) {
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
            // 字段区限高可滚动：字段多（修改资料弹窗 11 行）+ 弹出软键盘时
            // 仍可滚到最底部字段，避免 Column 溢出
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: max(
                    200.0,
                    MediaQuery.of(ctx).size.height -
                        MediaQuery.of(ctx).viewInsets.bottom -
                        160),
              ),
              child: SingleChildScrollView(
                child: Column(children: fields),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 0.5, thickness: 0.5, color: dc(0xFFEEEEEE)),
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: _btn(cancelText, dc(0xFF888888),
                      () => Navigator.pop(ctx)),
                ),
                Container(width: 0.5, color: dc(0xFFEEEEEE)),
                Expanded(
                  child: _btn(confirmText, dc(0xFF333333), onConfirm),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _fieldRow(String label, TextEditingController ctrl,
    {bool number = false, String? hint}) {
  // 原 bg_wechat_chat_stroke_rect_4_707070：0.33dp 描边 #707070 圆角4，高33（长文本可换行撑开）
  return Container(
    constraints: const BoxConstraints(minHeight: 33),
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: BoxDecoration(
      border: Border.all(color: dc(0xFF707070), width: 0.5),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Row(
      children: [
        const SizedBox(width: 4),
        Text(label, style: _labelStyle),
        const SizedBox(width: 4),
        Expanded(
          child: TextField(
            controller: ctrl,
            keyboardType: number ? TextInputType.number : TextInputType.text,
            style: _labelStyle,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              hintText: hint,
              hintStyle: _labelStyle,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _switchRow(String label, bool initial, ValueChanged<bool> onChanged,
    {Color? activeTrackColor,
    bool afterLabel = false}) {
  // 原星标行 ll_star：SwitchButton 55×33 marginStart20 marginEnd5 紧跟标签，不贴右
  return StatefulBuilder(
    builder: (context, setState) => Container(
      constraints: const BoxConstraints(minHeight: 33),
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070), width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: afterLabel
          ? Row(
              children: [
                const SizedBox(width: 4),
                Text(label, style: _labelStyle),
                const SizedBox(width: 20),
                Transform.scale(
                  scale: 0.78,
                  child: Switch(
                    value: initial,
                    onChanged: (v) {
                      setState(() => initial = v);
                      onChanged(v);
                    },
                    activeTrackColor: activeTrackColor ?? dc(0xFF283149),
                    inactiveTrackColor: dc(0xFFDDDDDD),
                    activeColor: Colors.white,
                    inactiveThumbColor: Colors.white,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                const SizedBox(width: 4),
                Expanded(child: Text(label, style: _labelStyle)),
                Transform.scale(
                  scale: 0.78,
                  child: Switch(
                    value: initial,
                    onChanged: (v) {
                      setState(() => initial = v);
                      onChanged(v);
                    },
                    activeTrackColor: activeTrackColor ?? dc(0xFF283149),
                    inactiveTrackColor: dc(0xFFDDDDDD),
                    activeColor: Colors.white,
                    inactiveThumbColor: Colors.white,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 5),
              ],
            ),
    ),
  );
}

Widget _btn(String text, Color color, VoidCallback onTap) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      alignment: Alignment.center,
      child: Text(text,
          style: TextStyle(fontSize: 11, color: color, fontFamily: 'SourceHanSans')),
    ),
  );
}

/// 头像选择（自动获取循环切换 / 从相册真实选择）。
/// [onNetPick] 非空时左侧按钮走自定义选择（公众号「常用图标」），
/// 返回 (资源路径, 名称)；名称通过 [onPickedTitle] 同步回填昵称框。
class _AvatarPicker extends StatefulWidget {
  final String initial;
  final ValueChanged<String> onChanged;
  final String netLabel;
  final Future<({String path, String? title})?> Function()? onNetPick;
  final ValueChanged<String>? onPickedTitle;
  const _AvatarPicker({
    required this.initial,
    required this.onChanged,
    this.netLabel = '自动获取',
    this.onNetPick,
    this.onPickedTitle,
  });
  @override
  State<_AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<_AvatarPicker> {
  late int _index;
  late String _current;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
    _index = _presetAvatars.indexOf(widget.initial);
    if (_index < 0) _index = 0;
  }

  Future<void> _onNetTap() async {
    if (widget.onNetPick != null) {
      final r = await widget.onNetPick!();
      if (r == null) return;
      setState(() => _current = r.path);
      widget.onChanged(r.path);
      if (r.title != null) widget.onPickedTitle?.call(r.title!);
      return;
    }
    // 自动获取：从晒一晒头像库随机取一张 + 随机昵称回填
    final avatars = randomAvatars;
    final nicks = nicknames;
    final avatar = avatars[_random.nextInt(avatars.length)];
    final name = nicks.isNotEmpty
        ? nicks[_random.nextInt(nicks.length)].trim()
        : null;
    setState(() => _current = avatar);
    widget.onChanged(avatar);
    if (name != null) widget.onPickedTitle?.call(name);
  }

  @override
  Widget build(BuildContext context) {
    // 原 XML：头像 marginTop16，img_net/img_local marginTop26（按钮顶部低于头像顶部10dp）
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _action(RImg.iconWechatCreateSingleNetImage, widget.netLabel,
                _onNetTap),
          ),
          const SizedBox(width: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: avatarImage(_current, width: 80, height: 80),
          ),
          const SizedBox(width: 24),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _action(RImg.iconWechatCreateSingleLocalImage, '从相册选择',
                () {
              HapticFeedback.selectionClick();
              _pickFromGallery();
            }),
          ),
        ],
      ),
    );
  }

  /// 从相册选择：调用系统相册真实选图
  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
      if (picked == null || !mounted) return;
      setState(() => _current = picked.path);
      widget.onChanged(picked.path);
    } catch (_) {
      // 模拟器无相册等异常场景忽略
    }
  }

  Widget _action(String icon, String label, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          // 原 img_net/img_local：39×39 浅灰椭圆底 + padding 8
          Container(
            width: 39,
            height: 39,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: dc(0xFFF1F1F1),
              shape: BoxShape.circle,
            ),
            child:
                Image.asset(icon, width: 23, height: 23, fit: BoxFit.contain),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: label == '从相册选择' ? 10 : 9,
                  color: dc(0xFF666666),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }
}

// ---------------- 红点设置（原 f62 底部弹窗 + YGKeyBoardView） ----------------

Color get _unreadSelectedBg => dc(0xFF283149); // dialog_red_count_chat
Color get _unreadGreyText => dc(0xFF676767);

/// 显示红点设置弹窗。回调 (聊天未读, 通讯录红点, 朋友圈红点)，空输入按 0。
Future<void> showWxUnreadCountDialog(
  BuildContext context, {
  required void Function(int chat, int address, int moments) onConfirm,
}) async {
  await showAppSheet<void>(
    context: context,
    backgroundColor: dcCard,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
    ),
    builder: (ctx) => _UnreadCountPanel(onConfirm: onConfirm),
  );
}

class _UnreadCountPanel extends StatefulWidget {
  final void Function(int chat, int address, int moments) onConfirm;
  const _UnreadCountPanel({required this.onConfirm});

  @override
  State<_UnreadCountPanel> createState() => _UnreadCountPanelState();
}

class _UnreadCountPanelState extends State<_UnreadCountPanel> {
  // 原 reset()：s/t/u 均置 -1，默认选中第 0 段
  final List<int> _values = [-1, -1, -1];
  int _current = 0;
  String _input = '';

  static const _labels = ['聊天未读消息', '通讯录红点', '朋友圈红点'];

  void _persistInput() {
    _values[_current] = _input.isEmpty ? -1 : (int.tryParse(_input) ?? -1);
  }

  void _selectSegment(int i) {
    setState(() {
      _persistInput();
      _current = i;
      _input = _values[i] >= 0 ? '${_values[i]}' : '';
    });
  }

  void _onKey(String k) {
    setState(() => _input += k);
  }

  void _onDelete() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  void _onNextOrDone() {
    _persistInput();
    if (_current < 2) {
      _selectSegment(_current + 1);
      return;
    }
    // 原 onKeyDoneClicked：空值按 0
    final chat = _values[0] >= 0 ? _values[0] : 0;
    final address = _values[1] >= 0 ? _values[1] : 0;
    final moments = _values[2] >= 0 ? _values[2] : 0;
    Navigator.pop(context);
    widget.onConfirm(chat, address, moments);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          // 三段 87×42 紧挨横排
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++) _segment(i),
            ],
          ),
          // 只读数字输入框（34 高，17sp #343436，左右 17 padding，hint 0）
          Container(
            height: 34,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Text(
              _input.isEmpty ? '0' : _input,
              style: TextStyle(
                fontSize: 17,
                color: _input.isEmpty
                    ? dc(0xFFB2B2B2)
                    : dc(0xFF343436),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
          _keyboard(),
        ],
      ),
    );
  }

  Widget _segment(int i) {
    final selected = _current == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _selectSegment(i),
      child: Container(
        width: 87,
        height: 42,
        color: selected ? _unreadSelectedBg : dcCard,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _labels[i],
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : _unreadGreyText,
                fontFamily: 'SourceHanSans',
              ),
            ),
            // 选中段数字行隐藏（gone），未选段显示已设值（-1 显示 0）
            if (!selected) ...[
              const SizedBox(height: 2),
              Text(
                _values[i] >= 0 ? '${_values[i]}' : '0',
                style: TextStyle(
                  fontSize: 11,
                  color: _unreadGreyText,
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _keyboard() {
    final nextLabel = _current < 2 ? '下一步' : '完成';
    final keys = <Widget>[
      for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
        _key(Text(k,
            style: TextStyle(
                fontSize: 22,
                color: dc(0xFF333333),
                fontFamily: 'SourceHanSans')), () => _onKey(k)),
      _key(
        Text(nextLabel,
            style: TextStyle(
                fontSize: 15,
                color: dc(0xFF333333),
                fontFamily: 'SourceHanSans')),
        _onNextOrDone,
      ),
      _key(
        Text('0',
            style: TextStyle(
                fontSize: 22,
                color: dc(0xFF333333),
                fontFamily: 'SourceHanSans')),
        () => _onKey('0'),
      ),
      _key(
          Icon(Icons.backspace_outlined,
              size: 22, color: dc(0xFF333333)),
          _onDelete),
    ];
    return Container(
      color: dc(0xFFD1D4D7),
      padding: const EdgeInsets.fromLTRB(0.5, 0.5, 0, 0),
      child: Column(
        children: [
          for (var row = 0; row < 4; row++)
            Row(
              children: [
                for (var col = 0; col < 3; col++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                          right: 0.5, bottom: 0.5),
                      child: keys[row * 3 + col],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _key(Widget child, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 52,
        color: dcCard,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

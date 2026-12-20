import '../res/r_img.dart';

/// 头像：全部使用参考 APK 内置默认资源，数据本地写死。
class Contact {
  final String id;
  final String name;
  final String avatar;
  final String? wxId; // 微信号 / 支付宝账号
  final String? sign; // 个性签名
  final String? region; // 地区
  final bool isGroup;
  final List<String> memberIds; // 群成员
  final bool blueName; // 会话列表名称蓝色（原 isFontBlue，如微信支付）

  /// 本地备注昵称（原 wechat_member_info.NICK_NAME 覆盖字段）。
  /// 聊天详情页「完成」写入的就是它，为空时回落 name（原 nickName 为空取 userName）。
  final String? nickName;

  /// 转账页真实姓名（原 REAL_NAME）。为空时转账页随机取预设脱敏名；
  /// 非空时除最后一个字外全部显示为 *（如「*明」「**俊」）。
  final String? realName;

  /// 手机号（原 wechat_member_info.PHONE，编辑弹窗「手机号:」字段）
  final String? phone;

  /// 申请备注（原 wechat_member_info.APPLY_NOTE，编辑弹窗「申请:」字段）
  final String? applyNote;

  /// 性别（原 SEX：0=男 1=女）
  final int sex;

  /// 星标（原 setIsStar，只改内存不落库）
  final bool isStar;

  /// 群聊显示人数（原 SHOW_MEMBER_NUM，0=用实际成员数）
  final int showMemberNum;

  /// 「新的朋友」记录：是否已添加（原 IS_ADD：1=已添加/已接受）
  final bool isAdded;

  /// 「新的朋友」记录：是否我主动添加（原 IS_ME_ADD：1=等待验证）
  final bool isMeAdd;

  /// 近三天（原 IN_THREE_DAY）
  final bool inThreeDay;

  /// 三天前（原 OUT_THREE_DAY）
  final bool outThreeDay;

  /// 好友状态（原 wechat_member_info.HAS_STATE）
  final bool hasState;

  /// 状态索引（原 STATE_PIC：hc2.a/b 数组索引 0-30）
  final int statePic;

  /// 状态文字（原 STATE_CONTENT：「说点什么…」）
  final String stateContent;

  /// 状态位置（原 STATE_ADDRESS：「添加位置」）
  final String stateAddress;

  /// 状态背景图本地路径（原 STATE_BACKGROUND，空=随机默认背景）
  final String stateBackground;

  /// 支付宝会员等级（原 zfb_member_info.TAG：1大众 2黄金 3铂金 4钻石，空按 1）
  final String? tag;

  /// 朋友圈显示（参考图「朋友圈显示」开关，默认开）
  final bool showMoment;

  /// 视频号显示（参考图「视频号显示」开关，默认关）
  final bool showVideoAccount;

  /// 视频号名称（参考图「视频号名称」输入行）
  final String? videoAccountName;

  /// 朋友资料页可编辑字段（原版星图）
  final String? remarkTag; // 标签
  final String? memo; // 备忘
  final String? source; // 来源
  final String? addTime; // 添加时间
  final String? permScope; // 权限

  const Contact({
    required this.id,
    required this.name,
    this.avatar = RImg.iconWechatDefaultHeadImage,
    this.wxId,
    this.sign,
    this.region,
    this.isGroup = false,
    this.memberIds = const [],
    this.blueName = false,
    this.nickName,
    this.realName,
    this.phone,
    this.applyNote,
    this.sex = 0,
    this.isStar = false,
    this.showMemberNum = 0,
    this.isAdded = true,
    this.isMeAdd = false,
    this.inThreeDay = false,
    this.outThreeDay = false,
    this.hasState = false,
    this.statePic = 0,
    this.stateContent = '',
    this.stateAddress = '',
    this.stateBackground = '',
    this.tag,
    this.showMoment = true,
    this.showVideoAccount = false,
    this.videoAccountName,
    this.remarkTag,
    this.memo,
    this.source,
    this.addTime,
    this.permScope,
  });

  /// 全局展示名：nickName 优先，为空回落 name（原 initData 的三目逻辑）
  String get displayName => (nickName != null && nickName!.isNotEmpty)
      ? nickName!
      : name;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar': avatar,
        'wxId': wxId,
        'sign': sign,
        'region': region,
        'isGroup': isGroup,
        'memberIds': memberIds,
        'blueName': blueName,
        'nickName': nickName,
        'realName': realName,
        'phone': phone,
        'applyNote': applyNote,
        'sex': sex,
        'isStar': isStar,
        'showMemberNum': showMemberNum,
        'isAdded': isAdded,
        'isMeAdd': isMeAdd,
        'inThreeDay': inThreeDay,
        'outThreeDay': outThreeDay,
        'hasState': hasState,
        'statePic': statePic,
        'stateContent': stateContent,
        'stateAddress': stateAddress,
        'stateBackground': stateBackground,
        'tag': tag,
        'showMoment': showMoment,
        'showVideoAccount': showVideoAccount,
        'videoAccountName': videoAccountName,
        'remarkTag': remarkTag,
        'memo': memo,
        'source': source,
        'addTime': addTime,
        'permScope': permScope,
      };

  factory Contact.fromJson(Map<String, dynamic> m) => Contact(
        id: m['id'] as String,
        name: m['name'] as String? ?? '',
        avatar: m['avatar'] as String? ?? RImg.iconWechatDefaultHeadImage,
        wxId: m['wxId'] as String?,
        sign: m['sign'] as String?,
        region: m['region'] as String?,
        isGroup: m['isGroup'] as bool? ?? false,
        memberIds: (m['memberIds'] as List?)?.cast<String>() ?? const [],
        blueName: m['blueName'] as bool? ?? false,
        nickName: m['nickName'] as String?,
        realName: m['realName'] as String?,
        phone: m['phone'] as String?,
        applyNote: m['applyNote'] as String?,
        sex: m['sex'] as int? ?? 0,
        isStar: m['isStar'] as bool? ?? false,
        showMemberNum: m['showMemberNum'] as int? ?? 0,
        isAdded: m['isAdded'] as bool? ?? true,
        isMeAdd: m['isMeAdd'] as bool? ?? false,
        inThreeDay: m['inThreeDay'] as bool? ?? false,
        outThreeDay: m['outThreeDay'] as bool? ?? false,
        hasState: m['hasState'] as bool? ?? false,
        statePic: m['statePic'] as int? ?? 0,
        stateContent: m['stateContent'] as String? ?? '',
        stateAddress: m['stateAddress'] as String? ?? '',
        stateBackground: m['stateBackground'] as String? ?? '',
        tag: m['tag'] as String?,
        showMoment: m['showMoment'] as bool? ?? true,
        showVideoAccount: m['showVideoAccount'] as bool? ?? false,
        videoAccountName: m['videoAccountName'] as String?,
        remarkTag: m['remarkTag'] as String?,
        memo: m['memo'] as String?,
        source: m['source'] as String?,
        addTime: m['addTime'] as String?,
        permScope: m['permScope'] as String?,
      );

  Contact copyWith({
    String? name,
    String? avatar,
    String? wxId,
    String? sign,
    String? region,
    bool? isGroup,
    List<String>? memberIds,
    bool? blueName,
    String? nickName,
    bool clearNickName = false,
    String? realName,
    String? phone,
    String? applyNote,
    int? sex,
    bool? isStar,
    int? showMemberNum,
    bool? isAdded,
    bool? isMeAdd,
    bool? inThreeDay,
    bool? outThreeDay,
    bool? hasState,
    int? statePic,
    String? stateContent,
    String? stateAddress,
    String? stateBackground,
    String? tag,
    bool? showMoment,
    bool? showVideoAccount,
    String? videoAccountName,
    String? remarkTag,
    String? memo,
    String? source,
    String? addTime,
    String? permScope,
  }) {
    return Contact(
      id: id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      wxId: wxId ?? this.wxId,
      sign: sign ?? this.sign,
      region: region ?? this.region,
      isGroup: isGroup ?? this.isGroup,
      memberIds: memberIds ?? this.memberIds,
      blueName: blueName ?? this.blueName,
      nickName: clearNickName ? null : (nickName ?? this.nickName),
      realName: realName ?? this.realName,
      phone: phone ?? this.phone,
      applyNote: applyNote ?? this.applyNote,
      sex: sex ?? this.sex,
      isStar: isStar ?? this.isStar,
      showMemberNum: showMemberNum ?? this.showMemberNum,
      isAdded: isAdded ?? this.isAdded,
      isMeAdd: isMeAdd ?? this.isMeAdd,
      inThreeDay: inThreeDay ?? this.inThreeDay,
      outThreeDay: outThreeDay ?? this.outThreeDay,
      hasState: hasState ?? this.hasState,
      statePic: statePic ?? this.statePic,
      stateContent: stateContent ?? this.stateContent,
      stateAddress: stateAddress ?? this.stateAddress,
      stateBackground: stateBackground ?? this.stateBackground,
      tag: tag ?? this.tag,
      showMoment: showMoment ?? this.showMoment,
      showVideoAccount: showVideoAccount ?? this.showVideoAccount,
      videoAccountName: videoAccountName ?? this.videoAccountName,
      remarkTag: remarkTag ?? this.remarkTag,
      memo: memo ?? this.memo,
      source: source ?? this.source,
      addTime: addTime ?? this.addTime,
      permScope: permScope ?? this.permScope,
    );
  }
}

enum MsgType {
  text,
  system, // 系统提示（撤回/入群等灰字）
  timeTip, // 居中时间
  image,
  voice,
  videoCall,
  video, // 虚拟视频消息（封面+播放图标+时长，原 postType 5）
  redPacket, // 微信红包
  redPacketReceived, // 「xx领取了你的红包」行（原 postType 15）
  transfer, // 微信转账
  paymentReceive, // 收款账单气泡（原 postType 21）
  businessCard,
  location,
  file,
  link,
  miniApp,
  sticker, // 表情包（自定义表情，原 postType 10，聊天里按屏宽0.33正方形显示）
}

enum RedPacketState { unopened, opened, expired }

enum TransferState { uncollected, collected, returned, expired }

class ChatMessage {
  final String id;

  /// 发送者 contactId；null 表示系统/时间
  final String? senderId;
  final MsgType type;
  final String text;

  /// 语音时长秒
  final int voiceSeconds;

  /// 语音音频文件本地路径（原 WechatMsgEntity.MSG_CONTENT2，空=无音频，
  /// 点击气泡时按 duration 走 CountDownManager 动画）
  final String? voicePath;

  /// 红包/转账金额
  final String amount;
  final String? redPacketGreeting;
  final RedPacketState redState;
  final TransferState transState;

  /// 转账状态变体（原 WechatMsgEntity.DURATION）：
  /// 0=普通（已收款/已退还），1=点收/退还的第二种文案（已被接收/已被退还）
  final int duration;

  /// 图片资源
  final String? image;

  /// 通话消息：已拒绝/已取消 等
  final String? callSuffix;
  final bool callIsVideo;

  /// 支付宝转账消息大卡变体（原 iv_chattings_image_left_2，长按「修改尺寸」切换）
  final bool transBig;

  /// 位置
  final String? locationName;
  final String? locationAddr;
  final double? locationLat;
  final double? locationLng;

  /// 文件
  final String? fileName;
  final String? fileSize;

  /// 链接/小程序/名片
  final String? linkTitle;
  final String? linkDesc;
  final String? linkImage;
  final String? cardName;

  /// 发送失败标记
  final bool sendFailed;

  /// 转账/收款消息时间（原 UPDATE_TIME，账单详情页可选改）
  final DateTime? transTime;

  ChatMessage copyWith({
    String? id,
    String? senderId,
    MsgType? type,
    String? text,
    int? voiceSeconds,
    String? voicePath,
    String? amount,
    String? redPacketGreeting,
    RedPacketState? redState,
    TransferState? transState,
    int? duration,
    String? image,
    String? callSuffix,
    bool? callIsVideo,
    bool? transBig,
    String? locationName,
    String? locationAddr,
    double? locationLat,
    double? locationLng,
    String? fileName,
    String? fileSize,
    String? linkTitle,
    String? linkDesc,
    String? linkImage,
    String? cardName,
    bool? sendFailed,
    DateTime? transTime,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      text: text ?? this.text,
      voiceSeconds: voiceSeconds ?? this.voiceSeconds,
      voicePath: voicePath ?? this.voicePath,
      amount: amount ?? this.amount,
      redPacketGreeting: redPacketGreeting ?? this.redPacketGreeting,
      redState: redState ?? this.redState,
      transState: transState ?? this.transState,
      duration: duration ?? this.duration,
      image: image ?? this.image,
      callSuffix: callSuffix ?? this.callSuffix,
      callIsVideo: callIsVideo ?? this.callIsVideo,
      transBig: transBig ?? this.transBig,
      locationName: locationName ?? this.locationName,
      locationAddr: locationAddr ?? this.locationAddr,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      linkTitle: linkTitle ?? this.linkTitle,
      linkDesc: linkDesc ?? this.linkDesc,
      linkImage: linkImage ?? this.linkImage,
      cardName: cardName ?? this.cardName,
      sendFailed: sendFailed ?? this.sendFailed,
      transTime: transTime ?? this.transTime,
    );
  }

  const ChatMessage({
    required this.id,
    this.senderId,
    this.type = MsgType.text,
    this.text = '',
    this.voiceSeconds = 0,
    this.voicePath,
    this.amount = '',
    this.redPacketGreeting,
    this.redState = RedPacketState.unopened,
    this.transState = TransferState.uncollected,
    this.duration = 0,
    this.image,
    this.callSuffix,
    this.callIsVideo = false,
    this.transBig = false,
    this.locationName,
    this.locationAddr,
    this.locationLat,
    this.locationLng,
    this.fileName,
    this.fileSize,
    this.linkTitle,
    this.linkDesc,
    this.linkImage,
    this.cardName,
    this.sendFailed = false,
    this.transTime,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'type': type.index,
        'text': text,
        'voiceSeconds': voiceSeconds,
        'voicePath': voicePath,
        'amount': amount,
        'redPacketGreeting': redPacketGreeting,
        'redState': redState.index,
        'transState': transState.index,
        'duration': duration,
        'image': image,
        'callSuffix': callSuffix,
        'callIsVideo': callIsVideo,
        'transBig': transBig,
        'locationName': locationName,
        'locationAddr': locationAddr,
        'locationLat': locationLat,
        'locationLng': locationLng,
        'fileName': fileName,
        'fileSize': fileSize,
        'linkTitle': linkTitle,
        'linkDesc': linkDesc,
        'linkImage': linkImage,
        'cardName': cardName,
        'sendFailed': sendFailed,
        'transTime': transTime?.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> m) => ChatMessage(
        id: m['id'] as String,
        senderId: m['senderId'] as String?,
        type: MsgType.values[(m['type'] as int?) ?? 0],
        text: m['text'] as String? ?? '',
        voiceSeconds: m['voiceSeconds'] as int? ?? 0,
        voicePath: m['voicePath'] as String?,
        amount: m['amount'] as String? ?? '',
        redPacketGreeting: m['redPacketGreeting'] as String?,
        redState: RedPacketState.values[(m['redState'] as int?) ?? 0],
        transState: TransferState.values[(m['transState'] as int?) ?? 0],
        duration: m['duration'] as int? ?? 0,
        image: m['image'] as String?,
        callSuffix: m['callSuffix'] as String?,
        callIsVideo: m['callIsVideo'] as bool? ?? false,
        transBig: m['transBig'] as bool? ?? false,
        locationName: m['locationName'] as String?,
        locationAddr: m['locationAddr'] as String?,
        locationLat: (m['locationLat'] as num?)?.toDouble(),
        locationLng: (m['locationLng'] as num?)?.toDouble(),
        fileName: m['fileName'] as String?,
        fileSize: m['fileSize'] as String?,
        linkTitle: m['linkTitle'] as String?,
        linkDesc: m['linkDesc'] as String?,
        linkImage: m['linkImage'] as String?,
        cardName: m['cardName'] as String?,
        sendFailed: m['sendFailed'] as bool? ?? false,
        transTime: m['transTime'] != null
            ? DateTime.tryParse(m['transTime'] as String)
            : null,
      );
}

/// 会话类型常量（原 wechat_chatlist.CHAT_TYPE）
abstract class ChatType {
  static const int single = 0; // 单聊
  static const int group = 1; // 群聊
  static const int official = 2; // 公众号
  static const int wechatPay = 3; // 微信支付
  static const int transferHelper = 4; // 微信转账助手
  static const int groupAssistant = 5; // 群发助手
  static const int fileTransfer = 6; // 文件传输助手
}

class ChatSession {
  final String id;
  final String contactId; // 对应 Contact
  final List<ChatMessage> messages;

  /// 列表展示字段
  final String timeText;
  final int unread;
  final bool pinned;
  final bool muted;
  final String draft;
  final bool isGroup;

  /// 会话类型（原 wechat_chatlist.CHAT_TYPE）：
  /// 0 单聊 / 1 群聊 / 2 公众号 / 3 微信支付 /
  /// 4 微信转账助手 / 5 群发助手 / 6 文件传输助手
  final int chatType;

  /// 群聊显示人数（原 SHOW_MEMBER_NUM，0=用实际成员数）
  final int showMemberNum;

  /// 最后一条消息摘要（本地写死，避免在列表层拼接各类型）
  final String lastDigest;

  /// 最后一条消息时间（发送/修改消息时刷新；列表页据此显示实时时间，
  /// null=沿用 timeText 手动/预置文本）
  final DateTime? lastUpdate;

  /// 是否显示免打扰红点（true=小圆点，false=数字角标）
  final bool digestRedDot;

  /// 聊天详情页 6 开关中除置顶/免打扰外的 4 个（原 wechat_chatlist 同名列）
  final bool earpiecePlay; // IS_EARPIECE_PLAY 使用听筒播放
  final bool showVideo; // IS_SHOW_VIDEO 显示视频动态
  final bool deleteFriend; // IS_DELETE_FRIEND 被对方删除
  final bool unfriend; // IS_UNFRIEND 被对方拉黑

  /// 欺诈风险禁止支付：开启后转账/红包输完支付密码即弹欺诈风险拦截弹窗
  final bool fraudRisk;

  /// 投诉提示：开启后聊天页名字下方显示「请仔细核实对方身份」红色提示条
  final bool showComplaint;

  /// 聊天背景本地图片路径（原 CHAT_BACKGROUND），空串=未设置
  final String chatBackground;

  /// 好友状态同步（原 wechat_chatlist.HAS_STATE，单聊会话跟随联系人状态）
  final bool hasState;

  /// 好友状态索引（原 wechat_chatlist.STATE_PIC：hc2.a 数组索引）
  final int statePic;

  const ChatSession({
    required this.id,
    required this.contactId,
    required this.timeText,
    this.messages = const [],
    this.unread = 0,
    this.pinned = false,
    this.muted = false,
    this.draft = '',
    this.isGroup = false,
    this.chatType = ChatType.single,
    this.showMemberNum = 0,
    this.lastDigest = '',
    this.lastUpdate,
    this.digestRedDot = false,
    this.earpiecePlay = false,
    this.showVideo = false,
    this.deleteFriend = false,
    this.unfriend = false,
    this.fraudRisk = false,
    this.showComplaint = false,
    this.chatBackground = '',
    this.hasState = false,
    this.statePic = 0,
  });

  ChatSession copyWith({
    String? timeText,
    int? unread,
    bool? pinned,
    bool? muted,
    String? draft,
    String? lastDigest,
    DateTime? lastUpdate,
    bool? digestRedDot,
    List<ChatMessage>? messages,
    bool? earpiecePlay,
    bool? showVideo,
    bool? deleteFriend,
    bool? unfriend,
    bool? fraudRisk,
    bool? showComplaint,
    String? chatBackground,
    int? chatType,
    int? showMemberNum,
    bool? hasState,
    int? statePic,
  }) {
    return ChatSession(
      id: id,
      contactId: contactId,
      timeText: timeText ?? this.timeText,
      messages: messages ?? this.messages,
      unread: unread ?? this.unread,
      pinned: pinned ?? this.pinned,
      muted: muted ?? this.muted,
      draft: draft ?? this.draft,
      isGroup: isGroup,
      chatType: chatType ?? this.chatType,
      showMemberNum: showMemberNum ?? this.showMemberNum,
      lastDigest: lastDigest ?? this.lastDigest,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      digestRedDot: digestRedDot ?? this.digestRedDot,
      earpiecePlay: earpiecePlay ?? this.earpiecePlay,
      showVideo: showVideo ?? this.showVideo,
      deleteFriend: deleteFriend ?? this.deleteFriend,
      unfriend: unfriend ?? this.unfriend,
      fraudRisk: fraudRisk ?? this.fraudRisk,
      showComplaint: showComplaint ?? this.showComplaint,
      chatBackground: chatBackground ?? this.chatBackground,
      hasState: hasState ?? this.hasState,
      statePic: statePic ?? this.statePic,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'contactId': contactId,
        'timeText': timeText,
        'unread': unread,
        'pinned': pinned,
        'muted': muted,
        'draft': draft,
        'isGroup': isGroup,
        'chatType': chatType,
        'showMemberNum': showMemberNum,
        'lastDigest': lastDigest,
        'lastUpdate': lastUpdate?.toIso8601String(),
        'digestRedDot': digestRedDot,
        'earpiecePlay': earpiecePlay,
        'showVideo': showVideo,
        'deleteFriend': deleteFriend,
        'unfriend': unfriend,
        'fraudRisk': fraudRisk,
        'showComplaint': showComplaint,
        'chatBackground': chatBackground,
        'hasState': hasState,
        'statePic': statePic,
        'messages': messages.map((e) => e.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> m) => ChatSession(
        id: m['id'] as String,
        contactId: m['contactId'] as String,
        timeText: m['timeText'] as String? ?? '',
        unread: m['unread'] as int? ?? 0,
        pinned: m['pinned'] as bool? ?? false,
        muted: m['muted'] as bool? ?? false,
        draft: m['draft'] as String? ?? '',
        isGroup: m['isGroup'] as bool? ?? false,
        chatType: m['chatType'] as int? ?? ChatType.single,
        showMemberNum: m['showMemberNum'] as int? ?? 0,
        lastDigest: m['lastDigest'] as String? ?? '',
        lastUpdate: m['lastUpdate'] != null
            ? DateTime.tryParse(m['lastUpdate'] as String)
            : null,
        digestRedDot: m['digestRedDot'] as bool? ?? false,
        earpiecePlay: m['earpiecePlay'] as bool? ?? false,
        showVideo: m['showVideo'] as bool? ?? false,
        deleteFriend: m['deleteFriend'] as bool? ?? false,
        unfriend: m['unfriend'] as bool? ?? false,
        fraudRisk: m['fraudRisk'] as bool? ?? false,
        showComplaint: m['showComplaint'] as bool? ?? false,
        chatBackground: m['chatBackground'] as String? ?? '',
        hasState: m['hasState'] as bool? ?? false,
        statePic: m['statePic'] as int? ?? 0,
        messages: (m['messages'] as List?)
                ?.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}

/// 通讯录字母分组
class ContactSection {
  final String letter;
  final List<Contact> contacts;
  const ContactSection(this.letter, this.contacts);
}

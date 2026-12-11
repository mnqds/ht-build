import '../models/chat.dart';
import '../res/r_img.dart';

/// 微信模块全部本地演示数据（写死，无后端/无联网）。
/// 数据严格对标原 APK 初始界面（用户提供原图 OCR 提取）。
class WxData {
  WxData._();

  // ---------------- 自己 ----------------
  static const Contact self = Contact(
    id: 'me',
    name: '',
    wxId: '',
    sign: '',
    region: '',
  );

  // ---------------- 联系人/会话对象 ----------------
  static const Contact jingjing = Contact(id: 'jingjing', name: '我叫静静', wxId: 'wxid_a7b3k9m2x5q8r1', nickName: '静静');
  static const Contact feihua = Contact(id: 'feihua', name: '飞花弄影', wxId: 'wxid_f8h2j5n3p7s4t6', nickName: '飞花');
  static const Contact payNotice =
      Contact(id: 'pay_notice', name: '微信支付', avatar: RImg.icPayMessage, blueName: true);
  static const Contact transferHelper = Contact(
      id: 'transfer_helper',
      name: '微信转账助手',
      avatar: RImg.iconTransferAssistant);
  static const Contact yemaozi = Contact(id: 'yemaozi', name: '夜猫子', wxId: 'wxid_y9m1z4k7w2e5r8', nickName: '夜猫');
  static const Contact xiri = Contact(id: 'xiri', name: '昔日', wxId: 'wxid_x3r6i9t2y5u8o1', nickName: '昔');
  static const Contact xyz = Contact(id: 'xyz', name: 'XYZ', wxId: 'wxid_x4y7z1a3b6c9d2', nickName: 'X');
  static const Contact ayin = Contact(id: 'ayin', name: '阿荫', wxId: 'wxid_a2y5i8n1g4h7k3', nickName: '荫');
  static const Contact maoni = Contact(id: 'maoni', name: '猫腻', wxId: 'wxid_m6a9o2n5i8t1y4', nickName: '腻');

  static const List<Contact> allContacts = [
    jingjing,
    feihua,
    payNotice,
    transferHelper,
    yemaozi,
    xiri,
    xyz,
    ayin,
    maoni,
  ];

  static Contact contactOf(String id) =>
      allContacts.firstWhere((c) => c.id == id, orElse: () => self);

  // ---------------- 会话列表（顺序即展示顺序） ----------------
  static const List<ChatSession> sessions = [
    ChatSession(
      id: 'jingjing',
      contactId: 'jingjing',
      timeText: '00:47',
      lastDigest: '',
    ),
    ChatSession(
      id: 'feihua',
      contactId: 'feihua',
      timeText: '13:12',
      messages: _feihuaMsgs,
      lastDigest: '飞花弄影领取了你的红包',
    ),
    ChatSession(
      id: 'pay_notice',
      contactId: 'pay_notice',
      timeText: '晚上10:11',
      chatType: ChatType.wechatPay,
      lastDigest: '零钱提现到账',
    ),
    ChatSession(
      id: 'transfer_helper',
      contactId: 'transfer_helper',
      timeText: '12:48',
      chatType: ChatType.transferHelper,
      lastDigest: '',
    ),
    ChatSession(
      id: 'yemaozi',
      contactId: 'yemaozi',
      timeText: '昨天22:28',
      lastDigest: '[转账]哈哈哈哈',
    ),
    ChatSession(
      id: 'xiri',
      contactId: 'xiri',
      timeText: '星期四',
      lastDigest: '2.点击下方输入框输入文字对话内容',
    ),
    ChatSession(
      id: 'xyz',
      contactId: 'xyz',
      timeText: '星期四',
      lastDigest: '3.点击+号使用转账红包图片视频地理位置.',
    ),
    ChatSession(
      id: 'ayin',
      contactId: 'ayin',
      timeText: '星期四',
      lastDigest: '5.左滑消息，修改时间和标记未读消息',
    ),
    ChatSession(
      id: 'maoni',
      contactId: 'maoni',
      timeText: '星期四',
      lastDigest: '6.长按文本消息、系统时间可以进行删除、',
    ),
  ];

  // ---------------- 各会话消息 ----------------
  // 飞花弄影：红包(已被领完) + 系统消息 + 位置 + 文件（对标原图2）
  static const List<ChatMessage> _feihuaMsgs = [
    ChatMessage(
      id: 'fh_1',
      senderId: 'me',
      type: MsgType.transfer,
      amount: '200.00',
      transState: TransferState.collected,
      text: '',
    ),
    ChatMessage(
      id: 'fh_2',
      senderId: 'me',
      type: MsgType.redPacket,
      amount: '8.88',
      redPacketGreeting: '恭喜发财，大吉大利',
      redState: RedPacketState.opened,
    ),
    ChatMessage(
      id: 'fh_3',
      type: MsgType.system,
      text: '飞花弄影领取了你的红包',
    ),
    ChatMessage(
      id: 'fh_4',
      senderId: 'feihua',
      type: MsgType.location,
      locationName: '阳门小康家园-北区',
      locationAddr: '江西省南昌市南昌县艾溪湖四路与创新大道交叉口',
    ),
    ChatMessage(
      id: 'fh_5',
      senderId: 'me',
      type: MsgType.file,
      fileName: '哈哈哈哈.doc',
      fileSize: '5MB',
    ),
    ChatMessage(
      id: 'fh_6',
      senderId: 'me',
      type: MsgType.redPacket,
      amount: '8.88',
      redPacketGreeting: '恭喜发财，大吉大利',
      redState: RedPacketState.opened,
    ),
    ChatMessage(
      id: 'fh_7',
      type: MsgType.system,
      text: '飞花弄影领取了你的红包',
    ),
    ChatMessage(
      id: 'fh_8',
      senderId: 'me',
      type: MsgType.redPacket,
      amount: '8.88',
      redPacketGreeting: '恭喜发财，大吉大利',
      redState: RedPacketState.opened,
    ),
  ];

  static Map<String, List<ChatMessage>> get messagesBySession => {
        'feihua': _feihuaMsgs,
      };

  static List<ChatMessage> messagesOf(String sessionId) =>
      List<ChatMessage>.from(messagesBySession[sessionId] ?? const []);

  // ---------------- 通讯录结构 ----------------
  static const List<MapEntry<String, String>> addressTopEntries = [
    MapEntry('新的朋友', RImg.iconWechatNewFrients),
    MapEntry('仅聊天的朋友', RImg.iconWechatChatFriends),
    MapEntry('群聊', RImg.iconWechatGroupChat),
    MapEntry('标签', RImg.iconWechatLabel),
    MapEntry('公众号', RImg.icWechatPublicNumber),
    MapEntry('服务号', RImg.icWechatService),
  ];

  static const List<ContactSection> addressSections = [];

  static const int friendsCount = 0;

  // ---------------- “我”页面 ----------------
  static const List<MapEntry<String, String>> mineServiceEntries = [];

  // ---------------- 发现页朋友圈 ----------------
  static const List<String> momentsAvatars = [];
}

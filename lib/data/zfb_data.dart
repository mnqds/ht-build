import '../models/chat.dart';
import '../res/r_img.dart';

/// 支付宝模块本地演示数据（写死，无后端/无联网）
class ZfbData {
  ZfbData._();

  static const Contact self = Contact(
    id: 'zfb_me',
    name: '',
    avatar: RImg.iconWechatDefaultHeadImage,
    wxId: '',
  );

  static const Contact serviceTip = Contact(
    id: 'zfb_service_tip',
    name: '服务提醒',
    avatar: RImg.iconMessageAliTopRound,
  );

  static const Contact payHelper = Contact(
    id: 'zfb_pay_helper',
    name: '支付助手',
  );

  static const Contact zhangwei = Contact(
    id: 'zfb_zhangwei',
    name: '张伟',
    wxId: '186****2345',
  );

  static const Contact landlord = Contact(
    id: 'zfb_landlord',
    name: '房东陈姐',
    wxId: '135****6677',
  );

  static const Contact eleme = Contact(
    id: 'zfb_eleme',
    name: '饿了么外卖',
  );

  static const Contact huabei = Contact(
    id: 'zfb_huabei',
    name: '花呗',
  );

  static const List<Contact> allContacts = [];

  /// 黑金版运行时创建的联系人（对标 zfb_member_info 表，内存态）
  static final List<Contact> runtimeContacts = [];

  /// 黑金版运行时会话消息（对标 zfb_chat_msg 表，内存态）
  static final Map<String, List<ChatMessage>> runtimeMessages = {};

  /// 会话聊天背景（对标 zfb_chatlist.CHAT_BACKGROUND，内存态，空=默认底色）
  static final Map<String, String> runtimeChatBg = {};

  /// 转账消息大卡样式（qn2.d / no1.d.N，长按「修改尺寸」全局切换）
  static bool showBigTransMoney = false;

  static Contact contactOf(String id) {
    for (final c in runtimeContacts) {
      if (c.id == id) return c;
    }
    return allContacts.firstWhere((c) => c.id == id, orElse: () => self);
  }

  static const List<ChatSession> sessions = [];

  static const List<ChatMessage> _zhangweiMsgs = [
    ChatMessage(id: 'z1', type: MsgType.timeTip, text: '上午 10:25'),
    ChatMessage(id: 'z2', senderId: 'zfb_zhangwei', text: '在吗，上次AA的饭钱给你转过去'),
    ChatMessage(
      id: 'z3',
      senderId: 'zfb_zhangwei',
      type: MsgType.transfer,
      amount: '186.00',
      text: '转账',
    ),
    ChatMessage(id: 'z4', senderId: 'zfb_me', text: '收到，谢了兄弟'),
    ChatMessage(id: 'z5', senderId: 'zfb_zhangwei', text: '客气啥，晚上再约球啊'),
  ];

  static const List<ChatMessage> _helperMsgs = [
    ChatMessage(id: 'h1', type: MsgType.timeTip, text: '昨天 12:30'),
    ChatMessage(
      id: 'h2',
      senderId: 'zfb_pay_helper',
      text: '你有一笔付款成功的交易，点击查看账单详情',
    ),
    ChatMessage(
      id: 'h3',
      senderId: 'zfb_pay_helper',
      type: MsgType.link,
      linkTitle: '付款成功 ￥36.00',
      linkDesc: '老盛兴汤包馆（万象城店）',
    ),
  ];

  static Map<String, List<ChatMessage>> get messagesBySession => {};

  static List<ChatMessage> messagesOf(String id) =>
      List<ChatMessage>.from(
          runtimeMessages[id] ?? messagesBySession[id] ?? const []);
}

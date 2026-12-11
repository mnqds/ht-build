import '../res/r_img.dart';

/// 好友状态数据（严格对标原 hc2.java）
///
/// hc2.d：31 个状态名
const List<String> kStateNames = [
  '美滋滋', '裂开', '胡思乱想', '发呆', '数羊', '搬砖', '沉迷学习', '忙',
  '摸鱼', '开会', '出差', '打卡', '吃饭', '运动', '喝咖啡', '喝酒',
  '喝奶茶', '逛街', '带娃', '浪', '听歌', '追剧', '吃瓜', '玩游戏',
  '看直播', '宅', '睡觉', '(未知)', '哈哈哈', '干饭', '拯救世界',
];

/// hc2.a：彩色 emoji 图（索引与 kStateNames 一一对应）
const List<String> kStateEmojiAssets = [
  RImg.filled1045, RImg.filled1022, RImg.filled1023, RImg.filled1024,
  RImg.filled1046, RImg.filled1025, RImg.filled1026, RImg.filled1027,
  RImg.filled1047, RImg.filled1028, RImg.filled1048, RImg.filled1029,
  RImg.filled1030, RImg.filled1031, RImg.filled1049, RImg.filled1032,
  RImg.filled1033, RImg.filled1034, RImg.filled1035, RImg.filled1036,
  RImg.filled1037, RImg.filled1038, RImg.filled1039, RImg.filled1040,
  RImg.filled1041, RImg.filled1042, RImg.filled1043, RImg.filled1044,
  RImg.filled1050, RImg.filled1051, RImg.filled1052,
];

/// hc2.b：白色 emoji 图（好友主页状态条用）
const List<String> kStateWhiteEmojiAssets = [
  RImg.filledAllWhite1045, RImg.filledAllWhite1022, RImg.filledAllWhite1023,
  RImg.filledAllWhite1024, RImg.filledAllWhite1046, RImg.filledAllWhite1025,
  RImg.filledAllWhite1026, RImg.filledAllWhite1027, RImg.filledAllWhite1047,
  RImg.filledAllWhite1028, RImg.filledAllWhite1048, RImg.filledAllWhite1029,
  RImg.filledAllWhite1030, RImg.filledAllWhite1031, RImg.filledAllWhite1049,
  RImg.filledAllWhite1032, RImg.filledAllWhite1033, RImg.filledAllWhite1034,
  RImg.filledAllWhite1035, RImg.filledAllWhite1036, RImg.filledAllWhite1037,
  RImg.filledAllWhite1038, RImg.filledAllWhite1039, RImg.filledAllWhite1040,
  RImg.filledAllWhite1041, RImg.filledAllWhite1042, RImg.filledAllWhite1043,
  RImg.filledAllWhite1044, RImg.filledAllWhite1050, RImg.filledAllWhite1051,
  RImg.filledAllWhite1052,
];

/// hc2.f1800c：状态背景图（好友主页无自定义背景时随机取一张）
const List<String> kStateBgAssets = [
  RImg.iconWechatStateBg1, RImg.iconWechatStateBg2, RImg.iconWechatStateBg3,
  RImg.iconWechatStateBg4, RImg.iconWechatStateBg5, RImg.iconWechatStateBg6,
  RImg.iconWechatStateBg7, RImg.iconWechatStateBg8, RImg.iconWechatStateBg9,
];

/// 状态选择网格显示顺序（严格对标 AddFriendStateActivity.getData() 的 28 项 emojiPos）
const List<int> kStateGridOrder = [
  0, 1, 28, 2, 3, 4, 5, 6, 7, 8, 9, 10, 19, 11, 13, 14, 15, 16,
  29, 18, 30, 20, 21, 22, 23, 25, 26, 27,
];

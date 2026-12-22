import 'package:flutter/material.dart';

/// 全部色值取自参考 APK res/values/colors.xml 及布局 XML 中的硬编码色值，
/// 未做任何主观调整。
class C {
  C._();

  // ============ 微信 ============
  static const Color wxGreen = Color(0xFF07C160); // 品牌绿：发送按钮/开关
  static const Color wxTabGreen = Color(0xFF48C169); // 底部 Tab 选中文字
  static const Color wxBubbleGreen = Color(0xFF95EC69); // 自己的气泡
  static const Color wxBg = Color(0xFFEDEDED); // 全局背景/导航栏
  static const Color wxTopBar = Color(0xFFEAEAEA); // 首页/聊天页导航栏（原版实测 #EAEAEA）
  static const Color wxWhite = Color(0xFFFFFFFF);
  static const Color wxInputBg = Color(0xFFF6F6F6); // 输入栏底色
  static const Color wxBoardBg = Color(0xFFF6F6F6); // 更多/表情面板底色
  static const Color wxStateBarBg = Color(0xFFF7F7F7); // 顶部状态提示条
  static const Color wxLine = Color(0xFFE0E0E0); // 会话列表分割线
  static const Color wxLine2 = Color(0xFFE2E2E2); // 导航栏下分割线
  static const Color wxLineDark = Color(0xFFD8D8D8); // 顶部分割线（深）
  static const Color wxMineLine = Color(0xFFD5D5D5); // “我”页行分割线
  static const Color wxLineE6 = Color(0xFFE6E6E6); // 聊天页 0.1 分割线
  static const Color wxName = Color(0xFF222222); // 会话名/正文黑
  static const Color wxTitle = Color(0xFF333333); // 导航栏标题
  static const Color wxNavTitle = Color(0xFF171717); // 导航栏标题 wechat_navigation_title_text #ff171717
  static const Color wxContent = Color(0xFFA7A7A7); // 次要内容/时间
  static const Color wxWxId = Color(0xFF868686); // 微信号
  static const Color wxGroupLabel = Color(0xFF7B7B7B); // 分组小标题
  static const Color wxMsgTime = Color(0xFF878889); // 群名/时间条文字
  static const Color wxStateText = Color(0xFF7C7C7C); // 状态条文字
  static const Color wxSideBar = Color(0xFF484848); // 通讯录字母索引
  static const Color wxRed = Color(0xFFFA5151); // 红点/未读/红包
  static const Color wxLink = Color(0xFF576B95); // 链接蓝
  static const Color wxYellow = Color(0xFFFFDA43); // 角色切换提示条
  static const Color wxSearchBg = Color(0xFFE5E5E5);

  // ============ 微信转账/红包卡片（bg_*.xml 原始色值，像素级） ============
  static const Color wxTransUnreceive = Color(0xFFFA9E3B); // bg_..._top_unreceive / bottom_unreceive 待收款
  static const Color wxTransReceived = Color(0xFFFCCD9C); // bg_trans_money_bottom 已收款
  static const Color wxTransReback = Color(0xFFE9CFB4); // bg_wechat_chat_trans_money_reback 已退还
  static const Color wxTransExpired = Color(0xFFEACEB5); // bg_wechat_chat_trans_money_expired 已过期
  static const Color wxRedUnreceive = Color(0xFFFA9E3B); // bg_wechat_chat_msg_red_package_unreceive 未领
  static const Color wxRedReceived = Color(0xFFFCCE9D); // bg_wechat_chat_msg_red_package_received 已领
  static const Color wxTriangleUnreceiveRed = Color(0xFFFA9D3B); // bg_wechat_triangle_fa9d3b 红包未领三角
  static const Color wxTriangleReceivedRed = Color(0xFFFDE1C3); // bg_wechat_triangle_fde1c3 红包已领三角
  static const Color wxRedStatus = Color(0xE6FFFFFF); // wechat_red_packet_status_* 已领取/已被领完 90%白
  static const Color wxRedFooterUnreceive = Color(0xCCFFFFFF); // wechat_red_packet_footer_active 未领脚注 80%白
  static const Color wxRedFooterReceived = Color(0xD9FFFFFF); // wechat_red_packet_footer_received 已领脚注 85%白
  // color_* 资源名只是编码了色彩，真实值在 colors.xml 中均为白色系：
  // 红包/转账卡片在橙色底上的文字/分隔线是白色。
  static const Color wxTransMain = Color(0xFFFFFFFF); // color_ca9968 主文案(白)
  static const Color wxTransSub = Color(0xFFFFFFFF); // color_ca9760 副文案/底部(白)
  static const Color wxTransMainUnreceive = Color(0xFFFFFFFF); // color_f8e9d2 待收主文案(白)
  static const Color wxTransSubUnreceive = Color(0xFFFFFFFF); // color_ffe5bd 待收副文案(白)
  static const Color wxTransHintUnreceive = Color(0xFFFFFFFF); // color_ffc17f 待收底部(白)
  static const Color wxTransHint = Color(0x7FFFFFFF); // color_7fca9760 底部「转账」50%白
  static const Color wxRedLineReceived = Color(0x7FFFFFFF); // color_7fca9760 已领分隔线(半透明白)
  static const Color wxRedLineUnreceive = Color(0x7FFFFFFF); // color_7feea052 未领分隔线(半透明白)

  // ============ 支付宝 ============
  static const Color zfbBlue = Color(0xFF1477FF); // Tab 选中主蓝
  static const Color zfbBlueLite = Color(0xFF388BFF); // Tab 小图标选中
  static const Color zfbTabText = Color(0xFF666666); // Tab 未选中文字
  static const Color zfbTabBg = Color(0xFFF8FCFF); // 底部栏底色
  static const Color zfbRed = Color(0xFFFF411B); // 支付宝红（角标/红包）
  static const Color zfbOrange = Color(0xFFFF9811);
  static const Color zfbPink = Color(0xFFE749AD);
  static const Color zfbBubbleBlue = Color(0xFF4BA1F6); // 自己的气泡
  static const Color zfbBg = Color(0xFFF5F5F5);
  static const Color zfbText333 = Color(0xFF333333);
  static const Color zfbText666 = Color(0xFF666666);
  static const Color zfbText999 = Color(0xFF999999);
}

import 'package:flutter/material.dart';

import '../data/wx_dark_store.dart';
import 'secure_assets.dart';

/// 深色资源切换层（对标 22.apk drawable-night 资源系统）。
/// 原版夜间模式由 Android 资源系统自动换 drawable-night 同名资源；
/// 本实现：深色时把浅色资源路径换成 assets/img/night/ 同名文件。
///
/// 夜间可用图片集合（109 张：drawable-night 107 webp + 1 gif，
/// drawable-night-xxhdpi 1 png，均为原 APK 夜间目录实际存在的文件）。
const Set<String> _nightAssets = {
  'bg_wechat_businesscard.webp',
  'bg_wechat_businesscard_right.webp',
  'bg_wechat_silence.webp',
  'icon_add.webp',
  'icon_bottom_heart.webp',
  'icon_bottom_heart_no.webp',
  'icon_bottom_search.webp',
  'icon_bottom_smiling_face.webp',
  'icon_bottom_smiling_face_no.webp',
  'icon_bottom_ye.webp',
  'icon_money_symbol.webp',
  'icon_more.webp',
  'icon_play.webp',
  'icon_search.webp',
  'icon_send_message.webp',
  'icon_wechatchatting_voicecall.webp',
  'icon_wechat_chatings_links.webp',
  'icon_wechat_chatings_system_alert.webp',
  'icon_wechat_chatings_videocall.webp',
  'icon_wechat_chatings_voicecall.webp',
  'icon_wechat_chatings_withdraw.webp',
  'icon_wechat_chatting_red_package_received.webp',
  'icon_wechat_chatting_trans_money_received.webp',
  'icon_wechat_chatting_trans_money_received_two.webp',
  'icon_wechat_chatting_trans_money_retrun.webp',
  'icon_wechat_chatting_videocall.webp',
  'icon_wechat_chat_keyboard.webp',
  'icon_wechat_detail_source_business_card_bg.webp',
  'icon_wechat_detail_source_location_bg.webp',
  'icon_wechat_detail_source_voice_bg.webp',
  'icon_wechat_draw_detail.webp',
  'icon_wechat_inputbar_faces.webp',
  'icon_wechat_inputbar_image_tip_bg.webp',
  'icon_wechat_inputbar_more.webp',
  'icon_wechat_inputbar_record.webp',
  'icon_wechat_keyboard_0.webp',
  'icon_wechat_keyboard_1.webp',
  'icon_wechat_keyboard_2.webp',
  'icon_wechat_keyboard_3.webp',
  'icon_wechat_keyboard_4.webp',
  'icon_wechat_keyboard_5.webp',
  'icon_wechat_keyboard_6.webp',
  'icon_wechat_keyboard_7.webp',
  'icon_wechat_keyboard_8.webp',
  'icon_wechat_keyboard_9.webp',
  'icon_wechat_keyboard_0_pass.webp',
  'icon_wechat_keyboard_1_pass.webp',
  'icon_wechat_keyboard_2_pass.webp',
  'icon_wechat_keyboard_3_pass.webp',
  'icon_wechat_keyboard_4_pass.webp',
  'icon_wechat_keyboard_5_pass.webp',
  'icon_wechat_keyboard_6_pass.webp',
  'icon_wechat_keyboard_7_pass.webp',
  'icon_wechat_keyboard_8_pass.webp',
  'icon_wechat_keyboard_9_pass.webp',
  'icon_wechat_keyboard_delete_pass.webp',
  'icon_wechat_keyboard_delete_two.webp',
  'icon_wechat_keyboard_dian.webp',
  'icon_wechat_keyboard_draw_three.webp',
  'icon_wechat_keyboard_draw_three_unclick.webp',
  'icon_wechat_keyboard_draw_two.webp',
  'icon_wechat_keyboard_draw_two_unclick.webp',
  'icon_wechat_keyboard_white_pass.webp',
  'icon_wechat_mine_more_btn.webp',
  'icon_wechat_moment_add_cameta_bg.webp',
  'icon_wechat_moreboard_collect.webp',
  'icon_wechat_moreboard_file.webp',
  'icon_wechat_moreboard_gift.webp',
  'icon_wechat_moreboard_location.webp',
  'icon_wechat_moreboard_people.webp',
  'icon_wechat_moreboard_persion.webp',
  'icon_wechat_moreboard_photo.webp',
  'icon_wechat_moreboard_red_package.webp',
  'icon_wechat_moreboard_take_photo.webp',
  'icon_wechat_moreboard_timestamp.webp',
  'icon_wechat_moreboard_trans_money.webp',
  'icon_wechat_moreboard_trans_money_fast.webp',
  'icon_wechat_moreboard_voice.webp',
  'icon_wechat_operations.webp',
  'icon_wechat_pay_down_bg.webp',
  'icon_wechat_record_opponent.webp',
  'icon_wechat_record_opponent_animation.gif',
  'icon_wechat_red_package_huifu_bg.webp',
  'icon_wechat_search_close_tip_bg.webp',
  'icon_wechat_search_list_right_bg.webp',
  'icon_wechat_search_net_tip_bg.webp',
  'icon_wechat_virtual_video.webp',
  'icon_we_chat_emoji_delete.webp',
  'ic_back.webp',
  'ic_input_pay_two.webp',
  'ic_moment_list_bottom_bg.webp',
  'ic_wallet_detail_button2_bg.webp',
  'ic_wechat_detail_face_add_bg.webp',
  'ic_wechat_red_packet_emoji_tip_bg.webp',
  'ic_wx_bottom_chat.webp',
  'ic_wx_bottom_find.webp',
  'ic_wx_bottom_find_checked.webp',
  'ic_wx_bottom_linkman.webp',
  'ic_wx_bottom_me.webp',
  'ic_wx_mine_camera_night.webp',
  'keyboard_back.webp',
  'setting.webp',
  // drawable-night-xxhdpi
  'ic_more_pay.png',
  'ic_wechat_chat_save_delete_bg.webp',
  'ic_wechat_chat_save_tip_bg.webp',
  'ic_wechat_mine_pay_tab1.webp',
  'ic_wechat_mine_pay_tab2.webp',
  'ic_wechat_mine_pay_tab3.webp',
  'ic_wechat_mine_pay_tab4.webp',
};

/// 深色资源路径切换：深色开且夜间目录存在同名文件 → assets/img/night/。
/// 匹配规则：先按完整文件名（含扩展）匹配；未命中再按主文件名匹配
///（原 APK 浅色 png / 夜间 webp 同名不同扩展的情况，如 ic_back/icon_more/icon_search）。
/// 用法：SecureImage.asset(da(RImg.iconSearch))。
String da(String asset) {
  if (!WxDarkStore.instance.isDark) return asset;
  final name = asset.split('/').last;
  if (_nightAssets.contains(name)) return 'assets/img/night/$name';
  final dot = name.lastIndexOf('.');
  if (dot > 0) {
    final stem = name.substring(0, dot);
    for (final n in _nightAssets) {
      final nDot = n.lastIndexOf('.');
      if (nDot > 0 && n.substring(0, nDot) == stem) {
        return 'assets/img/night/$n';
      }
    }
  }
  return asset;
}

/// 夜间形状专色（对标 22.apk drawable-night 里 27 个 shape xml 的硬编码色，
/// 不在 values-night 颜色表内，须单独映射）。
/// 浅色 argb → 夜间 argb，深色关时返回原色。
Color dshape(int lightArgb) {
  if (!WxDarkStore.instance.isDark) return Color(lightArgb);
  return Color(_nightShapes[lightArgb] ?? lightArgb);
}

/// drawable-night shape 色表（浅色名 → 夜间 solid 色）：
/// bg_wechat_chat_text_ffffff → 292929；bg_wechat_chat_text_95ec69 → 3EB575；
/// triangle_ffffff → 292929；triangle_95ec69 → 3EB575；
/// moments 白气泡 → 2C2C2C；表情面板白底 → 1F2021；
/// 红包已领 → AF6E2A / 未领 → DF8E36；fde1c3 三角 → AF6E2A；fa9d3b 三角 → DF8E36；
/// 转账 bottom → AF6E28 / bottom_unreceive → E18D35 / top_unreceive → DF8E36；
/// expired/reback → 7D4F1D；triangle_normal → E18D35；
/// voice_grey/location_card → 292929；零钱通过灰圈 → 2A2B2C
const Map<int, int> _nightShapes = {
  0xFFFFFFFF: 0xFF292929, // 对方白气泡/白三角
  0xFF95EC69: 0xFF3EB575, // 自己绿气泡/绿三角
  0xFFA9EA7A: 0xFF3EB575, // 变体绿
  0xFFFDE1C3: 0xFFAF6E2A, // 浅橙三角 fde1c3 → 红包已领深橙
  0xFFE9CFB4: 0xFFAF6E28, // 转账 bottom 族 → AF6E28
  0xFFEACEB5: 0xFFAF6E28,
  0xFFFCCD9C: 0xFFE18D35, // 转账 bottom_unreceive / triangle_normal
  0xFFFCCE9D: 0xFFE18D35,
  0xFFFA9D3B: 0xFFDF8E36, // fa9d3b 三角 / 红包未领
  0xFFB2B2B2: 0xFF7D4F1D, // 过期/退还底（灰→深棕）
  0xFFF2F2F2: 0xFF2A2B2C, // 零钱通过灰圈
};

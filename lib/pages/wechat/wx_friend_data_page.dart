import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/app_transitions.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_new_edit_dialog.dart';
import '../../res/secure_assets.dart';

/// 好友「朋友资料」页（原版星图 MuMu 实测 2026-12-19）：
/// 导航 #EAEAEA 高 71.7；分组标题条 #EDEDED（备注 36 / 权限 35.5 / 更多信息 30）；
/// 普通行高 50.3、更多信息行高 54；分割线左 14.3 右 0 #E5E5E5；
/// 标签 17sp Medium #111，值 17sp #999，右侧箭头；点击各行可修改对应数据。
class WxFriendDataPage extends StatefulWidget {
  final Contact contact;
  const WxFriendDataPage({super.key, required this.contact});

  @override
  State<WxFriendDataPage> createState() => _WxFriendDataPageState();
}

class _WxFriendDataPageState extends State<WxFriendDataPage> {
  late Contact _c;

  @override
  void initState() {
    super.initState();
    _c = widget.contact;
  }

  Future<void> _edit({
    required String title,
    required String initial,
    required Contact Function(Contact c, String v) apply,
    TextInputType? keyboardType,
    int? maxLength,
  }) async {
    HapticFeedback.selectionClick();
    final v = await showWxSimpleEditDialog(
      context,
      title: title,
      initial: initial,
      keyboardType: keyboardType,
      maxLength: maxLength,
    );
    if (v == null) return;
    final next = apply(_c, v.trim());
    setState(() => _c = next);
    WxChatStore.instance.updateFriend(next.id, next);
  }

  Future<void> _editPermission() async {
    HapticFeedback.selectionClick();
    const options = ['聊天、朋友圈、微信运动等', '仅聊天'];
    final cur = _c.permScope ?? options.first;
    final picked = await showAppDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 12),
                  child: Text('设置权限',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                for (final o in options)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(ctx).pop(o),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      color: o == cur ? dc(0xFFF7F7F7) : dcCard,
                      child: Text(o,
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                Container(height: 0.5, color: dc(0xFFEEEEEE)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: SizedBox(
                    height: 50,
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null) return;
    final next = _c.copyWith(permScope: picked);
    setState(() => _c = next);
    WxChatStore.instance.updateFriend(next.id, next);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            ColoredBox(
              color: dc(0xFFEAEAEA),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEAEAEA)),
                  SizedBox(
                    height: 47.7,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('朋友资料',
                              style: TextStyle(
                                  fontSize: 17,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: dc(0xFF111111),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).pop(_c);
                            },
                            child: Container(
                              width: 52,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 16),
                              child: SecureImage.asset(da(RImg.wxNavBack),
                                  width: 17, height: 17, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _section('备注', 36),
                  _row('备注名', _c.displayName,
                      valueColor: 0xFFB2B2B2,
                      onTap: () => _edit(
                            title: '备注名',
                            initial: _c.nickName ?? _c.displayName,
                            apply: (c, v) => v.isEmpty
                                ? c.copyWith(clearNickName: true)
                                : c.copyWith(nickName: v),
                          )),
                  _row('电话', _c.phone ?? '',
                      valueColor: 0xFFB2B2B2,
                      onTap: () => _edit(
                            title: '电话',
                            initial: _c.phone ?? '',
                            keyboardType: TextInputType.phone,
                            maxLength: 20,
                            apply: (c, v) => c.copyWith(phone: v),
                          )),
                  _row('标签', _c.remarkTag ?? '',
                      valueColor: 0xFFB2B2B2,
                      onTap: () => _edit(
                            title: '标签',
                            initial: _c.remarkTag ?? '',
                            maxLength: 20,
                            apply: (c, v) => c.copyWith(remarkTag: v),
                          )),
                  _row('备忘', _c.memo ?? '',
                      valueColor: 0xFFB2B2B2,
                      chevron: false,
                      onTap: () => _edit(
                            title: '备忘',
                            initial: _c.memo ?? '',
                            maxLength: 60,
                            apply: (c, v) => c.copyWith(memo: v),
                          )),
                  _row('照片', '',
                      valueColor: 0xFFB2B2B2,
                      onTap: () {},
                      showDivider: false),
                  _section('权限', 36),
                  _row('权限', _c.permScope ?? '聊天、朋友圈、微信运动等',
                      valueColor: 0xFF737373,
                      onTap: _editPermission,
                      showDivider: false),
                  _section('更多信息', 35.7),
                  _row('我和他的共同群聊', '0个',
                      valueColor: 0xFF191919, chevron: false),
                  Container(height: 7.3, color: dc(0xFFEDEDED)),
                  _row('来源', _sourceLabel(_c.source),
                      valueColor: 0xFF737373, chevron: false),
                  _row('添加时间', _c.addTime ?? '2026年09月',
                      valueColor: 0xFF737373,
                      chevron: false,
                      showDivider: false),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _sourceLabel(String? src) {
    final s = (src ?? '').trim();
    if (s.isEmpty || s.contains('手机号')) return '对方通过搜索手机号添加';
    if (s.contains('微信号') || s == '来自微信号搜索') return '对方通过搜索微信号添加';
    if (s.contains('QQ')) return '对方通过搜索QQ号添加';
    if (s.contains('群聊')) return '对方通过群聊添加';
    if (s.contains('通讯录')) return '对方通过手机通讯录添加';
    if (s.contains('名片')) return '对方通过名片添加';
    return s;
  }

  Widget _section(String label, double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: dc(0xFFEDEDED),
      padding: const EdgeInsets.only(left: 14.7),
      alignment: Alignment.centerLeft,
      child: Text(label,
          style: TextStyle(
              fontSize: 13,
              height: 1.2,
              color: dc(0xFF666666),
              fontFamily: 'SourceHanSans')),
    );
  }

  Widget _row(String label, String value,
      {VoidCallback? onTap,
      bool showDivider = true,
      bool chevron = true,
      int valueColor = 0xFF737373}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50.3,
        color: dcCard,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 14.7, right: chevron ? 12.3 : 20.8),
              child: Row(
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF191919),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(value,
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.4,
                            color: dc(valueColor),
                            fontFamily: 'SourceHanSans')),
                  ),
                  if (chevron) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.chevron_right,
                        size: 17, color: dc(0xFFB2B2B2)),
                  ],
                ],
              ),
            ),
            if (showDivider)
              Positioned(
                left: 14.3,
                right: 0,
                bottom: 0,
                child: SizedBox(
                    height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
              ),
          ],
        ),
      ),
    );
  }
}

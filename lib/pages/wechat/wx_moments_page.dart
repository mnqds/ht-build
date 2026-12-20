import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/wx_moments_store.dart';
import '../../data/wx_profile_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_create_dialogs.dart';
import 'wx_moments_dialogs.dart';
import 'wx_moments_edit_page.dart';
import 'wx_virtual_video_page.dart';
import '../../res/app_transitions.dart';

class WxMomentsPage extends StatefulWidget {
  const WxMomentsPage({super.key});

  @override
  State<WxMomentsPage> createState() => _WxMomentsPageState();
}

class _WxMomentsPageState extends State<WxMomentsPage> {
  final ScrollController _scroll = ScrollController();
  double _opacity = 0; // 顶部白底色度
  final Map<String, bool> _expandedMap = {}; // 全文展开状态

  // 对标 item_wechat_moments_list_head.xml：iv_top_bg 封面高 240dip
  static const double _coverH = 240;

  @override
  void initState() {
    super.initState();
    // 首次进入时填充预置数据
    WxMomentsStore.instance.ensureInit(_defaultMoments());
    _scroll.addListener(() {
      final o = (_scroll.offset / (_coverH - 90)).clamp(0.0, 1.0);
      if ((o - _opacity).abs() > 0.02) setState(() => _opacity = o);
    });
  }

  List<MomentItem> _defaultMoments() {
    final now = DateTime.now();
    final p = WxProfileStore.instance;
    return [
      MomentItem(
        id: 'm_1',
        name: p.name.isEmpty ? '账号1' : p.name,
        avatar: p.avatar,
        text: '见过九宫格的朋友圈嘛\n点赞和评论都可随便编辑哦\n点击页面头部可批量添加朋友圈',
        images: [
          'assets/img/wx_moment_01.webp',
          'assets/img/wx_moment_02.webp',
          'assets/img/wx_moment_03.webp',
          'assets/img/wx_moment_04.webp',
          'assets/img/wx_moment_05.webp',
          'assets/img/wx_moment_06.webp',
          'assets/img/wx_moment_07.webp',
          'assets/img/wx_moment_08.webp',
          'assets/img/wx_moment_09.webp',
        ],
        createdAt: now.subtract(const Duration(days: 1)),
        location: '广州市·广州塔',
        likes: ['示例好友1', '示例好友2', '周一帆', '许星河', '苏晴', '顾夏', '叶子', '江南'],
        comments: ['示例好友1：拍得真好', '娱乐神器：九宫格绝了'],
        isMine: true,
      ),
    ];
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// 右上角相机菜单（对标 dialog_wechat_moments_operation.xml：6 项）
  bool _showFriendsMoments = true;

  void _showCameraMenu() {
    HapticFeedback.selectionClick();
    showAppDialog(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          decoration: BoxDecoration(
            color: dcCard,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('选择操作',
                    style: TextStyle(
                        fontSize: 11,
                        color: dc(0xFFAAAAAA),
                        fontFamily: 'SourceHanSans')),
              ),
              const SizedBox(height: 26),
              _opRow(RImg.iconWechatDialog2,
                  _showFriendsMoments ? '隐藏朋友的新动态' : '显示朋友的新动态',
                  () {
                Navigator.pop(context);
                setState(() => _showFriendsMoments = !_showFriendsMoments);
              }),
              _opRow(RImg.iconWechatDialog14, '发布图文', () {
                Navigator.pop(context);
                Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const WxMomentsEditPage(type: 0)));
              }),
              _opRow(RImg.iconWechatDialog15, '发布链接', () {
                Navigator.pop(context);
                Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const WxMomentsEditPage(type: 2)));
              }),
              _opRow(RImg.iconWechatDialog16, '发布视频', () {
                Navigator.pop(context);
                Navigator.of(context).push(AppPageRoute(
                    builder: (_) => const WxVirtualVideoPage()));
              }),
              // 原版 index4：x12.failToastShort("正在开发~")
              _opRow(RImg.iconWechatDialog17, '一键生成朋友圈相册', () {
                Navigator.pop(context);
                showAppToast(context, '正在开发~');
              }),
              _opRow(RImg.iconWechatDialog9, '清空朋友圈', () {
                Navigator.pop(context);
                _clearAllMoments();
              }, red: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opRow(String icon, String label, VoidCallback onTap,
      {bool red = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Image.asset(icon, width: 20, height: 20, fit: BoxFit.contain),
            const SizedBox(width: 16),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: red ? const Color(0xFFFF4243) : dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  /// 清空朋友圈
  void _clearAllMoments() {
    final store = WxMomentsStore.instance;
    for (final m in List.of(store.moments)) {
      store.deleteMoment(m.id);
    }
  }

  /// ⋯ 菜单（对标 dialog_wechat_moments_edit.xml + kc2，见 wx_moments_dialogs.dart）
  void _showEditMenu(MomentItem m) {
    HapticFeedback.selectionClick();
    showMomentsEditMenu(context, moment: m);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Stack(
          children: [
            ListenableBuilder(
              listenable: WxMomentsStore.instance,
              builder: (context, _) {
                final moments = WxMomentsStore.instance.moments;
                return ListView(
                  controller: _scroll,
                  padding: EdgeInsets.zero,
                  children: [
                    _cover(),
                    _qmSection(),
                    for (final m in moments)
                      Column(
                        children: [
                          _momentTile(m),
                          // item 底部：v_bg_2 10dp + 0.5dp #E4E5E6 分割线
                          Container(height: 10, color: dcCard),
                          Container(
                              height: 0.5, color: dc(0xFFE4E5E6)),
                        ],
                      ),
                    const SizedBox(height: 30),
                  ],
                );
              },
            ),
            _floatingBar(),
          ],
        ),
      ),
    );
  }

  // ---------------- 封面 + 自己头像（对标 item_wechat_moments_list_head.xml） ----------------
  Widget _cover() {
    final width = MediaQuery.of(context).size.width;
    // 点击封面从相册更换背景图（对标原APK朋友圈封面更换），默认自绘封面
    final cover = WxMomentsStore.instance.coverPath;
    return SizedBox(
      width: width,
      height: _coverH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // iv_top_bg：封面（点击换图）
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                try {
                  final picked = await ImagePicker()
                      .pickImage(source: ImageSource.gallery, maxWidth: 1440);
                  if (picked == null || !mounted) return;
                  WxMomentsStore.instance.setCover(picked.path);
                } catch (_) {}
              },
              child: cover != null
                  ? Image.file(File(cover),
                      width: width, height: _coverH, fit: BoxFit.cover)
                  : Image.asset(RImg.wxMomentsCoverPhoto,
                      width: width, height: _coverH, fit: BoxFit.cover),
            ),
          ),
          // iv_icon：自己头像 55×55，marginTop205 / marginEnd15（叠出封面底部35）
          Positioned(
            top: 205,
            right: 15,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: avatarImage(WxProfileStore.instance.avatar,
                    width: 55, height: 55, fit: BoxFit.cover),
              ),
            ),
          ),
          // tv_name：18sp 粗体白字，marginTop5（顶对齐头像），marginRight10 在头像左侧
          Positioned(
            top: 210,
            right: 80,
            child: Text(WxProfileStore.instance.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'SourceHanSans',
                  shadows: [
                    Shadow(
                        color: Color(0x66000000),
                        blurRadius: 3,
                        offset: Offset(0, 1)),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  /// tv_qm 签名区：头像下方16dp、宽220右对齐、13sp #737373 最多2行；
  /// 其后 v_zhiding 预留 32dp（头像下探20 + 上边距16 = 36 与流程衔接）
  Widget _qmSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          width: 220,
          margin: const EdgeInsets.only(top: 36, right: 15),
          child: Text(WxProfileStore.instance.sign,
              maxLines: 2,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: 13,
                  color: dc(0xFF737373),
                  fontFamily: 'SourceHanSans')),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  // ---------------- 动态（对标 item_wechat_moments.xml） ----------------
  Widget _momentTile(MomentItem m) {
    final isLong = m.text.length > 100;
    final expanded = _expandedMap[m.id] ?? false;
    return Container(
      margin: const EdgeInsets.only(top: 3, bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头像 36x36 marginTop5
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(m.avatar, width: 36, height: 36, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 名字 16sp bold #576B95
                Padding(
                  padding: const EdgeInsets.only(top: 3, bottom: 3),
                  child: Text(m.name,
                      style: TextStyle(
                          fontSize: 17,
                          color: dc(0xFF576B95),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'SourceHanSans')),
                ),
                // 正文 15sp #191919 maxLines5
                Padding(
                  padding: const EdgeInsets.only(bottom: 3, right: 13),
                  child: Text(
                    m.text,
                    maxLines: isLong && !expanded ? 5 : null,
                    overflow: isLong && !expanded ? TextOverflow.ellipsis : null,
                    style: TextStyle(
                        fontSize: 15,
                        color: dc(0xFF191919),
                        fontFamily: 'SourceHanSans'),
                  ),
                ),
                // 全文
                if (isLong && !expanded)
                  GestureDetector(
                    onTap: () => setState(() => _expandedMap[m.id] = true),
                    child: Text('全文',
                        style: TextStyle(
                            fontSize: 17,
                            color: dc(0xFF576B95),
                            fontFamily: 'SourceHanSans')),
                  ),
                // 配图（对标 cl_pic：marginTop10，单图100/多图3列79）
                if (m.images.isNotEmpty)
                  MomentImagesGrid(
                    images: m.images,
                    margin: const EdgeInsets.only(top: 10, right: 10),
                  ),
                // tv_address：10sp #838383 marginTop3+paddingTop5（有位置时显示）
                if (m.location != null && m.location!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(m.location!,
                        style: TextStyle(
                            fontSize: 10,
                            color: dc(0xFF838383),
                            fontFamily: 'SourceHanSans')),
                  ),
                // 时间行 h30
                SizedBox(
                  height: 30,
                  child: Row(
                    children: [
                      Text(MomentItem.listTime(m.createdAt),
                          style: TextStyle(
                              fontSize: 11,
                              color: dc(0xFF838383),
                              fontFamily: 'SourceHanSans')),
                      const Spacer(),
                      // 自己的动态：删除图标 iv_delete 27x22 paddingH8；
                      // 别人的：更多按钮 iv_more 30x28（对标 Java 显隐规则）
                      m.isMine
                          ? GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _showEditMenu(m),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: SizedBox(
                                  width: 27,
                                  height: 22,
                                  child: Image.asset(
                                      RImg.iconWechatMomentDeleteNormalBg,
                                      fit: BoxFit.contain),
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: () => _showEditMenu(m),
                              child: SizedBox(
                                width: 30,
                                height: 28,
                                child: Image.asset(da(RImg.iconWechatOperations),
                                    fit: BoxFit.contain),
                              ),
                            ),
                      const SizedBox(width: 10),
                    ],
                  ),
                ),
                // 点赞+评论卡 ll_like bg=F6F7F8
                if (m.likes.isNotEmpty || m.comments.isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.fromLTRB(7, 9, 13, 8),
                    color: dc(0xFFF6F7F8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.likes.isNotEmpty)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 2, right: 6),
                                child: Image.asset(RImg.iconMomentPraise,
                                    width: 13,
                                    height: 13,
                                    color: dc(0xFF576B95),
                                    fit: BoxFit.contain),
                              ),
                              Expanded(
                                child: Text(m.likes.join('、'),
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: dc(0xFF576B95),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ],
                          ),
                        if (m.likes.isNotEmpty && m.comments.isNotEmpty)
                          Container(
                              height: 0.33,
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              color: dc(0xFFD6D6D6)),
                        for (final c in m.comments)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: _commentText(c),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _commentText(String c) {
    final idx = c.indexOf('：');
    if (idx < 0) {
      return Text(c,
          style: TextStyle(
              fontSize: 15,
              color: dc(0xFF191919),
              fontFamily: 'SourceHanSans'));
    }
    final name = c.substring(0, idx);
    final rest = c.substring(idx + 1);
    final replyIdx = name.indexOf('回复');
    if (replyIdx > 0) {
      final sender = name.substring(0, replyIdx);
      final replyTo = name.substring(replyIdx + 2);
      return Text.rich(
        TextSpan(children: [
          TextSpan(
              text: sender,
              style: TextStyle(
                  color: dc(0xFF576B95),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'SourceHanSans')),
          TextSpan(
              text: '回复',
              style: TextStyle(
                  color: dc(0xFF191919),
                  fontSize: 15,
                  fontFamily: 'SourceHanSans')),
          TextSpan(
              text: replyTo,
              style: TextStyle(
                  color: dc(0xFF576B95),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'SourceHanSans')),
          TextSpan(
              text: '：',
              style: TextStyle(
                  color: dc(0xFF191919),
                  fontSize: 15,
                  fontFamily: 'SourceHanSans')),
          TextSpan(
              text: rest,
              style: TextStyle(
                  color: dc(0xFF191919),
                  fontSize: 15,
                  fontFamily: 'SourceHanSans')),
        ]),
      );
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(
            text: name,
            style: TextStyle(
                color: dc(0xFF576B95),
                fontSize: 15,
                fontWeight: FontWeight.bold,
                fontFamily: 'SourceHanSans')),
        TextSpan(
            text: '：',
            style: TextStyle(
                color: dc(0xFF191919),
                fontSize: 15,
                fontFamily: 'SourceHanSans')),
        TextSpan(
            text: rest,
            style: TextStyle(
                color: dc(0xFF191919),
                fontSize: 15,
                fontFamily: 'SourceHanSans')),
      ]),
    );
  }

  // ---------------- 悬浮导航 ----------------
  Widget _floatingBar() {
    final dark = _opacity > 0.5;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.white.withOpacity(_opacity),
        child: Column(
          children: [
            StatusBarSpacer(color: Colors.white.withOpacity(_opacity)),
            SizedBox(
              height: 44,
              child: Stack(
                children: [
                  Positioned(
                    left: 5,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 44,
                        padding: const EdgeInsets.only(left: 6, right: 14),
                        alignment: Alignment.centerLeft,
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                              dark ? const Color(0xFF1A1A1A) : Colors.white,
                              BlendMode.srcIn),
                          child: Image.asset(da(RImg.icBack),
                              height: 18, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Opacity(
                      opacity: _opacity,
                      child: Text('朋友圈',
                          style: TextStyle(
                              fontSize: 17,
                              color: dc(0xFF171717),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _showCameraMenu();
                      },
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                            dark ? const Color(0xFF1A1A1A) : Colors.white,
                            BlendMode.srcIn),
                        child: Image.asset(RImg.icWxMineCamera,
                            width: 24, height: 24, fit: BoxFit.contain),
                      ),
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

/// 默认朋友圈封面：柔和天空 + 层叠远山（自绘）
class _CoverPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFB7C9D6), Color(0xFF7E9BB2)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), sky);

    // 光晕
    final glow = Paint()
      ..color = const Color(0x33FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(Offset(w * 0.72, h * 0.28), 60, glow);

    // 远山
    final far = Paint()..color = const Color(0xFF6E8AA0);
    final p1 = Path()
      ..moveTo(0, h * 0.62)
      ..lineTo(w * 0.18, h * 0.48)
      ..lineTo(w * 0.38, h * 0.6)
      ..lineTo(w * 0.58, h * 0.45)
      ..lineTo(w * 0.8, h * 0.6)
      ..lineTo(w, h * 0.5)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(p1, far);

    // 近山
    final near = Paint()..color = const Color(0xFF56728A);
    final p2 = Path()
      ..moveTo(0, h * 0.78)
      ..lineTo(w * 0.25, h * 0.6)
      ..lineTo(w * 0.5, h * 0.76)
      ..lineTo(w * 0.72, h * 0.58)
      ..lineTo(w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(p2, near);

    // 底部压暗
    final shade = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0x00000000), Color(0x22000000)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, h * 0.4, w, h * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, h * 0.4, w, h * 0.6), shade);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

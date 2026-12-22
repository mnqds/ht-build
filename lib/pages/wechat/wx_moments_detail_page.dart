import 'package:flutter/material.dart';

import '../../data/wx_moments_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_moments_dialogs.dart';
import 'wx_moments_edit_page.dart' show MomentImagesGrid;
import '../../res/secure_assets.dart';

/// 微信「朋友圈详情」页（对应 wei_act_moments_detail.xml + MomentsDetailActivity）：
/// 头像/昵称/正文/时间 + 点赞头像墙 + 评论列表 + 底部评论输入条（原版 edt_input 不可输入）
class WxMomentsDetailPage extends StatefulWidget {
  final MomentItem moment;

  const WxMomentsDetailPage({super.key, required this.moment});

  @override
  State<WxMomentsDetailPage> createState() => _WxMomentsDetailPageState();
}

class _WxMomentsDetailPageState extends State<WxMomentsDetailPage> {
  bool _expandedText = false; // tv_bottom「全文」点击展开

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED), // stick_background
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEDEDED)),
            _titleBar(context),
            Expanded(
              child: ListenableBuilder(
                listenable: WxMomentsStore.instance,
                builder: (context, _) {
                  final exists =
                      WxMomentsStore.instance.byId(widget.moment.id) != null;
                  if (!exists) {
                    // 动态已被删除 → 返回
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (context.mounted) Navigator.maybePop(context);
                    });
                  }
                  final m = exists ? WxMomentsStore.instance.byId(widget.moment.id)! : widget.moment;
                  return Container(
                    color: dcCard, // we_chat_detail_bg
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _content(m),
                          if (m.likes.isNotEmpty) _praiseCard(m),
                          if (m.comments.isNotEmpty) ...[
                            const SizedBox(height: 1),
                            _commentCard(m),
                          ],
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            _inputBar(),
          ],
        ),
      ),
    );
  }

  /// rl_title：goBack 30×50(padding10 ml5) + 「详情」16sp + iv_right 50×50(padding15)
  Widget _titleBar(BuildContext context) {
    return Container(
      height: 50,
      color: dc(0xFFEDEDED),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 30,
                height: 50,
                margin: const EdgeInsets.only(left: 5),
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(da(RImg.icBack), fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('详情',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showMomentsEditMenu(context,
                  moment: widget.moment, isDetail: true),
              child: Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(15),
                child: SecureImage.asset(da(RImg.iconMore), fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 内容区：iv_icon 42×42 ml15 mt15（圆角10）+ tv_name 15sp bold #576B95 +
  /// tv_text 16sp #191919 + 时间行（tv_timestamp 11sp #838383 + iv_delete + iv_more 30×28）
  Widget _content(MomentItem m) {
    return Padding(
      padding: const EdgeInsets.only(top: 15, left: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: avatarImage(m.avatar,
                width: 42, height: 42, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10), // 名字/正文起始 67 = 15 + 42 + 10
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 3, right: 3),
                  child: Text(m.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: dc(0xFF576B95),
                          fontFamily: 'SourceHanSans')),
                ),
                if (m.text.isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 3, right: 13, bottom: 3),
                    child: Text(m.text,
                        maxLines: _expandedText ? null : 5,
                        overflow: _expandedText
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 17,
                            height: 1.35,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                if (m.text.length > 100 && !_expandedText)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _expandedText = true),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text('全文',
                          style: TextStyle(
                              fontSize: 17,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                // 配图（对标 MomentsDetailActivity r0 GridLayoutManager 3 列）
                if (m.images.isNotEmpty)
                  MomentImagesGrid(images: m.images),
                // 时间行：tv_timestamp h30（左3补齐 70）+ iv_delete + iv_more(mEnd10)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: SizedBox(
                    height: 30,
                    child: Row(
                      children: [
                        Text(MomentItem.detailTime(m.createdAt),
                            style: TextStyle(
                                fontSize: 11,
                                color: dc(0xFF838383),
                                fontFamily: 'SourceHanSans')),
                        // 自己的动态：iv_delete 27×22dp + paddingH 8dp（对标
                        // wei_act_moments_detail.xml:31 → 图标实际绘制区 11×22dp）
                        if (m.isMine) ...[
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showMomentsEditMenu(context,
                                moment: widget.moment, isDetail: true),
                            child: Container(
                              width: 27,
                              height: 22,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: SecureImage.asset(
                                  RImg.iconWechatMomentDeleteNormalBg,
                                  fit: BoxFit.contain),
                            ),
                          ),
                        ],
                        const Spacer(),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showMomentsEditMenu(context,
                              moment: widget.moment, isDetail: true),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: SecureImage.asset(da(RImg.iconWechatOperations),
                                width: 30, height: 28, fit: BoxFit.contain),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ll_company_praise：#F6F7F8 marginH10 mt10：心形 14×12 ml7 mt18 + 点赞人头像墙（30×30 间距5）
  Widget _praiseCard(MomentItem m) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
      color: dc(0xFFF6F7F8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 18, 0, 0),
            child: SecureImage.asset(RImg.iconCompanyItemDetailHeart,
                width: 14, height: 12, fit: BoxFit.contain),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 5, 13, 5),
              child: Wrap(
                spacing: 5,
                runSpacing: 5,
                children: [
                  for (final name in m.likes)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: avatarImage(avatarForName(name),
                          width: 30, height: 30, fit: BoxFit.cover),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ll_company_comments：#F6F7F8 marginH10：评论图标 14×13 ml7 mt18 + 评论列表
  /// 评论 item（item_wechat_moments_detail_commend.xml）：头像 30×30 mt5 + 名字 12sp bold #586A90 +
  /// 内容 13sp 黑（回复xx 13sp bold #586A90）+ 时间 10sp #818283 右上；item 间距 mb13
  Widget _commentCard(MomentItem m) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: dc(0xFFF6F7F8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(7, 18, 0, 0),
            child: SecureImage.asset(RImg.iconCompanyItemDetailComment,
                width: 14, height: 13, fit: BoxFit.contain),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 9, 13, 5),
              child: Column(
                children: [
                  for (final c in m.comments) _commentItem(c),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _commentItem(String c) {
    // 评论串格式：「A：内容」或「A回复B：内容」
    String sender = c;
    String? replyTo;
    String content = '';
    final i = c.indexOf('：');
    if (i > 0) {
      final head = c.substring(0, i);
      content = c.substring(i + 1);
      const mark = '回复';
      final r = head.indexOf(mark);
      if (r > 0) {
        sender = head.substring(0, r);
        replyTo = head.substring(r + mark.length);
      } else {
        sender = head;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(avatarForName(sender),
                  width: 30, height: 30, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sender,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF586A90),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    children: [
                      if (replyTo != null) ...[
                        TextSpan(
                            text: '回复',
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFF000000),
                                fontFamily: 'SourceHanSans')),
                        TextSpan(
                            text: replyTo,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: dc(0xFF586A90),
                                fontFamily: 'SourceHanSans')),
                      ],
                      TextSpan(
                          text: content,
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFF000000),
                              fontFamily: 'SourceHanSans')),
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

  /// cl_input：#F6F7F8 h50：评论输入框（原版 enabled=false）+ 表情/图片/发送图标
  Widget _inputBar() {
    return Container(
      color: dc(0xFFF6F7F8),
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36,
              margin: const EdgeInsets.only(left: 15, right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: dcCard,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text('评论',
                  style: TextStyle(
                      fontSize: 13,
                      color: dc(0xFFA7A7A7),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          SecureImage.asset(da(RImg.iconWechatInputbarFaces),
              width: 24, height: 24, fit: BoxFit.contain),
          const SizedBox(width: 11.67),
          SecureImage.asset(da(RImg.iconWechatInputbarImageTipBg),
              width: 24.33, height: 19.67, fit: BoxFit.contain),
          const SizedBox(width: 9),
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: SecureImage.asset(RImg.iconCommentSend,
                width: 54, height: 29, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}

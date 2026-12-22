import 'package:flutter/material.dart';
import '../../data/wx_moments_store.dart';
import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_moments_detail_page.dart';
import 'wx_moments_edit_page.dart';
import '../../res/secure_assets.dart';

/// 微信「朋友圈相册」页（对标 wei_act_moments_list.xml + yx0 适配器）
/// 结构：head(封面+名字+签名) → 年份头(70dp「2026年」) → 动态条目(日期+内容) → 相机块
class WxMomentsListPage extends StatelessWidget {
  const WxMomentsListPage(
      {super.key, this.ownerName, this.ownerAvatar, this.ownerContact});

  /// 传了即为查看指定好友的相册（对标 yx0.setWechatUser：头部显示好友资料、
  /// 列表过滤该好友动态）
  final String? ownerName;
  final String? ownerAvatar;

  /// 从好友主页进入时传入该好友：相册仍可点相机发动态，发布人默认该好友
  final Contact? ownerContact;

  static final _me = WxProfileStore.instance;

  /// 是否为查看好友相册（非自己的）
  bool get isOwnerView => ownerName != null;

  @override
  Widget build(BuildContext context) {
    // 监听动态数据：发布/删除后列表即时刷新
    return ListenableBuilder(
      listenable: WxMomentsStore.instance,
      builder: (context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final store = WxMomentsStore.instance;
    final isOwner = ownerName != null;
    // 对标 MomentsListActivity：UPDATE_TIME 倒序；我的相册取 isMine，
    // 好友相册取该好友的动态（好友无备注时按昵称，改过备注时按头像匹配）
    final list = store.moments
        .where((m) => isOwner
            ? (!m.isMine &&
                (m.avatar == ownerAvatar || m.name == ownerName))
            : m.isMine)
        .toList()
      ..sort((a, b) =>
          (b.createdAt ?? DateTime(1970)).compareTo(a.createdAt ?? DateTime(1970)));
    final thisYear = DateTime.now().year;

    final rows = <_Row>[_Row.type3()];
    // postType5 相机块（对标 MomentsListActivity.getMomentList：head 之后、
    // 动态之前就 add 相机实体，所以发布后相机不会被新动态挤走）
    // 原版仅自己的相册显示相机块；查看好友相册无相机块
    if (!isOwner) rows.add(_Row.add());
    int? lastYear;
    for (final m in list) {
      final y = (m.createdAt ?? DateTime(1970)).year;
      if (y != thisYear && y != lastYear) {
        rows.add(_Row.type2(y));
      }
      lastYear = y;
      rows.add(_Row.item(m));
    }

    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard, // we_chat_list_bg
        body: Stack(
          children: [
            Positioned.fill(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: rows.length,
                itemBuilder: (context, i) =>
                    _buildRow(context, rows, i, store),
              ),
            ),
            // cl_top：返回 icon_back_white 43x43 padding10 marginTop4（status 后）
            Positioned(
              left: 0,
              top: MediaQuery.of(context).padding.top + 4,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 43,
                  height: 43,
                  padding: const EdgeInsets.all(10),
                  child: SecureImage.asset(RImg.iconBackWhite,
                      width: 23, height: 23, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(BuildContext context, List<_Row> rows, int i,
      WxMomentsStore store) {
    final r = rows[i];
    switch (r.kind) {
      case _RowKind.head:
        return _head(context, empty: rows.length == 1);
      case _RowKind.year:
        // item_wechat_moments_list_year：70dp，「2026年」20sp bold #191919 marginTop40 marginStart15
        return SizedBox(
          height: 70,
          child: Padding(
            padding: const EdgeInsets.only(left: 15, top: 40),
            child: Text('${r.year}年',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF191919),
                    fontFamily: 'SourceHanSans')),
          ),
        );
      case _RowKind.add:
        return _addRow(context, rows, i);
      case _RowKind.item:
        return _itemRow(context, rows, i, r.moment!, store);
    }
  }

  Widget _defaultCover() {
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          OverflowBox(
            maxHeight: 450,
            alignment: Alignment.bottomCenter,
            child: SecureImage.asset('assets/img/wx_moments_cover.jpg',
                width: double.infinity,
                height: 450,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: dc(0xFF808080))),
          ),
          // 原版封面花田整体偏深、饱和
          Container(color: Colors.black.withOpacity(0.30)),
        ],
      ),
    );
  }

  /// 原版实测：封面高 324dp；头像 61×61dp 圆角 10、右距 15dp、下沿超出封面 17.3dp；
  /// 名字 20sp bold 白；签名 14sp #737373 右对齐；无动态时显示居中的「— —」。
  Widget _head(BuildContext context, {bool empty = false}) {
    final showName = ownerName ?? _me.name;
    final showAvatar = ownerAvatar ?? _me.avatar;
    final signText = isOwnerView
        ? ((ownerContact?.sign?.isNotEmpty ?? false)
            ? ownerContact!.sign!
            : '热爱生活~')
        : _me.sign;
    return Column(
      children: [
        SizedBox(
          height: 341.3,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 324,
                child: WxMomentsStore.instance.coverPath != null && !isOwnerView
                    ? SecureImage.asset(WxMomentsStore.instance.coverPath!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: dc(0xFF808080)))
                    : _defaultCover(),
              ),
              Positioned(
                right: 15 + 61 + 10,
                top: 285,
                child: Text(showName,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
              Positioned(
                right: 15,
                top: 280,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: avatarImage(showAvatar, width: 61, height: 61),
                ),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 220,
            margin: const EdgeInsets.only(top: 16, right: 15),
            child: isOwnerView
                ? Text(signText,
                    textAlign: TextAlign.right,
                    maxLines: 2,
                    style: TextStyle(
                        fontSize: 14,
                        color: dc(0xFF737373),
                        fontFamily: 'SourceHanSans'))
                : ListenableBuilder(
                    listenable: _me,
                    builder: (_, __) => _me.sign.isEmpty
                        ? const SizedBox.shrink()
                        : Text(_me.sign,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            style: TextStyle(
                                fontSize: 14,
                                color: dc(0xFF737373),
                                fontFamily: 'SourceHanSans')),
                  ),
          ),
        ),
        if (empty && isOwnerView) ...[
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                  width: 11,
                  height: 1.4,
                  color: dc(0xFFB3B3B3)),
              const SizedBox(width: 5),
              Container(
                  width: 11,
                  height: 1.4,
                  color: dc(0xFFB3B3B3)),
            ],
          ),
        ],
        const SizedBox(height: 32), // v_zhiding 32dp
      ],
    );
  }

  /// postType==5 相机块：79x79 图 + 下方留白，点击进入发表页（OnMomentAddClick）
  Widget _addRow(BuildContext context, List<_Row> rows, int i) {
    final isLast = i == rows.length - 1;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(AppPageRoute(
          builder: (_) => WxMomentsEditPage(defaultSender: ownerContact))),
      child: Column(
        children: [
          const SizedBox(height: 28), // v_space2
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 79,
              height: 79,
              margin: const EdgeInsets.only(left: 75),
              color: dc(0xFFF7F7F7),
              child: SecureImage.asset(da(RImg.iconWechatMomentAddCametaBg),
                  fit: BoxFit.contain),
            ),
          ),
          if (isLast) _bottomSpace(),
        ],
      ),
    );
  }

  /// 末条底部：v_space3 75dp + ic_moment_list_bottom_bg 70x13
  Widget _bottomSpace() {
    return Container(
      height: 75,
      alignment: Alignment.center,
      child: SecureImage.asset(da(RImg.icMomentListBottomBg),
          width: 70, height: 13, fit: BoxFit.fill),
    );
  }

  /// 动态条目（yx0.onBindViewHolder type1 规则）
  Widget _itemRow(
      BuildContext context, List<_Row> rows, int i, MomentItem m, _) {
    final t = m.createdAt ?? DateTime(1970);
    final now = DateTime.now();
    // getTime：今天=1 / 昨天=2 / 更早=0
    final isToday = t.year == now.year && t.month == now.month && t.day == now.day;
    final isYesterday = !isToday &&
        t.year == now.year &&
        t.month == now.month &&
        now.day - t.day == 1;

    // 与前一条的间隔/日期显示：前一条是头/年份头/相机块 → 28dp+日期；同天 → 5dp 无日期
    var prevIsHead = rows[i - 1].kind != _RowKind.item;
    if (!prevIsHead) {
      final pt = rows[i - 1].moment!.createdAt!;
      prevIsHead = !(pt.year == t.year && pt.month == t.month && pt.day == t.day);
    }
    final headSpace = prevIsHead ? 28.0 : 5.0;

    // 「仅对朋友展示最近三天的内容」：今天条目且是最后一条动态/下一条非今天
    String? showDesc;
    if (isToday) {
      _Row? next;
      for (var j = i + 1; j < rows.length; j++) {
        if (rows[j].kind == _RowKind.item) {
          next = rows[j];
          break;
        }
        if (rows[j].kind == _RowKind.add) break;
      }
      if (next == null ||
          !(next.moment!.createdAt!.year == now.year &&
              next.moment!.createdAt!.month == now.month &&
              next.moment!.createdAt!.day == now.day)) {
        showDesc = '仅对朋友展示最近三天的内容';
      }
    }

    // 末条动态显示底部留白（对标 yx0：i2 == size-1 才显示 v_space3）
    final isLastItem = i == rows.length - 1;
    // 内容列（对标 item_wechat_moments_list.xml：
    // cl_pic / tv_content 均 marginStart 75dp、marginEnd 14dp，从左侧 75dp 开始）
    Widget content;
    if (m.images.isNotEmpty) {
      content = Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 最多 2 张 79×79（APK 仅 iv_image1/iv_image2，紧邻无间距）
            for (final img in m.images.take(2))
              GestureDetector(
                onTap: () => _openDetail(context, m),
                child: SizedBox(
                  width: 79,
                  height: 79,
                  child: momentImage(img, fit: BoxFit.cover),
                ),
              ),
            if (m.text.isNotEmpty)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openDetail(context, m),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6, right: 10, top: 3),
                    child: Text(m.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 15,
                            color: dc(0xFF191919),
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ),
          ],
        ),
      );
    } else {
      // tv_content：bg#F7F7F7 15sp #191919 maxLines2 paddingV10 paddingStart7
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openDetail(context, m),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(right: 14),
          padding: const EdgeInsets.only(left: 7, top: 10, bottom: 10),
          color: dc(0xFFF7F7F7),
          child: Text(m.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF191919),
                  fontFamily: 'SourceHanSans')),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDetail(context, m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: headSpace),
          // 日期列与内容同一行（tv_day marginStart15 marginTop3，占左 60dp）
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 75,
                child: Padding(
                  padding: const EdgeInsets.only(left: 15, top: 3),
                  child: prevIsHead
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                                isToday
                                    ? '今天'
                                    : isYesterday
                                        ? '昨天'
                                        : t.day.toString().padLeft(2, '0'),
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: dc(0xFF191919),
                                    fontFamily: 'SourceHanSans')),
                            if (!isToday && !isYesterday)
                              Padding(
                                padding: const EdgeInsets.only(left: 1, bottom: 1),
                                child: Text('${t.month}月',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: dc(0xFF191919),
                                        fontFamily: 'SourceHanSans')),
                              ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              Expanded(child: content),
            ],
          ),
          if (showDesc != null)
            // cl_show_set：126dp，左右 22x1 线 + 13sp 灰 + 前往设置 13sp #576B95
            SizedBox(
              height: 126,
              child: Column(
                children: [
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 22, height: 1, color: dc(0xFF7F7F7F)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        child: Text(showDesc,
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFF7F7F7F),
                                fontFamily: 'SourceHanSans')),
                      ),
                      Container(width: 22, height: 1, color: dc(0xFF7F7F7F)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('前往设置',
                      style: TextStyle(
                          fontSize: 13,
                          color: dc(0xFF576B95),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                ],
              ),
            ),
          if (isLastItem) _bottomSpace(),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, MomentItem m) {
    Navigator.of(context).push(
        AppPageRoute(builder: (_) => WxMomentsDetailPage(moment: m)));
  }
}

enum _RowKind { head, year, item, add }

class _Row {
  final _RowKind kind;
  final MomentItem? moment;
  final int? year;
  const _Row._(this.kind, this.moment, this.year);
  factory _Row.type3() => const _Row._(_RowKind.head, null, null);
  factory _Row.type2(int y) => _Row._(_RowKind.year, null, y);
  factory _Row.item(MomentItem m) => _Row._(_RowKind.item, m, null);
  factory _Row.add() => const _Row._(_RowKind.add, null, null);
}

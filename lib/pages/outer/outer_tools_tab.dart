import 'package:flutter/material.dart';

import '../../res/app_transitions.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../alipay/zfb_ant_credit_pay_page.dart';
import '../alipay/zfb_balance_page.dart';
import '../home/my_wallet_page.dart';
import '../home/video_watermark_page.dart';
import '../wechat/wx_add_friend_page.dart';
import '../wechat/wx_moments_page.dart';
import 'outer_collect_sound_page.dart';
import 'outer_ui.dart';

/// 外层「工具」Tab：渐变大标题 + 搜索 + 分类筛选 + 常用 + 分组工具清单。
class OuterToolsTab extends StatefulWidget {
  const OuterToolsTab({super.key});

  @override
  State<OuterToolsTab> createState() => _OuterToolsTabState();
}

class _OuterToolsTabState extends State<OuterToolsTab> {
  static const _categories = ['全部', '支付装扮', '社交装扮', '媒体处理', '整蛊模拟'];

  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';
  String _category = '全部';

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<_ToolEntry> _entries(BuildContext context) => [
        _ToolEntry('装逼余额', '修改小支账户余额', '支付装扮',
            asset: RImg.saiQaBalance,
            grad: kOuterGradBlue,
            onTap: () => _open(context, const ZfbBalancePage())),
        _ToolEntry('装逼零钱', '修改微信零钱余额', '支付装扮',
            asset: RImg.saiQwWallet,
            tintPng: true,
            grad: kOuterGradGreen,
            onTap: () => _open(context, const MyWalletPage())),
        _ToolEntry('花呗扮穷', '调整花呗可用额度', '支付装扮',
            asset: RImg.saiQaHuabei,
            grad: kOuterGradCyan,
            onTap: () => _open(context, const ZfbAntCreditPayPage())),
        _ToolEntry('朋友圈集赞', '生成点赞与评论效果', '社交装扮',
            icon: Icons.thumb_up_alt_rounded,
            grad: kOuterGradTeal,
            onTap: () => _open(context, const WxMomentsPage())),
        _ToolEntry('新的朋友', '模拟好友申请列表', '社交装扮',
            icon: Icons.person_add_alt_1_rounded,
            grad: kOuterGradOrange,
            onTap: () => _open(context, const WxAddFriendPage())),
        _ToolEntry('视频去水印', '解析链接并保存到相册', '媒体处理',
            icon: Icons.video_library_rounded,
            grad: kOuterGradViolet,
            onTap: () => _open(context, const VideoWatermarkPage())),
        _ToolEntry('模拟收款声音', '多种收款语音装逼效果', '整蛊模拟',
            icon: Icons.campaign_rounded,
            grad: kOuterGradPink,
            onTap: () => _open(context, const OuterCollectSoundPage())),
        _ToolEntry('模拟来电', '自定义来电界面', '整蛊模拟',
            icon: Icons.phone_in_talk_rounded,
            grad: kOuterGradIndigo,
            upcoming: true),
        _ToolEntry('模拟没电关机', '低电量弹窗', '整蛊模拟',
            icon: Icons.battery_charging_full_rounded,
            grad: kOuterGradAmber,
            upcoming: true),
      ];

  bool _match(_ToolEntry e) {
    if (_category != '全部' && e.category != _category) return false;
    if (_query.isEmpty) return true;
    final q = _query.trim().toLowerCase();
    return e.title.toLowerCase().contains(q) ||
        e.subtitle.toLowerCase().contains(q);
  }

  Color _catColor(String cat) {
    switch (cat) {
      case '支付装扮':
        return const Color(0xFF1A5CFF);
      case '社交装扮':
        return const Color(0xFF12B886);
      case '媒体处理':
        return const Color(0xFF7B5CFF);
      default:
        return const Color(0xFFFF7A45);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final k = constraints.maxWidth / 390.0;
        final all = _entries(context);
        final visible = all.where(_match).toList();
        return Container(
          color: kOuterBg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, k),
              Expanded(
                child: Transform.translate(
                  offset: Offset(0, -22 * k),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16 * k, 0, 16 * k, 6 * k),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _searchBox(k),
                        SizedBox(height: 10 * k),
                        _chips(k),
                        _sectionHead(k, '常用',
                            top: 11, bottom: 7, count: null),
                        _favRow(context, k),
                        _sectionHead(k, '全部工具',
                            top: 11,
                            bottom: 4,
                            count: '共 ${visible.length} 个'),
                        if (visible.isEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 36 * k),
                            child: Center(
                              child: Text(
                                '没有找到相关工具',
                                style: TextStyle(
                                  fontSize: 13 * k,
                                  color: kOuterSub,
                                  fontFamily: 'SourceHanSans',
                                ),
                              ),
                            ),
                          )
                        else
                          for (final cat in _categories.skip(1))
                            ..._group(context, k, cat,
                                visible.where((e) => e.category == cat).toList()),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- 渐变头图 ----------------
  Widget _header(BuildContext context, double k) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28 * k)),
      child: Container(
        decoration: const BoxDecoration(gradient: kOuterBrandGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: OuterHeaderDecor(
                k: k,
                mark: '具',
                markSize: 128,
                markRight: 20,
                markBottom: -40,
                ringSize: 190,
                ringRight: -60,
                ringTop: 20,
              ),
            ),
            Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top),
                SizedBox(
                  height: 44 * k,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16 * k),
                    child: Row(
                      children: [
                        Text(
                          '工具',
                          style: TextStyle(
                            fontSize: 22 * k,
                            height: 1.0,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5 * k,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans',
                          ),
                        ),
                        const Spacer(),
                        outerHeaderIconButton(
                          k: k,
                          icon: Icons.search,
                          onTap: () => _searchFocus.requestFocus(),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24 * k),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHead(double k, String title,
      {double top = 15, double bottom = 9, String? count}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(2 * k, top * k, 2 * k, bottom * k),
      child: Row(
        children: [
          Container(
            width: 4 * k,
            height: 16 * k,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2 * k),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5C97FF), Color(0xFF1A5CFF)],
              ),
            ),
          ),
          SizedBox(width: 8 * k),
          Text(
            title,
            style: TextStyle(
              fontSize: 16 * k,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2 * k,
              color: const Color(0xFF141B2E),
              fontFamily: 'SourceHanSans',
            ),
          ),
          const Spacer(),
          if (count != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 9 * k, vertical: 3 * k),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF1F8),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                count,
                style: TextStyle(
                  fontSize: 11 * k,
                  height: 1.0,
                  color: const Color(0xFF7C8599),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchBox(double k) {
    return Container(
      height: 42 * k,
      padding: EdgeInsets.symmetric(horizontal: 10 * k),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14 * k),
        border: Border.all(color: const Color(0xFFDFE5F2), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1F112C6E),
            blurRadius: 20 * k,
            offset: Offset(0, 8 * k),
          ),
        ],
      ),
      child: Row(
        children: [
          OuterGradientTile(
            size: 28 * k,
            radius: 9 * k,
            grad: kOuterGradBlue,
            child: Icon(Icons.search, size: 15 * k, color: Colors.white),
          ),
          SizedBox(width: 9 * k),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              focusNode: _searchFocus,
              onChanged: (v) => setState(() => _query = v),
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                fontSize: 12.5 * k,
                height: 1.2,
                color: kOuterInk,
                fontFamily: 'SourceHanSans',
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: '搜索工具，如：水印、来电',
                hintStyle: TextStyle(
                  fontSize: 12.5 * k,
                  height: 1.2,
                  color: const Color(0xFF9AA3B5),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chips(double k) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const ClampingScrollPhysics(),
      child: Row(
        children: [
          for (final cat in _categories) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _category = cat),
              child: Container(
                height: 28 * k,
                padding: EdgeInsets.symmetric(horizontal: 10 * k),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: _category == cat
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF3E86FF), Color(0xFF1A5CFF)],
                        )
                      : null,
                  color: _category == cat ? null : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _category == cat
                        ? Colors.transparent
                        : const Color(0xFFE2E7F2),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _category == cat
                          ? const Color(0x521A5CFF)
                          : const Color(0x0A112C6E),
                      blurRadius: _category == cat ? 10 * k : 6 * k,
                      offset: Offset(0, _category == cat ? 4 * k : 2 * k),
                    ),
                  ],
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontSize: 12 * k,
                    height: 1.0,
                    fontWeight:
                        _category == cat ? FontWeight.w700 : FontWeight.w400,
                    color: _category == cat
                        ? Colors.white
                        : const Color(0xFF5E6678),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
            if (cat != _categories.last) SizedBox(width: 6 * k),
          ],
        ],
      ),
    );
  }

  Widget _favRow(BuildContext context, double k) {
    final items = [
      _FavItem('装逼零钱', Icons.account_balance_wallet_rounded, kOuterGradGreen,
          () => _open(context, const MyWalletPage())),
      _FavItem('朋友圈集赞', Icons.thumb_up_alt_rounded, kOuterGradTeal,
          () => _open(context, const WxMomentsPage())),
      _FavItem('视频去水印', Icons.video_library_rounded, kOuterGradViolet,
          () => _open(context, const VideoWatermarkPage())),
      _FavItem('模拟来电', Icons.phone_in_talk_rounded, kOuterGradBlue,
          () => showAppToast(context, '模拟来电即将上线')),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: 9 * k),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: items[i].onTap,
              child: Container(
                padding: EdgeInsets.fromLTRB(4 * k, 9 * k, 4 * k, 8 * k),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14 * k),
                  border: Border.all(color: kOuterLine, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x0F172B63),
                      blurRadius: 12 * k,
                      offset: Offset(0, 4 * k),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    OuterGradientTile(
                      size: 34 * k,
                      radius: 11 * k,
                      grad: items[i].grad,
                      child: Icon(items[i].icon,
                          size: 19 * k, color: Colors.white),
                    ),
                    SizedBox(height: 6 * k),
                    Text(
                      items[i].title,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11 * k,
                        height: 1.1,
                        color: const Color(0xFF2C3242),
                        fontFamily: 'SourceHanSans',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _group(
      BuildContext context, double k, String title, List<_ToolEntry> items) {
    if (items.isEmpty) return const [];
    final color = _catColor(title);
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(2 * k, 9 * k, 2 * k, 5 * k),
        child: Row(
          children: [
            Container(
              width: 12 * k,
              height: 12 * k,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 6 * k,
                height: 6 * k,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
            SizedBox(width: 6 * k),
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5 * k,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3 * k,
                color: const Color(0xFF5F687C),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ],
        ),
      ),
      OuterPanel(
        k: k,
        radius: 15,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++)
              _toolRow(context, k, items[i], showDivider: i > 0),
          ],
        ),
      ),
    ];
  }

  Widget _toolRow(BuildContext context, double k, _ToolEntry e,
      {required bool showDivider}) {
    final tile = OuterGradientTile(
      size: 34 * k,
      radius: 11 * k,
      grad: e.grad,
      child: e.asset != null
          ? outerAssetIcon(e.asset!, 18 * k,
              tint: Colors.white, tintPng: e.tintPng)
          : Icon(e.icon, size: 18 * k, color: Colors.white),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: e.upcoming || e.onTap == null
          ? () => showAppToast(context, '${e.title}即将上线')
          : e.onTap!,
      child: Container(
        height: 46 * k,
        padding: EdgeInsets.symmetric(horizontal: 11 * k),
        decoration: showDivider
            ? const BoxDecoration(
                border: Border(top: BorderSide(color: kOuterDivider, width: 1)),
              )
            : null,
        child: Row(
          children: [
            Opacity(opacity: e.upcoming ? 0.55 : 1, child: tile),
            SizedBox(width: 10 * k),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5 * k,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                      color: e.upcoming
                          ? const Color(0xFF99A2B2)
                          : kOuterCellText,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  SizedBox(height: 3 * k),
                  Text(
                    e.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5 * k,
                      height: 1.1,
                      color: kOuterSub,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                ],
              ),
            ),
            if (e.upcoming)
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 8 * k, vertical: 4 * k),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E9),
                  borderRadius: BorderRadius.circular(7 * k),
                ),
                child: Text(
                  '即将上线',
                  style: TextStyle(
                    fontSize: 10 * k,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFFF6B2C),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              )
            else
              outerChevron(k: k),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }
}

class _FavItem {
  final String title;
  final IconData icon;
  final OuterGrad grad;
  final VoidCallback onTap;

  const _FavItem(this.title, this.icon, this.grad, this.onTap);
}

class _ToolEntry {
  final String title;
  final String subtitle;
  final String category;
  final String? asset;
  final IconData? icon;
  final bool tintPng;
  final OuterGrad grad;
  final bool upcoming;
  final VoidCallback? onTap;

  const _ToolEntry(
    this.title,
    this.subtitle,
    this.category, {
    this.asset,
    this.icon,
    this.tintPng = false,
    required this.grad,
    this.upcoming = false,
    this.onTap,
  });
}

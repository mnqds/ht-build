import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common/ui.dart';
import 'zfb_fund_sector_pages.dart';
import 'zfb_fund_sub_pages.dart';
import 'zfb_gold_page.dart';
import '../../res/secure_assets.dart';

/// 理财页 → 基金（原版「基金市场」，对照 1080×2344 实跑截图）
class ZfbFundMainPage extends StatefulWidget {
  const ZfbFundMainPage({super.key});

  @override
  State<ZfbFundMainPage> createState() => _ZfbFundMainPageState();
}

class _ZfbFundMainPageState extends State<ZfbFundMainPage> {
  static const _img = 'assets/img/ali_fund_';
  static const _blue = Color(0xFF1677FF);

  int _index = 0;
  String _search = '示例消费创新混合C';
  String _slogan = '好基会上支付宝·投资赢利用户2.04亿人';
  String _challengeText = '收益挑战赛进行中';
  String _rewardText = '查看最新奖池金额 ›';
  String _laoyouText = '专属最高286元回归礼';
  String _dividendText = '还没买第一只？红利基金10元就能开始';

  static const _grid = [
    ['基金排行', 'mk-grid-paihang.png'],
    ['热门板块', 'mk-grid-bankuai.png'],
    ['金选好基', 'mk-grid-jinxuan.png'],
    ['值得投', 'mk-grid-zhidetou.png'],
    ['潜力信号', 'mk-grid-qianli.png'],
    ['偏股基金', 'mk-grid-piangu.png'],
    ['偏债基金', 'mk-grid-pianzhai.png'],
    ['指数+', 'mk-grid-zhishu.png'],
    ['全球投资', 'mk-grid-quanqiu.png'],
    ['新发基金', 'mk-grid-xinfa.png'],
    ['黄金', 'mk-grid-huangjin.png'],
  ];

  Future<String?> _edit(String title, String value) async {
    final ctrl = TextEditingController(text: value);
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 26),
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: SizedBox(
            width: 308,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(title,
                    style: const TextStyle(
                        fontSize: 19,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        fontFamily: 'PingFangSC')),
                const SizedBox(height: 20),
                Container(
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.only(left: 10, right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          style: const TextStyle(
                              fontSize: 16.5,
                              height: 1.0,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans'),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setSt(() {}),
                        ),
                      ),
                      if (ctrl.text.isNotEmpty)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            ctrl.clear();
                            setSt(() {});
                          },
                          child: Container(
                            width: 17,
                            height: 17,
                            decoration: const BoxDecoration(
                              color: Color(0xFFBDBDBD),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                size: 12, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(height: 0.6, color: const Color(0xFFE8E8E8)),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: const Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF111111),
                                    fontFamily: 'PingFangSC')),
                          ),
                        ),
                      ),
                      Container(
                          width: 0.6,
                          height: 52,
                          color: const Color(0xFFE8E8E8)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx, ctrl.text.trim()),
                          child: const Center(
                            child: Text('确认',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2196F3),
                                    fontFamily: 'PingFangSC')),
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
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F8),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    // ===== 红色头部 + banner =====
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFF5332F), Color(0xFFF44A45)],
                        ),
                      ),
                      padding: EdgeInsets.only(top: top + 6),
                      child: Column(
                        children: [
                          _headerRow(),
                          const SizedBox(height: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () async {
                              final v = await _edit('修改顶部宣传语', _slogan);
                              if (v != null && v.isNotEmpty && mounted)
                                setState(() => _slogan = v);
                            },
                            child: Text(_slogan,
                                style: const TextStyle(
                                    fontSize: 10.5, color: Color(0xCCFFFFFF))),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SecureImage.asset('${_img}mk-event.jpg',
                                  width: double.infinity,
                                  height: 122,
                                  fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                    // ===== 白色内容区 =====
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFF5F6F8),
                        borderRadius: BorderRadius.vertical(
                            top: Radius.circular(14)),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          _gridSection(),
                          const SizedBox(height: 8),
                          _challengeBar(),
                          const SizedBox(height: 10),
                          _laoyouCard(),
                          const SizedBox(height: 14),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('基金小白第一笔怎么买？',
                                  style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A1A1A))),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SecureImage.asset('${_img}mk-xinren.jpg',
                                  width: double.infinity, fit: BoxFit.fitWidth),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => showAppToast(context, '模拟页面'),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SecureImage.asset('${_img}mk-banner.jpg',
                                    width: double.infinity,
                                    fit: BoxFit.fitWidth),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _dividendBar(),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _headerRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 10),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const SizedBox(
              width: 26,
              height: 34,
              child: Center(
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 18, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final v = await _edit('修改搜索框文字', _search);
                if (v != null && v.isNotEmpty && mounted)
                  setState(() => _search = v);
              },
              child: Container(
                height: 32,
                padding: const EdgeInsets.only(left: 10, right: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search,
                        size: 16, color: Color(0xFF9A9A9A)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(_search,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13.5, color: Color(0xFF333333))),
                    ),
                    Container(
                        width: 0.7, height: 14, color: const Color(0xFFDDDDDD)),
                    const SizedBox(width: 8),
                    const Text('搜索',
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: _blue)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '模拟页面'),
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF3EC8FF), Color(0xFF1978FF)]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.smart_toy, size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '模拟页面'),
            child: const Icon(Icons.qr_code_scanner,
                size: 22, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _gridSection() {
    const row1 = [
      ['基金排行', 'mk-grid-paihang.png'],
      ['热门板块', 'mk-grid-bankuai.png'],
      ['金选好基', 'mk-grid-jinxuan.png'],
      ['值得投', 'mk-grid-zhidetou.png'],
      ['潜力信号', 'mk-grid-qianli.png'],
      ['股债搭配', 'mk-grid-guzhai.png'],
    ];
    const row2 = [
      ['偏股基金', 'mk-grid-piangu.png'],
      ['偏债基金', 'mk-grid-pianzhai.png'],
      ['指数+', 'mk-grid-zhishu.png'],
      ['全球投资', 'mk-grid-quanqiu.png'],
      ['新发基金', 'mk-grid-xinfa.png'],
      ['黄金基金', 'mk-grid-huangjin.png'],
    ];
    return SizedBox(
      height: 146,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 6, right: 6),
        child: Column(
          children: [
            Row(
              children: [
                for (final it in row1)
                  SizedBox(width: 68, child: _gridItem(it[0], it[1])),
              ],
            ),
            Row(
              children: [
                for (final it in row2)
                  SizedBox(width: 68, child: _gridItem(it[0], it[1])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _gridItem(String label, String icon) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (label == '基金排行') {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const ZfbFundListPage(title: '排行')),
          );
        } else if (label == '黄金基金') {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ZfbGoldPage()),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => ZfbFundSectorPage(title: label)),
          );
        }
      },
      child: SizedBox(
        height: 71,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SecureImage.asset('$_img$icon', width: 28, height: 28,
                fit: BoxFit.contain),
            const SizedBox(height: 5),
            Text(label,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF333333))),
          ],
        ),
      ),
    );
  }

  Widget _challengeBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF8B9BFF), Color(0xFF6E7DFA)]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events_outlined, size: 16, color: Colors.white),
          const SizedBox(width: 5),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final v = await _edit('修改挑战赛文案', _challengeText);
              if (v != null && v.isNotEmpty && mounted)
                setState(() => _challengeText = v);
            },
            child: Text(_challengeText,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final v = await _edit('修改奖池文案', _rewardText);
              if (v != null && v.isNotEmpty && mounted)
                setState(() => _rewardText = v);
            },
            child: Text(_rewardText,
                style: const TextStyle(fontSize: 12, color: Color(0xE6FFFFFF))),
          ),
        ],
      ),
    );
  }

  Widget _laoyouCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('老友专享',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
              const Spacer(),
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(right: 4),
                decoration: const BoxDecoration(
                    color: Color(0xFFCCCCCC), shape: BoxShape.circle),
              ),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                    color: Color(0xFFCCCCCC), shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SecureImage.asset('${_img}mk-laoyou-gift.png',
                  width: 18, height: 18),
              const SizedBox(width: 6),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final v = await _edit('修改老友专享文案', _laoyouText);
                    if (v != null && v.isNotEmpty && mounted)
                      setState(() => _laoyouText = v);
                  },
                  child: Text(_laoyouText,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF222222))),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFF8A3D), Color(0xFFFF5A1F)]),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text('去看看',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dividendBar() {
    return Container(
      height: 36,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
                color: Color(0xFFFA3A2A), shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          const Text('分红实况',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFA3A2A))),
          const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final v = await _edit('修改分红实况文案', _dividendText);
                if (v != null && v.isNotEmpty && mounted)
                  setState(() => _dividendText = v);
              },
              child: Text(_dividendText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222))),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '模拟页面'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFA3A2A),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Text('看名单',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    const icons = ['mk-tab-market.png', 'mk-tab-rank.png', 'mk-tab-watch.png', 'mk-tab-holding.png'];
    const labels = ['基金市场', '排行', '自选', '持有'];
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i == 0) {
                        setState(() => _index = 0);
                      } else if (i == 1 || i == 2) {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ZfbFundListPage(
                                title: i == 1 ? '排行' : '自选'),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => const ZfbFundHoldPage()),
                        );
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SecureImage.asset('$_img${icons[i]}',
                            width: 22,
                            height: 22,
                            fit: BoxFit.contain,
                            color: _index == i
                                ? _blue
                                : const Color(0xFF98999A),
                            colorBlendMode: BlendMode.srcIn),
                        const SizedBox(height: 3),
                        Text(labels[i],
                            style: TextStyle(
                                fontSize: 10.5,
                                color: _index == i
                                    ? _blue
                                    : const Color(0xFF98999A))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

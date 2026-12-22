import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

const String _fundImg = 'assets/img/ali_fund_';

/// 通用修改弹窗（原版样式：白底圆角14、灰底#F4F4F5输入框、取消/确认）
Future<String?> zfbEditTextDialog(
  BuildContext context,
  String title,
  String value, {
  String? subtitle,
  Color confirmColor = const Color(0xFF2196F3),
}) {
  final ctrl = TextEditingController(text: value);
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 26),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.0,
                        color: Color(0xFF8A8A8E),
                        fontFamily: 'SourceHanSans')),
              ],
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
                        width: 0.6, height: 52, color: const Color(0xFFE8E8E8)),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx, ctrl.text.trim()),
                        child: Center(
                          child: Text('确认',
                              style: TextStyle(
                                  fontSize: 18,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: confirmColor,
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

/// 基金条目（可编辑）
class FundItem {
  String name;
  String typeRisk;
  String pct;
  FundItem(this.name, this.typeRisk, this.pct);
}

List<FundItem> defaultFundItems() => [
      FundItem('示例沪深300指数联接A', '指数型 · 中风险', '+18.66%'),
      FundItem('星图稳健增长混合C', '混合型 · 中高风险', '+12.38%'),
      FundItem('示例科技先锋股票A', '混合型 · 中高风险', '+8.21%'),
    ];

/// 基金排行 / 自选 子页（对照原版 1080×2344 截图）
class ZfbFundListPage extends StatefulWidget {
  final String title;
  const ZfbFundListPage({super.key, required this.title});

  @override
  State<ZfbFundListPage> createState() => _ZfbFundListPageState();
}

class _ZfbFundListPageState extends State<ZfbFundListPage> {
  final List<FundItem> _items = defaultFundItems();

  Future<void> _showInfo(FundItem it) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 44),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 26),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(it.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
            ),
            const SizedBox(height: 16),
            Text('近一年收益率 ${it.pct}',
                style: const TextStyle(
                    fontSize: 15, color: Color(0xFF555555))),
            const SizedBox(height: 8),
            const Text('已加入基金产品清单',
                style: TextStyle(fontSize: 15, color: Color(0xFF555555))),
            const SizedBox(height: 18),
            Container(height: 0.6, color: const Color(0xFFEAEAEA)),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(ctx),
                child: const Center(
                  child: Text('知道了',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D6BD8))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editItem(FundItem it) async {
    final name = await zfbEditTextDialog(context, '修改基金名称', it.name);
    if (name == null || name.isEmpty || !mounted) return;
    final typeRisk = await zfbEditTextDialog(context, '修改基金类型', it.typeRisk);
    if (typeRisk == null || typeRisk.isEmpty || !mounted) return;
    final pct = await zfbEditTextDialog(context, '修改近一年收益率', it.pct);
    if (pct == null || pct.isEmpty || !mounted) return;
    setState(() {
      it.name = name;
      it.typeRisk = typeRisk;
      it.pct = pct;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F8),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F6F8),
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const Center(
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 20, color: Color(0xFF1A1A1A)),
            ),
          ),
          title: Text(widget.title,
              style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A))),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 20),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 6),
                  for (var i = 0; i < _items.length; i++) ...[
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showInfo(_items[i]),
                      onLongPress: () => _editItem(_items[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_items[i].name,
                                      style: const TextStyle(
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A1A1A))),
                                  const SizedBox(height: 6),
                                  Text(_items[i].typeRisk,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF999999))),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(_items[i].pct,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFD9333F),
                                    fontFamily: 'AlipayNumber')),
                          ],
                        ),
                      ),
                    ),
                    if (i != _items.length - 1)
                      Container(
                          height: 0.6, color: const Color(0xFFEFEFEF)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 基金持有子页（对照原版 1080×2344 截图）
class ZfbFundHoldPage extends StatefulWidget {
  const ZfbFundHoldPage({super.key});

  @override
  State<ZfbFundHoldPage> createState() => _ZfbFundHoldPageState();
}

class _ZfbFundHoldPageState extends State<ZfbFundHoldPage> {
  static const _blue = Color(0xFF1768FF);
  String _total = '1,237,547.67';
  String _yesterday = '+66.66';
  String _holdEarn = '+777.77';
  String _totalEarn = '+8,888.88';
  String _mktTitle = '上证创近4年新高';
  String _mktSub = '气势如虹，慢牛来了吗？';
  int _filter = 0;
  final _filters = ['全部', '偏股', '偏债', '指数', '基金'];

  final _holdings = [
    ['星图示例基金财富号', '星图稳健增长混合C', '50,000.00', '-200.00', '+3,000.00', '6.38%'],
    ['示例科技基金财富号', '示例科技先锋股票A', '300,000.00', '+500.00', '-1,000.00', '-0.33%'],
  ];

  Future<void> _edit(String title, String cur, ValueChanged<String> save) async {
    final v = await zfbEditTextDialog(context, title, cur);
    if (v != null && v.isNotEmpty && mounted) setState(() => save(v));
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
                child: Column(
                  children: [
                    // 蓝色头部
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF1E7BFF), Color(0xFF1565F5)],
                        ),
                      ),
                      padding: EdgeInsets.only(top: top + 4),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 44,
                            child: Stack(
                              children: [
                                Positioned(
                                  left: 4,
                                  top: 0,
                                  bottom: 0,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => Navigator.maybePop(context),
                                    child: const SizedBox(
                                      width: 40,
                                      child: Center(
                                        child: Icon(
                                            Icons.arrow_back_ios_new_rounded,
                                            size: 19,
                                            color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                                const Center(
                                  child: Text('基金',
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white)),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showAppToast(context, '资金安全有保障'),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_user_outlined,
                                    size: 14, color: Color(0xE6FFFFFF)),
                                SizedBox(width: 3),
                                Text('资金安全有保障',
                                    style: TextStyle(
                                        fontSize: 12.5, color: Color(0xE6FFFFFF))),
                                Icon(Icons.chevron_right,
                                    size: 15, color: Color(0xE6FFFFFF)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('总金额(元)',
                                  style: TextStyle(
                                      fontSize: 13, color: Color(0xD9FFFFFF))),
                              SizedBox(width: 3),
                              Icon(Icons.visibility_outlined,
                                  size: 14, color: Color(0xD9FFFFFF)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                _edit('修改基金总金额', _total, (v) => _total = v),
                            child: Text(_total,
                                style: const TextStyle(
                                    fontSize: 31,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    fontFamily: 'AlipayNumber')),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _stat('昨日收益(元) ›', _yesterday,
                                  () => _edit('修改昨日收益', _yesterday,
                                      (v) => _yesterday = v)),
                              _stat('持有收益(元)', _holdEarn,
                                  () => _edit('修改持有收益', _holdEarn,
                                      (v) => _holdEarn = v)),
                              _stat('累计收益(元)', _totalEarn,
                                  () => _edit('修改累计收益', _totalEarn,
                                      (v) => _totalEarn = v)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showAppToast(context, '我的总资产'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 6),
                              decoration: BoxDecoration(
                                border:
                                    Border.all(color: const Color(0x99FFFFFF)),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Text('我的总资产 ›',
                                  style: TextStyle(
                                      fontSize: 13, color: Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                    // 五个功能入口
                    Transform.translate(
                      offset: const Offset(0, -12),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _tool('shouyimx.png', '收益明细'),
                            _tool('chicangfx.png', '持仓分析'),
                            _tool('jiaoyijl.png', '交易记录'),
                            _tool('touzijh.png', '买卖计划'),
                            _tool('qingcangfx.png', '清仓分析'),
                          ],
                        ),
                      ),
                    ),
                    // 大势卡片
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '模拟页面'),
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDEFE9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text('大势\n追踪',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 13,
                                      height: 1.3,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFD9333F))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _edit('修改大势标题', _mktTitle,
                                        (v) => _mktTitle = v),
                                    child: Text(_mktTitle,
                                        style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1A1A1A))),
                                  ),
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _edit('修改大势副标题', _mktSub,
                                        (v) => _mktSub = v),
                                    child: Text(_mktSub,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFFD9333F))),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 7),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: const Color(0xFFD9333F)),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Text('看解读',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFD9333F))),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // 我的持有
                    Container(
                      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text('我的持有',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1A1A1A))),
                              Spacer(),
                              Text('更新时间排序',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF666666))),
                              Icon(Icons.unfold_more,
                                  size: 16, color: Color(0xFF666666)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (var i = 0; i < _filters.length; i++)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => setState(() => _filter = i),
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 10),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _filter == i
                                            ? _blue
                                            : const Color(0xFFF0F4FF),
                                        borderRadius:
                                            BorderRadius.circular(18),
                                      ),
                                      child: Text(_filters[i],
                                          style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                              color: _filter == i
                                                  ? Colors.white
                                                  : _blue)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            children: [
                              Expanded(
                                  flex: 5,
                                  child: Text('名称',
                                      style: TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF999999)))),
                              Expanded(
                                  flex: 4,
                                  child: Text('金额/昨日收益',
                                      style: TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF999999)))),
                              Expanded(
                                  flex: 3,
                                  child: Text('持有收益/率',
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF999999)))),
                            ],
                          ),
                          for (final h in _holdings) _holdingRow(h),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String val, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(fontSize: 12.5, color: Color(0xD9FFFFFF))),
            const SizedBox(height: 6),
            Text(val,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: 'AlipayNumber')),
          ],
        ),
      ),
    );
  }

  Widget _tool(String icon, String label) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '模拟页面'),
        child: Column(
          children: [
            SecureImage.asset('$_fundImg$icon', width: 26, height: 26),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 12.5, color: Color(0xFF333333))),
          ],
        ),
      ),
    );
  }

  Widget _holdingRow(List<String> h) {
    final double up = h[4].startsWith('-') ? -1 : 1;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                    color: Color(0xFF1E5FD6), shape: BoxShape.circle),
                child: const Icon(Icons.account_balance,
                    size: 11, color: Colors.white),
              ),
              const SizedBox(width: 6),
              Text(h[0],
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333))),
              const Icon(Icons.chevron_right, size: 15, color: Color(0xFF999999)),
              const Spacer(),
              const Text('答题有礼',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD9333F))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _edit('修改基金名称', h[1], (v) => h[1] = v),
                  child: Text(h[1],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A))),
                ),
              ),
              Expanded(
                flex: 4,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _edit('修改持有金额', h[2], (v) => h[2] = v),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(h[2],
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                              fontFamily: 'AlipayNumber')),
                      const SizedBox(height: 3),
                      Text(h[3],
                          style: TextStyle(
                              fontSize: 13,
                              color: h[3].startsWith('-')
                                  ? const Color(0xFF00A870)
                                  : const Color(0xFFD9333F))),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _edit('修改持有收益', h[4], (v) => h[4] = v),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(h[4],
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: up < 0
                                  ? const Color(0xFF00A870)
                                  : const Color(0xFFD9333F),
                              fontFamily: 'AlipayNumber')),
                      const SizedBox(height: 3),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _edit('修改持有收益率', h[5], (v) => h[5] = v),
                        child: Text(h[5],
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: up < 0
                                    ? const Color(0xFF00A870)
                                    : const Color(0xFFD9333F))),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bottomBar() {
    const icons = [
      'mk-tab-market.png',
      'mk-tab-rank.png',
      'mk-tab-watch.png',
      'mk-tab-holding.png'
    ];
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
                      if (i == 3) return;
                      if (i == 0) {
                        Navigator.maybePop(context);
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ZfbFundListPage(
                                title: i == 1 ? '排行' : '自选'),
                          ),
                        );
                      }
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SecureImage.asset('$_fundImg${icons[i]}',
                            width: 22,
                            height: 22,
                            fit: BoxFit.contain,
                            color: i == 3
                                ? _blue
                                : const Color(0xFF98999A),
                            colorBlendMode: BlendMode.srcIn),
                        const SizedBox(height: 3),
                        Text(labels[i],
                            style: TextStyle(
                                fontSize: 10.5,
                                color: i == 3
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

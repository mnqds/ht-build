import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common/ui.dart';
import 'zfb_fund_sub_pages.dart';
import '../../res/secure_assets.dart';

/// 理财页「黄金」入口（对照原版 1080×2344 实跑截图）
/// 底部三 tab：黄金 / 银行黄金 / 黄金基金，均支持点击修改数据。
class ZfbGoldPage extends StatefulWidget {
  const ZfbGoldPage({super.key});

  @override
  State<ZfbGoldPage> createState() => _ZfbGoldPageState();
}

class _ZfbGoldPageState extends State<ZfbGoldPage> {
  static const _img = 'assets/img/ali_gold_';
  static const _brown = Color(0xFF5B2A08);
  static const _gold = Color(0xFF9A6A1E);
  static const _green = Color(0xFF00A870);
  static const _hint = Color(0xFF9A9288);

  int _tab = 0;
  bool _showAssets = true;
  bool _showTrend = false;
  bool _priceExpand = false;

  // 黄金资产
  String _bankGold = '待开户';
  String _fundGold = '888,888.88';
  String _bankGoldSub = '存在银行，实时交易';
  String _fundGoldSub = '去「理财-基金」查看';

  // 今日金价
  String _marketTitle = '现货黄金跌破4000美元';
  String _targetPrice = '4900';
  String _targetGram = '约1064元/克';
  String _au = '884.00';
  String _auChg = '+0.96  +0.11%';
  String _lon = '4043.79';
  String _lonChg = '+3.50  +0.09%';
  String _shop = '1228.00';
  String _shopName = '示例金店';

  // 银行黄金
  final _bankNames = ['星辰积存金', '云帆积存金'];
  final _bankPrices = ['844.48', '844.47'];
  final _bankChgs = ['-0.35%', '-0.36%'];
  final _bankFees = ['买入0费用', '买入0手续费'];

  // 黄金基金
  String _goldGram = '1,234.5678';
  String _goldValue = '888,888.88';
  String _goldEarnRate = '';
  String _goldYesterday = '+8,888.88';
  String _goldHoldEarn = '+66,666.66';
  String _goldTotalEarn = '+99,999.99';

  Future<void> _edit(String title, String cur, ValueChanged<String> save,
      {bool sub = true}) async {
    final v = await zfbEditTextDialog(context, title, cur,
        subtitle: sub ? '修改后自动保存到本机' : null,
        confirmColor: const Color(0xFFC79A3D));
    if (v != null && v.isNotEmpty && mounted) setState(() => save(v));
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['黄金', '银行黄金', '黄金'];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        body: Column(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFDF2DC),
                      Color(0xFFFBF4E7),
                      Color(0xFFF7F7F7),
                    ],
                    stops: [0.0, 0.36, 0.62],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      _header(titles[_tab]),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _tab == 0
                              ? _goldBody()
                              : (_tab == 1 ? _bankTabBody() : _fundTabBody()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _bottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _header(String title) {
    return SizedBox(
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
                  child: Icon(Icons.arrow_back_ios_new_rounded,
                      size: 18, color: Color(0xFF3A2A18)),
                ),
              ),
            ),
          ),
          Center(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4A2709))),
          ),
          Positioned(
            right: 6,
            top: 0,
            bottom: 0,
            child: Row(
              children: [
                if (_tab == 2)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '模拟页面'),
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: SecureImage.asset('${_img}home-more.png',
                          width: 22, height: 22),
                    ),
                  ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _showMoreMenu(),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.more_horiz,
                        size: 22, color: Color(0xFF4A2709)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _menuItem('修改黄金资产数据', () {
              Navigator.pop(ctx);
              _edit('修改黄金价值(元)', _fundGold, (v) => _fundGold = v);
            }),
            _menuItem('修改今日金价', () {
              Navigator.pop(ctx);
              _edit('修改AU9999 金价', _au, (v) => _au = v);
            }),
            _menuItem('隐藏/显示金额', () {
              Navigator.pop(ctx);
              setState(() => _showAssets = !_showAssets);
            }),
            _menuItem('取消', () => Navigator.pop(ctx), color: const Color(0xFF888888)),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(String label, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 52,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0), width: 0.6)),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 16,
                color: color ?? const Color(0xFF222222))),
      ),
    );
  }

  // ==================== 黄金 tab ====================
  Widget _goldBody() {
    return Column(
      children: [
        _assetsCard(),
        const SizedBox(height: 10),
        _priceCard(),
        const SizedBox(height: 10),
        _bankGoldCard(showExpand: true),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _assetsCard() {
    final display = _showAssets ? _fundGold : '****';
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 2, 12, 0),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('黄金资产',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
              const SizedBox(width: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showAssets = !_showAssets),
                child: Icon(
                    _showAssets
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 16,
                    color: const Color(0xFFD9962B)),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '资金安全'),
                child: Row(
                  children: [
                    SecureImage.asset('${_img}home-shield.png',
                        width: 14, height: 14),
                    const SizedBox(width: 2),
                    const Text('资金安全',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xFFC58A2F))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _edit('修改银行黄金(元)', _bankGold,
                      (v) => _bankGold = v),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF8F1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text('银行黄金(元)',
                                style:
                                    TextStyle(fontSize: 12.5, color: _brown)),
                            Icon(Icons.chevron_right,
                                size: 15, color: _brown),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(_bankGold,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: _brown,
                                  fontFamily: 'AlipayNumber')),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _edit('修改银行黄金说明', _bankGoldSub,
                              (v) => _bankGoldSub = v,
                              sub: false),
                          child: Text(_bankGoldSub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: _hint)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _edit('修改黄金价值(元)', _fundGold,
                      (v) => _fundGold = v),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF8F1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text('黄金基金(元)',
                                style:
                                    TextStyle(fontSize: 12.5, color: _brown)),
                            Icon(Icons.chevron_right,
                                size: 15, color: _brown),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(display,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: _brown,
                                  fontFamily: 'AlipayNumber')),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _edit('修改黄金基金说明', _fundGoldSub,
                              (v) => _fundGoldSub = v,
                              sub: false),
                          child: Text(_fundGoldSub,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: _hint)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('今日金价',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '已订阅金价提醒'),
                child: const Row(
                  children: [
                    Icon(Icons.notifications_none,
                        size: 15, color: Color(0xFFD9962B)),
                    SizedBox(width: 2),
                    Text('订阅金价',
                        style: TextStyle(
                            fontSize: 13, color: Color(0xFFC58A2F))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF3E4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _edit('修改市场追踪', _marketTitle,
                      (v) => _marketTitle = v,
                      sub: false),
                  child: Row(
                    children: [
                      const Text('市场追踪',
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _brown)),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8402A),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('重磅',
                            style: TextStyle(fontSize: 10, color: Colors.white)),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(_marketTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF3A2A18))),
                      ),
                      const Icon(Icons.chevron_right,
                          size: 16, color: Color(0xFF9A8A78)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Expanded(
                      child: Text('机构年底目标价预期',
                          style: TextStyle(
                              fontSize: 12.5, color: Color(0xFF6B4A22))),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _edit('修改目标价(美元/盎司)', _targetPrice,
                          (v) => _targetPrice = v,
                          sub: false),
                      child: Text('$_targetPrice美元/盎司',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8A5A1A))),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _edit('修改目标价(元/克)', _targetGram,
                          (v) => _targetGram = v,
                          sub: false),
                      child: Text('($_targetGram)',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8A5A1A))),
                    ),
                    const Icon(Icons.chevron_right,
                        size: 14, color: Color(0xFF9A8A78)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _quote('AU9999', _au, _auChg, () {
                  _edit('修改AU9999 金价', _au, (v) => _au = v);
                }, () {
                  _edit('修改AU9999 涨跌', _auChg, (v) => _auChg = v);
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _quote('伦敦金', _lon, _lonChg, () {
                  _edit('修改伦敦金 金价', _lon, (v) => _lon = v);
                }, () {
                  _edit('修改伦敦金 涨跌', _lonChg, (v) => _lonChg = v);
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _quote('门店金价', _shop, _shopName, () {
                  _edit('修改门店金价', _shop, (v) => _shop = v);
                }, () {
                  _edit('修改金店名称', _shopName, (v) => _shopName = v);
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _showTrend = !_showTrend),
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('展开实时走势',
                        style: TextStyle(fontSize: 12.5, color: _hint)),
                    const SizedBox(width: 2),
                    Icon(
                        _showTrend
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 16,
                        color: _hint),
                  ],
                ),
                if (_showTrend) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF8F1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _trendPoint('今日', _au, _auChg),
                        _trendPoint('伦敦金', _lon, _lonChg),
                        _trendPoint('门店', _shop, _shopName),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _trendPoint(String t, String v, String c) {
    return Column(
      children: [
        Text(t, style: const TextStyle(fontSize: 11.5, color: _hint)),
        const SizedBox(height: 4),
        Text(v,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _brown,
                fontFamily: 'AlipayNumber')),
        const SizedBox(height: 2),
        Text(c, style: const TextStyle(fontSize: 11, color: _gold)),
      ],
    );
  }

  Widget _quote(String label, String value, String chg, VoidCallback onTap,
      VoidCallback onChgTap) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF8F1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF3A2A18))),
          const SizedBox(height: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Text(value,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3A2A18),
                    fontFamily: 'AlipayNumber')),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onChgTap,
            child: Text(chg,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 10.5,
                    color: chg.startsWith('-') ? _gold : _gold)),
          ),
        ],
      ),
    );
  }

  Widget _bankGoldCard({bool showExpand = true}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('银行黄金',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
              SizedBox(width: 8),
              Text('存在银行，实时交易',
                  style: TextStyle(fontSize: 12, color: _hint)),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < 2; i++) _bankRow(i),
          if (showExpand) ...[
            const SizedBox(height: 4),
            Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '模拟页面'),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('展开', style: TextStyle(fontSize: 12.5, color: _hint)),
                    SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down, size: 15, color: _hint),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bankRow(int i) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SecureImage.asset('${_img}gold-bank-${i == 0 ? 'xingchen' : 'yunfan'}.png',
              width: 24, height: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _edit('修改第${i == 0 ? '一' : '二'}家银行名称',
                          _bankNames[i], (v) => _bankNames[i] = v),
                      child: Text(_bankNames[i],
                          style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A))),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCEBD2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Text('交易中',
                          style: TextStyle(
                              fontSize: 9.5, color: Color(0xFFD9861E))),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _edit('修改第${i == 0 ? '一' : '二'}家手续费',
                          _bankFees[i], (v) => _bankFees[i] = v),
                      child: Text(_bankFees[i],
                          style: const TextStyle(
                              fontSize: 10.5, color: Color(0xFFD9861E))),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _edit('修改第${i == 0 ? '一' : '二'}家金价',
                          _bankPrices[i], (v) => _bankPrices[i] = v),
                      child: Text(_bankPrices[i],
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3A2A18),
                              fontFamily: 'AlipayNumber')),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _edit('修改第${i == 0 ? '一' : '二'}家涨跌幅',
                          _bankChgs[i], (v) => _bankChgs[i] = v),
                      child: Text(_bankChgs[i],
                          style: const TextStyle(fontSize: 11, color: _green)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '模拟页面'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF5A2D0C),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Text('去开户',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 银行黄金 tab ====================
  Widget _bankTabBody() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(12, 2, 12, 10),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () =>
                _edit('修改银行黄金(元)', _bankGold, (v) => _bankGold = v),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('银行黄金(元)',
                    style: TextStyle(fontSize: 12.5, color: _hint)),
                const SizedBox(height: 8),
                Text(_bankGold,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _brown,
                        fontFamily: 'AlipayNumber')),
                const SizedBox(height: 8),
                const Text('存在银行，实时交易',
                    style: TextStyle(fontSize: 12, color: _hint)),
              ],
            ),
          ),
        ),
        _bankGoldCard(showExpand: false),
        const SizedBox(height: 24),
      ],
    );
  }

  // ==================== 黄金基金 tab ====================
  Widget _fundTabBody() {
    final eye = _showAssets;
    final gram = eye ? _goldGram : '****';
    final val = eye ? _goldValue : '****';
    final y = eye ? _goldYesterday : '****';
    final h = eye ? _goldHoldEarn : '****';
    final t = eye ? _goldTotalEarn : '****';
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(12, 2, 12, 10),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('我的黄金(克)',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A))),
                  const SizedBox(width: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _showAssets = !_showAssets),
                    child: Icon(
                        eye
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 17,
                        color: const Color(0xFFD9962B)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE9C98F)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_user_outlined,
                            size: 11, color: Color(0xFFC58A2F)),
                        SizedBox(width: 2),
                        Text('资金安全',
                            style: TextStyle(
                                fontSize: 10.5, color: Color(0xFFC58A2F))),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '银行黄金账户'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDEFD9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('银行黄金账户',
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFB8741E))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _edit('修改我的黄金克数', _goldGram,
                    (v) => _goldGram = v),
                child: Row(
                  children: [
                    Text(gram,
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF3A2A18),
                            fontFamily: 'AlipayNumber')),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right,
                        size: 20, color: Color(0xFF9A9288)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('价值 ',
                      style: TextStyle(fontSize: 13, color: _hint)),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _edit('修改黄金价值(元)', _goldValue, (v) => _goldValue = v),
                    child: Text('$val元',
                        style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3A2A18))),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.info_outline, size: 13, color: _hint),
                  const SizedBox(width: 10),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _edit('修改收益率', _goldEarnRate, (v) => _goldEarnRate = v),
                    child: Text(
                        _goldEarnRate.isEmpty ? '收益 ﹀' : '收益 $_goldEarnRate',
                        style: const TextStyle(fontSize: 13, color: _hint)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _earnCol('昨日收益(元)', y,
                      () => _edit('修改昨日收益', _goldYesterday, (v) => _goldYesterday = v)),
                  _earnCol('持有收益(元)', h,
                      () => _edit('修改持有收益', _goldHoldEarn, (v) => _goldHoldEarn = v)),
                  _earnCol('累计收益(元)', t,
                      () => _edit('修改累计收益', _goldTotalEarn, (v) => _goldTotalEarn = v)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '模拟页面'),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF3E4),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Text('卖出',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4A2709))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '模拟页面'),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A2709),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Text('买入',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAppToast(context, '模拟页面'),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time, size: 15, color: Color(0xFFD9962B)),
                      SizedBox(width: 4),
                      Text('定时买入',
                          style: TextStyle(
                              fontSize: 13, color: Color(0xFFD9962B))),
                      Icon(Icons.chevron_right,
                          size: 16, color: Color(0xFFD9962B)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _funTool('jiaoyijl.png', '交易记录'),
              _funTool('shouyimx.png', '收益明细'),
              _funTool('dingtougl.png', '定投管理'),
              _funTool('zhinengmr.png', '智能买入'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _priceCard(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _earnCol(String label, String val, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(fontSize: 12, color: _hint)),
            const SizedBox(height: 6),
            Text(val,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3A2A18),
                    fontFamily: 'AlipayNumber')),
          ],
        ),
      ),
    );
  }

  Widget _funTool(String icon, String label) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '模拟页面'),
        child: Column(
          children: [
            SecureImage.asset('${_img}$icon', width: 24, height: 24),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 12.5, color: Color(0xFF333333))),
          ],
        ),
      ),
    );
  }

  Widget _bottomNav() {
    Widget item(String label, String icon, String iconOn, int idx) {
      final on = _tab == idx;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _tab = idx),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SecureImage.asset('${_img}${on ? iconOn : icon}',
                  width: 22, height: 22, fit: BoxFit.contain),
              const SizedBox(height: 3),
              Text(label,
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                      color: on
                          ? const Color(0xFFD9962B)
                          : const Color(0xFF7A7A7A))),
            ],
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 54,
          child: Row(
            children: [
              item('黄金', 'home-tab-gold-off.png', 'home-tab-gold.png', 0),
              item('银行黄金', 'home-tab-bank.png', 'home-tab-bank-on.png', 1),
              item('黄金基金', 'home-tab-fund.png', 'home-tab-fund-on.png', 2),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common/ui.dart';
import 'zfb_fund_sub_pages.dart';

/// 理财页各服务入口（稳健理财/定期/股票/保险/高端理财/养老金/帮你投/指数+/更多）
/// 通用子页面：展示资产卡 + 推荐产品列表，全部关键数据可点击修改。
class ZfbWealthServicePage extends StatefulWidget {
  final String title;
  const ZfbWealthServicePage({super.key, required this.title});

  @override
  State<ZfbWealthServicePage> createState() => _ZfbWealthServicePageState();
}

class _ZfbWealthServicePageState extends State<ZfbWealthServicePage> {
  static const _blue = Color(0xFF1677FF);

  late String _amount;
  String _yesterday = '+0.00';
  String _holdEarn = '+0.00';
  late final List<List<String>> _products;

  @override
  void initState() {
    super.initState();
    switch (widget.title) {
      case '稳健理财':
        _amount = '209,229.71';
        break;
      case '股票':
        _amount = '45,774.20';
        break;
      case '定期':
        _amount = '161,950.13';
        break;
      case '保险':
        _amount = '7 份';
        break;
      case '高端理财':
        _amount = '131,593.22';
        break;
      case '养老金':
        _amount = '0.00';
        break;
      case '帮你投':
        _amount = '47,279.58';
        break;
      case '指数+':
        _amount = '9,332.45';
        break;
      default:
        _amount = '0.00';
    }
    _products = [
      ['${widget.title}精选产品A', '近一年 +6.88%', '中低风险'],
      ['${widget.title}精选产品B', '近一年 +8.21%', '中风险'],
      ['${widget.title}精选产品C', '近一年 +12.38%', '中高风险'],
    ];
  }

  Future<void> _edit(String title, String cur, ValueChanged<String> save) async {
    final v = await zfbEditTextDialog(context, title, cur);
    if (v != null && v.isNotEmpty && mounted) setState(() => save(v));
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
          backgroundColor: Colors.white,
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
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A))),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2B7BFF), Color(0xFF1668E8)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${widget.title}总金额(元)',
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xD9FFFFFF))),
                  const SizedBox(height: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _edit('修改${widget.title}金额', _amount, (v) => _amount = v),
                    child: Text(_amount,
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFamily: 'AlipayNumber')),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              _edit('修改昨日收益', _yesterday, (v) => _yesterday = v),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('昨日收益(元)',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xD9FFFFFF))),
                              const SizedBox(height: 4),
                              Text(_yesterday,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'AlipayNumber')),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              _edit('修改持有收益', _holdEarn, (v) => _holdEarn = v),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('持有收益(元)',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xD9FFFFFF))),
                              const SizedBox(height: 4),
                              Text(_holdEarn,
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'AlipayNumber')),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('${widget.title}推荐',
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A))),
                      const Spacer(),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showAppToast(context, '模拟页面'),
                        child: const Text('查看更多 ›',
                            style: TextStyle(fontSize: 13, color: _blue)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  for (var i = 0; i < _products.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _edit('修改产品名称',
                                      _products[i][0], (v) => _products[i][0] = v),
                                  child: Text(_products[i][0],
                                      style: const TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF1A1A1A))),
                                ),
                                const SizedBox(height: 5),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _edit('修改产品风险等级',
                                      _products[i][2], (v) => _products[i][2] = v),
                                  child: Text(_products[i][2],
                                      style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF999999))),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _edit('修改产品收益率', _products[i][1],
                                (v) => _products[i][1] = v),
                            child: Text(_products[i][1],
                                style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFD9333F))),
                          ),
                        ],
                      ),
                    ),
                    if (i != _products.length - 1)
                      Container(height: 0.6, color: const Color(0xFFEFEFEF)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '模拟页面'),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: const Text('卖出',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: _blue)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '模拟页面'),
                    child: Container(
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _blue,
                        borderRadius: BorderRadius.circular(23),
                      ),
                      child: const Text('买入',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

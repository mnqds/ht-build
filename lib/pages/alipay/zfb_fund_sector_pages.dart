import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/common/ui.dart';
import 'zfb_fund_sub_pages.dart';

class _SectorItem {
  String name;
  String desc;
  String value;
  _SectorItem(this.name, this.desc, this.value);
}

/// 基金宫格各入口子页面：热门板块 / 金选好基 / 值得投 / 潜力信号 /
/// 偏股基金 / 偏债基金 / 指数+ / 全球投资 / 新发基金 / 股债搭配
/// 对照原版「基金市场」的列表风格，名/简介/数值均可点击修改。
class ZfbFundSectorPage extends StatefulWidget {
  final String title;
  const ZfbFundSectorPage({super.key, required this.title});

  @override
  State<ZfbFundSectorPage> createState() => _ZfbFundSectorPageState();
}

class _ZfbFundSectorPageState extends State<ZfbFundSectorPage> {
  static const _blue = Color(0xFF1677FF);

  late String _pageTitle;
  late String _subTitle;
  late String _actionLabel;
  late final List<_SectorItem> _items;

  @override
  void initState() {
    super.initState();
    _pageTitle = widget.title;
    switch (widget.title) {
      case '热门板块':
        _subTitle = '实时追踪市场热度';
        _actionLabel = '查看板块相关基金';
        _items = [
          _SectorItem('半导体', '政策利好 · 资金净流入 12.6亿', '+3.25%'),
          _SectorItem('人工智能', '算力需求爆发', '+2.68%'),
          _SectorItem('新能源车', '销量超预期', '+1.42%'),
          _SectorItem('医药生物', '估值低位修复', '+0.86%'),
          _SectorItem('大消费', '旺季催化', '+0.53%'),
          _SectorItem('国防军工', '订单预期波动', '-0.32%'),
        ];
        break;
      case '金选好基':
        _subTitle = '优中选优 · 长期持有';
        _actionLabel = '了解金选标准';
        _items = [
          _SectorItem('示例沪深300指数联接A', '指数型 · 中风险 · 近3年 +28.66%', '+18.66%'),
          _SectorItem('星图稳健增长混合C', '混合型 · 中高风险 · 近3年 +35.12%', '+12.38%'),
          _SectorItem('示例科技先锋股票A', '混合型 · 中高风险 · 近3年 +42.08%', '+8.21%'),
        ];
        break;
      case '值得投':
        _subTitle = '每周精选 · 专业投顾策略';
        _actionLabel = '立即跟投';
        _items = [
          _SectorItem('稳健理财策略', '目标年化 4.5% · 中低风险', '92分'),
          _SectorItem('均衡配置策略', '目标年化 7.0% · 中风险', '88分'),
          _SectorItem('进取成长策略', '目标年化 10.5% · 中高风险', '85分'),
        ];
        break;
      case '潜力信号':
        _subTitle = '多维数据捕捉潜力机会';
        _actionLabel = '订阅潜力信号';
        _items = [
          _SectorItem('主力资金流入', '近5日净流入 8.6亿元', '强烈'),
          _SectorItem('估值处于低位', '近10年分位 18%', '较强'),
          _SectorItem('业绩预增', '净利润预增 65%', '较强'),
          _SectorItem('机构密集调研', '近30日 126家机构', '中等'),
          _SectorItem('技术面突破', '站上60日均线', '中等'),
        ];
        break;
      case '偏股基金':
        _subTitle = '权益仓位≥80% · 追求成长';
        _actionLabel = '按收益排序';
        _items = [
          _SectorItem('示例消费创新混合C', '偏股混合型 · 中高风险', '+15.32%'),
          _SectorItem('星图成长精选混合A', '偏股混合型 · 高风险', '+22.18%'),
          _SectorItem('示例新能源主题股票A', '股票型 · 高风险', '+9.76%'),
        ];
        break;
      case '偏债基金':
        _subTitle = '债券打底 · 稳健增值';
        _actionLabel = '查看全部偏债基金';
        _items = [
          _SectorItem('星图稳利债券A', '中长期纯债 · 中低风险', '+4.68%'),
          _SectorItem('示例双利增强债券C', '混合债券型 · 中低风险', '+6.25%'),
          _SectorItem('示例短债债券A', '短期纯债 · 低风险', '+3.12%'),
        ];
        break;
      case '指数+':
        _subTitle = '紧跟指数 · 增强收益';
        _actionLabel = '定投指数+';
        _items = [
          _SectorItem('沪深300', '示例沪深300ETF联接', '3,921.06 +0.86%'),
          _SectorItem('中证500', '示例中证500指数增强', '5,842.13 +1.12%'),
          _SectorItem('纳斯达克100', '全球科技龙头', '19,320.45 -0.24%'),
          _SectorItem('黄金指数', '黄金ETF联接', '2,345.67 +0.48%'),
        ];
        break;
      case '全球投资':
        _subTitle = '一键配置全球资产';
        _actionLabel = '开启全球配置';
        _items = [
          _SectorItem('美国市场', '标普500ETF联接 · 中高风险', '+8.66%'),
          _SectorItem('中国香港', '恒生指数基金 · 中风险', '+5.32%'),
          _SectorItem('日本市场', '日经225ETF联接 · 中高风险', '+6.18%'),
          _SectorItem('印度市场', '印度基金LOF · 中高风险', '+9.76%'),
          _SectorItem('越南市场', '越南QDII · 中高风险', '-1.24%'),
        ];
        break;
      case '新发基金':
        _subTitle = '掘金新基 · 火热募集';
        _actionLabel = '立即认购';
        _items = [
          _SectorItem('示例新质生产力混合A', '募集期 12.01-12.15 · 拟任基金经理 示例', '募集 68%'),
          _SectorItem('星图科技创新股票C', '募集期 12.05-12.20 · 限额 50亿', '募集 42%'),
          _SectorItem('示例红利低波指数A', '募集期 12.10-12.24 · 指数增强', '募集 85%'),
        ];
        break;
      case '股债搭配':
        _subTitle = '股债平衡 · 分散风险';
        _actionLabel = '一键配置股债组合';
        _items = [
          _SectorItem('稳健组合 20/80', '20%股票 + 80%债券 · 低波动', '+4.26%'),
          _SectorItem('平衡组合 50/50', '50%股票 + 50%债券 · 攻守兼备', '+7.85%'),
          _SectorItem('进取组合 80/20', '80%股票 + 20%债券 · 长期增值', '+11.42%'),
        ];
        break;
      default:
        _subTitle = '精选基金产品';
        _actionLabel = '查看全部';
        _items = [
          _SectorItem('示例优选基金A', '混合型 · 中风险', '+8.88%'),
          _SectorItem('示例优选基金C', '债券型 · 中低风险', '+4.52%'),
        ];
    }
  }

  Future<void> _edit(String title, String cur, ValueChanged<String> save) async {
    final v = await zfbEditTextDialog(context, title, cur);
    if (v != null && v.isNotEmpty && mounted) setState(() => save(v));
  }

  Color _valueColor(String v) {
    if (v.startsWith('-')) return const Color(0xFF00A870);
    if (v.startsWith('+') || v.contains('+')) return const Color(0xFFD9333F);
    return const Color(0xFF2D6BD8);
  }

  Future<void> _showInfo(_SectorItem it) async {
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
              child: Text('${widget.title} · ${it.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A))),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(it.desc,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14.5, color: Color(0xFF666666))),
            ),
            const SizedBox(height: 14),
            Text(it.value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _valueColor(it.value))),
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
          title: Text(_pageTitle,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A))),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            // 顶部概览卡
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3A8BFF), Color(0xFF1565E8)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () =>
                        _edit('修改页面主标题', _pageTitle, (v) => _pageTitle = v),
                    child: Text(_pageTitle,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                  const SizedBox(height: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _edit('修改页面副标题', _subTitle, (v) => _subTitle = v),
                    child: Text(_subTitle,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xD9FFFFFF))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // 列表卡
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < _items.length; i++) ...[
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _showInfo(_items[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF2FF),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                _items[i].name.substring(0, 1),
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: _blue),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _edit('修改名称', _items[i].name,
                                        (v) => _items[i].name = v),
                                    child: Text(_items[i].name,
                                        style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1A1A1A))),
                                  ),
                                  const SizedBox(height: 5),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _edit('修改说明', _items[i].desc,
                                        (v) => _items[i].desc = v),
                                    child: Text(_items[i].desc,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF999999))),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _edit('修改数值', _items[i].value,
                                  (v) => _items[i].value = v),
                              child: Text(_items[i].value,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: _valueColor(_items[i].value),
                                      fontFamily: 'AlipayNumber')),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (i != _items.length - 1)
                      Container(height: 0.6, color: const Color(0xFFEFEFEF)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            // 底部操作按钮
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showAppToast(context, '模拟页面'),
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _blue,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Text(_actionLabel,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text('点击名称/说明/数值可直接修改，点条目查看详情',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFFB0B0B0))),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_bill_create_page.dart';
import 'zfb_bill_detail_page.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 账单（zfb_act_bill_list.xml / ZfbBillListActivity）
/// 右上角「···」→ 直接打开添加账单页（原 P.setOnClickListener(new b())）；
/// 列表按月分组（head 136dp + 条目 104dp），长按弹「确认删除该条账单信息吗？」。
class ZfbBillListPage extends StatelessWidget {
  const ZfbBillListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        // 全应用 AppScale 已把画布统一到 360dp，这里保持默认 360
        child: Scaffold(
          backgroundColor: const Color(0xFFF6F6F6),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFF6F6F6)),
              _titleBar(context),
              _filterBar(),
              Expanded(
                child: ListenableBuilder(
                  listenable: ZfbBillStore.instance,
                  builder: (_, __) {
                    final groups = _groupBills();
                    if (groups.isEmpty) return const SizedBox();
                    return SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        children: [
                          for (final g in groups) ...[
                            _groupHead(g),
                            for (var i = 0; i < g.bills.length; i++)
                              _billRow(context, g.bills[i],
                                  isLast: i == g.bills.length - 1 &&
                                      g == groups.last),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<_BillGroup> _groupBills() {
    final bills = ZfbBillStore.instance.billsOf(false);
    final map = <String, List<ZfbBill>>{};
    for (final b in bills) {
      final d = DateTime.fromMillisecondsSinceEpoch(b.transferTime);
      map.putIfAbsent('${d.year}-${d.month}', () => []).add(b);
    }
    final keys = map.keys.toList()
      ..sort((a, b) {
        final ya = int.parse(a.split('-')[0]), ma = int.parse(a.split('-')[1]);
        final yb = int.parse(b.split('-')[0]), mb = int.parse(b.split('-')[1]);
        if (ya != yb) return yb - ya;
        return mb - ma;
      });
    return [
      for (final k in keys)
        _BillGroup(int.parse(k.split('-')[1]), map[k]!)
    ];
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(RImg.iconBackBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          // 搜索框：与返回箭头/「···」同一垂直中线（33 高居中于 50 标题栏）
          Align(
            alignment: Alignment.center,
            child: Container(
              height: 33,
              margin: const EdgeInsets.fromLTRB(41, 0, 55, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                // bg_alipay_mine_bill_search.xml：18dp 圆角
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 9),
                  Image.asset(RImg.iconAlipayAddressBookSearch,
                      width: 15, height: 15, fit: BoxFit.contain),
                  const SizedBox(width: 6),
                  const Text('搜索交易记录',
                      style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB2B2B2),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  // 竖线：上下各留 5dp（33-10=23）
                  Container(width: 1, height: 23, color: const Color(0xFFDEDEDE)),
                  const SizedBox(width: 13),
                  const Text('搜索',
                      style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB2B2B2),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 13),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ZfbBillCreatePage())),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Image.asset(RImg.iconMoreBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterBar() {
    // 参考截图（402pt 基准）实测 ÷1.11667 换算到 360 设计宽：
    //   胶囊 左起 15.0→13.4、宽 54.1→48.5、高 26.7→23.9、间距 14.0→12.5
    //   订单胶囊右缘 341.7→306.1；筛选文字 343.7→307.9
    //   三角 9.7×6.7→8.7×6.0（左缘 377.0→337.7）；右距 15.7→14.1
    // 5 个胶囊与「筛选」同一条行、同一中线，合计 359dp ≤ 360
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 13.4),
          _chip('全部', blue: true),
          const SizedBox(width: 9),
          _chip('支出'),
          const SizedBox(width: 12.5),
          _chip('转账'),
          const SizedBox(width: 12.5),
          _chip('退款'),
          const SizedBox(width: 12.5),
          _chip('订单'),
          const Spacer(),
          const Text('筛选',
              style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5.4),
          Image.asset(RImg.iconTriangleAli,
              width: 8.7, height: 6.0, fit: BoxFit.contain),
          const SizedBox(width: 14.1),
        ],
      ),
    );
  }

  /// 参考图胶囊 48.5×23.9（360 设计宽），文字 11.6sp 居中
  Widget _chip(String text, {bool blue = false}) {
    return Container(
      width: 48.5,
      height: 23.9,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 11.6,
              fontWeight: blue ? FontWeight.bold : FontWeight.normal,
              color: blue ? const Color(0xFF1978FA) : const Color(0xFF333333),
              fontFamily: 'SourceHanSans')),
    );
  }

  /// item_zfb_bill_list_type_head.xml：136dp mx10 mt5，
  /// bg=icon_bg_alipay_mine_bill_top；月 29#161718 + 月 13#333435 + 三角 11×13；
  /// 支出 11#989898 + 值 13#333（下方 mt1）；收入列左起 96；
  /// 「收支分析」行 13#333 + 箭头 5×10；白字胶囊 69×31 右下 mr11 mb17；底线 #EDEDED
  Widget _groupHead(_BillGroup g) {
    var out = 0, inc = 0;
    for (final b in g.bills) {
      if (b.changeType == 1) {
        inc += b.money;
      } else {
        out += b.money;
      }
    }
    return Container(
      height: 136,
      margin: const EdgeInsets.fromLTRB(10.7, 5, 10.7, 0),
      decoration: const BoxDecoration(
        image: DecorationImage(
            image: AssetImage(RImg.iconBgAlipayMineBillTop), fit: BoxFit.fill),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 15,
            top: 15,
            right: 11,
            bottom: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${g.month}',
                        style: const TextStyle(
                            fontSize: 29,
                            color: Color(0xFF161718),
                            fontFamily: 'AlipayNumber')),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 3),
                      child: Text('月',
                          style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF333435),
                              fontFamily: 'SourceHanSans')),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 5, bottom: 10),
                      child: Image.asset(RImg.iconTriangleAli,
                          width: 11, height: 13, fit: BoxFit.contain),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                SizedBox(
                  height: 36,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('支出 ',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF989898),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 1),
                            Text(ZfbThemeStore.fmtMoney(out),
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF333333),
                                    fontFamily: 'AlipayNumber')),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 96,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(' 收入 ',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF989898),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 1),
                            Text(ZfbThemeStore.fmtMoney(inc),
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF333333),
                                    fontFamily: 'AlipayNumber')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    // 参考图：左侧「设置收支预算 ›」（非「收支分析」）
                    const Text('设置收支预算',
                        style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 7),
                    Image.asset(RImg.iconAlipayBillRight,
                        width: 5, height: 10, fit: BoxFit.contain),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 11,
            bottom: 17,
            child: Container(
              width: 69,
              height: 31,
              alignment: Alignment.center,
              // 对标 bg_alipay_bill_analysis_back.xml：蓝色渐变 16dp 圆角
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D97FD), Color(0xFF2279D9)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text('收支分析',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            // 与账单行分割线(bottom:10)保持同一节奏，
            // 使第一行标题上方间距与其余行一致
            bottom: 10,
            child: Divider(height: 1, thickness: 1, color: Color(0xFFEDEDED)),
          ),
        ],
      ),
    );
  }

  /// item_zfb_bill_list_type_info.xml：104dp 白 mx10；
  /// icon 32×32@(18,15)（无图→灰圆 e5e5e5）；title 14#1B1C1D（icon+15，对齐 icon 顶）；
  /// type 12#9A9A9A mt5；time 12#9A9A9A mt5；money 14bold 右15
  /// （收 +#DF4049 / 支 -#1B1C1D）；divider #EDEDED left69
  Widget _billRow(BuildContext context, ZfbBill b, {bool isLast = false}) {
    final income = b.changeType == 1;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ZfbBillDetailPage(bill: b))),
      onLongPress: () => showZfbConfirmDialog(context,
          content: '确认删除该条账单信息吗？',
          onSure: () => ZfbBillStore.instance
              .removeAt(ZfbBillStore.instance.bills.indexOf(b))),
      child: Container(
        height: 104,
        margin: const EdgeInsets.symmetric(horizontal: 10.7),
        // 参考图：整块账单底为白卡，最后一行左下/右下带圆角
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: isLast
              ? const BorderRadius.only(
                  bottomLeft: Radius.circular(10.7),
                  bottomRight: Radius.circular(10.7))
              : BorderRadius.zero,
        ),
        child: Stack(
          children: [
            Positioned(
              left: 18,
              top: 15,
              child: b.head.isEmpty
                  ? Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                          color: Color(0xFFE5E5E5), shape: BoxShape.circle),
                    )
                  : ClipOval(
                      child: avatarImage(b.head, width: 32, height: 32)),
            ),
            Positioned(
              left: 65,
              top: 15,
              right: 15,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ZfbBillStore.listTitle(b),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF1B1C1D),
                              fontFamily: 'SourceHanSans'),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          b.payNote,
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9A9A9A),
                              fontFamily: 'SourceHanSans'),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ZfbBillStore.fmtListTime(b.transferTime),
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF9A9A9A),
                              fontFamily: 'SourceHanSans'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${income ? '+' : '-'}${ZfbThemeStore.fmtMoney(b.money)}',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: income
                            ? const Color(0xFFDF4049)
                            : const Color(0xFF1B1C1D),
                        fontFamily: 'AlipayNumber'),
                  ),
                ],
              ),
            ),
            // 参考图：分割线紧贴时间文字下方（时间文字底 ≈ 行内 80dp）
            if (!isLast)
              const Positioned(
                left: 69,
                right: 0,
                bottom: 10,
                child:
                    Divider(height: 1, thickness: 1, color: Color(0xFFEDEDED)),
              ),
          ],
        ),
      ),
    );
  }
}

class _BillGroup {
  final int month;
  final List<ZfbBill> bills;
  const _BillGroup(this.month, this.bills);
}

import 'package:flutter/material.dart';
import '../../data/wx_bill_statistics_store.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'wx_bill_month_ranking_list_create_page.dart';
import '../../res/app_transitions.dart';

/// 微信-收支统计（对标 wei_act_bill_statistics.xml，含 wei_fm_bill_month / wei_fm_bill_year）。
/// 业务逻辑对标 BillMonthFragment / BillMonthFragment 的 na/ka/ma 适配器。
class WxBillStatisticsPage extends StatefulWidget {
  const WxBillStatisticsPage({super.key});

  @override
  State<WxBillStatisticsPage> createState() => _WxBillStatisticsPageState();
}

class _WxBillStatisticsPageState extends State<WxBillStatisticsPage> {
  bool _month = true;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF3CB371),
        body: Column(
          children: [
            const StatusBarSpacer(color: Color(0xFF3CB371)),
            // 返回（整体上移：45 → 38）
            SizedBox(
              height: 38,
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 45,
                      height: 38,
                      padding: const EdgeInsets.all(15),
                      alignment: Alignment.center,
                      child: Image.asset(RImg.icClose,
                          width: 15, height: 15, fit: BoxFit.contain),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // 月/年 切换
                    SizedBox(
                      height: 42,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _tab('月账单', _month,
                                () => setState(() => _month = true)),
                            const SizedBox(width: 26),
                            _tab('年账单', !_month,
                                () => setState(() => _month = false)),
                          ],
                        ),
                      ),
                    ),
                    if (_month) const _MonthBill() else const _YearBill(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(String t, bool selected, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(t,
              style: TextStyle(
                  fontSize: 17,
                  color: selected ? Colors.white : const Color(0x99FFFFFF),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 40,
            color: selected ? Colors.white : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- 通用部件

/// 月/年账单头部区（严格对标 wei_fm_bill_month.xml / wei_fm_bill_year.xml 相对布局）：
/// ll_top（marginTop30、paddingLeft22、wrap 高）→ img_header_bg（layout_below=ll_top，高140）；
/// tv_expenditure_num（below ll_top，marginTop32，paddingStart23）与 ll_money（marginTop20，
/// marginStart23）叠在背景图内；space_view（below ll_top，高76，marginTop32）透明覆盖，
/// 点击改交易笔数；白卡（layout_bill_content / cl_bill）顶部正好在背景底缘（ll_top+140），
/// 由调用方作为下一个兄弟节点紧跟其后。
Widget _billHeadZone({
  required BuildContext context,
  required String timeText,
  required ValueChanged<DateTime> onTime,
  required DateTime initial,
  required String timeMode,
  required int selected,
  required VoidCallback onExpenditure,
  required VoidCallback onIncome,
  required VoidCallback onOther,
  required bool showSummary,
  required String countText,
  required int moneyCents,
  required VoidCallback onEditCount,
}) {
  return Column(
    children: [
      // 整体上移：原 marginTop30 → 18，白卡顶边随之上提
      const SizedBox(height: 18),
      // ll_top：paddingLeft22，高 wrap（胶囊 42×21）
      Padding(
        padding: const EdgeInsets.only(left: 22),
        child: SizedBox(
          height: 21,
          child: Row(
            children: [
              // tv_time + imageView10（marginLeft3，rotation 270）
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showWxTimeSelect(
                  context,
                  mode: timeMode,
                  initial: initial,
                  onSelected: onTime,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(timeText,
                        style: const TextStyle(
                            fontSize: 17,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 3),
                    Transform.rotate(
                      angle: 4.71239,
                      child: Image.asset(RImg.iconBackWhite,
                          width: 13, height: 13, fit: BoxFit.contain),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _pill('支出', selected: selected == 0, onTap: onExpenditure),
              const SizedBox(width: 14),
              _pill('收入', selected: selected == 1, onTap: onIncome),
              const SizedBox(width: 14),
              _pill('其他', selected: selected == 2, onTap: onOther),
              const SizedBox(width: 14),
            ],
          ),
        ),
      ),
      // img_header_bg：高140，fitXY；笔数/金额/space_view 叠在其内
      SizedBox(
        height: 140,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(RImg.iconWeChatMonthBillBg,
                  fit: BoxFit.fill),
            ),
            // tv_expenditure_num + ll_money（其他态 billType=0 时均 gone）
            Positioned(
              top: 32,
              left: 23,
              right: 0,
              child: Offstage(
                offstage: !showSummary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(countText,
                        style: const TextStyle(
                            fontSize: 12,
                            color: Color(0x99FFFFFF),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(height: 20),
                    // 金额行：总金额=构成之和自动联动，无需手动编辑
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Text('¥',
                              style: TextStyle(
                                  fontSize: 24,
                                  color: Colors.white,
                                  fontFamily: 'WeChatSans',
                                  fontWeight: FontWeight.w500)),
                        ),
                        const SizedBox(width: 5),
                        Text((moneyCents / 100).toStringAsFixed(2),
                            style: const TextStyle(
                                fontSize: 30,
                                color: Colors.white,
                                fontFamily: 'WeChatSans',
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // space_view：透明高76，点击改交易笔数（其他态 gone）
            if (showSummary)
              Positioned(
                top: 32,
                left: 0,
                right: 0,
                height: 76,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onEditCount,
                  child: const SizedBox.expand(),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// 胶囊（rl_expenditure 42×21：选中显示 bg_month_bill_checked 白描边，
/// 未选中 ImageView gone 仅灰字）
Widget _pill(String t, {required bool selected, required VoidCallback onTap}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      width: 42,
      height: 21,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(50),
        border: selected
            ? Border.all(color: Colors.white, width: 1)
            : null,
      ),
      child: Text(t,
          style: TextStyle(
              fontSize: 12,
              color: selected ? Colors.white : const Color(0x99FFFFFF),
              fontFamily: 'SourceHanSans')),
    ),
  );
}

// ---------------------------------------------------------------- 构成条目

/// 构成/排行榜条目渲染规则（对标 na / ma 适配器按 title 取图标与进度条颜色）
class _CatStyle {
  final String icon;
  final String? barColor; // null = 无进度条（progressBar GONE）
  const _CatStyle(this.icon, this.barColor);
}

const _green = '3CB371';
const _red = 'FD7656';
const _blue = '55A4FC';
const _yellow = 'FEC455';
const _gold = 'FEC32D';

/// na（item_bill_statistics_month_total）图标映射
_CatStyle _catStyle(String title) {
  switch (title) {
    case '转账':
    case '收转账':
      return const _CatStyle(RImg.iconBillTransferAccountsBg, _green);
    case '微信红包':
    case '发红包':
    case '收红包':
      return const _CatStyle(RImg.iconYearRedPackage, _red);
    case '消费支出':
      return const _CatStyle(RImg.iconYearBillConsumption, _blue);
    case '支付群收款':
      return const _CatStyle(RImg.iconYearGroup, _green);
    case '亲属卡交易':
      return const _CatStyle(RImg.iconYearCard, _yellow);
    case '退款':
      return const _CatStyle(RImg.iconYearBillRefund, _yellow);
    case '二维码收款':
      return const _CatStyle(RImg.iconWechatPayDetailTop, _gold);
    case '其他':
      return const _CatStyle(RImg.iconYearBillOther, _blue);
    case '经营收款':
      return const _CatStyle(RImg.iconYearBillBusiness, _green);
    case '零钱充值':
    case '零钱提现':
      return const _CatStyle(RImg.iconWeChatChange, null);
    case '零钱通转入':
      return const _CatStyle(RImg.iconYearBillTransferAccounts, null);
    case '零钱通转出':
      return const _CatStyle(RImg.iconWeChatChangeThrough, null);
    case '信用卡还款':
      return const _CatStyle(RImg.iconWeChatBank, null);
  }
  return const _CatStyle(RImg.iconYearBillOther, null);
}

/// ma（item_bill_statistics_month_ranking_list）图标映射：仅微信红包不同
_CatStyle _rankStyle(String title) {
  if (title == '微信红包') {
    return const _CatStyle(RImg.iconWechatBillTotalImgBg6, null);
  }
  return _catStyle(title);
}

/// na 条目行：高45，图标18@22 + 标题13sp(宽80) + 进度条108×6 + 金额 + 箭头@18
Widget _constituteItem(
    BuildContext context, String title, int money, int total,
    {VoidCallback? onTap}) {
  final style = _catStyle(title);
  final percent = total <= 0 ? 5 : ((money * 100) / total).round();
  final barColor = style.barColor == null
      ? null
      : Color(int.parse('FF${style.barColor}', radix: 16));
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          const SizedBox(width: 4),
          Image.asset(style.icon, width: 18, height: 18, fit: BoxFit.contain),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF111111),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: barColor == null
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 108,
                      height: 6,
                      decoration: BoxDecoration(
                        color: dc(0xFFE5E5E5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (percent < 5 ? 5 : percent) / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          Text('¥${(money / 100).toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 13,
                  color: dc(0xFF111111),
                  fontFamily: 'WeChatSans',
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Image.asset(RImg.iconArrawRight, width: 5, height: 10,
              fit: BoxFit.contain),
        ],
      ),
    ),
  );
}

/// 年构成条目行（item_bill_statistics_year）：高48，图标20@25 + 标题13sp(宽70)@10
/// + 进度条117×6 + 金额@8 + 箭头@18（与月条目规格不同，禁止混用）
Widget _yearConstituteItem(
    BuildContext context, String title, int money, int total,
    {VoidCallback? onTap}) {
  final style = _catStyle(title);
  final percent = total <= 0 ? 5 : ((money * 100) / total).round();
  final barColor = style.barColor == null
      ? null
      : Color(int.parse('FF${style.barColor}', radix: 16));
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          const SizedBox(width: 25),
          Image.asset(style.icon, width: 20, height: 20, fit: BoxFit.contain),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFF111111),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: barColor == null
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 117,
                      height: 6,
                      decoration: BoxDecoration(
                        color: dc(0xFFE5E5E5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (percent < 5 ? 5 : percent) / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          Text('¥${(money / 100).toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 13,
                  color: dc(0xFF111111),
                  fontFamily: 'WeChatSans',
                  fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Image.asset(RImg.iconArrawRight,
                width: 5, height: 10, fit: BoxFit.contain),
          ),
        ],
      ),
    ),
  );
}

/// ma 条目行：高58，序号@26 + 图标20@53 + 标题 + 金额 + 箭头@27
Widget _rankingItem(BuildContext context, int position, String title,
    int money, String headUrl,
    {VoidCallback? onTap, VoidCallback? onLongPress}) {
  final style = headUrl.isNotEmpty ? null : _rankStyle(title);
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    onLongPress: onLongPress,
    child: SizedBox(
      height: 58,
      child: Stack(
        children: [
          // tv_position @26
          Positioned(
            left: 26,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('$position',
                  style: TextStyle(
                      fontSize: 13,
                      color: dc(0xFF666666),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          // iv_head @53
          Positioned(
            left: 53,
            top: 0,
            bottom: 0,
            child: Center(
              child: headUrl.isNotEmpty
                  ? ClipOval(
                      child: avatarImage(headUrl,
                          width: 20, height: 20, fit: BoxFit.cover))
                  : Image.asset(style!.icon,
                      width: 20, height: 20, fit: BoxFit.contain),
            ),
          ),
          // 标题(扩展) + 金额 + 箭头（行内端对齐）
          Positioned(
            left: 81,
            right: 27,
            top: 0,
            bottom: 0,
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          color: dc(0xFF333333),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(width: 20),
                Text('¥${(money / 100).toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF111111),
                        fontFamily: 'WeChatSans',
                        fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                Image.asset(RImg.iconArrawRight,
                    width: 5, height: 10, fit: BoxFit.contain),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- 月账单

/// 月账单（对标 wei_fm_bill_month.xml + BillMonthFragment）
class _MonthBill extends StatefulWidget {
  const _MonthBill();

  @override
  State<_MonthBill> createState() => _MonthBillState();
}

class _MonthBillState extends State<_MonthBill> {
  int _billType = 1; // 1=支出 2=收入 0=其他
  late int _selYear;
  late int _selMonth;
  final ScrollController _barCtrl = ScrollController();

  static const List<String> _expendTitles =
      WxBillStatisticsStore.monthExpenditureTitles;
  static const List<String> _incomeTitles =
      WxBillStatisticsStore.monthIncomeTitles;
  static const List<String> _otherTitles =
      WxBillStatisticsStore.monthOtherTitles;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selYear = now.year;
    _selMonth = now.month;
    // 初始视窗显示最新 6 个月（原 reverseLayout 滚动到 position 0）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_barCtrl.hasClients) {
        _barCtrl.jumpTo(_barCtrl.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _barCtrl.dispose();
    super.dispose();
  }

  Map<String, int> get _catMap {
    final d = WxBillStatisticsStore.instance.monthData(_selYear, _selMonth);
    return _billType == 1
        ? d.expenditure
        : _billType == 2
            ? d.income
            : d.other;
  }

  List<String> get _titles =>
      _billType == 1 ? _expendTitles : _billType == 2 ? _incomeTitles : _otherTitles;

  /// 构成列表（原 setBillData：转账始终显示，其余仅 money>0，降序）
  List<MapEntry<String, int>> get _constituteList {
    final list = _titles.map((t) => MapEntry(t, _catMap[t] ?? 0)).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list
        .where((e) => e.key == '转账' || e.value > 0)
        .toList();
  }

  /// 全部合计（含 0 项，对标 j2 累加）
  int get _total => _titles.fold(0, (s, t) => s + (_catMap[t] ?? 0));

  /// 排行榜列表（支出=非消费支出项+用户条目；收入=构成同列表）
  List<dynamic> get _rankingList {
    if (_billType == 2) return _constituteList;
    final base = _titles
        .map((t) => MapEntry(t, _catMap[t] ?? 0))
        .where((e) => e.key != '消费支出' && e.value > 0)
        .toList();
    final beans = WxBillStatisticsStore.instance
        .ranking(_selYear, _selMonth)
        .map((b) => MapEntry(b.title, b.money))
        .toList();
    final all = [...base, ...beans]..sort((a, b) => b.value.compareTo(a.value));
    return all;
  }

  BarMonth _barOf(int y, int m) {
    for (final b in WxBillStatisticsStore.instance.barMonths) {
      if (b.year == y && b.month == m) return b;
    }
    return WxBillStatisticsStore.instance.barMonths.last;
  }

  /// 头部总金额 = 当月对应构成之和（编辑构成项后自动联动）
  int get _amountCents =>
      WxBillStatisticsStore.instance.monthTotal(_selYear, _selMonth, _billType);

  void _editCount() {
    showWxEditTextDialog(
      context,
      title: '交易笔数',
      hint: '请输入交易笔数',
    ).then((v) {
      final n = int.tryParse(v ?? '');
      if (n == null) return;
      WxBillStatisticsStore.instance
          .setMonthCount(_selYear, _selMonth, _billType, n);
    });
  }

  /// fa 弹窗：设置金额（构成条目编辑）
  void _editConstitute() {
    final titles = List<String>.from(_titles);
    _showConstituteDialog(
      context,
      rows: [
        for (final t in titles)
          (t, ((_catMap[t] ?? 0) / 100).toStringAsFixed(2)),
      ],
    ).then((result) {
      if (result == null) return;
      for (final e in result.entries) {
        final cents = ((double.tryParse(e.value) ?? 0) * 100).round();
        WxBillStatisticsStore.instance
            .setMonthCat(_selYear, _selMonth, _billType, e.key, cents);
      }
    });
  }

  /// 「柱状图金额」弹窗（对标 dialog_edit_double + 参考图实测）：
  /// 长按柱状图 → 一次编辑窗口内 6 个月金额，柱高随金额联动变化。
  /// 金额取值同 qy0.getMoneyText：支出态取 moneyOut，其余取 moneyIn。
  void _editBars() {
    final bars = WxBillStatisticsStore.instance.barMonths;
    final idxs = <int>[];
    for (int i = bars.length - 6; i < bars.length; i++) {
      if (i >= 0) idxs.add(i);
    }
    if (idxs.isEmpty) return;
    final labels = [
      for (final i in idxs) '${bars[i].month.toString().padLeft(2, '0')}月',
    ];
    final values = [
      for (final i in idxs)
        ((_billType == 1 ? bars[i].moneyOut : bars[i].moneyIn) / 100)
            .toStringAsFixed(2),
    ];
    showWxEditDoubleDialog(context,
            title: '柱状图金额', labels: labels, values: values)
        .then((res) {
      if (res == null || res.length != idxs.length) return;
      // 其他态不写回（对标 qy0.onTextValuesConfirmed）
      if (_billType == 0) return;
      for (var k = 0; k < idxs.length; k++) {
        final v = double.tryParse(res[k]);
        if (v == null) continue;
        final b = bars[idxs[k]];
        WxBillStatisticsStore.instance
            .setBarMoney(b.year, b.month, _billType, (v * 100).round());
      }
    });
  }

  void _deleteRank(MapEntry<String, int> e) {
    showAppDialog<void>(
      context: context,
      builder: (ctx) => _NormalConfirmDialog(
        message: '确认删除${e.key}的信息？',
        confirmText: '删除',
        onConfirm: () {
          final beans = WxBillStatisticsStore.instance.ranking(_selYear, _selMonth);
          for (final b in beans) {
            if (b.title == e.key && b.money == e.value) {
              WxBillStatisticsStore.instance
                  .removeRanking(_selYear, _selMonth, b.currPos);
              break;
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WxBillStatisticsStore.instance,
      builder: (context, _) {
        final store = WxBillStatisticsStore.instance;
        final constitute = _constituteList;
        final ranking = _rankingList;
        // 柱状图最大值（最近 6 个月窗口内 in/out 最大值，对标 changeBillData）
        final bars = store.barMonths;
        int maxMoney = 1;
        for (int i = bars.length - 6; i < bars.length; i++) {
          maxMoney = maxMoney > bars[i].moneyIn ? maxMoney : bars[i].moneyIn;
          maxMoney = maxMoney > bars[i].moneyOut ? maxMoney : bars[i].moneyOut;
        }
        final showSummary = _billType != 0;
        return Column(
          children: [
            _billHeadZone(
              context: context,
              timeText: '$_selYear年$_selMonth月',
              timeMode: 'ym',
              initial: DateTime(_selYear, _selMonth),
              onTime: (dt) => setState(() {
                _selYear = dt.year;
                _selMonth = dt.month;
              }),
              selected: _billType == 1 ? 0 : (_billType == 2 ? 1 : 2),
              onExpenditure: () => setState(() => _billType = 1),
              onIncome: () => setState(() => _billType = 2),
              onOther: () => setState(() => _billType = 0),
              showSummary: showSummary,
              countText: _billType == 1
                  ? '共支出${store.monthCount(_selYear, _selMonth, 1)}笔，合计'
                  : '共收入${store.monthCount(_selYear, _selMonth, 2)}笔，合计',
              moneyCents: _amountCents,
              onEditCount: _editCount,
            ),
            // 内容卡片（layout_bill_content：below ll_top marginTop140，
            // 即紧贴 140 高背景底缘，白卡顶部圆角10）
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: dcCard,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ll_search 记账本
                  Container(
                    height: 44,
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: dc(0xFFF7F7F7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 17),
                        Image.asset(RImg.iconAccountBook,
                            width: 19, height: 19, fit: BoxFit.contain),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Text('使用记账本，查看分类统计(餐饮、交通等)',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: dc(0xFF7B7B7B),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 18),
                          child: Image.asset(RImg.iconArrawRight,
                              width: 5, height: 10, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                  ),
                  // tv_comparison_title（对标参考图：20sp #111111，左边距 19）
                  Padding(
                    padding: const EdgeInsets.only(left: 19, top: 9),
                    child: Text(
                        _billType == 1
                            ? '每月支出对比'
                            : _billType == 2
                                ? '每月收入对比'
                                : '个人资金流转',
                        style: TextStyle(
                            fontSize: 20,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                  // recycle_bar：330×172 水平居中，marginTop50；
                  // 长按柱状图 → 「柱状图金额」弹窗（可改 6 个月金额）
                  const SizedBox(height: 50),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onLongPress: _editBars,
                    child: SizedBox(
                      height: 172,
                      child: Center(
                        child: SizedBox(
                          width: 330,
                          child: ListView.builder(
                            controller: _barCtrl,
                            scrollDirection: Axis.horizontal,
                            itemExtent: 55,
                            itemCount: bars.length,
                            itemBuilder: (context, i) =>
                                _barItem(bars[i], maxMoney),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // tv_ranking_expenditure
                  Padding(
                    padding: const EdgeInsets.only(left: 25, top: 45),
                    child: Text(
                        _billType == 1
                            ? '当月支出构成'
                            : _billType == 2
                                ? '当月收入构成'
                                : '当月其它构成',
                        style: TextStyle(
                            fontSize: 13,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(height: 16),
                  // recycle_view 构成列表
                  for (final e in constitute)
                    _constituteItem(context, e.key, e.value, _total,
                        onTap: _editConstitute),
                  // tv_ranking_list（收入态不响应点击，对标 m 监听 billType==2 return）
                  if (_billType != 0)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (_billType == 2) return;
                        Navigator.of(context).push(AppPageRoute(
                          builder: (_) =>
                              const WxBillMonthRankingListCreatePage(),
                        ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(left: 25, top: 16),
                        child: Text(
                            _billType == 1
                                ? '当月支出排行榜(前10)'
                                : '当月收入排行榜(前10)',
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFF111111),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  const SizedBox(height: 16),
                  // recycle_list 排行榜
                  if (_billType != 0)
                    for (int i = 0; i < ranking.length; i++)
                      _rankingItem(
                        context,
                        i + 1,
                        ranking[i].key,
                        ranking[i].value,
                        _headUrlOf(ranking[i]),
                        onTap: () => Navigator.of(context).push(AppPageRoute(
                          builder: (_) =>
                              const WxBillMonthRankingListCreatePage(),
                        )),
                        onLongPress: _headUrlOf(ranking[i]).isNotEmpty
                            ? () => _deleteRank(ranking[i])
                            : null,
                      ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _headUrlOf(MapEntry<String, int> e) {
    for (final b in WxBillStatisticsStore.instance
        .ranking(_selYear, _selMonth)) {
      if (b.title == e.key && b.money == e.value && b.headUrl.isNotEmpty) {
        return b.headUrl;
      }
    }
    return '';
  }

  /// 柱状图条目（item_bill_statistics_month_detail：宽55高172）
  /// 对标参考图：金额在柱顶上方，当月金额/月份为绿色+黑色加粗，其余灰绿/灰色。
  Widget _barItem(BarMonth b, int maxMoney) {
    // 金额字段：billType==1（支出）取 moneyOut，billType==2（收入）取 moneyIn，
    // 其他态与 qy0.getMoneyText 一致取 moneyIn
    final value = _billType == 1 ? b.moneyOut : b.moneyIn;
    final yuan = value / 100;
    final label = yuan >= 10000
        ? '¥${(yuan / 10000).toStringAsFixed(1)}万'
        : '¥${yuan.toStringAsFixed(2)}';
    final barH = (value / maxMoney * 110).clamp(2.0, 110.0);
    final isJanuary = b.month == 1;
    final isCur = b.year == _selYear && b.month == _selMonth;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() {
        _selYear = b.year;
        _selMonth = b.month;
      }),
      child: SizedBox(
        width: 55,
        height: 172,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 金额（柱顶上方 8）
            Positioned(
              left: 0,
              right: 0,
              bottom: 40 + barH + 8,
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: isCur ? FontWeight.bold : FontWeight.normal,
                      color: isCur
                          ? const Color(0xFF3CB371)
                          : const Color(0xFFCAECD5),
                      fontFamily: 'SourceHanSans')),
            ),
            // 柱
            Positioned(
              left: (55 - 17) / 2,
              bottom: 40,
              child: Container(
                width: 17,
                height: barH,
                color: const Color(0xFFCAECD5),
              ),
            ),
            // 基线
            const Positioned(
              left: 0,
              right: 0,
              bottom: 40,
              child: SizedBox(
                height: 1,
                child: ColoredBox(color: Color(0xFFCAECD5)),
              ),
            ),
            // 月份（贴近容器底部）
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Text('${b.month}月',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: isCur ? FontWeight.bold : FontWeight.normal,
                      color: isCur
                          ? dc(0xFF111111)
                          : dc(0xFF959595),
                      fontFamily: 'SourceHanSans')),
            ),
            // 1月显示年份（tv_year1 右对齐）
            if (isJanuary)
              Positioned(
                right: 11,
                bottom: 2,
                child: Text('${b.year}',
                    style: TextStyle(
                        fontSize: 9,
                        color: dc(0xFF959595),
                        fontFamily: 'SourceHanSans')),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- 年账单

/// 年账单（对标 wei_fm_bill_year.xml + BillYearFragment）
class _YearBill extends StatefulWidget {
  const _YearBill();

  @override
  State<_YearBill> createState() => _YearBillState();
}

class _YearBillState extends State<_YearBill> {
  int _billType = 1; // 1=支出 2=收入 0=其他
  late int _selYear;

  static const List<String> _expendTitles =
      WxBillStatisticsStore.yearExpenditureTitles;
  static const List<String> _incomeTitles =
      WxBillStatisticsStore.yearIncomeTitles;
  static const List<String> _otherTitles =
      WxBillStatisticsStore.yearOtherTitles;

  @override
  void initState() {
    super.initState();
    _selYear = DateTime.now().year;
  }

  Map<String, int> get _catMap {
    final d = WxBillStatisticsStore.instance.yearData(_selYear);
    return _billType == 1
        ? d.expenditure
        : _billType == 2
            ? d.income
            : d.other;
  }

  List<String> get _titles =>
      _billType == 1 ? _expendTitles : _billType == 2 ? _incomeTitles : _otherTitles;

  /// 年构成列表（原 setBillData：仅 money>0，降序）
  List<MapEntry<String, int>> get _constituteList {
    final list = _titles.map((t) => MapEntry(t, _catMap[t] ?? 0)).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.where((e) => e.value > 0).toList();
  }

  /// 年账单总金额 = 构成之和（编辑构成项后自动联动）
  int get _total => WxBillStatisticsStore.instance.yearTotal(_selYear, _billType);

  void _editCount() {
    showWxEditTextDialog(context, title: '交易笔数', hint: '请输入交易笔数').then((v) {
      final n = int.tryParse(v ?? '');
      if (n == null) return;
      WxBillStatisticsStore.instance.setYearCount(_selYear, _billType, n);
    });
  }

  void _editConstitute() {
    final titles = List<String>.from(_titles);
    _showConstituteDialog(
      context,
      rows: [
        for (final t in titles)
          (t, ((_catMap[t] ?? 0) / 100).toStringAsFixed(2)),
      ],
    ).then((result) {
      if (result == null) return;
      for (final e in result.entries) {
        final cents = ((double.tryParse(e.value) ?? 0) * 100).round();
        WxBillStatisticsStore.instance
            .setYearCat(_selYear, _billType, e.key, cents);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: WxBillStatisticsStore.instance,
      builder: (context, _) {
        final store = WxBillStatisticsStore.instance;
        final constitute = _constituteList;
        final showSummary = _billType != 0;
        return Column(
          children: [
            _billHeadZone(
              context: context,
              timeText: '$_selYear年',
              timeMode: 'y',
              initial: DateTime(_selYear),
              onTime: (dt) => setState(() => _selYear = dt.year),
              selected: _billType == 1 ? 0 : (_billType == 2 ? 1 : 2),
              onExpenditure: () => setState(() => _billType = 1),
              onIncome: () => setState(() => _billType = 2),
              onOther: () => setState(() => _billType = 0),
              showSummary: showSummary,
              countText: _billType == 1
                  ? '共支出${store.yearCount(_selYear, 1)}笔，合计'
                  : '共收入${store.yearCount(_selYear, 2)}笔，合计',
              moneyCents: _total,
              onEditCount: _editCount,
            ),
            // 内容卡（cl_bill：below space_view marginTop32；space 高76 marginTop32，
            // 合计 ll_top 下 140，正好贴背景底缘，故卡片自身无额外顶部间距）
            // 最小高度撑满整屏：滚动到底不再露出底部绿底（与支出构成白底无色差）
            ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height),
              child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: dcCard,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // tv_comparison_title：16sp #ff111111，marginLeft25 marginTop34
                  Padding(
                    padding: const EdgeInsets.only(left: 25, top: 34),
                    child: Text(
                        _billType == 1
                            ? '支出构成'
                            : _billType == 2
                                ? '收入构成'
                                : '个人资金流转',
                        style: TextStyle(
                            fontSize: 17,
                            color: dc(0xFF111111),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(height: 14),
                  // recycle_view：年专用 item（48/20@25/70/117）
                  for (final e in constitute)
                    _yearConstituteItem(context, e.key, e.value, _total,
                        onTap: _editConstitute),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------- 弹窗

/// fa / la 弹窗（dialog_bill_constitute）：白底横向边距20，「设置金额」+ 行列表
/// （高30 描边圆角行：标题 + 数字输入）+ 底部「取消 | 确定」。
Future<Map<String, String>?> _showConstituteDialog(
  BuildContext context, {
  required List<(String, String)> rows,
}) {
  final controllers = {
    for (final r in rows) r.$1: TextEditingController(text: r.$2),
  };
  return showAppDialog<Map<String, String>>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 20),
            child: Text('设置金额',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final r in rows)
                    Container(
                      height: 30,
                      margin: const EdgeInsets.fromLTRB(20, 5, 20, 5),
                      decoration: BoxDecoration(
                        border: Border.all(color: dc(0xFF707070)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: const EdgeInsets.only(left: 4),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 80,
                            child: Text(r.$1,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: dc(0xFF333333),
                                    fontFamily: 'SourceHanSans')),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: TextField(
                              controller: controllers[r.$1],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              style: TextStyle(
                                  fontSize: 12,
                                  color: dc(0xFF333333),
                                  fontFamily: 'SourceHanSans'),
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            height: 45,
            margin: const EdgeInsets.only(top: 10, bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(ctx),
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 12,
                              color: dc(0xFF888888),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(ctx, {
                      for (final e in controllers.entries)
                        e.key: e.value.text,
                    }),
                    child: Center(
                      child: Text('确定',
                          style: TextStyle(
                              fontSize: 12,
                              color: dc(0xFF333333),
                              fontFamily: 'SourceHanSans')),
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

/// 原 NormalDialog 骨架：白底圆角 + 取消 / 删除
class _NormalConfirmDialog extends StatelessWidget {
  const _NormalConfirmDialog({
    required this.message,
    required this.confirmText,
    required this.onConfirm,
  });

  final String message;
  final String confirmText;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Text(message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
            ),
            Container(height: 0.5, color: dc(0xFFE5E5E5)),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(width: 0.5, height: 48, color: dc(0xFFE5E5E5)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.maybePop(context);
                        onConfirm();
                      },
                      child: Center(
                        child: Text(confirmText,
                            style: const TextStyle(
                                fontSize: 17,
                                color: Color(0xFF3FB838),
                                fontFamily: 'SourceHanSans')),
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

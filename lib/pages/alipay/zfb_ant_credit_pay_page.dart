import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxTimeSelect;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 花呗（zfb_act_ant_credit_pay.xml + AntCreditPayActivity）
/// v_title_bg 滚动渐显 alpha=scrollY/280；>=240 标题转黑；总计账单下还款日每月X日
class ZfbAntCreditPayPage extends StatefulWidget {
  const ZfbAntCreditPayPage({super.key});

  @override
  State<ZfbAntCreditPayPage> createState() => _ZfbAntCreditPayPageState();
}

class _ZfbAntCreditPayPageState extends State<ZfbAntCreditPayPage> {
  final ScrollController _scroll = ScrollController();
  double _alpha = 0; // v_title_bg 透明度
  bool _dark = false; // 原 isStatusBarChange：scrollY>=240 标题转黑

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final y = _scroll.offset;
      final a = y <= 280 ? y / 280.0 : 1.0;
      final d = y >= 240;
      if (a != _alpha || d != _dark) {
        setState(() {
          _alpha = a;
          _dark = d;
        });
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: _dark,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F5F6),
          body: Stack(
            children: [
              Positioned.fill(child: _content(context)),
              _titleBar(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    final fg = _dark ? Colors.black : Colors.white;
    // 对标原IPA截图：返回/标题/客服/设置整行中心≈0.0812h，较默认上移≈18pt
    final padTop = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        // 原 v_title_bg：白色渐显，覆盖状态栏+标题栏
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: Colors.white.withOpacity(_alpha)),
          ),
        ),
        Column(
          children: [
            SizedBox(height: padTop > 18 ? padTop - 18 : 0),
            SizedBox(
              height: 50,
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: ColorFiltered(
                        colorFilter:
                            ColorFilter.mode(fg, BlendMode.srcIn),
                        child: SecureImage.asset(RImg.icCreditBack,
                            width: 20, height: 20, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  Text('花呗',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: fg,
                          fontFamily: 'SourceHanSans')),
                  Container(
                    width: 1.5,
                    height: 17,
                    color: fg,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  Text('信用购',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: fg,
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  ColorFiltered(
                    colorFilter: ColorFilter.mode(fg, BlendMode.srcIn),
                    child: SecureImage.asset(RImg.iconAlipayMineServiceBg,
                        width: 22, height: 22, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 20),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: ColorFiltered(
                      colorFilter:
                          ColorFilter.mode(fg, BlendMode.srcIn),
                      child: SecureImage.asset(RImg.icSetting,
                          width: 20, height: 20, fit: BoxFit.contain),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    return ListenableBuilder(
      listenable: ZfbThemeStore.instance,
      builder: (_, __) => SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            _head(context),
            SecureImage.asset(RImg.icAlipayCreditPayTipBg1,
                width: double.infinity, height: 352, fit: BoxFit.fill),
            SecureImage.asset(RImg.icAlipayCreditPayTipBg2,
                width: double.infinity, height: 190, fit: BoxFit.fill),
            _recordRow(context),
            SecureImage.asset(RImg.icPlaceholder,
                width: double.infinity, fit: BoxFit.fitWidth),
          ],
        ),
      ),
    );
  }

  Widget _head(BuildContext context) {
    final s = ZfbThemeStore.instance;
    final nextMonth = s.blackAntMonth >= 1 && s.blackAntMonth <= 12
        ? s.blackAntMonth
        : (DateTime.now().month + 1 > 12
            ? 1
            : DateTime.now().month + 1);
    final dueDay =
        DateTime.fromMillisecondsSinceEpoch(s.blackAntDueDate).day;
    return SizedBox(
      height: 249,
      child: Stack(
        children: [
          Positioned.fill(
            child: SecureImage.asset(RImg.icAlipayCreditPayTipBg3, fit: BoxFit.fill),
          ),
          // tv_month：{下月}月应还(元)，mt92 居中（点击修改月份）
          Positioned(
            top: 92,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showZfbIntEdit(context,
                    title: '应还月份',
                    hint: '请输入月份(1-12)',
                    onSure: (v) => ZfbThemeStore.instance
                        .setBlackFinance(antMonth: v.clamp(1, 12))),
                child: Text('$nextMonth月应还(元)',
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFB7D7FF),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          // tv_money 行：tv_month 下方 mt5，居中（点击设置已用额度）
          Positioned(
            top: 115,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showZfbMoneyEdit(context,
                    title: '已用额度',
                    hint: '请输入已用额度金额',
                    onSure: (fen) =>
                        ZfbThemeStore.instance.setBlackFinance(antUsed: fen)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(ZfbThemeStore.fmtMoney(s.blackAntUsed),
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'AlipayNumber')),
                    const SizedBox(width: 6),
                    ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                          Color(0xFFB7D7FF), BlendMode.srcIn),
                      child: SecureImage.asset(RImg.icArrowRight,
                          width: 9, height: 14, fit: BoxFit.fill),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // iv_tip：tv_month 下方 mt38，居中 137×34
          Positioned(
            top: 148,
            left: 0,
            right: 0,
            child: Center(
              child: SecureImage.asset(RImg.icAlipayCreditPayTipBg5,
                  width: 137, height: 34, fit: BoxFit.fill),
            ),
          ),
          // ll_due_date：iv_tip 下方 mt23，start 47（点击时间选择写还款日）
          Positioned(
            top: 205,
            left: 47,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showWxTimeSelect(context,
                  title: '发送时间',
                  onSelected: (dt) => ZfbThemeStore.instance
                      .setBlackFinance(
                          antDueDate: dt.millisecondsSinceEpoch)),
              child: Column(
                children: [
                  const Text('总计账单',
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                  Text('还款日每月$dueDay日',
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB9D7FC),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          ),
          // ll_mine_quota：iv_tip 下方 mt23，end 47（点击设置总额度）
          Positioned(
            top: 205,
            right: 47,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showZfbMoneyEdit(context,
                  title: '总额度',
                  hint: '请输入总额度金额',
                  onSure: (fen) => ZfbThemeStore.instance
                      .setBlackFinance(antTotal: fen)),
              child: Column(
                children: [
                  const Text('我的额度',
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 2),
                  Text(
                      '${ZfbThemeStore.fmtMoney(s.blackAntTotal - s.blackAntUsed)}可用',
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB9D7FC),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordRow(BuildContext context) {
    final s = ZfbThemeStore.instance;
    return Container(
      height: 49,
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.only(left: 8, right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SecureImage.asset(RImg.icCreditPoint,
              width: 12, height: 12, fit: BoxFit.contain),
          const SizedBox(width: 8),
          // tv_consumption_record：消费成功{X}元（点击编辑花呗消费）
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showZfbMoneyEdit(context,
                title: '花呗消费',
                hint: '请输入花呗消费金额',
                onSure: (fen) =>
                    ZfbThemeStore.instance.setBlackFinance(antSingle: fen)),
            child: Text(
                '消费成功${(s.blackAntSingle / 100).toStringAsFixed(2)}元',
                style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF333435),
                    fontFamily: 'SourceHanSans')),
          ),
          const Spacer(),
          // tv_spend_time（点击时间选择写 SP C）
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showWxTimeSelect(context,
                title: '发送时间',
                onSelected: (dt) => ZfbThemeStore.instance.setBlackFinance(
                    antSpendTime: dt.millisecondsSinceEpoch)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                  ZfbThemeStore.fmtAlipayTime(s.blackAntSpendTime),
                  style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF98999A),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          const SizedBox(width: 7),
          SecureImage.asset(RImg.icCreditNext,
              width: 7, height: 11, fit: BoxFit.contain),
        ],
      ),
    );
  }
}

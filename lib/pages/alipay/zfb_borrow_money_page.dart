import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxSaveMoneyDialog;
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 借呗（zfb_act_borrow_money.xml 数据驱动布局）
/// 标题栏 50dp #1478fc（左：返回+「借呗」；右：查询/设置）
/// 头图 ic_loan_bg 294dp fitXY；通知条 cl_notice 38dp 可关闭；
/// tv_name mt50 / tv_money mt14 / tv_loan_rate mt13 居中叠加头图；
/// 新人福利卡 352dp 压头图；功能卡 96dp 白底 r3；底部图 62dp 钉 parent 底。
class ZfbBorrowMoneyPage extends StatefulWidget {
  const ZfbBorrowMoneyPage({super.key});

  @override
  State<ZfbBorrowMoneyPage> createState() => _ZfbBorrowMoneyPageState();
}

class _ZfbBorrowMoneyPageState extends State<ZfbBorrowMoneyPage> {
  static const Color _blue = Color(0xFF1478FC);

  /// 通知条显隐（原 V=iv_close 点击隐藏 cl_notice）
  bool _showNotice = true;

  /// 原 formatWithoutTrailingZeros：去尾零
  static String _trimNum(double v) {
    var s = v.toStringAsFixed(4);
    while (s.contains('.') && s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: ListenableBuilder(
          listenable: ZfbThemeStore.instance,
          builder: (context, _) => Scaffold(
            backgroundColor: const Color(0xFFF5F5F5),
            body: Column(
              children: [
                const StatusBarSpacer(color: _blue),
                _titleBar(context),
                Expanded(
                  child: Stack(
                    children: [
                      // 头图 294dp fitXY（top=标题栏底）
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SecureImage.asset(RImg.icLoanBg,
                            width: double.infinity,
                            height: 294,
                            fit: BoxFit.fill),
                      ),
                      // 头部内容列（对标约束链：
                      // tv_name mt50 → tv_money mt14 → tv_loan_rate mt13
                      // → 福利卡 mt10 → 功能卡 mt7）
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              const SizedBox(height: 50),
                              _nameText(),
                              const SizedBox(height: 14),
                              _moneyText(context),
                              const SizedBox(height: 13),
                              _rateText(context),
                              const SizedBox(height: 10),
                              _welfare(),
                              const SizedBox(height: 7),
                              _features(),
                            ],
                          ),
                        ),
                      ),
                      // 通知条（覆盖头图顶 38dp，可关闭）
                      if (_showNotice)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: _notice(),
                        ),
                      // 底部图钉 parent 底 62dp
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: SecureImage.asset(RImg.icLoanBottom,
                            width: double.infinity,
                            height: 62,
                            fit: BoxFit.fill),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- 标题栏（cl_title_bar） ----------------
  Widget _titleBar(BuildContext context) {
    return Container(
      height: 50,
      color: _blue,
      child: Stack(
        children: [
          // img_left 30×50 padding10 centerInside
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: SizedBox(
                width: 30,
                height: 50,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: SecureImage.asset(RImg.icCreditBack, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          // tv_left「借呗」18sp 白 ml6（返回键右侧，非居中）
          const Positioned(
            left: 36,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('借呗',
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          // img_center 22×50 icon_alipay_query marginEnd 50
          Positioned(
            right: 50,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 22,
              height: 50,
              child: SecureImage.asset(RImg.iconAlipayQuery, fit: BoxFit.contain),
            ),
          ),
          // img_right 50×50 padding15 ic_setting
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: SizedBox(
              width: 50,
              height: 50,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: SecureImage.asset(RImg.icSetting, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 通知条（cl_notice #fdf9ed 38dp） ----------------
  Widget _notice() {
    return Container(
      height: 38,
      color: const Color(0xFFFDF9ED),
      padding: const EdgeInsets.only(left: 13, right: 12),
      child: Row(
        children: [
          SecureImage.asset(RImg.icHuabeiNotice,
              width: 16, height: 15, fit: BoxFit.contain),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('“理赔”“配合办案”等为由让您使用借呗，均为诈骗。',
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFFFD6011),
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(width: 15),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _showNotice = false),
            child: SecureImage.asset(RImg.icHuabeiClose,
                width: 12, height: 13, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  // ---------------- tv_name ----------------
  Widget _nameText() {
    return const Text('你先生，你的可借额度(元)',
        style: TextStyle(
            fontSize: 15,
            color: Color(0xFFE9FCF4),
            fontFamily: 'SourceHanSans'));
  }

  // ---------------- tv_money（点击弹充值金额键盘） ----------------
  Widget _moneyText(BuildContext context) {
    final s = ZfbThemeStore.instance;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final v = await showWxSaveMoneyDialog(context);
        if (v == null) return;
        final d = double.tryParse(v);
        if (d == null) return;
        s.setBlackLicai(jieBei: (d * 100).round());
      },
      child: Text(ZfbThemeStore.fmtIntMoney(s.blackJieBei),
          style: const TextStyle(
              fontSize: 50,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'AlipayNumber')),
    );
  }

  // ---------------- tv_loan_rate（点击弹日利率编辑） ----------------
  Widget _rateText(BuildContext context) {
    final s = ZfbThemeStore.instance;
    final day = _trimNum(s.blackJieBeiRate / 100);
    final year = _trimNum(s.blackJieBeiRate * 365 / 10000);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final v = await showZfbEditDialog(
          context,
          title: '日利率',
          initial: day,
          hint: '请输入日利率',
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
        );
        if (v == null) return;
        final d = double.tryParse(v.trim());
        if (d == null) return;
        s.setBlackLicai(jieBeiRate: (d * 100).round());
      },
      child: Text('年利率$year%，日利率万$day（年利率 = 日利率*365）',
          style: const TextStyle(
              fontSize: 13,
              color: Color(0xFFE9FCF4),
              fontFamily: 'SourceHanSans')),
    );
  }

  // ---------------- 新人福利卡（cl1 352dp） ----------------
  Widget _welfare() {
    return Container(
      height: 352,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Stack(
        children: [
          Positioned.fill(
            child: SecureImage.asset(RImg.icLoanNewcomerWelfare, fit: BoxFit.fill),
          ),
          // 顶部文案链：tv_newcomer mt34 → tv1 mt21 → 副标题 mt9
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Column(
              children: [
                const SizedBox(height: 34),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        width: 22,
                        height: 1,
                        color: const Color(0xFFD4D5D6)),
                    const SizedBox(width: 10),
                    const Text('新人专享福利',
                        style: TextStyle(
                            fontSize: 17,
                            color: Color(0xFF3C4345),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 10),
                    Container(
                        width: 22,
                        height: 1,
                        color: const Color(0xFFD4D5D6)),
                  ],
                ),
                const SizedBox(height: 21),
                const Text('借1元得8.8元红包',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3C4345),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 9),
                const Text('取用后红包立即到账',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3C4345),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          // tv2「借1元」48dp 白底 r3 蓝字 mb59 ms/me24（btn_bg_loan）
          Positioned(
            left: 24,
            right: 24,
            bottom: 59,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text('借1元',
                  style: TextStyle(
                      fontSize: 18,
                      color: Color(0xFF0F52FF),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          // tv3「放弃优惠借更多」13sp #cbfcff mt14（tv2 下方）
          Positioned(
            left: 0,
            right: 0,
            bottom: 29,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('放弃优惠借更多',
                    style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFCBFCFF),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 2),
                SecureImage.asset(RImg.icSmallArrow,
                    width: 4, height: 6, fit: BoxFit.contain),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 功能卡（96dp btn_bg_loan 白底 r3） ----------------
  Widget _features() {
    return Container(
      height: 96,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
      ),
      // spread_inside：首项 ms30、末项 me30，中间均分
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _feature(RImg.icEasyShopping, '轻松购物'),
          _feature(RImg.icLoanEmergency, '安心应急'),
          _feature(RImg.icFlexibleTurnover, '灵活周转'),
        ],
      ),
    );
  }

  Widget _feature(String icon, String text) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: 22, height: 24, fit: BoxFit.contain),
        const SizedBox(height: 12),
        Text(text,
            style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF333435),
                fontFamily: 'SourceHanSans')),
      ],
    );
  }
}

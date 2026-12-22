import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_address_book_page.dart';
import 'zfb_ant_credit_pay_page.dart';
import 'zfb_balance_page.dart';
import 'zfb_bill_list_page.dart';
import 'zfb_borrow_money_page.dart';
import 'zfb_fund_main_page.dart';
import 'zfb_main_page.dart';
import 'zfb_pay_code_page.dart';
import 'zfb_pay_success_page.dart';
import 'zfb_replace_app_icon_page.dart';
import 'zfb_total_assets_new_page.dart';
import 'zfb_trans_bank_card_page.dart';
import 'zfb_zhima_credit_page.dart';
import '../../res/secure_assets.dart';

/// 支付宝「小支」助手页（zfb_act_xiao_zhi.xml）
class ZfbXiaoZhiPage extends StatelessWidget {
  const ZfbXiaoZhiPage({super.key});

  static const Color _line = Color(0xB2EBEBEB);

  /// 20 项功能格子（原 XiaoZhiViewModel.initData，4 列）
  static const List<_Act> _acts = [
    _Act('余额', RImg.iconBalanceAli),
    _Act('创建单聊', RImg.iconSingleChatAli),
    _Act('财富', RImg.aliChange),
    _Act('转账', RImg.iconTransferAli),
    _Act('红包', RImg.iconRedPackageAli),
    _Act('余额明细', RImg.iconBalanceDetailAli),
    _Act('账单', RImg.iconBillAli),
    _Act('总资产', RImg.iconTotalAssets),
    _Act('通讯录', RImg.iconAddressBookAli),
    _Act('我的', RImg.iconWmineAli),
    _Act('口碑', RImg.iconWordOfMouth),
    _Act('朋友', RImg.iconFriendsAli),
    _Act('支付成功', RImg.iconPayAssistant),
    _Act('转账至银行卡', RImg.iconBank),
    _Act('花呗', RImg.iconAntCreditPay, hot: true),
    _Act('借呗', RImg.iconBorrowBai, hot: true),
    _Act('芝麻信用', RImg.iconCredit, hot: true),
    _Act('基金', RImg.iconAliFund, hot: true),
    _Act('锁屏通知', RImg.iconAliInform),
    _Act('修改图标', RImg.iconAliReplace, hot: true),
  ];

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            const StatusBarSpacer(color: Colors.white),
            _titleBar(context),
            Container(height: 1, color: _line),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 黑金卡 198×112 marginStart12 + 底部17间距(含底部分割线)
                    _jumpCard(RImg.icAliZhiJump1Bg, 198, 112, 12,
                        onTap: () => _goMain(context, black: true)),
                    const SizedBox(height: 16),
                    Container(
                        height: 1,
                        margin: const EdgeInsets.only(left: 15),
                        color: _line),
                    const SizedBox(height: 16),
                    // 普通卡 150×92 marginStart20
                    _jumpCard(RImg.icAliZhiJump2Bg, 150, 92, 20,
                        onTap: () => _goMain(context, black: false)),
                    const SizedBox(height: 17),
                    _actionGrid(context),
                    Container(
                        height: 1,
                        margin: const EdgeInsets.only(left: 15, top: 20),
                        color: _line),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('小支',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _jumpCard(
      String img, double w, double h, double left,
      {required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(width: left),
          SecureImage.asset(img, width: w, height: h, fit: BoxFit.fill),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: SecureImage.asset(RImg.iconArrawRight,
                width: 6, height: 12, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  /// 功能格子：paddingHorizontal5，4列，item marginTop5
  Widget _actionGrid(BuildContext context) {
    final rows = <Widget>[];
    for (var r = 0; r < _acts.length; r += 4) {
      rows.add(Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c = r; c < r + 4 && c < _acts.length; c++)
            Expanded(child: _actionItem(context, _acts[c])),
        ],
      ));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(children: rows),
    );
  }

  /// item_xiao_zhi_action.xml：55×55图标 padding7，火苗20×20右上，9sp #283149 文字
  Widget _actionItem(BuildContext context, _Act a) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onAction(context, a.label),
      child: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Column(
          children: [
            SizedBox(
              width: 55,
              height: 55,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child:
                          SecureImage.asset(a.icon, fit: BoxFit.contain),
                    ),
                  ),
                  if (a.hot)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: SecureImage.asset(RImg.iconHomeFire,
                          width: 20, height: 20, fit: BoxFit.contain),
                    ),
                ],
              ),
            ),
            Text(a.label,
                style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF283149),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  /// 原 ik2.java 点击逻辑（格子跳转均为普通版主页，jumpType 默认1）
  void _onAction(BuildContext context, String label) {
    switch (label) {
      case '转账':
        // 走「收付款」页，由页内「转账」行进入快捷转账（对标实机入口层级）
        _goMainTab(context, 0, thenPush: const ZfbPayCodePage());
        break;
      case '余额':
        _push(context, const ZfbBalancePage());
        break;
      case '创建单聊':
        _goMainTab(context, 3);
        break;
      case '财富':
        _goMainTab(context, 1);
        break;
      case '红包':
        showAppToast(context, '请前往消息界面操作');
        break;
      case '余额明细':
        showAppToast(context, '开发中');
        break;
      case '账单':
        _push(context, const ZfbBillListPage());
        break;
      case '总资产':
        _push(context, const ZfbTotalAssetsNewPage());
        break;
      case '通讯录':
        _goMainTab(context, 3, thenPush: const ZfbAddressBookPage());
        break;
      case '我的':
        _goMainTab(context, 4);
        break;
      case '口碑':
        _goMainTab(context, 2);
        break;
      case '朋友':
        _goMainTab(context, 3);
        break;
      case '支付成功':
        _push(context, const ZfbPaySuccessPage());
        break;
      case '转账至银行卡':
        _push(context, const ZfbTransBankCardPage());
        break;
      case '花呗':
        _push(context, const ZfbAntCreditPayPage());
        break;
      case '借呗':
        _push(context, const ZfbBorrowMoneyPage());
        break;
      case '芝麻信用':
        _push(context, const ZfbZhimaCreditPage());
        break;
      case '基金':
        _push(context, const ZfbFundMainPage());
        break;
      case '锁屏通知':
        showAppToast(context, '开发中');
        break;
      case '修改图标':
        _push(context, const ZfbReplaceAppIconPage());
        break;
    }
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }

  /// 格子动作进入主页（普通版）+ 指定 tab，可再叠加一个页面
  void _goMainTab(BuildContext context, int index, {Widget? thenPush}) {
    ZfbThemeStore.instance.setBlack(false);
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => ZfbMainPage(initialIndex: index)));
    if (thenPush != null) {
      Navigator.of(context).push(AppPageRoute(builder: (_) => thenPush));
    }
  }

  /// 卡片点击：jumpType=2 黑金 / 1 普通，原 finish() → pushReplacement
  void _goMain(BuildContext context, {required bool black}) {
    ZfbThemeStore.instance.setBlack(black);
    Navigator.of(context).pushReplacement(
      AppPageRoute(builder: (_) => const ZfbMainPage()),
    );
  }
}

class _Act {
  final String label;
  final String icon;
  final bool hot;
  const _Act(this.label, this.icon, {this.hot = false});
}

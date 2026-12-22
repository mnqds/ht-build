import 'package:flutter/material.dart';
import '../../data/wx_chat_store.dart';
import '../../data/wx_dark_store.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_add_friend_page.dart';
import 'wx_auto_reply_list_page.dart';
import 'wx_bill_list_page.dart';
import 'wx_bill_statistics_page.dart';
import 'wx_trans_helper_manage_page.dart';
import 'wx_group_assistant_page.dart';
import 'wx_main_page.dart';
import 'wx_moments_page.dart';
import 'wx_pay_qrcode_page.dart';
import 'wx_wallet_detail_history_page.dart';
import 'wx_wallet_page.dart';
import 'wx_wallet_through_page.dart';
import 'wx_wechat_pay_page.dart';
import '../../res/secure_assets.dart';

/// 小微助手页：顶部联系人卡片 + 4列×5行 20 个功能格子 + 深色模式开关
/// 严格对标参考截图（安卓/iOS 共用同一布局）
class WxXiaoWeiPage extends StatefulWidget {
  const WxXiaoWeiPage({super.key});

  @override
  State<WxXiaoWeiPage> createState() => _WxXiaoWeiPageState();
}

class _WxXiaoWeiPageState extends State<WxXiaoWeiPage> {
  /// 深色模式开关状态读取全局 WxDarkStore（对标 22.apk z.getInstance() 的
  /// darkMode 布尔，XiaoWeiActivity.onCheckedChanged → setDefaultNightMode）
  bool get _darkMode => WxDarkStore.instance.isDark;

  /// 20 项功能格子（4 列 × 5 行），图标均为原 APK 资源
  static const List<_Act> _acts = [
    _Act('创建单聊', RImg.icWxBottomMeChecked),
    _Act('微信零钱', RImg.icWxSurplusCount),
    _Act('创建群聊', RImg.icWxGroupChat),
    _Act('发现', RImg.icWxFind),
    _Act('红包', RImg.icWxRedPackage),
    _Act('转账', RImg.icWxTransfer),
    _Act('新的朋友', RImg.icWxNewFriends),
    _Act('通讯录', RImg.icWxBottomLinkmanChecked),
    _Act('钱包', RImg.iconWallet),
    _Act('零钱提现', RImg.icWxWithdraw),
    _Act('零钱明细', RImg.icWxSurplusDetails),
    _Act('微信支付', RImg.icWxPay),
    _Act('扫码支付', RImg.iconWechatTransMoneyDetail3),
    _Act('群发助手', RImg.icBulkMessageAssistant),
    _Act('账单', RImg.iconYearGroup),
    _Act('转账助手', RImg.transferIcon),
    _Act('自动回复', RImg.iconAutoResponse, hot: true),
    _Act('账单统计', RImg.iconYearBill),
    _Act('朋友圈', RImg.icWxFriendCircle),
    _Act('我的', RImg.icWxChat),
  ];

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            Container(height: 1, color: const Color(0xB2EBEBEB)),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _xiaoWeiCard(context),
                    Container(height: 1, color: const Color(0xB2EBEBEB)),
                    const SizedBox(height: 15),
                    _actionGrid(),
                    const SizedBox(height: 20),
                    Container(height: 8, color: dc(0xFFF2F2F2)),
                    _darkModeRow(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 标题栏：返回箭头 + 居中「小微」
  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: Center(
                  child: SecureImage.asset(RImg.iconBackMomentsBlack,
                      width: 20, height: 20),
                ),
              ),
            ),
          ),
          Center(
            child: Text('小微',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF171717))),
          ),
        ],
      ),
    );
  }

  /// 顶部联系人卡片：头像 + customer/小微 + 右箭头，点击进入微信主页
  Widget _xiaoWeiCard(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const WxMainPage())),
      child: SizedBox(
        height: 115,
        child: Stack(
          children: [
            Positioned(
              left: 20,
              top: 14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SecureImage.asset(RImg.iconInformPreviewWeChat,
                    width: 87, height: 87, fit: BoxFit.cover),
              ),
            ),
            Positioned(
              left: 122,
              top: 32,
              child: Text('customer',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: dc(0xFF9E9E9E))),
            ),
            Positioned(
              left: 122,
              top: 52,
              child: Text('小微',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF171717))),
            ),
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: SecureImage.asset(RImg.iconXiaoweiArrowsRight,
                    width: 24, height: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 4 列 × 5 行功能格子
  Widget _actionGrid() {
    final rows = <Widget>[];
    for (var r = 0; r < 5; r++) {
      rows.add(Row(
        children: [
          for (var c = 0; c < 4; c++)
            Expanded(child: _actionItem(_acts[r * 4 + c])),
        ],
      ));
      if (r < 4) rows.add(const SizedBox(height: 24));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(children: rows),
    );
  }

  Widget _actionItem(_Act act) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onAction(act.label),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SecureImage.asset(act.icon, fit: BoxFit.contain),
                  ),
                ),
                if (act.hot)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: SecureImage.asset(RImg.iconHomeFire, width: 20, height: 20),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(act.label,
              style: TextStyle(fontSize: 10, color: dc(0xFF283149))),
        ],
      ),
    );
  }

  /// 深色模式行：月亮图标 + 胶囊文字 + 开关，整体水平居中
  Widget _darkModeRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 15, top: 12, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SecureImage.asset(RImg.iconShengse, width: 30, height: 30),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: dc(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text('深色模式',
                style: TextStyle(fontSize: 12, color: dc(0xFF283149))),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => WxDarkStore.instance.toggle(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 40,
              height: 23,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _darkMode
                    ? const Color(0xFF26B1B3)
                    : dc(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Align(
                alignment: _darkMode
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  width: 19,
                  height: 19,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onAction(String label) {
    Widget? page;
    switch (label) {
      case '创建单聊':
      case '创建群聊':
      case '发现':
      case '通讯录':
      case '我的':
        page = const WxMainPage();
        break;
      case '微信零钱':
      case '钱包':
        page = const WxWalletPage();
        break;
      case '新的朋友':
        page = const WxAddFriendPage();
        break;
      case '零钱提现':
        page = const WxWalletThroughPage();
        break;
      case '零钱明细':
        page = const WxWalletDetailHistoryPage();
        break;
      case '微信支付':
        page = const WxWechatPayPage();
        break;
      case '扫码支付':
        page = const WxPayQrcodePage();
        break;
      case '群发助手':
        page = const WxGroupAssistantPage();
        break;
      case '账单':
        page = const WxBillListPage();
        break;
      case '转账助手':
        // 对标竞品：进入「微信转账助手」管理页（收款日报等卡片页，会话不存在则先创建）
        WxChatStore.instance.ensureAssistant(ChatType.transferHelper);
        page = const WxTransHelperManagePage();
        break;
      case '自动回复':
        page = const WxAutoReplyListPage();
        break;
      case '账单统计':
        page = const WxBillStatisticsPage();
        break;
      case '朋友圈':
        page = const WxMomentsPage();
        break;
      case '红包':
      case '转账':
        showAppToast(context, '请前往消息界面操作');
        return;
    }
    if (page != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page!));
    }
  }
}

class _Act {
  final String label;
  final String icon;
  final bool hot;
  const _Act(this.label, this.icon, {this.hot = false});
}

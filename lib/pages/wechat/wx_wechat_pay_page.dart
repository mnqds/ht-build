import 'package:flutter/material.dart';

import '../../data/wx_chat_store.dart';
import '../../res/fonts.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_bill_create_page.dart';
import 'wx_bill_detail_page.dart';
import 'wx_wechat_pay_create_page.dart';
import 'wx_wechat_pay_withdraw_update_page.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 原 APK 常量：nc2 中用于判定提现/商家消费卡片底部行显隐的时间分界
final DateTime _kPayCutoff = DateTime(2025, 5, 27, 17, 0, 0);

Color get _kPayTime => dc(0xFF878889); // we_chat_pay_time
Color get _kPayText => dc(0xFF000000); // we_chat_textBack
Color get _kPayLine => dc(0xFFE4E5E6);

/// 微信字族回退：中文回退思源黑体（同 F.wx）
const List<String> kWxSansFb = ['SourceHanSans'];

/// 卡片内时间展示格式（nc2 中 `new SimpleDateFormat("yyyy-MM-dd HH:mm:ss")`）
String _fullTime(DateTime? t) {
  if (t == null) return '';
  String p2(int v) => v.toString().padLeft(2, '0');
  return '${t.year}-${p2(t.month)}-${p2(t.day)} ${p2(t.hour)}:${p2(t.minute)}:${p2(t.second)}';
}

/// 微信-微信支付（对标 wei_act_wechat_pay.xml + WechatPayActivity + nc2）
/// 右上角设置图标点击弹出「选择操作」5 项（dialog_wechat_pay_operations.xml）
class WxWechatPayPage extends StatelessWidget {
  const WxWechatPayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFECEDEE),
        body: Column(
          children: [
            _titleBar(context, titleSize: 16, barHeight: 50, searchSize: 17),
            // ===== 支付消息列表（原 recycle_view） =====
            Expanded(
              child: ListenableBuilder(
                listenable: WxChatStore.instance,
                builder: (context, _) {
                  final list = WxChatStore.instance.payMessages;
                  // 对标 WechatPayActivity$d（ItemDecoration）：
                  // 首项下 6dp、末项上 6dp、其余项上下各 3dp
                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: list.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: EdgeInsets.only(
                        top: i == list.length - 1 ? 6 : 3,
                        bottom: i == 0 ? 6 : 3,
                      ),
                      child: _payItem(ctx, list[i]),
                    ),
                  );
                },
              ),
            ),
            _bottomBar(textSize: 16, iconSize: 26, height: 52),
          ],
        ),
      ),
    );
  }

  // ---------------- 消息项 ----------------
  Widget _payItem(BuildContext context, WxPayMsg m) {
    // item_wechat_pay_detail_time.xml：11dip 灰字居中，上 12 下 9
    if (m.isTime) {
      return Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 9),
        child: Center(
          child: Text(
            m.transferTime == null ? '' : weChatTimeFormat2(m.transferTime!),
            style: TextStyle(
                fontSize: 11, color: _kPayTime, fontFamily: kWxSans),
          ),
        ),
      );
    }

    final isWithdraw = m.type == 12 || m.type == 13;
    final isBill = m.isBill; // type 4 / 5

    // ---- 显隐（严格按 nc2.onBindViewHolder 六分支） ----
    final showMoneyType = m.type == 12 || m.type == 13 || m.type == 14;
    final showImgPay = isBill;
    final showLineTop = m.type == 5;
    final showBank = isWithdraw;
    final showTime1 = isWithdraw;
    final showArrive = m.type == 12 || m.type == 13 || m.type == 14;
    final showRemark = m.type == 14 || m.type == 4 || _showAcquirer(m);
    final showBottom = isWithdraw
        ? (m.transferTime != null && !m.transferTime!.isAfter(_kPayCutoff))
        : (m.type == 14 || m.type == 4);
    final showMerchantLine = m.type == 12 || m.type == 13 || m.type == 4;
    final showMerchantRow = m.type == 4;

    // ---- 文案 ----
    String moneyTitle;
    switch (m.type) {
      case 12:
      case 13:
        moneyTitle = '提现金额';
        break;
      case 14:
        moneyTitle = '收款金额';
        break;
      default:
        moneyTitle = _payMethodText(m);
    }

    // item_wechat_pay_detail_info.xml：白底 6 圆角，左右 margin 14
    return GestureDetector(
      onTap: () => _onCardTap(context, m),
      onLongPress: () => _onCardLongPress(context, m),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== 头部：img_pay + tv_money_type / tv_money_type_two =====
            Padding(
              padding: const EdgeInsets.only(left: 15, top: 16, right: 15),
              child: Row(
                children: [
                  if (showImgPay) ...[
                    _imgPay(m.billHead),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        m.billTitle ?? '',
                        style: TextStyle(
                            fontSize: 15,
                            fontFamily: F.wx.first,
                            fontFamilyFallback: kWxSansFb,
                            fontWeight: FontWeight.w500,
                            color: _kPayText),
                      ),
                    ),
                  ] else
                    Expanded(
                      child: Text(
                        showMoneyType
                            ? (m.type == 12
                                ? '零钱提现发起'
                                : m.type == 13 ? '零钱提现已到账' : '收款到账通知')
                            : '',
                        style: TextStyle(
                            fontSize: 15,
                            fontFamily: kWxSans,
                            color: _kPayText),
                      ),
                    ),
                ],
              ),
            ),

            if (showLineTop)
              Container(
                  height: 0.5,
                  margin: const EdgeInsets.only(top: 16),
                  color: _kPayLine),

            // ===== tv_money_title =====
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Text(
                moneyTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15, fontFamily: kWxSans, color: _kPayText),
              ),
            ),

            // ===== 金额行（¥符号与数字顶部对齐）=====
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: 5),
                    child: Text('¥',
                        style: TextStyle(
                            fontSize: 28,
                            fontFamily: kWxSans,
                            color: _kPayText)),
                  ),
                  Text(
                    yuanText(m.money),
                    style: TextStyle(
                        fontSize: 38,
                        fontFamily: F.wx.first,
                        fontFamilyFallback: kWxSansFb,
                        fontWeight: FontWeight.w500,
                        color: _kPayText),
                  ),
                ],
              ),
            ),

            // ===== tv_bill_detail（仅 type 5） =====
            if (m.type == 5)
              Padding(
                padding: const EdgeInsets.only(top: 5, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('账单详情',
                        style: TextStyle(
                            fontSize: 13,
                            fontFamily: kWxSans,
                            color: _kPayTime)),
                    const SizedBox(width: 7),
                    SecureImage.asset(RImg.iconArrawRight,
                        width: 16, height: 16, fit: BoxFit.contain),
                  ],
                ),
              ),

            // ===== 数据区：标签列/值列均 wrap_content（对标 XML 两列均非权重，
            // 值列紧跟标签列 marginLeft 15；tv_arrive_title 自带 marginRight 10） =====
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        left: 15, top: 4, right: showArrive ? 10 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(showBank, '提现银行'),
                        _label(showTime1, '提现时间'),
                        _label(showArrive,
                            m.type == 12 ? '预计到账时间' : m.type == 13 ? '到账时间' : '汇总'),
                        _label(showRemark,
                            m.type == 4 ? '交易状态' : m.type == 14 ? '备注' : '收单机构'),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _value(showBank,
                            '${m.payBank ?? ''}(${m.payBankNum ?? ''})'),
                        _value(showTime1, _fullTime(m.transferTime)),
                        _value(
                            showArrive,
                            m.type == 14
                                ? '今日${m.backCount ?? ''}笔收款，共计¥${yuanText(m.backMoney)}'
                                : _fullTime(m.collectionTime)),
                        _value(
                            showRemark,
                            m.type == 4
                                ? '支付成功，对方已收款'
                                : m.type == 14
                                    ? '收款成功，已存入零钱。点击可查看详情'
                                    : (m.acquirer ?? '')),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ===== line + tv_info =====
            if (showBottom) ...[
              Container(
                  height: 0.5,
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  color: _kPayLine),
              _infoRow(
                m.type == 14
                    ? '收款小账单'
                    : m.type == 4 ? '查看账单详情' : '查看详情',
              ),
            ],

            // ===== view_merchant + rl_merchant =====
            if (showMerchantLine)
              Container(
                  height: 0.5,
                  margin: const EdgeInsets.symmetric(horizontal: 15),
                  color: _kPayLine),
            if (showMerchantRow) _merchantRow(),
          ],
        ),
      ),
    );
  }

  /// nc2$a：type 5 的「收单机构」行显隐（<= 2025-05-27 17:00:00 或时间为空时显示）
  bool _showAcquirer(WxPayMsg m) {
    if (m.type != 5) return false;
    final t = m.transferTime;
    return t == null || !t.isAfter(_kPayCutoff);
  }

  /// nc2：tv_money_title 的 payMethod 三分支文案
  String _payMethodText(WxPayMsg m) {
    switch (m.payMethod) {
      case 1:
        return '使用零钱通支付';
      case 2:
        return '使用${m.payBank ?? ''}储蓄卡(${m.payBankNum ?? ''})支付';
      default:
        return '使用零钱支付';
    }
  }

  Widget _imgPay(String? billHead) {
    if (billHead == null || billHead.isEmpty) {
      return SecureImage.asset(RImg.iconWechatPayDetailTop,
          width: 22, height: 22, fit: BoxFit.contain);
    }
    return ClipOval(
      child: avatarImage(billHead, width: 22, height: 22),
    );
  }

  Widget _label(bool show, String text) => show
      ? Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(text,
              style: TextStyle(
                  fontSize: 15, fontFamily: kWxSans, color: _kPayTime)),
        )
      : const SizedBox.shrink();

  Widget _value(bool show, String text) => show
      ? Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(text,
              style: TextStyle(
                  fontSize: 15, fontFamily: kWxSans, color: _kPayText)),
        )
      : const SizedBox.shrink();

  /// tv_info：14dip，height 41dip，padding L/R 15，右侧箭头
  Widget _infoRow(String text) {
    return SizedBox(
      height: 41,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          children: [
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 15, fontFamily: kWxSans, color: _kPayText)),
            ),
            SecureImage.asset(RImg.iconArrawRight,
                width: 16, height: 16, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  /// rl_merchant：「查看名片」+ 右侧「查看累计付款」（marginEnd 33）
  Widget _merchantRow() {
    return SizedBox(
      height: 41,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Row(
              children: [
                Text('查看名片',
                    style: TextStyle(
                        fontSize: 15, fontFamily: kWxSans, color: _kPayText)),
                const SizedBox(width: 7),
                SecureImage.asset(RImg.iconArrawRight,
                    width: 16, height: 16, fit: BoxFit.contain),
              ],
            ),
          ),
          Positioned(
            right: 33,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('查看累计付款',
                  style: TextStyle(
                      fontSize: 15, fontFamily: kWxSans, color: _kPayTime)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 卡片点击（nc2$a） ----------------
  void _onCardTap(BuildContext context, WxPayMsg m) {
    if (m.type == 4) {
      _openBillDetail(context, m);
    } else if (m.type == 5) {
      final hasGoods = (m.goodsName ?? '').isNotEmpty;
      final hasShop = (m.shopAccount ?? '').isNotEmpty;
      if (hasGoods && hasShop) {
        _openBillDetail(context, m);
      } else {
        Navigator.of(context).push(AppPageRoute(
            builder: (_) => const WxWechatPayCreatePage(payType: 5)));
      }
    }
    // 其余 type 原 APK 无任何跳转
  }

  void _openBillDetail(BuildContext context, WxPayMsg m) {
    final cents = int.tryParse(m.money) ?? 0;
    final payMethod = m.payMethod == 1
        ? '零钱通'
        : (m.payMethod == 2
            ? '${m.payBank ?? ''}储蓄卡(${m.payBankNum ?? ''})'
            : '零钱');
    Navigator.of(context).push(AppPageRoute(
      builder: (_) => WxBillDetailPage(
        type: m.type,
        changeType: 0,
        title: m.billTitle ?? '转账',
        moneyCents: cents,
        peerAvatar: m.billHead,
        payMethodText: payMethod,
        transferTime: m.transferTime ?? DateTime.now(),
        collectTime: m.collectionTime,
        remark: '二维码收款',
        goodsName: m.goodsName ?? '',
        shopName: m.shopAccount ?? '',
      ),
    ));
  }

  // ---------------- 卡片长按（WechatPayActivity$e） ----------------
  void _onCardLongPress(BuildContext context, WxPayMsg m) {
    // type 12 / 13 走「编辑 / 删除」底部菜单，其余直接确认删除
    if (m.type == 12 || m.type == 13) {
      showWxBottomMenu(
        context,
        items: const ['编辑', '删除'],
        onSelected: (i) {
          if (i == 0) {
            _gotoEdit(context, m);
          } else {
            _confirmDelete(context, m);
          }
        },
      );
      return;
    }
    _confirmDelete(context, m);
  }

  Future<void> _gotoEdit(BuildContext context, WxPayMsg m) async {
    final res = await Navigator.of(context).push<WxPayMsg>(
      AppPageRoute(builder: (_) => WxWechatPayWithdrawUpdatePage(msg: m)),
    );
    if (res != null) WxChatStore.instance.updatePayMessage(m, res);
  }

  void _confirmDelete(BuildContext context, WxPayMsg m) {
    showAppDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('确认删除该条消息吗？',
                  style: TextStyle(
                      fontSize: 13,
                      fontFamily: kWxSans,
                      color: dc(0xFF333333))),
              const SizedBox(height: 16),
              Divider(
                  height: 0.5, thickness: 0.5, color: dc(0xFFEEEEEE)),
              SizedBox(
                height: 42,
                child: Row(children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.pop(ctx),
                      child: Center(
                          child: Text('取消',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontFamily: kWxSans,
                                  color: dc(0xFF888888)))),
                    ),
                  ),
                  Container(width: 0.5, color: dc(0xFFEEEEEE)),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        WxChatStore.instance.deletePayMessage(m);
                        Navigator.pop(ctx);
                      },
                      child: Center(
                          child: Text('删除',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontFamily: kWxSans,
                                  color: dc(0xFF333333)))),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- 「选择操作」弹窗（dialog_wechat_pay_operations.xml） ----------------
  void _showOperations(BuildContext context) {
    showAppDialog(
      context: context,
      builder: (ctx) => _PayOperationsDialog(hostContext: context),
    );
  }

  Widget _bottomBar(
      {required double textSize,
      required double iconSize,
      required double height}) {
    return Container(
      height: height,
      color: dc(0xFFF7F7F7),
      child: Row(
        children: [
          Container(
            margin: const EdgeInsets.only(left: 12, top: 13, right: 12),
            child: SecureImage.asset(da(RImg.icInputPayTwo),
                width: iconSize, height: iconSize, fit: BoxFit.contain),
          ),
          Container(
              width: 0.6,
              height: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: dc(0xFFDDDEDF)),
          Expanded(
            child: Center(
              child: Text('我的账单',
                  style: TextStyle(
                      fontSize: textSize,
                      fontFamily: kWxSans,
                      color: dc(0xFF000000))),
            ),
          ),
          Container(
              width: 0.6,
              height: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: dc(0xFFDDDEDF)),
          Expanded(
            child: Center(
              child: Text('支付服务',
                  style: TextStyle(
                      fontSize: textSize,
                      fontFamily: kWxSans,
                      color: dc(0xFF000000))),
            ),
          ),
          Container(
              width: 0.6,
              height: double.infinity,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: dc(0xFFDDDEDF)),
          Expanded(
            child: Center(
              child: Text('摇优惠',
                  style: TextStyle(
                      fontSize: textSize,
                      fontFamily: kWxSans,
                      color: dc(0xFF000000))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _titleBar(BuildContext context,
      {required double titleSize,
      required double barHeight,
      required double searchSize}) {
    return Column(
      children: [
        StatusBarSpacer(color: dc(0xFFEFEFEF)),
        Container(
          height: barHeight,
          color: dc(0xFFEFEFEF),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Center(
                // 原 APK：tv_title getPaint().setFakeBoldText(true)
                child: Text('微信支付',
                    style: TextStyle(
                        fontSize: titleSize,
                        fontFamily: kWxSans,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF171717))),
              ),
              Positioned(
                left: 5,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    width: 30,
                    height: 35,
                    padding: const EdgeInsets.all(10),
                    alignment: Alignment.center,
                    child: SecureImage.asset(da(RImg.icBack),
                        width: 18, height: 18, fit: BoxFit.contain),
                  ),
                ),
              ),
              Positioned(
                right: 51,
                top: 0,
                bottom: 0,
                child: Center(
                  child: SecureImage.asset(da(RImg.iconSearch),
                      width: searchSize,
                      height: searchSize,
                      fit: BoxFit.contain),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // 原 App：setting 图标点击弹出「选择操作」5 项
                  onTap: () => _showOperations(context),
                  child: Container(
                    width: 50,
                    padding: const EdgeInsets.all(15),
                    alignment: Alignment.center,
                    child: SecureImage.asset(da(RImg.setting),
                        width: 20, height: 20, fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 「选择操作」弹窗（对标 dialog_wechat_pay_operations.xml + WechatPayActivity$g$a）
class _PayOperationsDialog extends StatelessWidget {
  final BuildContext hostContext;
  const _PayOperationsDialog({required this.hostContext});

  static const _ops = [
    ('新增提现发起', RImg.iconWechatDialog1),
    ('新增支付凭证', RImg.iconWechatDialog1),
    ('新增收款到账通知', RImg.iconWechatDialog1),
    ('新增时间', RImg.iconWechatDialog2),
    ('新增商家消费', RImg.iconWechatDialog2),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('选择操作',
                style: TextStyle(
                    fontSize: 11,
                    fontFamily: kWxSans,
                    color: dc(0xFFAAAAAA))),
            const SizedBox(height: 26),
            for (final op in _ops)
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _onTap(op.$1);
                },
                child: SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 20),
                      SecureImage.asset(op.$2, width: 30, height: 30),
                      const SizedBox(width: 16),
                      Text(op.$1,
                          style: TextStyle(
                              fontSize: 11,
                              fontFamily: kWxSans,
                              color: dc(0xFF000000))),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// WechatPayActivity$g$a：which 1/2/3 → payType 12/4/14；4 → 时间条；5 → 商家消费二级菜单
  void _onTap(String label) async {
    final store = WxChatStore.instance;
    switch (label) {
      case '新增提现发起':
      case '新增支付凭证':
      case '新增收款到账通知':
        final payType = label == '新增提现发起'
            ? 12
            : label == '新增支付凭证'
                ? 4
                : 14;
        final msg = await Navigator.of(hostContext).push<WxPayMsg>(
          AppPageRoute(builder: (_) => WxWechatPayCreatePage(payType: payType)),
        );
        if (msg != null) store.addPayMessage(msg);
        return;

      case '新增时间':
        // 原 App：TimeSelectDialog，标题「发送时间」，落库为时间条（type 11）
        showWxTimeSelect(
          hostContext,
          title: '发送时间',
          onSelected: (t) => store.addPayMessage(WxPayMsg(type: 11, transferTime: t)),
        );
        return;

      case '新增商家消费':
        // 原 App：BottomMenuDialog ["带详情页","不带详情页"]
        showWxBottomMenu(
          hostContext,
          items: const ['带详情页', '不带详情页'],
          onSelected: (i) async {
            final WxPayMsg? msg;
            if (i == 0) {
              // 带详情页 → BillCreateActivity（jumpType = 商家消费）
              msg = await Navigator.of(hostContext).push<WxPayMsg>(
                AppPageRoute(builder: (_) => const WxBillCreatePage()),
              );
            } else {
              // 不带详情页 → WechatPayCreateActivity，payType = 5
              msg = await Navigator.of(hostContext).push<WxPayMsg>(
                AppPageRoute(builder: (_) => const WxWechatPayCreatePage(payType: 5)),
              );
            }
            if (msg != null) store.addPayMessage(msg);
          },
        );
        return;
    }
  }
}
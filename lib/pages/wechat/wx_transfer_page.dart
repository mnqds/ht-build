import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxTimeSelect;

/// 微信转账详情 —— 对标 wei_act_trans_money_detail.xml + TransMoneyDetailActivity
/// 状态机（setDetailData）：
///  - 我发的转账（duration=1，selfSent=true）被对方领取（readState=1）：
///    「{对方}已收款」+ 图标 detail_3 + 右上···显示 + 无零钱余额/零钱通区块
///  - 我发的转账待对方领取（readState=0）：「待对方收款」+ detail_4，无操作按钮
///  - 对方发的转账（selfSent=false）我已领取：「你已收款，资金已存入零钱」+
///    detail_3 + 零钱余额行 + 零钱通区块（ll_title + 上下两条线）
///  - 对方发的转账待我领取：「待你收款」+ detail_4 + 底部收款按钮/退还
class WxTransferDetailPage extends StatefulWidget {
  final String amount;
  final String fromName;

  /// 进入时是否已是「已收款」状态（只读查看，不再显示收款按钮）
  final bool initCollected;

  /// true=我发起的转账（收款方是对方）
  final bool selfSent;

  /// 转账说明（msgContent，非空时时间区顶部显示一行）
  final String? note;

  const WxTransferDetailPage({
    super.key,
    required this.amount,
    required this.fromName,
    this.initCollected = false,
    this.selfSent = false,
    this.note,
  });

  @override
  State<WxTransferDetailPage> createState() => _WxTransferDetailPageState();
}

class _WxTransferDetailPageState extends State<WxTransferDetailPage> {
  late bool _collected;
  late String _transTime;
  String? _collectTime;

  @override
  void initState() {
    super.initState();
    _collected = widget.initCollected;
    _transTime = _now();
    if (_collected) _collectTime = _now();
  }

  String _now() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    // 对标 TransMoneyDetailActivity：SimpleDateFormat("yyyy年MM月dd日 HH:mm:ss")
    return '${n.year}年${two(n.month)}月${two(n.day)}日'
        ' ${two(n.hour)}:${two(n.minute)}:${two(n.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final selfCollected = widget.selfSent && _collected;
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard, // we_chat_list_bg
        body: Column(
          children: [
            // 标题栏 50dp：返回 ic_back 30x35 marginLeft5 padding10 +
            // 右上··· icon_more 50x50 padding15（仅「对方已收款」显示，iv_right）
            Column(
              children: [
                StatusBarSpacer(color: dcCard),
                SizedBox(
                  height: 50,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.maybePop(context),
                          child: Container(
                            width: 30,
                            height: 35,
                            margin: const EdgeInsets.only(left: 5),
                            padding: const EdgeInsets.all(10),
                            child: Image.asset(da(RImg.icBack),
                                fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      if (selfCollected)
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {},
                            child: Container(
                              width: 50,
                              height: 50,
                              padding: const EdgeInsets.all(15),
                              child: Image.asset(da(RImg.iconMore),
                                  fit: BoxFit.contain),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            // img_title：待收款 detail_4 / 已收款 detail_3，49x49 marginTop40 居中
            const SizedBox(height: 40),
            Image.asset(
                _collected
                    ? RImg.iconWechatTransMoneyDetail3
                    : RImg.iconWechatTransMoneyDetail4,
                width: 49, height: 49, fit: BoxFit.contain),
            // tv_hint 15sp 黑 marginTop36 居中
            const SizedBox(height: 36),
            Text(_hintText(),
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
            // ll_money marginTop15：icon_money_symbol 25x48 + 45sp bold 黑
            // （原 F1 Typeface=WeChatSansStd-Medium）
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Image.asset(da(RImg.iconMoneySymbol),
                    width: 25, height: 48, fit: BoxFit.contain),
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(widget.amount,
                      style: TextStyle(
                          fontSize: 45,
                          height: 1.05,
                          fontWeight: FontWeight.bold,
                          color: dc(0xFF000000),
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: ['SourceHanSans'])),
                ),
              ],
            ),
            // ll_changeMoney「零钱余额」13sp #576B95 marginTop13（仅「你已收款」）
            if (!widget.selfSent && _collected)
              Padding(
                padding: EdgeInsets.only(top: 13),
                child: Text('零钱余额',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF576B95),
                        fontFamily: 'SourceHanSans')),
              ),
            // view_line 1px #E8E8E8 marginH30（goneMarginTop40）
            Container(
              margin: const EdgeInsets.only(left: 30, right: 30, top: 40),
              height: 1,
              color: dc(0xFFE8E8E8),
            ),
            // ll_time marginH30 marginTop16：转账说明/转账时间/收款时间 13sp
            Padding(
              padding: const EdgeInsets.only(left: 30, right: 30, top: 16),
              child: Column(
                children: [
                  if (widget.note != null && widget.note!.isNotEmpty) ...[
                    _timeRow('转账说明', widget.note!,
                        clickable: false, bottomMargin: 9),
                    _timeRow('转账时间', _transTime),
                  ] else
                    _timeRow('转账时间', _transTime, onTap: () => _editTime(false)),
                  if (_collectTime != null)
                    _timeRow('收款时间', _collectTime!,
                        onTap: () => _editTime(true), topMargin: 9),
                ],
              ),
            ),
            // view_line_one + ll_title + view_line_two：零钱通区块
            // （仅「你已收款」显示，r1/Q1/R1）
            if (!widget.selfSent && _collected) ...[
              Container(
                margin: const EdgeInsets.only(left: 25, right: 25, top: 16),
                height: 0.5,
                color: dc(0xFFE8E8E8),
              ),
              SizedBox(
                height: 72,
                child: Row(
                  children: [
                    const SizedBox(width: 25),
                    Image.asset(RImg.iconWechatTransMoneyDetail1,
                        width: 44, height: 44, fit: BoxFit.contain),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 30,
                            child: Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text('零钱通 七日年化1.56%',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: dc(0xFF838383),
                                      fontFamily: 'SourceHanSans')),
                            ),
                          ),
                          SizedBox(
                            height: 34,
                            child: Text('转入零钱通 省心赚收益',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: dc(0xFF181818),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 54,
                      height: 29,
                      margin: const EdgeInsets.only(right: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF07C160),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text('转入',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 25),
                height: 0.5,
                color: dc(0xFFE8E8E8),
              ),
            ],
            const Spacer(),
            // ll_return：仅「待你收款」显示。收款 166x43 #07C160 圆角5 + 提示行
            if (!widget.selfSent && !_collected)
              Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      // 对标 TransMoneyDetailActivity setResult(transType) 后 finish，
                      // 由聊天页写入已收款消息并更新零钱（updateWallet postType13）
                      Navigator.of(context).pop(true);
                    },
                    child: Container(
                      width: 166,
                      height: 43,
                      margin: const EdgeInsets.only(bottom: 18),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF07C160),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text('收款',
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                  // 1天内未确认提示 13sp #878787 +「退还」13sp #576B95
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('1天内未确认，将退还给对方。',
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFF878787),
                              fontFamily: 'SourceHanSans')),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context).pop(false),
                        child: Text('退还',
                            style: TextStyle(
                                fontSize: 13,
                                color: dc(0xFF576B95),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                ],
              ),
            // tv_bill_detail "账单详情" 13sp #576B95 marginBottom24 居中
            Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Text('账单详情',
                  style: TextStyle(
                      fontSize: 13,
                      color: dc(0xFF576B95),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  /// tv_hint 文案（setDetailData 状态分支）
  String _hintText() {
    if (_collected) {
      // 我发的转账：E1 = 对方昵称 + "已收款"（T 显示右上···）
      // 对方发的转账：E1 = "你已收款，资金已存入零钱"
      return widget.selfSent
          ? '${widget.fromName}已收款'
          : '你已收款，资金已存入零钱';
    }
    // 待收款：E1 = z ? "待对方收款" : "待你收款"
    return widget.selfSent ? '待对方收款' : '待你收款';
  }

  /// 转账/收款时间行点击修改（原 n1/q1 → TimeSelectDialog「发送时间」）
  void _editTime(bool collect) {
    showWxTimeSelect(context, title: '发送时间', onSelected: (t) {
      final n = t;
      String two(int v) => v.toString().padLeft(2, '0');
      final s = '${n.year}年${two(n.month)}月${two(n.day)}日'
          ' ${two(n.hour)}:${two(n.minute)}:${two(n.second)}';
      setState(() {
        if (collect) {
          _collectTime = s;
        } else {
          _transTime = s;
        }
      });
    });
  }

  Widget _timeRow(String label, String value,
      {bool clickable = true,
      VoidCallback? onTap,
      double topMargin = 0,
      double bottomMargin = 0}) {
    final row = Row(
      children: [
        Expanded(
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  color: dc(0xFF878787),
                  fontFamily: 'SourceHanSans')),
        ),
        Text(value,
            style: TextStyle(
                fontSize: 13,
                color: dc(0xFF18191A),
                fontFamily: 'SourceHanSans')),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(top: topMargin, bottom: bottomMargin),
      child: clickable && onTap != null
          ? GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row)
          : row,
    );
  }
}

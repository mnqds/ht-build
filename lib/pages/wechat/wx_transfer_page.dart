import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxTimeSelect;
import '../../res/secure_assets.dart';

/// 微信转账详情（按原版星图 APK 实测重排）
/// - 自己发出待收款：蓝色时钟 wait + 「待{对方}收款」+ 提示行 + 转账时间
/// - 已收款：绿色对勾 success + 「{对方}已收款」/「已收款」+ 对方已确认收款。+ 转账/收款时间
/// - 已过期：红色! timeout + 「{对方}过期未收款，已退还」+ 已退款到零钱 详情 + 转账/退款时间
/// - 已退还：黄色返回箭头 refund + 「{对方}已退还」/「已退还」+ 转账/退还时间
class WxTransferDetailPage extends StatefulWidget {
  final String amount;
  final String fromName;

  /// 进入时是否已是「已收款」状态（只读查看，不再显示收款按钮）
  final bool initCollected;

  /// true=我发起的转账（收款方是对方）
  final bool selfSent;

  /// 进入时消息的转账状态（用于区分 已退还/已过期）
  final TransferState? state;

  /// 转账时间（来自消息 transTime，缺省取当前时间）
  final DateTime? transTime;

  /// 转账说明（msgContent，非空时时间区顶部显示一行）
  final String? note;

  const WxTransferDetailPage({
    super.key,
    required this.amount,
    required this.fromName,
    this.initCollected = false,
    this.selfSent = false,
    this.state,
    this.transTime,
    this.note,
  });

  @override
  State<WxTransferDetailPage> createState() => _WxTransferDetailPageState();
}

class _WxTransferDetailPageState extends State<WxTransferDetailPage> {
  late bool _collected;
  late TransferState _state;
  late String _transTime;
  String? _collectTime;

  @override
  void initState() {
    super.initState();
    _collected = widget.initCollected;
    _state = widget.state ??
        (_collected ? TransferState.collected : TransferState.uncollected);
    if (_state == TransferState.collected) _collected = true;
    _transTime = _fmt(widget.transTime ?? DateTime.now());
    if (_collected) _collectTime = _now();
  }

  String _now() => _fmt(DateTime.now());

  String _fmt(DateTime n) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}年${two(n.month)}月${two(n.day)}日'
        ' ${two(n.hour)}:${two(n.minute)}:${two(n.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final pending = _state == TransferState.uncollected;
    final expired = _state == TransferState.expired;
    final returned = _state == TransferState.returned;
    final collected = _state == TransferState.collected;

    // 状态图标（原版素材 46.7dp 居中，顶部 94.3dp）
    final String statusIcon = collected
        ? RImg.wxStatusSuccess
        : expired
            ? RImg.wxStatusTimeout
            : returned
                ? RImg.wxStatusRefund
                : RImg.wxStatusWait;

    // 标题
    final String title;
    if (collected) {
      title = widget.selfSent ? '${widget.fromName}已收款' : '已收款';
    } else if (expired) {
      title = widget.selfSent ? '${widget.fromName}过期未收款，已退还' : '转账已过期';
    } else if (returned) {
      title = widget.selfSent ? '${widget.fromName}已退还' : '已退还';
    } else {
      title = widget.selfSent ? '待${widget.fromName}收款' : '待你收款';
    }

    // 提示行（灰色文案 + 可选蓝色可点文字）
    final String hintText;
    String? hintLink;
    if (pending) {
      if (widget.selfSent) {
        hintText = '1天内对方未收款，将退还给你。';
        hintLink = '提醒对方收款';
      } else {
        hintText = '1天内未确认，将退还给对方。';
        hintLink = '退还';
      }
    } else if (collected) {
      hintText = widget.selfSent ? '对方已确认收款。' : '你已收款，资金已存入零钱';
    } else if (expired) {
      hintText = widget.selfSent ? '已退款到零钱' : '未在1天内收款，已退还给对方';
      hintLink = widget.selfSent ? '详情' : null;
    } else {
      hintText = widget.selfSent ? '已退还到零钱' : '已退还给对方';
    }

    final timeRows = <(String, String)>[
      ('转账时间', _transTime),
      if (collected) ('收款时间', _collectTime ?? _now()),
      if (expired) ('退款时间', _collectTime ?? _now()),
      if (returned) ('退还时间', _collectTime ?? _now()),
    ];

    final double sideMargin = pending ? 23 : 29.5;

    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            // 顶部栏：返回 + ···（原版所有状态均显示右上···）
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
                            child: SecureImage.asset(RImg.wxNavBack,
                                fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {},
                          child: Container(
                            width: 50,
                            height: 50,
                            padding: const EdgeInsets.all(15),
                            child: SecureImage.asset(RImg.wxNavMore,
                                fit: BoxFit.contain),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // 状态图标：原版顶部 94.3dp → 50 顶栏后 20.3dp
            const SizedBox(height: 20.3),
            SecureImage.asset(statusIcon, width: 46.7, height: 46.7),
            const SizedBox(height: 35),
            // 标题 17sp w600 #1F1F1F
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F1F1F),
                      fontFamily: 'SourceHanSans')),
            ),
            const SizedBox(height: 24),
            // 金额：¥ 26sp + 数字 40sp，粗体（原版金额字形高约 27.7dp）
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('¥',
                    style: TextStyle(
                        fontSize: 26,
                        height: 1.0,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF181818),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: const ['SourceHanSans'])),
                const SizedBox(width: 2),
                Text(widget.amount,
                    style: TextStyle(
                        fontSize: 40,
                        height: 1.0,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF181818),
                        fontFamily: 'WeChatSans',
                        fontFamilyFallback: const ['SourceHanSans'])),
              ],
            ),
            const SizedBox(height: 27),
            // 提示行
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(hintText,
                      style: TextStyle(
                          fontSize: pending ? 15 : 14,
                          color: dc(0xFF878787),
                          fontFamily: 'SourceHanSans')),
                  if (hintLink != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (pending && !widget.selfSent) {
                          Navigator.of(context).pop(false);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(left: 7),
                        child: Text(hintLink,
                            style: TextStyle(
                                fontSize: pending ? 15 : 14,
                                fontWeight: FontWeight.w500,
                                color: dc(0xFF576B95),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                ],
              ),
            ),
            if (pending && !widget.selfSent) ...[
              const SizedBox(height: 28),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.of(context).pop(true);
                },
                child: Container(
                  width: 166,
                  height: 43,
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
            ],
            // 分隔线
            Container(
              margin: EdgeInsets.only(top: 21, left: sideMargin, right: sideMargin),
              height: 1,
              color: dc(0xFFEBEBEB),
            ),
            // 时间行
            Padding(
              padding: EdgeInsets.only(
                  left: sideMargin, right: sideMargin, top: 15),
              child: Column(
                children: [
                  for (var i = 0; i < timeRows.length; i++)
                    Padding(
                      padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                      child: Row(
                        children: [
                          Text(timeRows[i].$1,
                              style: TextStyle(
                                  fontSize: 14,
                                  height: 1.25,
                                  color: pending && widget.selfSent
                                      ? dc(0xFF575757)
                                      : dc(0xFF878787),
                                  fontFamily: 'SourceHanSans')),
                          const Spacer(),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _editTime(i),
                            child: Text(timeRows[i].$2,
                                style: TextStyle(
                                    fontSize: 14,
                                    height: 1.25,
                                    fontWeight: pending && widget.selfSent
                                        ? FontWeight.normal
                                        : FontWeight.w600,
                                    color: pending && widget.selfSent
                                        ? dc(0xFF575757)
                                        : dc(0xFF242424),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const Spacer(),
            // 底部「账单详情」14sp #576B95
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.only(bottom: 38),
                child: Text('账单详情',
                    style: TextStyle(
                        fontSize: 14,
                        color: dc(0xFF576B95),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editTime(int row) {
    showWxTimeSelect(context, title: row == 0 ? '转账时间' : '收款时间',
        onSelected: (t) {
      setState(() {
        if (row == 0) {
          _transTime = _fmt(t);
        } else {
          _collectTime = _fmt(t);
        }
      });
    });
  }
}

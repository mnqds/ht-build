import 'package:flutter/material.dart';

import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_balance_withdraw_page.dart';
import 'zfb_bill_create_page.dart';
import 'zfb_merchant_balance_bill_detail_page.dart';
import 'zfb_merchant_balance_bills_page.dart';
import 'zfb_merchant_bank_page.dart';
import 'zfb_merchant_transfer_page.dart';
import 'zfb_merchant_xiaohebao_page.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 我的余额（原版 星图自媒体 · 商家版余额，ali-balance 资源）
/// 实测：顶部蓝色渐变 + 余额卡（保障条/金额/提现充值）+ 五入口卡 + 余额变动明细
class ZfbMerchantBalancePage extends StatefulWidget {
  const ZfbMerchantBalancePage({super.key});

  @override
  State<ZfbMerchantBalancePage> createState() => _ZfbMerchantBalancePageState();
}

class _ZfbMerchantBalancePageState extends State<ZfbMerchantBalancePage> {
  static const Color _blue = Color(0xFF1677FF);
  static const Color _text = Color(0xFF222222);
  static const Color _hint = Color(0xFF999999);
  static const Color _orange = Color(0xFFFE6010);
  static const String _font = 'SourceHanSans';
  static const String _num = 'WeChatSans';

  bool _visible = true;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ListenableBuilder(
        listenable:
            Listenable.merge([ZfbThemeStore.instance, ZfbBillStore.instance]),
        builder: (_, __) => ZfbScale(
          child: Scaffold(
            backgroundColor: const Color(0xFFEFF3F5),
            body: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF1476FB),
                          Color(0xFF8FC4F8),
                          Color(0xFFEFF3F5)
                        ],
                        stops: [0.0, 0.28, 0.52],
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    SizedBox(height: MediaQuery.paddingOf(context).top),
                    _header(context),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          children: [
                            _balanceCard(),
                            const SizedBox(height: 8.3),
                            _quickCard(),
                            const SizedBox(height: 8.3),
                            _detailCard(),
                            const SizedBox(height: 19),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => showAppToast(context, '开发中'),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 6),
                                child: Text('我的客服',
                                    style: TextStyle(
                                        fontSize: 14.3,
                                        height: 1.37,
                                        fontWeight: FontWeight.w500,
                                        color: _blue,
                                        fontFamily: _font)),
                              ),
                            ),
                            const SizedBox(height: 23.3),
                            const Center(
                              child: Text('余额升级服务由支付宝和网商银行提供',
                                  style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.05,
                                      color: _hint,
                                      fontFamily: _font)),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 41.3,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 39.3,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 18, top: 10.4),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: Size(10.7, 20.3),
                    painter: _Chevron(color: Colors.white, left: true),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 39.3,
            top: 0,
            bottom: 0,
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, 1.7),
                child: const Text('余额',
                    style: TextStyle(
                        fontSize: 19,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        fontFamily: _font)),
              ),
            ),
          ),
          const Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Center(
              child: Icon(Icons.more_horiz, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _balanceCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12.7, 17, 12.7, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          Container(
            height: 30.3,
            color: const Color(0xFFE2EFFE),
            child: Transform.translate(
              offset: const Offset(0, 1.2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SecureImage.asset(RImg.mbAnquan, width: 15, height: 16),
                  const SizedBox(width: 4),
                  const Text('资金安全有保障',
                      style: TextStyle(
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: _blue,
                          fontFamily: _font)),
                  const SizedBox(width: 3),
                  SecureImage.asset(RImg.mbArrowBlue, width: 5, height: 9),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('可用余额(元)',
                  style: TextStyle(
                      fontSize: 14.5,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: _text,
                      fontFamily: _font)),
              const SizedBox(width: 2.3),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _visible = !_visible),
                child: const SizedBox(
                  width: 24.3,
                  height: 22,
                  child: Center(
                    child: Image(
                      image: SecureAssetImage(RImg.mbEye),
                      width: 24.3,
                      height: 18.7,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 64.7,
            child: Center(
              child: Transform.translate(
                offset: const Offset(2, 7.3),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZfbMoneyEdit(context,
                      title: '设置余额',
                      hint: '请输入余额金额',
                      onSure: (fen) =>
                          ZfbThemeStore.instance.setBlackFinance(balance: fen)),
                  child: Text(
                      _visible
                          ? ZfbThemeStore.fmtMoney(
                              ZfbThemeStore.instance.blackBalance)
                          : '****',
                      style: const TextStyle(
                          fontSize: 38,
                          height: 1.15,
                          letterSpacing: -0.55,
                          fontWeight: FontWeight.w500,
                          color: _text,
                          fontFamily: _num)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 52.3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.3),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.push(
                        context,
                        ZfbSlideRoute(
                            builder: (_) => const ZfbBalanceWithdrawPage())),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                            color: const Color(0xFFE3E6EA), width: 0.8),
                      ),
                      child: const Text('提现',
                          style: TextStyle(
                              fontSize: 19,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: _text,
                              fontFamily: _font)),
                    ),
                  ),
                ),
                const SizedBox(width: 13.3),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.push(
                        context,
                        ZfbSlideRoute(
                            builder: (_) =>
                                const ZfbBillCreatePage(isBalance: true))),
                    child: Container(
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1398FB), Color(0xFF1677FB)],
                        ),
                      ),
                      child: const Text('充值',
                          style: TextStyle(
                              fontSize: 19,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              fontFamily: _font)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19.7),
        ],
      ),
    );
  }

  Widget _quickCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.only(top: 18, bottom: 25.7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Row(
            children: [
              _quickItem(RImg.mbZhuanzhang, '转账',
                  onTap: () => Navigator.push(
                      context,
                      ZfbSlideRoute(
                          builder: (_) => const ZfbMerchantTransferPage()))),
              _quickItem(RImg.mbYinhangka, '银行卡',
                  badge: true,
                  onTap: () => Navigator.push(
                      context,
                      ZfbSlideRoute(
                          builder: (_) => const ZfbMerchantBankPage()))),
              _quickItem(RImg.mbQinqingka, '亲情卡'),
              _quickItem(RImg.mbXiaohebao, '小荷包',
                  onTap: () => Navigator.push(
                      context,
                      ZfbSlideRoute(
                          builder: (_) => const ZfbMerchantXiaohebaoPage()))),
              _quickItem(RImg.mbMianfei, '免费额度'),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 13,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Container(
                  width: 23.3,
                  height: 2.7,
                  color: const Color(0xFFE3E3E3),
                  alignment: Alignment.centerLeft,
                  child: Container(width: 11.7, color: const Color(0xFF8E8E8E)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickItem(String icon, String label,
      {bool badge = false, VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap ?? () => showAppToast(context, '开发中'),
        child: SizedBox(
          height: 50.3,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Column(
                  children: [
                    SecureImage.asset(icon,
                        width: 26, height: 26, fit: BoxFit.contain),
                    const SizedBox(height: 8),
                    Text(label,
                        style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: _text,
                            fontFamily: _font)),
                  ],
                ),
              ),
              if (badge)
                Positioned(
                  top: -6.7,
                  left: 36.7,
                  child: Container(
                    width: 34.7,
                    height: 13.7,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF573D),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Text('可省钱',
                        style: TextStyle(
                            fontSize: 9,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontFamily: _font)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailCard() {
    final entries = ZfbBillStore.instance.bills
        .asMap()
        .entries
        .where((e) => e.value.isBalance)
        .toList();
    final bills = entries.map((e) => e.value).toList();
    // 原 backMoney 重算：前 3 条显示该笔交易前余额，第 4 条起固定 "0.00"
    var temp = ZfbThemeStore.instance.blackBalance;
    final backs = <String>[];
    for (var i = 0; i < bills.length; i++) {
      if (i < 3) {
        backs.add(ZfbThemeStore.fmtMoney(temp).replaceAll(',', ''));
        final b = bills[i];
        temp += b.changeType == 1 ? -b.money : b.money;
      } else {
        backs.add('0.00');
      }
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.fromLTRB(12.7, 12.7, 12.7, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('余额变动明细',
                  style: TextStyle(
                      fontSize: 14.4,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: _text,
                      fontFamily: _font)),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.push(
                    context,
                    ZfbSlideRoute(
                        builder: (_) => const ZfbMerchantBalanceBillsPage())),
                child: Row(
                  children: const [
                    Text('全部',
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            color: _hint,
                            fontFamily: _font)),
                    SizedBox(width: 4),
                    CustomPaint(
                      size: Size(5, 9),
                      painter: _Chevron(color: Color(0xFFCCCCCC)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (bills.isEmpty)
            ..._demoRows()
          else
            ...List.generate(bills.length, (i) {
              final b = bills[i];
              final income = b.changeType == 1;
              return Column(
                children: [
                  _detailRow(
                    title: ZfbBillStore.balanceTitle(b),
                    time: ZfbBillStore.fmtFull(b.transferTime),
                    amount:
                        '${income ? '+' : '-'}${ZfbThemeStore.fmtMoney(b.money)}',
                    balanceText: '余额 ${backs[i]}元',
                    income: income,
                    head: b.head,
                    onTap: () => _openDetail(
                      context,
                      billIndex: entries[i].key,
                      title: ZfbBillStore.balanceTitle(b),
                      amount:
                          '${income ? '+' : '-'}${ZfbThemeStore.fmtMoney(b.money)}',
                      income: income,
                      time: ZfbBillStore.fmtFull(b.transferTime),
                      balance: backs[i],
                    ),
                  ),
                  if (i != bills.length - 1)
                    Container(height: 0.67, color: const Color(0xFFF0F0F0)),
                ],
              );
            }),
        ],
      ),
    );
  }

  /// 无真实账单时的原版示例数据（与原版截图一致）
  List<Widget> _demoRows() {
    const rows = [
      ('发红包-退款', '2026-12-12 13:18:37', '+158.00', '余额 1234555.89元', true, ''),
      (
        '转账收款-TestBZ',
        '2026-12-11 13:24:52',
        '+88.00',
        '余额 1234397.89元',
        true,
        RImg.rrAvatarFriend
      ),
      ('发红包', '2026-12-11 13:18:37', '-158.00', '余额 1234309.89元', false, ''),
    ];
    return [
      for (var i = 0; i < rows.length; i++)
        Column(
          children: [
            _detailRow(
              title: rows[i].$1,
              time: rows[i].$2,
              amount: rows[i].$3,
              balanceText: rows[i].$4,
              income: rows[i].$5,
              head: rows[i].$6,
              onTap: () => _openDetail(
                context,
                title: rows[i].$1,
                amount: rows[i].$3,
                income: rows[i].$5,
                time: rows[i].$2,
                balance: rows[i].$4.replaceAll('余额 ', '').replaceAll('元', ''),
              ),
            ),
            if (i != rows.length - 1)
              Container(height: 0.67, color: const Color(0xFFF0F0F0)),
          ],
        ),
    ];
  }

  Widget _detailRow({
    required String title,
    required String time,
    required String amount,
    required String balanceText,
    required bool income,
    required String head,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 69,
        child: Row(
          children: [
            head.isEmpty
                ? const SizedBox(
                    width: 30,
                    height: 30,
                    child: Center(child: ZfbYuanCircle(diameter: 26)),
                  )
                : ClipOval(
                    child: avatarImage(head, width: 30, height: 30),
                  ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          color: _text,
                          fontFamily: _font)),
                  const SizedBox(height: 5),
                  Text(time,
                      style: const TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          color: _hint,
                          fontFamily: _font)),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amount,
                    style: TextStyle(
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: income ? _orange : _text,
                        fontFamily: _num)),
                const SizedBox(height: 5),
                Text(balanceText,
                    style: const TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: _hint,
                        fontFamily: _font)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(
    BuildContext context, {
    int? billIndex,
    required String title,
    required String amount,
    required bool income,
    required String time,
    required String balance,
  }) {
    Navigator.push(
      context,
      ZfbSlideRoute(
        builder: (_) => ZfbMerchantBalanceBillDetailPage(
          billIndex: billIndex,
          title: title,
          amount: amount,
          income: income,
          time: time,
          account: title,
          txn: '${time.replaceAll(RegExp(r'[^0-9]'), '')}20004001135999',
          balance: balance,
        ),
      ),
    );
  }
}

class _Chevron extends CustomPainter {
  final Color color;
  final bool left;
  const _Chevron({required this.color, this.left = false});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (left) {
      path.moveTo(size.width * 0.72, 0);
      path.lineTo(size.width * 0.18, size.height / 2);
      path.lineTo(size.width * 0.72, size.height);
    } else {
      path.moveTo(size.width * 0.18, 0);
      path.lineTo(size.width * 0.72, size.height / 2);
      path.lineTo(size.width * 0.18, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Chevron oldDelegate) =>
      oldDelegate.color != color || oldDelegate.left != left;
}

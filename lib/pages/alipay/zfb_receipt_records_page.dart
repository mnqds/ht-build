import 'package:flutter/material.dart';

import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 收款记录（原版 星图自媒体 · 商家收款记录，ali-receipt-records 资源）
/// 实测：浅灰底 + 标题栏 + 开通助手横幅 + 全部/收钱码/经营码/自定义查询
/// 日期分组卡：今日空态、12月11日 1笔 ¥88.00、9月4日 2笔 ¥9088.88
class ZfbReceiptRecordsPage extends StatefulWidget {
  const ZfbReceiptRecordsPage({super.key});

  @override
  State<ZfbReceiptRecordsPage> createState() => _ZfbReceiptRecordsPageState();
}

class _ZfbReceiptRecordsPageState extends State<ZfbReceiptRecordsPage> {
  static const Color _blue = Color(0xFF1677FF);
  static const Color _text = Color(0xFF222222);
  static const Color _hint = Color(0xFF999999);
  static const String _font = 'SourceHanSans';
  static const String _num = 'WeChatSans';

  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F5F5),
          body: Column(
            children: [
              SizedBox(height: MediaQuery.paddingOf(context).top),
              _header(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _banner(),
                      const SizedBox(height: 12),
                      _tabs(),
                      const SizedBox(height: 30),
                      _dateLabel('今日 12月13日', chip: true),
                      const SizedBox(height: 12),
                      _emptyCard(),
                      const SizedBox(height: 34.7),
                      _dateLabel('12月11日'),
                      const SizedBox(height: 12),
                      _dayCard(
                        count: '1',
                        total: '88.00',
                        actual: '88.00',
                        points: '5积分待领取，可兑提现额度',
                        items: const [
                          _Tx('**)', '13:24:52', '+88.00', RImg.rrAvatarFriend),
                        ],
                      ),
                      const SizedBox(height: 35),
                      _dateLabel('9月4日'),
                      const SizedBox(height: 12),
                      _dayCard(
                        count: '2',
                        total: '9088.88',
                        actual: '9088.88',
                        points: '10积分待领取，可兑提现额度',
                        items: const [
                          _Tx('**楠', '22:49:41', '+200.00', RImg.rrAvatarNan),
                          _Tx('**华', '22:41:18', '+8888.88',
                              RImg.rrAvatarFriend),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── 头部 ─────────────────────────
  Widget _header(BuildContext context) {
    return SizedBox(
      height: 41.3,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 88,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 18, top: 10.4),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: Size(10.7, 20.3),
                    painter: _Chevron(left: true, color: Color(0xFF222222)),
                  ),
                ),
              ),
            ),
          ),
          const Center(
            child: Text('收款记录',
                style: TextStyle(
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: _text,
                    fontFamily: _font)),
          ),
          const Positioned(
            right: 25.3,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('全部账单',
                  style: TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      color: Color(0xFF666666),
                      fontFamily: _font)),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── 开通助手横幅 ─────────────────────────
  Widget _banner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6.7, 12, 0),
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFECF5FD),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text('开启收款助手，打开支付宝首页就能看账',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: _text,
                    fontFamily: _font)),
          ),
          const SizedBox(width: 8),
          const Text('一键开通',
              style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: _blue,
                  fontFamily: _font)),
        ],
      ),
    );
  }

  // ───────────────────────── 筛选 tabs ─────────────────────────
  Widget _tabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.7),
      child: SizedBox(
        height: 29,
        child: Row(
          children: [
            _tabPill('全部', 0),
            _tabPill('收钱码', 1),
            _tabPill('经营码', 2),
            const Spacer(),
            Container(
              height: 29,
              padding: const EdgeInsets.symmetric(horizontal: 9.7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                  Text('自定义查询',
                      style: TextStyle(
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF333333),
                          fontFamily: _font)),
                  SizedBox(width: 6),
                  CustomPaint(
                    size: Size(5, 8),
                    painter: _Chevron(color: Color(0xFFCCCCCC)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabPill(String label, int index) {
    final selected = _tab == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tab = index),
      child: Container(
        height: 29,
        margin: const EdgeInsets.only(right: 3),
        padding: const EdgeInsets.symmetric(horizontal: 9.7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: selected ? _blue : const Color(0xFF333333),
                fontFamily: _font)),
      ),
    );
  }

  // ───────────────────────── 日期行 ─────────────────────────
  Widget _dateLabel(String text, {bool chip = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.7),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12.6),
            child: Text(text,
                style: const TextStyle(
                    fontSize: 15.5,
                    height: 1.05,
                    color: _hint,
                    fontFamily: _font)),
          ),
          const Spacer(),
          if (chip)
            Container(
              height: 22,
              padding: const EdgeInsets.only(left: 8, right: 2.7),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF6FE),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  SecureImage.asset(RImg.rrChipCoin, width: 13, height: 13),
                  const SizedBox(width: 4),
                  const Text('收钱攒积分',
                      style: TextStyle(
                          fontSize: 14.4,
                          height: 1.07,
                          color: Color(0xFF333333),
                          fontFamily: _font)),
                  const SizedBox(width: 3),
                  const CustomPaint(
                    size: Size(5, 8),
                    painter: _Chevron(color: Color(0xFF9BB7CC)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ───────────────────────── 今日空态 ─────────────────────────
  Widget _emptyCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      height: 146.7,
      padding: const EdgeInsets.only(top: 18.7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          SecureImage.asset(RImg.rrEmpty,
              width: 76.7, height: 76.7, fit: BoxFit.contain),
          const SizedBox(height: 14.3),
          const Text('今天暂无收款记录',
              style: TextStyle(
                  fontSize: 15.3,
                  height: 1.05,
                  fontWeight: FontWeight.w600,
                  color: _text,
                  fontFamily: _font)),
        ],
      ),
    );
  }

  // ───────────────────────── 日期明细卡 ─────────────────────────
  Widget _dayCard({
    required String count,
    required String total,
    required String actual,
    required String points,
    required List<_Tx> items,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      padding: const EdgeInsets.fromLTRB(12.7, 20.3, 12.7, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('收款笔数',
                  style: TextStyle(
                      fontSize: 14.3,
                      height: 1.15,
                      color: _hint,
                      fontFamily: _font)),
              const Spacer(),
              const Text('收款总额',
                  style: TextStyle(
                      fontSize: 14.3,
                      height: 1.15,
                      color: _hint,
                      fontFamily: _font)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(count,
                  style: const TextStyle(
                      fontSize: 31,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: _text,
                      fontFamily: _num)),
              const Padding(
                padding: EdgeInsets.only(left: 2, bottom: 3),
                child: Text('笔',
                    style: TextStyle(
                        fontSize: 20,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: _text,
                        fontFamily: _font)),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Text('¥',
                    style: TextStyle(
                        fontSize: 22,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: _text,
                        fontFamily: _num)),
              ),
              Text(total,
                  style: const TextStyle(
                      fontSize: 38,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: _text,
                      fontFamily: _num)),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Text('实际到账',
                  style: TextStyle(
                      fontSize: 14.3,
                      height: 1.15,
                      color: _hint,
                      fontFamily: _font)),
              const SizedBox(width: 24.3),
              const Expanded(child: _Dashes()),
              const SizedBox(width: 10),
              Text('¥ $actual',
                  style: const TextStyle(
                      fontSize: 16,
                      height: 1.15,
                      color: _hint,
                      fontFamily: _font)),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Text('积分奖励',
                  style: TextStyle(
                      fontSize: 14.3,
                      height: 1.15,
                      color: _hint,
                      fontFamily: _font)),
              const Spacer(),
              SecureImage.asset(RImg.rrPointsCoin, width: 17, height: 17),
              const SizedBox(width: 5),
              SizedBox(
                width: 175,
                child: Text(points,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                        fontSize: 14.3,
                        height: 1.15,
                        fontWeight: FontWeight.w500,
                        color: _blue,
                        fontFamily: _font)),
              ),
              const SizedBox(width: 7.7),
              SecureImage.asset(RImg.rrChevronBlue, width: 5, height: 9),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Text('收钱福利',
                  style: TextStyle(
                      fontSize: 14.3,
                      height: 1.15,
                      color: _hint,
                      fontFamily: _font)),
              const Spacer(),
              SecureImage.asset(RImg.rrPerk, width: 16, height: 16.3),
              const SizedBox(width: 7.3),
              const SizedBox(
                width: 175,
                child: Text('领新款收钱工具，首次碰收款奖2元',
                    style: TextStyle(
                        fontSize: 14.3,
                        height: 1.63,
                        fontWeight: FontWeight.w500,
                        color: _text,
                        fontFamily: _font)),
              ),
              const SizedBox(width: 8),
              const CustomPaint(
                size: Size(5, 9),
                painter: _Chevron(color: Color(0xFFCCCCCC)),
              ),
            ],
          ),
          const SizedBox(height: 1),
          ...items.map(_txRow),
          const SizedBox(height: 3),
        ],
      ),
    );
  }

  Widget _txRow(_Tx tx) {
    return SizedBox(
      height: 73,
      child: Row(
        children: [
          ClipOval(
            child: SecureImage.asset(tx.avatar,
                width: 38.7, height: 38.7, fit: BoxFit.cover),
          ),
          const SizedBox(width: 9),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.name,
                  style: const TextStyle(
                      fontSize: 15,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: _text,
                      fontFamily: _font)),
              const SizedBox(height: 4),
              Text(tx.time,
                  style: const TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      color: _hint,
                      fontFamily: _font)),
            ],
          ),
          const Spacer(),
          Text(tx.amount,
              style: const TextStyle(
                  fontSize: 22,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: _text,
                  fontFamily: _num)),
        ],
      ),
    );
  }
}

class _Tx {
  final String name;
  final String time;
  final String amount;
  final String avatar;
  const _Tx(this.name, this.time, this.amount, this.avatar);
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 9).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
                width: 4, height: 0.8, color: const Color(0xFFDDDDDD)),
          ),
        );
      },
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

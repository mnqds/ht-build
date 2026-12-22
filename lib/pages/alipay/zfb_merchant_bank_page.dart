import 'package:flutter/material.dart';

import '../../data/zfb_bank_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 银行卡（原版 星图自媒体 · 商家版「银行卡」页，实测 1080×2344 @3x）
/// 深色渐变背景 + 推荐银行服务 + 26 张卡总览卡（三列/通知/卡堆/操作条）+
/// 底部白色优惠区（用卡支付有优惠 / 银行卡立减金）
class ZfbMerchantBankPage extends StatefulWidget {
  const ZfbMerchantBankPage({super.key});

  @override
  State<ZfbMerchantBankPage> createState() => _ZfbMerchantBankPageState();
}

class _ZfbMerchantBankPageState extends State<ZfbMerchantBankPage> {
  static const Color _white70 = Color(0xB3FFFFFF);
  static const Color _white50 = Color(0x80FFFFFF);
  static const String _font = 'SourceHanSans';

  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFF0A1426),
          body: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF0C1C3A),
                        Color(0xFF13223E),
                        Color(0xFF0A1426),
                      ],
                      stops: [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
              // 顶部装饰：斜放的半透明银行卡
              Positioned(
                right: -26,
                top: -14,
                child: Transform.rotate(
                  angle: -0.22,
                  child: Container(
                    width: 132,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0x12FFFFFF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0x14FFFFFF)),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          left: 12,
                          top: 14,
                          child: Container(
                            width: 22,
                            height: 16,
                            decoration: BoxDecoration(
                              color: const Color(0x1FFFFFFF),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: Container(
                            width: 54,
                            height: 5,
                            decoration: BoxDecoration(
                              color: const Color(0x1AFFFFFF),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ],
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
                      child: ListenableBuilder(
                        listenable: ZfbBankStore.instance,
                        builder: (context, _) => Column(
                          children: [
                            _banner(),
                            const SizedBox(height: 10),
                            _mainCard(context),
                            _offers(),
                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 40.7,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 21, top: 11),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: Size(11, 20),
                    painter:
                        _Chevron(color: Colors.white, left: true, stroke: 1.9),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 40.7,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('银行卡',
                  style: TextStyle(
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: _font)),
            ),
          ),
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '开发中'),
                    child: Container(
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0x1FFFFFFF),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.add_circle_outline,
                              size: 13, color: Colors.white),
                          SizedBox(width: 3),
                          Text('添加卡',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.2,
                                  color: Colors.white,
                                  fontFamily: _font)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => showAppToast(context, '开发中'),
                    child: const Icon(Icons.more_horiz,
                        size: 20, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _banner() {
    return Padding(
      padding: const EdgeInsets.only(left: 12.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('推荐银行服务',
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.2,
                  color: _white70,
                  fontFamily: _font)),
          const SizedBox(height: 12),
          Row(
            children: [
              _bankCircle(RImg.iconBankLogoAbc5, '农业银行'),
              _bankCircle(RImg.iconBankLogoCcb1, '建设银行'),
              _bankCircle(RImg.iconBankLogoCgb11, '广发银行'),
              _bankCircle(RImg.iconBankLogoCitic7, '中信银行'),
              _bankCircle(RImg.iconBankLogoCib22, '兴业银行'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bankCircle(String logo, String label) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '开发中'),
        child: Column(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: ClipOval(
                child: SecureImage.asset(logo, width: 26, height: 26),
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.2,
                    color: Colors.white,
                    fontFamily: _font)),
          ],
        ),
      ),
    );
  }

  Widget _mainCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.7),
      decoration: BoxDecoration(
        color: const Color(0xFF18263F),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
            child: Column(
              children: [
                // 数量行
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _editCardCount,
                      child: Text('${ZfbBankStore.instance.cardCount}',
                          style: const TextStyle(
                              fontSize: 44,
                              height: 0.95,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFamily: 'WeChatSans')),
                    ),
                    const SizedBox(width: 3),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 5),
                      child: Text('张银行卡',
                          style: TextStyle(
                              fontSize: 15,
                              height: 1.2,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              fontFamily: _font)),
                    ),
                    const SizedBox(width: 3),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 7),
                      child: CustomPaint(
                        size: Size(5, 9),
                        painter: _Chevron(color: _white70, stroke: 1.1),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _visible = !_visible),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Icon(
                          _visible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 17,
                          color: _white50,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 三列
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statCol('储蓄卡可查余额', '查看', () {}),
                    _statCol('信用卡还款', '查看', () {}, leading: true),
                    _statCol(
                      '本月累计支出',
                      _visible
                          ? ZfbBankStore.fmtMoney(
                              ZfbBankStore.instance.monthSpendCents)
                          : '****',
                      _editMonthSpend,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _noticeRow(
                  icon: Icons.currency_yen,
                  iconBg: const Color(0xFF243550),
                  text: ZfbBankStore.instance.notice1Text,
                  tail: ZfbBankStore.instance.notice1Tail,
                  onTap: _editNotice1Text,
                  onTapTail: _editNotice1Tail,
                ),
                const SizedBox(height: 10),
                _noticeRow(
                  icon: Icons.credit_card,
                  iconBg: const Color(0xFFD9A43B),
                  text: ZfbBankStore.instance.notice2Text,
                  badge: '3',
                  onTap: _editNotice2,
                ),
              ],
            ),
          ),
          // 银行卡堆（浅色底槽）
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 7),
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: const Color(0xFF1C2C49),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _stackedCard(
                  which: 1,
                  logo: RImg.iconBankLogoCom2,
                  name: ZfbBankStore.instance.card1Name,
                  type: ZfbBankStore.instance.card1Type,
                  last4: ZfbBankStore.instance.card1Last4,
                  tag: '当前默认',
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF0E63C4), Color(0xFF0E9B8C)],
                  ),
                ),
                const SizedBox(height: 5),
                _stackedCard(
                  which: 2,
                  logo: RImg.iconBankLogoIcbc4,
                  name: ZfbBankStore.instance.card2Name,
                  type: ZfbBankStore.instance.card2Type,
                  last4: ZfbBankStore.instance.card2Last4,
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFFE04340), Color(0xFFAF1E28)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 查余额 / 查卡号 / 查账单
          Container(
            height: 46,
            decoration: const BoxDecoration(color: Color(0xFF0E1B31)),
            child: Row(
              children: [
                _actionItem('查余额'),
                _actionDivider(),
                _actionItem('查卡号'),
                _actionDivider(),
                _actionItem('查账单'),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '开发中'),
            child: SizedBox(
              height: 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('展开全部(${ZfbBankStore.instance.cardCount})',
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.2,
                          color: _white70,
                          fontFamily: _font)),
                  const SizedBox(width: 3),
                  const CustomPaint(
                    size: Size(8, 5),
                    painter: _Chevron(color: _white70, down: true, stroke: 1.1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCol(String label, String value, VoidCallback? onTap,
      {bool leading = false}) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap ?? () => showAppToast(context, '开发中'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.2,
                    color: _white50,
                    fontFamily: _font)),
            const SizedBox(height: 5),
            Row(
              children: [
                if (leading) ...[
                  const Icon(Icons.swap_horiz,
                      size: 11, color: Color(0xFF3FA9FF)),
                  const SizedBox(width: 2),
                ],
                Text(value,
                    style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: _font)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _noticeRow({
    required IconData icon,
    required Color iconBg,
    required String text,
    String? tail,
    String? badge,
    VoidCallback? onTap,
    VoidCallback? onTapTail,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () => showAppToast(context, '开发中'),
      child: SizedBox(
        height: 24,
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 10, color: Colors.white),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      color: _white70,
                      fontFamily: _font)),
            ),
            if (tail != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTapTail,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(tail,
                      style: const TextStyle(
                          fontSize: 10.5,
                          height: 1.2,
                          color: _white50,
                          fontFamily: _font)),
                ),
              ),
              const SizedBox(width: 2),
              const CustomPaint(
                size: Size(4, 7),
                painter: _Chevron(color: Color(0x66FFFFFF), stroke: 1.0),
              ),
            ],
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                width: 15,
                height: 15,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Color(0xFF1677FF), shape: BoxShape.circle),
                child: Text(badge,
                    style: const TextStyle(
                        fontSize: 9,
                        height: 1.0,
                        color: Colors.white,
                        fontFamily: _font)),
              ),
              const SizedBox(width: 2),
              const CustomPaint(
                size: Size(4, 7),
                painter: _Chevron(color: Color(0x66FFFFFF), stroke: 1.0),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stackedCard({
    required int which,
    required String logo,
    required String name,
    required String type,
    required String last4,
    String? tag,
    required Gradient gradient,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _cardMenu(which),
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: ClipOval(child: SecureImage.asset(logo, width: 19, height: 19)),
            ),
            const SizedBox(width: 8),
            Text(name,
                style: const TextStyle(
                    fontSize: 15,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: _font)),
            const Spacer(),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$type $last4',
                    style: const TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: Colors.white,
                        fontFamily: _font)),
                if (tag != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    height: 14,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0x331677FF),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                          color: const Color(0x80FFFFFF), width: 0.6),
                    ),
                    child: Text(tag,
                        style: const TextStyle(
                            fontSize: 8.5,
                            height: 1.0,
                            color: Colors.white,
                            fontFamily: _font)),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionItem(String label) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '开发中'),
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  fontFamily: _font)),
        ),
      ),
    );
  }

  Widget _actionDivider() {
    return Container(width: 0.67, height: 18, color: const Color(0xFF2A3B57));
  }

  Widget _offers() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F6F7),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('用卡支付有优惠',
                  style: TextStyle(
                      fontSize: 13.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF222222),
                      fontFamily: _font)),
              const Spacer(),
              const Text('累计已省',
                  style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      color: Color(0xFF666666),
                      fontFamily: _font)),
              const SizedBox(width: 3),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _editSaved,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('¥',
                        style: TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            color: Color(0xFF222222),
                            fontFamily: 'WeChatSans')),
                    const SizedBox(width: 1),
                    Text(
                        ZfbBankStore.fmtMoney(ZfbBankStore.instance.savedCents),
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF222222),
                            fontFamily: 'WeChatSans')),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              const CustomPaint(
                size: Size(5, 8),
                painter: _Chevron(color: Color(0xFFBBBBBB), stroke: 1.1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('银行卡立减金',
                  style: TextStyle(
                      fontSize: 17,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: _font)),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showAppToast(context, '开发中'),
                child: Row(
                  children: const [
                    Text('更多',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            color: Color(0xFF999999),
                            fontFamily: _font)),
                    SizedBox(width: 2),
                    CustomPaint(
                      size: Size(4, 7),
                      painter: _Chevron(color: Color(0xFFBBBBBB), stroke: 1.1),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 74,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _ShiIcon(),
                      SizedBox(height: 1),
                      Text('最多减',
                          style: TextStyle(
                              fontSize: 10,
                              height: 1.2,
                              color: Color(0xFF666666),
                              fontFamily: _font)),
                      SizedBox(height: 1),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _editPromoMax,
                            child: Text(
                                ZfbBankStore.fmtOneDecimal(
                                    ZfbBankStore.instance.promoMaxCents),
                                style: const TextStyle(
                                    fontSize: 22,
                                    height: 1.0,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFE63B2E),
                                    fontFamily: 'WeChatSans')),
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Text('元',
                                style: TextStyle(
                                    fontSize: 11,
                                    height: 1.0,
                                    color: Color(0xFFE63B2E),
                                    fontFamily: 'WeChatSans')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                    width: 0.67, height: 54, color: const Color(0xFFEDEDED)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.savings_outlined,
                              size: 15, color: Color(0xFF1677FF)),
                          const SizedBox(width: 4),
                          Flexible(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _editPromoBank,
                              child: Text(ZfbBankStore.instance.promoBank,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF222222),
                                      fontFamily: _font)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _editPromoCondition,
                        child: Text(ZfbBankStore.instance.promoCondition,
                            style: const TextStyle(
                                fontSize: 11.5,
                                height: 1.2,
                                color: Color(0xFF666666),
                                fontFamily: _font)),
                      ),
                      const SizedBox(height: 2),
                      const Text('通用场景（部分场景除外）',
                          style: TextStyle(
                              fontSize: 10.5,
                              height: 1.2,
                              color: Color(0xFF999999),
                              fontFamily: _font)),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAppToast(context, '开发中'),
                  child: Container(
                    height: 27,
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFC39247), Color(0xFFA9742A)]),
                      borderRadius: BorderRadius.circular(13.5),
                    ),
                    child: const Text('去看看',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontFamily: _font)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 编辑动作 ----------

  void _editCardCount() {
    showZfbIntEdit(
      context,
      title: '银行卡数量',
      hint: '请输入数量',
      onSure: (v) => ZfbBankStore.instance.setCardCount(v),
    );
  }

  void _editMonthSpend() {
    showZfbMoneyEdit(
      context,
      title: '本月累计支出',
      hint: '请输入金额',
      onSure: (fen) => ZfbBankStore.instance.setMonthSpend(fen),
    );
  }

  void _editSaved() {
    showZfbMoneyEdit(
      context,
      title: '累计已省',
      hint: '请输入金额',
      onSure: (fen) => ZfbBankStore.instance.setSaved(fen),
    );
  }

  void _editPromoMax() {
    showZfbMoneyEdit(
      context,
      title: '最多减',
      hint: '请输入金额',
      onSure: (fen) => ZfbBankStore.instance.setPromoMax(fen),
    );
  }

  Future<void> _editPromoBank() async {
    final s = await showZfbEditDialog(
      context,
      title: '修改银行',
      hint: '请输入银行名称',
      initial: ZfbBankStore.instance.promoBank,
    );
    if (s == null) return;
    ZfbBankStore.instance.setPromoBank(s);
  }

  Future<void> _editPromoCondition() async {
    final s = await showZfbEditDialog(
      context,
      title: '修改使用条件',
      hint: '如 满1.0元可享',
      initial: ZfbBankStore.instance.promoCondition,
    );
    if (s == null) return;
    ZfbBankStore.instance.setPromoCondition(s);
  }

  Future<void> _editNotice1Text() async {
    final s = await showZfbEditDialog(
      context,
      title: '修改通知内容',
      hint: '请输入内容',
      initial: ZfbBankStore.instance.notice1Text,
    );
    if (s == null) return;
    ZfbBankStore.instance.setNotice1(text: s);
  }

  Future<void> _editNotice1Tail() async {
    final s = await showZfbEditDialog(
      context,
      title: '修改日期',
      hint: '如 11-01',
      initial: ZfbBankStore.instance.notice1Tail,
    );
    if (s == null) return;
    ZfbBankStore.instance.setNotice1(tail: s);
  }

  Future<void> _editNotice2() async {
    final s = await showZfbEditDialog(
      context,
      title: '修改通知内容',
      hint: '请输入内容',
      initial: ZfbBankStore.instance.notice2Text,
    );
    if (s == null) return;
    ZfbBankStore.instance.setNotice2(s);
  }

  void _cardMenu(int which) {
    showWxBottomMenu(
      context,
      items: const ['修改名称', '修改卡类型', '修改尾号'],
      onSelected: (i) {
        if (i == 0) {
          _editCardField(which, 'name');
        } else if (i == 1) {
          _editCardField(which, 'type');
        } else if (i == 2) {
          _editCardField(which, 'last4');
        }
      },
    );
  }

  Future<void> _editCardField(int which, String field) async {
    final s = ZfbBankStore.instance;
    final cur = which == 1
        ? (field == 'name'
            ? s.card1Name
            : field == 'type'
                ? s.card1Type
                : s.card1Last4)
        : (field == 'name'
            ? s.card2Name
            : field == 'type'
                ? s.card2Type
                : s.card2Last4);
    final title = field == 'name'
        ? '修改银行名称'
        : field == 'type'
            ? '修改卡类型'
            : '修改尾号';
    final v = await showZfbEditDialog(
      context,
      title: title,
      hint: '请输入',
      initial: cur,
    );
    if (v == null) return;
    s.setCard(
      which,
      name: field == 'name' ? v : null,
      type: field == 'type' ? v : null,
      last4: field == 'last4' ? v : null,
    );
  }
}

/// 立减金「十」形图标
class _ShiIcon extends StatelessWidget {
  const _ShiIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(painter: _ShiPainter()),
    );
  }
}

class _ShiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFE63B2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(Offset(size.width / 2, 1.5),
        Offset(size.width / 2, size.height - 1.5), p);
    canvas.drawLine(Offset(1.5, size.height / 2 - 1),
        Offset(size.width - 1.5, size.height / 2 - 1), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Chevron extends CustomPainter {
  final Color color;
  final bool left;
  final bool down;
  final double stroke;
  const _Chevron({
    required this.color,
    this.left = false,
    this.down = false,
    this.stroke = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (down) {
      path.moveTo(0, size.height * 0.15);
      path.lineTo(size.width / 2, size.height * 0.85);
      path.lineTo(size.width, size.height * 0.15);
    } else if (left) {
      path.moveTo(size.width * 0.85, 0);
      path.lineTo(size.width * 0.15, size.height / 2);
      path.lineTo(size.width * 0.85, size.height);
    } else {
      path.moveTo(size.width * 0.15, 0);
      path.lineTo(size.width * 0.85, size.height / 2);
      path.lineTo(size.width * 0.15, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Chevron oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.left != left ||
      oldDelegate.down != down ||
      oldDelegate.stroke != stroke;
}

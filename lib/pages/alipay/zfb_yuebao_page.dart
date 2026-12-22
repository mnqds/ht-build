import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

class ZfbYuebaoPage extends StatefulWidget {
  const ZfbYuebaoPage({super.key});

  @override
  State<ZfbYuebaoPage> createState() => _ZfbYuebaoPageState();
}

class _ZfbYuebaoPageState extends State<ZfbYuebaoPage> {
  static const _assets = 'assets/images/alipay/yue_bao';
  static const _heikaLogos = [
    RImg.heika0,
    RImg.heika1,
    RImg.heika2,
    RImg.iconAlipayYuebaoBlackcardLogo,
  ];

  int _cardLv = 3;
  bool _hidden = false;
  bool _showNotice = true;

  @override
  Widget build(BuildContext context) {
    final extraTop =
        (MediaQuery.paddingOf(context).top - 24.0).clamp(0.0, 999.0);
    return ListenableBuilder(
      listenable: ZfbThemeStore.instance,
      builder: (context, _) {
        final s = ZfbThemeStore.instance;
        return PageAnnotated(
          darkIcons: false,
          child: ZfbScale(
            child: Scaffold(
              backgroundColor: const Color(0xFFF2F2F0),
              body: SingleChildScrollView(
                child: SizedBox(
                  width: 360,
                  height: 781.333 + extraTop,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 433.333,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: const [
                                Color(0xFFFE6B39),
                                Color(0xFFFC733B),
                                Color(0xFFFB9D54),
                                Color(0xFFF8B68A),
                                Color(0xFFF5D5C1),
                                Color(0xFFF3EAE4),
                                Color(0xFFF2F2F0),
                              ],
                              stops: const [0, .23, .385, .538, .692, .846, 1],
                            ),
                          ),
                        ),
                      ),
                      _buildHeader(context, s, extraTop),
                      _buildMainCard(context, s, extraTop),
                      _buildFinanceCard(extraTop),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 741.833 + extraTop,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '余额宝对应货币基金销售服务由蚂蚁基金等提供',
                              style: TextStyle(
                                fontSize: 11.5,
                                height: 1.2,
                                color: const Color(0xFFC6C6C2),
                                fontFamily: 'SourceHanSans',
                              ),
                            ),
                            const SizedBox(width: 4),
                            SecureImage.asset(
                              '$_assets/yiwen.png',
                              width: 10.667,
                              height: 10.667,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, ZfbThemeStore s, double extraTop) {
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: 24 + extraTop,
          width: 48.667,
          height: 41.333,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const Center(
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Positioned(
          left: 154.667,
          top: 32.667 + extraTop,
          width: 50.667,
          height: 18,
          child: SecureImage.asset('$_assets/title.png', fit: BoxFit.fill),
        ),
        Positioned(
          left: 90,
          right: 90,
          top: 54 + extraTop,
          height: 22.667,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final r = await showZfbEditDialog(
                  context,
                  title: '七日年化',
                  initial: s.yuebaoRate,
                  hint: '请输入七日年化收益率',
                  appendColon: false,
                );
                if (r != null && r.isNotEmpty) {
                  s.setYuebaoRate(r.trim());
                }
              },
              child: Container(
                width: 126.667,
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: const Color(0x20FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  '七日年化${s.yuebaoRate}% ›',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 281.667,
          top: 30 + extraTop,
          width: 26,
          height: 26,
          child: SecureImage.asset('$_assets/pifu.png', fit: BoxFit.contain),
        ),
        Positioned(
          left: 315,
          top: 24 + extraTop,
          width: 45,
          height: 41.333,
          child: const Center(
            child: Icon(Icons.more_horiz, size: 22, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildMainCard(BuildContext context, ZfbThemeStore s, double extraTop) {
    final total = _hidden ? '******' : ZfbThemeStore.fmtMoney(s.blackMoneyTotal);
    final available = _hidden
        ? '******'
        : ZfbThemeStore.fmtMoney(s.blackMoneyTotal).replaceAll(',', '');
    return Positioned(
      left: 13.333,
      top: 90.667 + extraTop,
      width: 333.333,
      height: 457,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13.333),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFBE3D7),
              Color(0xFFFFFBF8),
              Colors.white,
              Colors.white,
            ],
            stops: [0, .18, .42, 1],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x0A000000), blurRadius: 8),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              left: 21,
              top: 30.667,
              child: Text(
                '总金额(元)',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.2,
                  color: const Color(0xFF888888),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            Positioned(
              left: 81.333,
              top: 27.667,
              width: 25,
              height: 20,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _hidden = !_hidden),
                child: Center(
                  child: SecureImage.asset(
                    _hidden ? '$_assets/eye_off.png' : '$_assets/eye.png',
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 111.667,
              top: 29.667,
              width: 61.333,
              height: 16,
              child: SecureImage.asset('$_assets/zijinaq.png', fit: BoxFit.fill),
            ),
            Positioned(
              left: 228,
              top: 26.667,
              width: 105.333,
              height: 25.333,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _cardLv = (_cardLv + 1) % 4),
                child: SecureImage.asset(_heikaLogos[_cardLv], fit: BoxFit.contain),
              ),
            ),
            Positioned(
              left: 21.667,
              top: 51,
              width: 290,
              height: 50.333,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _editTotal(context),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          total,
                          style: const TextStyle(
                            fontSize: 38.5,
                            height: 1,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF333438),
                            fontFamily: 'AlipayNumber',
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: Color(0xFFBDBDBD),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16.333,
              top: 116.333,
              width: 300.667,
              height: 62.333,
              child: SecureImage.asset('$_assets/keyongbg.png', fit: BoxFit.fill),
            ),
            Positioned(
              left: 32,
              top: 129,
              height: 20,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _editTotal(context),
                child: Row(
                  children: [
                    SecureImage.asset(
                      '$_assets/keyong.png',
                      width: 24,
                      height: 13.6,
                      fit: BoxFit.fill,
                    ),
                    const SizedBox(width: 17),
                    Text(
                      available,
                      style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF333333),
                        fontFamily: 'AlipayNumber',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 178,
              top: 129,
              height: 20,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showZfbMoneyEdit(
                  context,
                  title: '设置攒着金额',
                  hint: '请输入攒着金额',
                  onSure: (fen) => s.setBlackFinance(yuebaoZan: fen),
                ),
                child: Row(
                  children: [
                    SecureImage.asset(
                      '$_assets/zanzhe2.png',
                      width: 24,
                      height: 13.6,
                      fit: BoxFit.fill,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      ZfbThemeStore.fmtMoney(s.blackYuebaoZan),
                      style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF333333),
                        fontFamily: 'AlipayNumber',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 289,
              top: 132.667,
              width: 16.333,
              height: 16.333,
              child: SecureImage.asset('$_assets/add.png', fit: BoxFit.contain),
            ),
            Positioned(
              left: 17.333,
              top: 194.667,
              child: Row(
                children: [
                  Text(
                    '昨日收益(元)',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.2,
                      color: const Color(0xFF888888),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  const SizedBox(width: 2),
                  SecureImage.asset('$_assets/yiwen.png', width: 5, height: 5),
                ],
              ),
            ),
            Positioned(
              left: 124,
              top: 194.667,
              child: Text(
                '累计收益(元)',
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  color: const Color(0xFF888888),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            Positioned(
              left: 228,
              top: 194.667,
              child: Text(
                '收益+',
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  color: const Color(0xFF888888),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            Positioned(
              left: 17.333,
              top: 220,
              width: 105.333,
              height: 31,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showZfbMoneyEdit(
                  context,
                  title: '设置昨日收益',
                  hint: '请输入昨日收益金额',
                  onSure: (fen) => s.setBlackLicai(yueBaoEarn: fen),
                ),
                child: Text(
                  s.blackYueBaoEarn == 0
                      ? '暂无收益'
                      : ZfbThemeStore.fmtMoney(s.blackYueBaoEarn),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.2,
                    color: Color(0xFFEF5B43),
                    fontFamily: 'AlipayNumber',
                  ),
                ),
              ),
            ),
            Positioned(
              left: 124,
              top: 220,
              width: 105.333,
              height: 31,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showZfbMoneyEdit(
                  context,
                  title: '设置累计收益',
                  hint: '请输入累计收益金额',
                  onSure: (fen) => s.setBlackFinance(yuebaoTotalEarn: fen),
                ),
                child: Text(
                  ZfbThemeStore.fmtMoney(s.blackYuebaoTotalEarn).replaceAll(',', ''),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.2,
                    color: Color(0xFF333333),
                    fontFamily: 'AlipayNumber',
                  ),
                ),
              ),
            ),
            Positioned(
              left: 228,
              top: 220,
              width: 53.667,
              height: 20.667,
              child: SecureImage.asset('$_assets/yqs.png', fit: BoxFit.fill),
            ),
            Positioned(
              left: 21.667,
              top: 269,
              width: 145,
              height: 47.667,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F5F0),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  '转出',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFE89A78),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
            Positioned(
              left: 166.667,
              top: 269,
              width: 145,
              height: 47.667,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFC943F), Color(0xFFFC7634)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  '转入',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
            if (_showNotice) ...[
              Positioned(
                left: 19,
                top: 324.333,
                width: 294.333,
                height: 49.667,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF7F5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: 31.667,
                top: 341,
                child: Text(
                  '转入有红包可使用，最高1.58元',
                  style: TextStyle(
                    fontSize: 13.25,
                    height: 1.2,
                    color: const Color(0xFF333333),
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
              Positioned(
                left: 281,
                top: 334.667,
                width: 32.333,
                height: 32.333,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _showNotice = false),
                  child: const Center(
                    child: Icon(Icons.close, size: 13, color: Color(0xFFB9B3AE)),
                  ),
                ),
              ),
            ],
            Positioned(
              left: 119.667,
              top: 382.333,
              child: Row(
                children: [
                  SecureImage.asset(
                    '$_assets/dingshi.png',
                    width: 14.667,
                    height: 14.333,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '定时转入',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.2,
                      color: const Color(0xFF333333),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right,
                    size: 16.333,
                    color: Color(0xFFB5B0AB),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 12,
              top: 426.667,
              child: const Text(
                '账户服务',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222222),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 429.333,
              child: Row(
                children: [
                  Text(
                    '更多',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      color: const Color(0xFF888888),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 12, color: Color(0xFFBDBDBD)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceCard(double extraTop) {
    return Positioned(
      left: 13.333,
      top: 560 + extraTop,
      width: 333.333,
      height: 171.333,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 12,
              top: 11.333,
              child: const Text(
                '稳健理财',
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF222222),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 13.333,
              child: Row(
                children: [
                  Text(
                    '追求更高收益',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      color: const Color(0xFF888888),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 12, color: Color(0xFFBDBDBD)),
                ],
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 45.333,
              child: const Divider(height: .333, thickness: .333, color: Color(0xFFEEEEEE)),
            ),
            _financeRow(
              top: 57.333,
              title: '活期理财',
              subtitle: '灵活申赎',
              rate: '2.10%',
            ),
            Positioned(
              left: 12,
              right: 12,
              top: 107.333,
              child: const Divider(height: .333, thickness: .333, color: Color(0xFFEEEEEE)),
            ),
            _financeRow(
              top: 118.667,
              title: '定期理财',
              subtitle: '追求更高收益',
              rate: '3.26%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _financeRow({
    required double top,
    required String title,
    required String subtitle,
    required String rate,
  }) {
    return Positioned(
      left: 12,
      right: 12,
      top: top,
      height: 50,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: Color(0xFF222222),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 24,
            child: Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                height: 1.2,
                color: Color(0xFF888888),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Text(
              rate,
              style: const TextStyle(
                fontSize: 15,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEA4037),
                fontFamily: 'AlipayNumber',
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 24,
            child: Text(
              '成立以来年化增长',
              style: const TextStyle(
                fontSize: 11,
                height: 1.2,
                color: Color(0xFF888888),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editTotal(BuildContext context) {
    showZfbMoneyEdit(
      context,
      title: '设置总金额',
      hint: '请输入总金额',
      onSure: (fen) => ZfbThemeStore.instance.setBlackLicai(moneyTotal: fen),
    );
  }
}

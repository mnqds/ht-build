import 'package:flutter/material.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';

/// 微信-零钱通（对标 wei_act_wallet_through.xml）
class WxWalletThroughPage extends StatefulWidget {
  const WxWalletThroughPage({super.key});

  @override
  State<WxWalletThroughPage> createState() => _WxWalletThroughPageState();
}

class _WxWalletThroughPageState extends State<WxWalletThroughPage> {
  int? _toCents(String s) {
    final v = double.tryParse(s);
    if (v == null) return null;
    return (v * 100).round();
  }

  /// 转入（原 WalletThroughActivity$c：balance + amount）
  Future<void> _transferIn() async {
    final r = await showWxSaveMoneyDialog(context,
        title: '转入金额', hint: '输入转入金额');
    if (r == null) return;
    final cents = _toCents(r);
    if (r.isEmpty || cents == null || cents <= 0) {
      showAppToast(context, '请输入金额');
      return;
    }
    WxWalletStore.instance.transferIn(cents);
  }

  /// 转出（原 WalletThroughActivity$d：balance - amount）
  Future<void> _transferOut() async {
    final r = await showWxSaveMoneyDialog(context,
        title: '转出金额', hint: '输入转出金额');
    if (r == null) return;
    final cents = _toCents(r);
    if (r.isEmpty || cents == null || cents <= 0) {
      showAppToast(context, '请输入金额');
      return;
    }
    WxWalletStore.instance.transferOut(cents);
  }

  /// 7日年化收益率（原 changeYield：SaveMoneyDialog，maxDecimal=4）
  Future<void> _changeYield() async {
    final r = await showWxSaveMoneyDialog(context,
        title: '7日年化收益率', hint: '请输入收益率', maxDecimal: 4);
    if (r == null) return;
    final v = double.tryParse(r);
    if (r.isEmpty || v == null) {
      showAppToast(context, '请输入收益率');
      return;
    }
    WxWalletStore.instance.setThroughYield(v);
  }

  /// 累计收益（原 changeEarnings：SaveMoneyDialog）
  Future<void> _changeEarnings() async {
    final r = await showWxSaveMoneyDialog(context,
        title: '累计收益', hint: '请输入累计收益');
    if (r == null) return;
    final cents = _toCents(r);
    if (r.isEmpty || cents == null) {
      showAppToast(context, '请输入收益率');
      return;
    }
    WxWalletStore.instance.setThroughEarnings(cents);
  }

  /// 当前购买产品（原 class l：EditNameDialog）
  Future<void> _changeProduct() async {
    final r = await showWxEditTextDialog(context,
        title: '当前购买产品',
        initial: WxWalletStore.instance.throughProduct,
        hint: '请输入当前购买产品');
    if (r == null || r.isEmpty) return;
    WxWalletStore.instance.setThroughProduct(r);
  }

  /// 昨日收益（原 class m：EditNameDialog，type=2）
  Future<void> _changeYesterdayEarnings() async {
    final r = await showWxEditTextDialog(context,
        title: '昨日收益',
        initial: WxWalletStore.instance.yesterdayEarnings.toString(),
        hint: '请输入昨日收益');
    if (r == null || r.isEmpty) return;
    final v = double.tryParse(r);
    if (v == null) return;
    WxWalletStore.instance.setYesterdayEarnings(v);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B7F4F),
        body: ListenableBuilder(
          listenable: WxWalletStore.instance,
          builder: (context, _) {
            final s = WxWalletStore.instance;
            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(RImg.iconBgChangeThrough2,
                      fit: BoxFit.cover),
                ),
                Column(
                  children: [
                    const StatusBarSpacer(color: Colors.transparent),
                    _titleBar(context),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            Center(
                              child: Image.asset(RImg.iconChangeThroughTitle,
                                  width: 38, height: 38, fit: BoxFit.contain),
                            ),
                            const SizedBox(height: 4),
                            const Center(
                              child: Text('零钱通',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontFamily: 'SourceHanSans')),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(RImg.icWalletThroughTipPic1Bg,
                                    width: 13,
                                    height: 14,
                                    fit: BoxFit.contain),
                                const SizedBox(width: 5),
                                const Text('资金安全保障中',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFFFEFFDE),
                                        fontFamily: 'SourceHanSans')),
                                const SizedBox(width: 5),
                                Transform.rotate(
                                  angle: 3.14159,
                                  child: Image.asset(RImg.iconFriendBackWhite,
                                      width: 5,
                                      height: 12,
                                      fit: BoxFit.contain),
                                ),
                              ],
                            ),
                            const SizedBox(height: 45),
                            // 白色卡片
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 7),
                              decoration: BoxDecoration(
                                color: dcCard,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                children: [
                                  const SizedBox(height: 35),
                                  Text('账户余额',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: dc(0xFF191A1B),
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Image.asset(RImg.iconMoneySymbol2,
                                          width: 22,
                                          height: 40,
                                          fit: BoxFit.contain),
                                      const SizedBox(width: 5),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                            (s.throughBalance / 100)
                                                .toStringAsFixed(2),
                                            style: TextStyle(
                                                fontSize: 38,
                                                fontWeight: FontWeight.w500,
                                                color: dc(0xFF191A1B),
                                                fontFamily: 'WeChatSans',
                                                fontFamilyFallback: [
                                                  'SourceHanSans'
                                                ])),
                                      ),
                                    ],
                                  ),
                                  Text('资金明细',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: dc(0xFF5D6686),
                                          fontFamily: 'SourceHanSans')),
                                  const SizedBox(height: 25),
                                  Row(
                                    children: [
                                      Expanded(
                                          child: _yieldItem(
                                              s.throughYield,
                                              _changeYield)),
                                      Container(
                                          width: 1,
                                          height: 70,
                                          color: dc(0xFFE6E6E6)),
                                      Expanded(
                                          child: _earningsItem(
                                              s.throughEarnings,
                                              s.yesterdayEarnings,
                                              _changeEarnings,
                                              _changeYesterdayEarnings)),
                                    ],
                                  ),
                                  const SizedBox(height: 38),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _roundBtn('转出',
                                          bg: dc(0xFFF1F2F3),
                                          color: const Color(0xFFEDB729),
                                          onTap: _transferOut),
                                      const SizedBox(width: 15),
                                      _roundBtn('转入',
                                          bg: const Color(0xFFEDB729),
                                          color: Colors.white,
                                          onTap: _transferIn),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                          RImg.icWalletThroughTipPic2Bg,
                                          width: 15,
                                          height: 15,
                                          fit: BoxFit.contain),
                                      const SizedBox(width: 5),
                                      Text('设置定时转入',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: dc(0xFF7E7F80),
                                              fontFamily: 'SourceHanSans')),
                                      const SizedBox(width: 5),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 16),
                                        child: Image.asset(
                                            RImg.iconChangeThroughArrowsGrey,
                                            width: 5,
                                            height: 10,
                                            fit: BoxFit.contain),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Padding(
                              padding: const EdgeInsets.only(left: 7),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text('更多产品',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFFF8F4C6),
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ),
                            const SizedBox(height: 7),
                            // 理财通卡片
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 7),
                              decoration: BoxDecoration(
                                color: dcCard,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  SizedBox(
                                    height: 42,
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 15),
                                        Image.asset(RImg.iconChangeThroughLicai,
                                            width: 16,
                                            height: 16,
                                            fit: BoxFit.contain),
                                        const SizedBox(width: 8),
                                        Text('理财通',
                                            style: TextStyle(
                                                fontSize: 15,
                                                color: dc(0xFF18191A),
                                                fontFamily: 'SourceHanSans')),
                                        const Spacer(),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 15),
                                          child: Image.asset(
                                              RImg.iconChangeThroughArrowsGrey,
                                              width: 5,
                                              height: 9,
                                              fit: BoxFit.contain),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                      height: 1,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      color: dc(0xFFE6E6E6)),
                                  _productRow('活期理财', '转出最快秒到账',
                                      '${s.licaiRate}%', '收益率'),
                                  Container(
                                      height: 1,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      color: dc(0xFFE6E6E6)),
                                  _productRow('定期理财', '追求更高收益',
                                      '${s.licaiMaxRate}%', '最高收益率'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 25),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('了解零钱通',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontFamily: 'SourceHanSans')),
                                const SizedBox(width: 5),
                                Image.asset(RImg.iconChangeThroughRight,
                                    width: 4, height: 8, fit: BoxFit.contain),
                                const SizedBox(width: 15),
                                const Text('常见问题',
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontFamily: 'SourceHanSans')),
                                const SizedBox(width: 5),
                                Image.asset(RImg.iconChangeThroughRight,
                                    width: 4, height: 8, fit: BoxFit.contain),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Text('零钱通对应货币基金销售服务由腾安基金销售公司提供',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFF7D784),
                                      fontFamily: 'SourceHanSans')),
                            ),
                            const SizedBox(height: 21),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 43,
      child: Stack(
        children: [
          Positioned(
            left: 3,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 38,
                height: 45,
                padding: const EdgeInsets.all(15),
                alignment: Alignment.center,
                child: Image.asset(RImg.iconFriendBackWhite,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            right: 3,
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _snack(context, '更多'),
              child: Container(
                width: 46,
                height: 35,
                padding: const EdgeInsets.all(15),
                alignment: Alignment.center,
                child: Image.asset(RImg.iconPointWhite,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _yieldItem(double yield, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('7日年化收益率',
                  style: TextStyle(
                      fontSize: 13,
                      color: dc(0xFF7E7F80),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 5),
              Image.asset(RImg.iconArrawRight,
                  width: 5, height: 9, fit: BoxFit.contain),
            ],
          ),
          const SizedBox(height: 4),
          Text('${yield.toStringAsFixed(4)}%',
              style: TextStyle(
                  fontSize: 20,
                  color: dc(0xFF191A1B),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _changeProduct,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: dc(0xFFF1F2F3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(WxWalletStore.instance.throughProduct,
                  style: TextStyle(
                      fontSize: 11,
                      color: dc(0xFF78797A),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _earningsItem(int earnings, double yesterday, VoidCallback onTap,
      VoidCallback onYesterdayTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('累计收益',
                  style: TextStyle(
                      fontSize: 13,
                      color: dc(0xFF7E7F80),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 5),
              Image.asset(RImg.iconArrawRight,
                  width: 5, height: 9, fit: BoxFit.contain),
            ],
          ),
          const SizedBox(height: 4),
          Text('￥${(earnings / 100).toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 20,
                  color: dc(0xFF191A1B),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onYesterdayTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: dc(0xFFF1F2F3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('昨日¥${yesterday.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontSize: 11,
                      color: dc(0xFF78797A),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundBtn(String t,
      {required Color bg, required Color color, VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 107,
        height: 45,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(t,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _productRow(String title, String sub, String rate, String rateLabel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 12,
                      color: dc(0xFF18191A),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 8),
              Text(sub,
                  style: TextStyle(
                      fontSize: 12,
                      color: dc(0xFF7E7E7E),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(rate,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFF7A900),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 8),
              Text(rateLabel,
                  style: TextStyle(
                      fontSize: 12,
                      color: dc(0xFF7E7E7E),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ],
      ),
    );
  }

  void _snack(BuildContext context, String t) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

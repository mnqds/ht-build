import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_balance_withdraw_success_page.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 余额提现（zfb_act_balance_withdraw.xml）
class ZfbBalanceWithdrawPage extends StatefulWidget {
  const ZfbBalanceWithdrawPage({super.key});

  @override
  State<ZfbBalanceWithdrawPage> createState() =>
      _ZfbBalanceWithdrawPageState();
}

class _ZfbBalanceWithdrawPageState extends State<ZfbBalanceWithdrawPage> {
  /// 可选到账银行卡（图标复用微信支付同款银行 Logo 资源）：图标/行名/尾号
  static const _banks = <(String, String, String)>[
    (RImg.iconBankLogoAbc5, '农业银行', '9217'),
    (RImg.iconBankLogoIcbc4, '工商银行', '2846'),
    (RImg.iconBankLogoCcb1, '建设银行', '5318'),
    (RImg.iconBankLogoBoc6, '中国银行', '7721'),
    (RImg.iconBankLogoCom2, '交通银行', '9034'),
    (RImg.iconBankLogoCmb0, '招商银行', '6688'),
    (RImg.iconBankLogoSpdb21, '浦发银行', '3155'),
  ];

  int _bankIndex = 0;

  /// 提现金额输入
  final TextEditingController _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  /// 用户改过的卡号尾号（按银行下标覆盖默认值）
  final Map<int, String> _customNums = {};

  String _numOf(int i) => _customNums[i] ?? _banks[i].$3;

  /// 修改当前选中银行的卡号尾号
  Future<void> _editBankNum() async {
    final r = await showZfbEditDialog(context,
        title: '银行卡号', initial: _numOf(_bankIndex), hint: '请输入银行卡号',
        appendColon: false);
    if (r != null && r.isNotEmpty) {
      setState(() => _customNums[_bankIndex] = r);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF6F6F6),
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bankRow(),
                      _withdrawCard(),
                    ],
                  ),
                ),
              ),
              _withdrawBtn(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      height: 50,
      color: Colors.white,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(RImg.iconBackBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('余额',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: SecureImage.asset(RImg.iconMoreBlack,
                  width: 20, height: 20, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bankRow() {
    final bank = _banks[_bankIndex];
    const nameStyle = TextStyle(
        fontSize: 17, color: Color(0xFF333333), fontFamily: 'SourceHanSans');
    // 对标 zfb_act_balance_withdraw.xml：页面灰底，「2小时内到账」是
    // 银行名下方的独立行（tv_time marginTop2、起点与 tv_bank 对齐 x=48），
    // 箭头 marginEnd=28；cl_withdraw 以 tv_bank 底为锚 marginTop=43
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 23, top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('到账银行卡',
              style: TextStyle(
                  fontSize: 17, color: Color(0xFF000000), fontFamily: 'SourceHanSans')),
          const SizedBox(height: 8),
          SizedBox(
            height: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showBankSheet,
                  child: Row(
                    children: [
                      SecureImage.asset(bank.$1,
                          width: 18, height: 18, fit: BoxFit.contain),
                      const SizedBox(width: 7),
                      Text('${bank.$2}(', style: nameStyle),
                    ],
                  ),
                ),
                // 卡号尾号：点击可修改
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _editBankNum,
                  child: Text(_numOf(_bankIndex), style: nameStyle),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showBankSheet,
                  child: Text(')', style: nameStyle),
                ),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _showBankSheet,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 28),
                    child: SecureImage.asset(RImg.iconArrawRight,
                        width: 6, height: 9, fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
          // tv_bank 底 → 卡片顶 = 43dp；「2小时内到账」叠在该间距内（top2，x=48）
          SizedBox(
            height: 43,
            child: Stack(
              children: [
                Positioned(
                  left: 25, // 48 - padding.left(23)
                  top: 2,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _showBankSheet,
                    child: const Text('2小时内到账',
                        style: TextStyle(
                            fontSize: 15, color: Color(0xFF999999), fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 选择银行底部弹窗：拖拽条 + 标题 + 银行列表，选中回填
  void _showBankSheet() {
    showAppSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (sctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5E5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('选择银行',
                  style: TextStyle(
                      fontSize: 17,
                      color: Color(0xFF333333),
                      fontWeight: FontWeight.w500,
                      fontFamily: 'SourceHanSans')),
            ),
            const SizedBox(height: 1, child: ColoredBox(color: Color(0xFFF0F0F0))),
            for (var i = 0; i < _banks.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() => _bankIndex = i);
                  Navigator.pop(sctx);
                },
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      SecureImage.asset(_banks[i].$1,
                          width: 22, height: 22, fit: BoxFit.contain),
                      const SizedBox(width: 12),
                      Text('${_banks[i].$2}(${_numOf(i)})',
                          style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                      const Spacer(),
                      if (i == _bankIndex)
                        const Icon(Icons.check,
                            size: 18, color: Color(0xFF1678FF)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _withdrawCard() {
    // 对标 zfb_act_balance_withdraw.xml cl_withdraw：
    // 分割线固定在卡片顶部126dp处；¥(marginBottom4)/输入框(5)/可用余额(13)/
    // 全部提现(35)均贴分割线上方；卡高 = 126+1+11+ll_feed(~20)+12 ≈ 170
    const cardH = 170.0;
    const lineTop = 126.0;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
      height: cardH,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // 提现金额标题 marginTop10 marginStart12
          const Positioned(
            left: 12,
            top: 10,
            child: Text('提现金额',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
          // ¥ 符号：marginStart5+paddingLeft5 → 文字可视 x=10；底贴分割线上方4dp
          const Positioned(
            left: 10,
            bottom: cardH - lineTop + 4,
            child: Text('¥',
                style: TextStyle(
                    fontSize: 28,
                    color: Colors.black,
                    fontFamily: 'AlipayNumber')),
          ),
          // 金额输入框：start_toEndOf tv_label + marginLeft5；底贴分割线上方5dp
          Positioned(
            left: 37,
            right: 12,
            bottom: cardH - lineTop + 5,
            child: TextField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                  fontSize: 48,
                  color: Colors.black,
                  fontFamily: 'AlipayNumber'),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          // 全部提现（蓝色）：bottom = 分割线上方35dp
          Positioned(
            right: 12,
            bottom: cardH - lineTop + 35,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _amountCtrl.text = ZfbThemeStore.fmtMoney(
                    ZfbThemeStore.instance.blackBalance);
                setState(() {});
              },
              child: const Padding(
                padding: EdgeInsets.only(top: 5, left: 5),
                child: Text('全部提现',
                    style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1777FE),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
          // 可用余额：bottom = 分割线上方13dp
          Positioned(
            right: 12,
            bottom: cardH - lineTop + 13,
            child: ListenableBuilder(
              listenable: ZfbThemeStore.instance,
              builder: (_, __) => Text(
                  '可用余额¥${ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackBalance)}',
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFCCCCCC),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          // 分割线：top 126，左右边距12
          const Positioned(
            left: 12,
            right: 12,
            top: lineTop,
            child: SizedBox(
                height: 1, child: ColoredBox(color: Color(0xFFEEEEEE))),
          ),
          // 剩余免费额度行：v_space(11) 之后
          Positioned(
            left: 12,
            top: lineTop + 1 + 11,
            child: Row(
              children: [
                const Text('剩余免费额度',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 3),
                const Text('¥',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF999999),
                        fontFamily: 'SourceHanSans')),
                const Text('0.00',
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF999999),
                        fontFamily: 'AlipayNumber')),
                const SizedBox(width: 5),
                SecureImage.asset(RImg.iconAlipayBalanceWithdrawFeedTipBg,
                    width: 13, height: 13, fit: BoxFit.contain),
              ],
            ),
          ),
          // 获得更多免费额度
          const Positioned(
            right: 11,
            top: lineTop + 1 + 11,
            child: Text('获得更多免费额度',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF4E6C9B),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  /// 提现：校验金额 → 密码确认 → 加载动画 → 跳转提现成功页（服务费 0.1%，最低 0.10 元）
  void _doWithdraw() {
    final v = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (v <= 0) {
      showAppToast(context, '请输入提现金额~');
      return;
    }
    final fee = v * 0.001;
    final feeStr = fee < 0.1 ? '0.10' : fee.toStringAsFixed(2);
    final bank = _banks[_bankIndex];
    final amountStr = v.toStringAsFixed(2);
    showZfbPaySheet(
      context,
      title: '提现到银行卡',
      money: amountStr,
      onPaySuccess: () {
        showZfbLoading(
          context,
          duration: const Duration(milliseconds: 1500),
          onDone: () {
            Navigator.of(context).push(AppPageRoute(
              builder: (_) => ZfbBalanceWithdrawSuccessPage(
                amount: amountStr,
                bank: '${bank.$2}(${_numOf(_bankIndex)})',
                fee: feeStr,
              ),
            ));
          },
        );
      },
    );
  }

  Widget _withdrawBtn() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _doWithdraw,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF1777FE),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Text('提现',
            style: TextStyle(
                fontSize: 18, color: Colors.white, fontFamily: 'SourceHanSans')),
      ),
    );
  }
}

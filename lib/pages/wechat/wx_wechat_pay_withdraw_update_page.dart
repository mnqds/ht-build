import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_chat_store.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../res/secure_assets.dart';

/// 微信-提现编辑（对标 wei_act_wechat_pay_withdraw_update.xml + WechatPayWithdrawUpdateActivity）
///  - edt_money 预填 money/100（BigDecimal(long).divide(100) 原样拼接）
///  - 提现时间 / 到账时间 → TimeSelectDialog，展示用 k12.getTimeText5 = "yyyy年M月d日 HH:mm:ss"
///  - 提现银行 → SelectBankDialog，落库时 payMethod 固定写 2
///  - 确定：金额为空 → toast「金额不正确~」；否则 money×100 后 finish
class WxWechatPayWithdrawUpdatePage extends StatefulWidget {
  final WxPayMsg msg;
  const WxWechatPayWithdrawUpdatePage({super.key, required this.msg});

  @override
  State<WxWechatPayWithdrawUpdatePage> createState() =>
      _WxWechatPayWithdrawUpdatePageState();
}

class _WxWechatPayWithdrawUpdatePageState
    extends State<WxWechatPayWithdrawUpdatePage> {
  late final TextEditingController _moneyCtrl;
  late DateTime? _transferTime;
  late DateTime? _collectionTime;
  late String? _payBank;
  late String? _payBankNum;

  @override
  void initState() {
    super.initState();
    final m = widget.msg;
    // 原 APK：new BigDecimal(money).divide(new BigDecimal("100")).doubleValue() 直接拼接
    _moneyCtrl = TextEditingController(text: _plainYuan(m.money));
    _transferTime = m.transferTime;
    _collectionTime = m.collectionTime;
    _payBank = m.payBank;
    _payBankNum = m.payBankNum;
  }

  @override
  void dispose() {
    _moneyCtrl.dispose();
    super.dispose();
  }

  /// money(分)/100 的原始拼接形态（不做 2 位补零，与 BigDecimal.doubleValue() 一致）
  static String _plainYuan(String cents) {
    final v = num.tryParse(cents);
    if (v == null) return '';
    return '${v / 100}';
  }

  /// k12.getTimeText5
  static String _timeText5(DateTime? t) {
    if (t == null) return '';
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${t.year}年${t.month}月${t.day}日 ${p2(t.hour)}:${p2(t.minute)}:${p2(t.second)}';
  }

  void _confirm() {
    final text = _moneyCtrl.text.trim();
    if (text.isEmpty) {
      showAppToast(context, '金额不正确~');
      return;
    }
    final cents = _toHundredLong(text);
    Navigator.pop(
      context,
      WxPayMsg(
        type: widget.msg.type,
        transferTime: _transferTime,
        collectionTime: _collectionTime,
        money: cents == null ? widget.msg.money : '$cents',
        payMethod: 2, // 原 APK：update 语句中 PAY_METHOD 固定写 2
        payBank: _payBank,
        payBankNum: _payBankNum,
      ),
    );
  }

  int? _toHundredLong(String s) {
    final v = double.tryParse(s);
    if (v == null) return null;
    return (v * 100).round();
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: '提现编辑',
              bg: dcCard,
              titleColor: dc(0xFF000000),
            ),
            Container(
                height: 0.33, color: dc(0xFFBCBCBC)), // 全宽分隔线
            _moneyRow(),
            _divider(),
            _selectRow('提现时间', _timeText5(_transferTime), () {
              showWxTimeSelect(
                context,
                initial: _transferTime,
                onSelected: (t) => setState(() => _transferTime = t),
              );
            }),
            _divider(),
            _selectRow('到账时间', _timeText5(_collectionTime), () {
              showWxTimeSelect(
                context,
                initial: _collectionTime,
                onSelected: (t) => setState(() => _collectionTime = t),
              );
            }),
            _divider(),
            _selectRow(
                '提现银行', '${_payBank ?? ''}(${_payBankNum ?? ''})', () {
              showWxBankSelect(context, onConfirm: (bank, num) {
                setState(() {
                  _payBank = bank;
                  _payBankNum = num;
                });
              });
            }),
            const SizedBox(height: 20),
            _confirmBtn(),
          ],
        ),
      ),
    );
  }

  /// ll_choose_money：标题 + edt_money（numberDecimal，hint「未选择」，右箭头）
  Widget _moneyRow() {
    return Container(
      height: 50,
      color: dcCard,
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 12),
            child: Text('提现金额',
                style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'SourceHanSans',
                    color: dc(0xFF000000))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _moneyCtrl,
              textAlign: TextAlign.right,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'SourceHanSans',
                  color: dc(0xFF000000)),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
                hintText: '未选择',
                hintStyle: TextStyle(
                    fontSize: 15,
                    fontFamily: 'SourceHanSans',
                    color: dc(0xFF000000)),
              ),
            ),
          ),
          const _rowArrow(),
        ],
      ),
    );
  }

  /// ll_choose_time / ll_choose_time1 / ll_choose_bank：右侧值 + 箭头
  Widget _selectRow(String label, String value, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        color: dcCard,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'SourceHanSans',
                      color: dc(0xFF000000))),
            ),
            const Spacer(),
            Text(value,
                style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'SourceHanSans',
                    color: dc(0xFF000000))),
            const _rowArrow(),
          ],
        ),
      ),
    );
  }

  Widget _confirmBtn() {
    return GestureDetector(
      onTap: _confirm,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF3FB838),
          borderRadius: BorderRadius.circular(2),
        ),
        child: const Text('确定',
            style: TextStyle(
                fontSize: 15,
                fontFamily: 'SourceHanSans',
                color: Colors.white)),
      ),
    );
  }

  Widget _divider() {
    return Container(
        height: 0.33,
        margin: const EdgeInsets.only(left: 12),
        color: dc(0xFFBCBCBC));
  }
}

class _rowArrow extends StatelessWidget {
  const _rowArrow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SecureImage.asset(RImg.iconAlipayMineBackBlack,
          width: 7.38, height: 12.89, fit: BoxFit.contain),
    );
  }
}
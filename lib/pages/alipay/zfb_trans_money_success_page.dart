import 'package:flutter/material.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';

/// 转账成功（zfb_act_trans_money_success.xml + ZfbTransMoneySuccessActivity）
/// 动态绑定：金额 DecimalFormat("###########0.00")、收款方名称、头像。
class ZfbTransMoneySuccessPage extends StatelessWidget {
  const ZfbTransMoneySuccessPage({
    super.key,
    required this.receive,
    required this.amount,
  });

  /// 收款方（原 receiveInfo）
  final Contact receive;

  /// 转账金额（元，原 transMoney 分）
  final String amount;

  /// 整数不带小数点（1 显示「1」），非整数保留两位小数（对标作图APK）
  String get _moneyText {
    final v = double.tryParse(amount) ?? 0;
    return fmtTransMoney(v);
  }

  /// 手机号脱敏：前3 + ****** + 后2（原 format）
  String get _maskedPhone {
    final p = receive.phone ?? '';
    if (p.length < 5) return p;
    return '${p.substring(0, 3)}******${p.substring(p.length - 2)}';
  }

  /// W（tv_name）与 X（tv_name_bottom），原 initData L63-78 三段逻辑
  String get _nameTop {
    final un = receive.name;
    final real = receive.realName ?? '';
    if (receive.phone != null && receive.phone!.isNotEmpty) {
      return real.isNotEmpty ? '$un($real)' : '$un($un)';
    }
    if (real.isNotEmpty) return '$un($real)';
    return '$un($un)';
  }

  String get _nameBottom {
    final un = receive.name;
    final real = receive.realName ?? '';
    if (receive.phone != null && receive.phone!.isNotEmpty) {
      return '$un($_maskedPhone)';
    }
    if (real.isNotEmpty) return '$un($real)';
    return '$un($un)';
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(RImg.iconAlipayPaySuccessBackBg,
                    fit: BoxFit.cover),
              ),
              // tv_finish（仅展示，原无点击事件）
              const Positioned(
                top: 55,
                right: 20,
                child: Text('完成',
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
              // NestedScrollView：bottom_toTopOf tv_finish2 + marginBottom 10
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 70,
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 62),
                      // ll_pay_tip：图标18 + 文字18sp
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(RImg.iconAlipayPaySuccessTipBg,
                              width: 18, height: 18, fit: BoxFit.contain),
                          const SizedBox(width: 3),
                          const Text('转账成功',
                              style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                      const SizedBox(height: 15),
                      // ll_successful_money：¥21×27(mt2 mr2) + 金额47sp粗
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2, right: 2),
                            child: Image.asset(RImg.iconAliMoneySymbol,
                                width: 21, height: 27, fit: BoxFit.contain),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: Text(_moneyText,
                                style: const TextStyle(
                                    fontSize: 47,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: 'AlipayNumber',
                                    height: 1.0)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _kv('收款方', _nameTop, valueSize: 15),
                      const SizedBox(height: 8),
                      _kv('付款方式', '余额宝(转出资金付款)', valueSize: 14),
                      const SizedBox(height: 12),
                      // iv_pic_tip1 + 底部白块头像/姓名
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        child: SizedBox(
                          width: double.infinity,
                          height: 111,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: Image.asset(
                                    RImg.iconAliSuccessfulTransTipBg1,
                                    fit: BoxFit.fill),
                              ),
                              // v_space：50×50 r5 白，left17 bottom17
                              Positioned(
                                left: 17,
                                bottom: 17,
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  alignment: Alignment.center,
                                  // img_icon：46×46 圆角5（Glide RoundedCorners）
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: avatarImage(receive.avatar,
                                        width: 46,
                                        height: 46,
                                        fit: BoxFit.cover),
                                  ),
                                ),
                              ),
                              // tv_name_bottom：14sp粗黑，v_space右侧9 / 顶部5
                              Positioned(
                                left: 76,
                                top: 54,
                                child: Text(_nameBottom,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        fontFamily: 'SourceHanSans')),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        child: Image.asset(RImg.iconAliSuccessfulTransTipBg2,
                            width: double.infinity, height: 250, fit: BoxFit.fill),
                      ),
                    ],
                  ),
                ),
              ),
              // tv_finish2：底部完成按钮（原 T，finish）
              Positioned(
                bottom: 15,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: Container(
                      width: 205,
                      height: 45,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        border:
                            Border.all(color: const Color(0xFF1576FF), width: 1),
                      ),
                      child: const Text('完成',
                          style: TextStyle(
                              fontSize: 18,
                              color: Color(0xFF1576FF),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String label, String value, {required double valueSize}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFFFEFFFE),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: valueSize,
                  color: const Color(0xFFFEFFFE),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/ios_preview_flag.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/pay_verify_sheet.dart';
import 'wx_money_input_page.dart';
import '../../res/app_transitions.dart';

/// 发红包结果：金额 + 祝福语（对应 et_money / et_desc）
class WxRedPacketDraft {
  final String amount;
  final String greeting;
  const WxRedPacketDraft(this.amount, this.greeting);
}

/// 微信-发红包页（对标 wei_act_create_red_packet_new.xml：
/// 单个金额 / 祝福语 / 红包封面 / 底部金额 / 塞钱进红包 / 底部提示）
class WxRedPacketCreatePage extends StatefulWidget {
  /// 欺诈风险禁止支付：true 时输完支付密码即弹欺诈风险拦截弹窗
  final bool fraudRisk;

  const WxRedPacketCreatePage({super.key, this.fraudRisk = false});

  @override
  State<WxRedPacketCreatePage> createState() => _WxRedPacketCreatePageState();
}

class _WxRedPacketCreatePageState extends State<WxRedPacketCreatePage> {
  final TextEditingController _greeting = TextEditingController();
  String _amount = '';

  void _onKey(String k) {
    setState(() {
      if (k == 'del') {
        if (_amount.isNotEmpty) {
          _amount = _amount.substring(0, _amount.length - 1);
        }
        return;
      }
      if (k == '.') {
        if (_amount.isEmpty) {
          _amount = '0.';
        } else if (!_amount.contains('.')) {
          _amount = '$_amount.';
        }
        return;
      }
      if (_amount.contains('.')) {
        final dec = _amount.split('.')[1];
        if (dec.length >= 2) return;
      }
      // 对标原 onKeyInput：仅限一个点 + 2 位小数，无其他限制
      _amount += k;
    });
  }

  /// 红色「确定」键：对标原 CreateRedPcketActivity.onKeyDoneClicked——仅关闭键盘弹层，
  /// 不触发支付（支付由「塞钱进红包」触发）
  void _onKeyDone() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop();
  }

  String get _moneyText =>
      _amount.isEmpty ? '' : (double.tryParse(_amount)?.toStringAsFixed(2) ?? _amount);

  void _submit() async {
    // 对标原 class h：金额无效（空/0/非数字）时静默无反应，不弹提示
    final v = double.tryParse(_amount);
    if (v == null || v <= 0) return;
    final g = _greeting.text.trim();
    final amount = v.toStringAsFixed(2);
    final greeting = g.isEmpty ? '恭喜发财，大吉大利' : g;
    // 面容支付验证：开关开启时先弹系统 FaceID/指纹；
    // 成功→跳过密码层；取消→中止；选「使用密码」→走原密码弹层
    final face =
        await showPayFaceVerifySheet(context, money: amount, title: '发红包');
    if (!mounted) return;
    if (face == PayVerifyResult.cancelled) return;
    // 弹密码支付层，输完6位密码后播「微信支付」加载动画
    final paid = face == PayVerifyResult.success
        ? true
        : await showAppDialog<bool>(
            context: context,
            barrierDismissible: false,
            barrierColor: const Color(0x66000000),
            // iOS：弹层贴屏幕底（键盘灰色延伸到底部手势区）
            useSafeArea: !(Platform.isIOS || kIosPreview),
            builder: (_) => Scaffold(
              backgroundColor: Colors.transparent,
              body: Column(
                children: [
                  const Spacer(),
                  _RedPacketPaySheet(amount: amount),
                ],
              ),
            ),
          );
    if (paid == true && mounted) {
      // 欺诈风险禁止支付：输完密码不扣款，弹拦截弹窗后直接返回
      if (widget.fraudRisk) {
        await showFraudRiskDialog(context);
        if (mounted) Navigator.of(context).pop();
        return;
      }
      showAppDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: const Color(0x66000000),
        builder: (_) => const WechatPayLoading(),
      );
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        Navigator.of(context).pop(); // 关闭加载动画
        Navigator.of(context).pop(WxRedPacketDraft(amount, greeting));
      }
    }
  }

  @override
  void dispose() {
    _greeting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEFEFEF),
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            StatusBarSpacer(color: dc(0xFFEFEFEF)),
            _titleBar(),
            Expanded(
              child: Column(
                children: [
                  _moneyCard(),
                  _greetingCard(),
                  _coverCard(),
                  // 原 ll_money marginTop=42dp，紧跟封面卡下方
                  const SizedBox(height: 42),
                  _bottomMoney(),
                  _createBtn(),
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.only(bottom: 15),
                    child: Text('可直接使用收到的零钱发红包',
                        style: TextStyle(
                            fontSize: 12,
                            color: dc(0xFF7C7C7C),
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 标题栏：返回 30×35 padding10 + 标题「发红包」16sp bold #171717 + 右上 3 点
  Widget _titleBar() {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Positioned(
            left: 5,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 30,
                  height: 35,
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(da(RImg.icBack), fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Center(
            child: Text('发红包',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF171717),
                    fontFamily: 'WeChatSans',
                    fontFamilyFallback: ['SourceHanSans'])),
          ),
          Positioned(
            right: 15,
            top: 0,
            bottom: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (_) => Container(
                  width: 2.74,
                  height: 2.74,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                      color: dc(0xFF1A1A1A), shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 单个金额卡：50dp 高，marginH15 marginTop15，圆角8 白底
  // 点击弹出键盘弹层（对标原版 WechatTransMoneyDialog：点 et_money 金额区弹出、无遮罩变暗、点外取消）
  Widget _moneyCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showMoneyKeyboard,
      child: Container(
        height: 50,
        margin: const EdgeInsets.fromLTRB(15, 15, 15, 0),
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const SizedBox(width: 10),
            Text('单个金额',
                style: TextStyle(
                    fontSize: 15,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 15, right: 17),
                child: Text(
                  _amount.isEmpty ? '¥0.00' : '¥$_moneyText',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      fontSize: 15,
                      color: dc(0xFF333333),
                      fontFamily: 'WeChatSans',
                      fontFamilyFallback: ['SourceHanSans']),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 键盘弹层（对标原版 WechatTransMoneyDialog：贴底弹出、无遮罩变暗、点外取消）
  void _showMoneyKeyboard() {
    HapticFeedback.selectionClick();
    showAppSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (_) => WxMoneyKeyboard(
        onKey: _onKey,
        onDone: _onKeyDone,
        actionAsset: RImg.iconWechatKeyboardDrawRed,
      ),
    );
  }

  // 祝福语卡：65dp 高，marginH15 marginTop15，圆角8 白底 + emoji 图标
  Widget _greetingCard() {
    return Container(
      height: 65,
      margin: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _greeting,
              maxLines: 1,
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF333333),
                  fontFamily: 'WeChatSans',
                  fontFamilyFallback: ['SourceHanSans']),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 20),
                hintText: '恭喜发财，大吉大利',
                hintStyle: TextStyle(
                    fontSize: 15,
                    color: dc(0xFFA7A7A7),
                    fontFamily: 'WeChatSans',
                    fontFamilyFallback: ['SourceHanSans']),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Image.asset(da(RImg.icWechatRedPacketEmojiTipBg),
                width: 23, height: 22, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  // 红包封面卡：50dp 高，marginH15 marginTop15，圆角8 白底 + 箭头
  // （原布局封面行无 id、无点击事件，纯展示）
  Widget _coverCard() {
    return Container(
      height: 50,
      margin: const EdgeInsets.fromLTRB(15, 15, 15, 0),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Text('红包封面',
              style: TextStyle(
                  fontSize: 15,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Image.asset(RImg.iconArrawRight,
                width: 6, height: 12, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  // 底部金额：¥ 文字 + 金额(43sp bold，基线对齐，两位小数)
  Widget _bottomMoney() {
    final text = _moneyText.isEmpty ? '0.00' : _moneyText;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text('¥',
            style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: dc(0xFF333333),
                fontFamily: 'WeChatSans',
                fontFamilyFallback: ['SourceHanSans'])),
        const SizedBox(width: 5),
        Text(text,
            style: TextStyle(
                fontSize: 43,
                height: 1.05,
                fontWeight: FontWeight.bold,
                color: dc(0xFF333333),
                fontFamily: 'WeChatSans',
                fontFamilyFallback: ['SourceHanSans'])),
      ],
    );
  }

  // 塞钱进红包按钮：165×43 圆角8 #fff35a52 白字 16dip
  Widget _createBtn() {
    return GestureDetector(
      onTap: _submit,
      child: Container(
        width: 165,
        height: 43,
        margin: const EdgeInsets.only(top: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF35A52),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('塞钱进红包',
            style: TextStyle(
                fontSize: 17,
                color: Colors.white,
                fontFamily: 'WeChatSans',
                fontFamilyFallback: ['SourceHanSans'])),
      ),
    );
  }
}

/// 红包支付密码弹层（对标 dialog_wechat_trans_money_pay.xml 的红包版）
class _RedPacketPaySheet extends StatefulWidget {
  final String amount;
  const _RedPacketPaySheet({required this.amount});

  @override
  State<_RedPacketPaySheet> createState() => _RedPacketPaySheetState();
}

class _RedPacketPaySheetState extends State<_RedPacketPaySheet> {
  String _pwd = '';

  void _onKey(String k) {
    setState(() {
      if (k == 'del') {
        if (_pwd.isNotEmpty) _pwd = _pwd.substring(0, _pwd.length - 1);
      } else if (k != '.' && k != 'done' && _pwd.length < 6) {
        _pwd += k;
      }
    });
    if (_pwd.length == 6) {
      // 输完6位密码 → 关闭密码弹层返回 true，由调用方播加载动画
      Navigator.of(context).pop(true);
    }
  }

  /// iOS 布局：按原IPA截图（1206×2622 @3x，÷1.117 换算回设计值）像素级对标——
  /// ×关闭 / 「微信红包」标题 / 大金额 / 分割线 / 付款方式+更改 / 零钱黄卡绿勾 /
  /// 6格密码框 / #ECEDEE 键盘（底部手势区同色）
  Widget _ios() {
    final kKbd = dc(0xFFECEDEE);
    return Container(
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ×：glyph 12pt @ left23.7pt top25.3pt（相对弹层顶）
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 21,
                height: 21,
                margin: const EdgeInsets.only(left: 16, top: 18),
                padding: const EdgeInsets.all(5),
                child: ColorFiltered(
                  colorFilter:
                      ColorFilter.mode(dc(0xFF333333), BlendMode.srcIn),
                  child: Image.asset(RImg.iconDialogTransMoneyClose,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          // 标题：16pt 纯黑 medium
          Text('微信红包',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 14),
          // 金额：¥ 与数字同高 + 32 bold 纯黑（基线对齐）
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('¥',
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF000000),
                      fontFamily: 'WeChatSans',
                      fontFamilyFallback: ['SourceHanSans'])),
              const SizedBox(width: 3),
              Text(widget.amount,
                  style: TextStyle(
                      fontSize: 32,
                      height: 1.15,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF000000),
                      fontFamily: 'WeChatSans',
                      fontFamilyFallback: ['SourceHanSans'])),
            ],
          ),
          // 分割线 #E5E5E5，左右内缩 25pt
          Container(
            margin: const EdgeInsets.only(left: 22, right: 22, top: 20),
            height: 0.5,
            color: dc(0xFFE5E5E5),
          ),
          // 付款方式 + 更改⌄：13pt #707070
          Padding(
            padding: const EdgeInsets.only(left: 22, right: 22, top: 14),
            child: Row(
              children: [
                Text('付款方式',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: dc(0xFF707070),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                Text('更改',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: dc(0xFF707070),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 5),
                Transform.rotate(
                  angle: 3.1415926 / 2, // rotation 90°
                  child: Image.asset(RImg.iconArrawRight,
                      width: 5, height: 10, fit: BoxFit.contain),
                ),
              ],
            ),
          ),
          // 零钱黄卡：#FEF9E7 高56pt 左右25pt 圆角3pt，金币19pt + 零钱13pt + 绿勾
          Container(
            margin: const EdgeInsets.only(left: 22, right: 22, top: 12),
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF9E7),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14.5),
                Image.asset(RImg.iconWechatLooseChange,
                    width: 17, height: 17, fit: BoxFit.contain),
                const SizedBox(width: 10),
                Text('零钱',
                    style: TextStyle(
                        fontSize: 11.5,
                        color: dc(0xFF707070),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 22),
                  child: Image.asset(RImg.iconWechatPayTypeSelectTipBg,
                      width: 11, height: 11, fit: BoxFit.contain),
                ),
              ],
            ),
          ),
          // 6 格密码框：46pt 方格 #F2F2F2 圆角3pt，间距8.3pt，左右43pt
          Container(
            height: 41,
            margin: const EdgeInsets.only(left: 34, right: 34, top: 21),
            child: Row(
              children: List.generate(6, (i) {
                final filled = i < _pwd.length;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3.7),
                    decoration: BoxDecoration(
                      color: dc(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    alignment: Alignment.center,
                    child: filled
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: dc(0xFF000000),
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 22),
          // 键盘 + 底部手势区（同为 #ECEDEE）
          Container(
            color: kKbd,
            child: SafeArea(
              top: false,
              child: WxPwdLetterKeyboard(onKey: _onKey),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS || kIosPreview) return _ios();
    return Container(
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 25,
                height: 25,
                margin: const EdgeInsets.only(left: 15, top: 15),
                padding: const EdgeInsets.all(5),
                child: ColorFiltered(
                  colorFilter:
                      ColorFilter.mode(dc(0xFF333333), BlendMode.srcIn),
                  child: Image.asset(RImg.iconDialogTransMoneyClose,
                      fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('微信红包',
                  style: TextStyle(
                      fontSize: 17,
                      color: dc(0xFF333333),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 6),
              Text('¥',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF333333),
                      fontFamily: 'WeChatSans',
                      fontFamilyFallback: ['SourceHanSans'])),
              const SizedBox(width: 3),
              Text(widget.amount,
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF333333),
                      fontFamily: 'WeChatSans',
                      fontFamilyFallback: ['SourceHanSans'])),
            ],
          ),
          Container(
            margin: const EdgeInsets.only(left: 20, right: 20, top: 18),
            height: 0.5,
            color: dc(0xFFE2E2E2),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 13),
            child: Row(
              children: [
                Text('支付方式',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF707070),
                        fontFamily: 'SourceHanSans')),
                Spacer(),
                Text('零钱',
                    style: TextStyle(
                        fontSize: 13,
                        color: dc(0xFF707070),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          // 6 格密码
          Container(
            height: 45,
            margin: const EdgeInsets.only(left: 50, right: 50, top: 18),
            child: Row(
              children: List.generate(6, (i) {
                final filled = i < _pwd.length;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(3.5),
                    decoration: BoxDecoration(
                      color: dc(0xFFEDEDED),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    alignment: Alignment.center,
                    child: filled
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: dc(0xFF000000),
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                  ),
                );
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: WxPwdLetterKeyboard(onKey: _onKey),
          ),
          SafeArea(top: false, child: const SizedBox.shrink()),
        ],
      ),
    );
  }
}


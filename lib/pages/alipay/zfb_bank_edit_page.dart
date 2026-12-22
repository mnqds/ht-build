import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/wx_bank_list.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/secure_assets.dart';

/// 原IPA「添加银行」页（仅iOS端，从支付密码弹窗银行卡行进入）：
/// 导航（取消/添加银行/完成）+ 表单两行（银行名称/银行卡后四位）
/// + 常用银行列表（原APK h90.smali 同款银行数组，选中橙√），完成回写 store。
/// 像素参数实测自原IPA截图（1206×2622 @3x）。
class ZfbBankEditPage extends StatefulWidget {
  const ZfbBankEditPage({super.key});

  @override
  State<ZfbBankEditPage> createState() => _ZfbBankEditPageState();
}

class _ZfbBankEditPageState extends State<ZfbBankEditPage> {
  static const _orange = Color(0xFFFF6A00); // 支付宝橙（选中√）

  late String _bank =
      ZfbThemeStore.instance.blackBankName; // 当前选中银行（进页取 store）
  late final TextEditingController _last4Ctrl = TextEditingController(
      text: ZfbThemeStore.instance.blackBankLast4);

  @override
  void dispose() {
    _last4Ctrl.dispose();
    super.dispose();
  }

  void _done() {
    final last4 = _last4Ctrl.text.trim();
    ZfbThemeStore.instance.setBlackBank(
      name: _bank,
      last4: last4.length == 4 ? last4 : null,
    );
    Navigator.of(context).pop();
  }

  /// 表单行：左标签 + 右侧值/输入（行高38，分割线左缩进15）
  Widget _formRow(String label, Widget right, {bool divide = true}) {
    return Column(children: [
      SizedBox(
        height: 38,
        child: Row(children: [
          const SizedBox(width: 15),
          Text(label,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF1A1A1A),
                  fontFamily: 'SourceHanSans')),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: right),
          ),
          const SizedBox(width: 15),
        ]),
      ),
      if (divide)
        Container(
            height: 0.5,
            margin: const EdgeInsets.only(left: 15),
            color: const Color(0xFFE5E5E5)),
    ]);
  }

  /// 银行列表行：logo 24 + 名称 15sp + 选中橙√（行高44）
  Widget _bankRow(int i) {
    final (name, logo) = kWxBankList[i];
    final selected = name == _bank;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _bank = name),
      child: SizedBox(
        height: 44,
        child: Row(children: [
          const SizedBox(width: 15),
          SecureImage.asset(logo, width: 24, height: 24, fit: BoxFit.contain),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name,
                style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'SourceHanSans')),
          ),
          if (selected)
            Container(
              width: 18,
              height: 18,
              margin: const EdgeInsets.only(right: 15),
              decoration:
                  const BoxDecoration(color: _orange, shape: BoxShape.circle),
              child: const Icon(Icons.check,
                  size: 13, color: Colors.white),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      body: Column(
        children: [
          // 状态栏 + 导航（取消/添加银行/完成，灰底）
          Container(
            color: const Color(0xFFEDEDED),
            child: Column(children: [
              SizedBox(height: MediaQuery.of(context).padding.top),
              SizedBox(
                height: 44,
                child: Stack(children: [
                  const Center(
                    child: Text('添加银行',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                            fontFamily: 'SourceHanSans')),
                  ),
                  Positioned(
                    left: 6,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        alignment: Alignment.center,
                        child: const Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    top: 0,
                    bottom: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _done,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        alignment: Alignment.center,
                        child: const Text('完成',
                            style: TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          // 表单白卡：银行名称 / 银行卡后四位
          Container(
            color: Colors.white,
            child: Column(children: [
              _formRow('银行名称',
                  Text(_bank,
                      style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans'))),
              _formRow(
                  '银行卡后四位',
                  TextField(
                    controller: _last4Ctrl,
                    textAlign: TextAlign.right,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                        fontSize: 15,
                        color: Color(0xFF1A1A1A),
                        fontFamily: 'AlipayNumber'),
                    decoration: const InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      counterText: '',
                      hintText: '请输入卡号后四位',
                      hintStyle: TextStyle(
                          fontSize: 15,
                          color: Color(0xFFBBBBBB),
                          fontFamily: 'SourceHanSans'),
                    ),
                  )),
            ]),
          ),
          // 常用银行灰条
          Container(
            color: const Color(0xFFEDEDED),
            padding: const EdgeInsets.fromLTRB(15, 7, 15, 7),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('常用银行',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.black.withValues(alpha: 0.45),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          // 银行列表
          Expanded(
            child: Container(
              color: Colors.white,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: kWxBankList.length,
                separatorBuilder: (_, __) => Container(
                    height: 0.5,
                    margin: const EdgeInsets.only(left: 51),
                    color: const Color(0xFFE5E5E5)),
                itemBuilder: (_, i) => _bankRow(i),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 基金编辑（zfb_act_fund_edit.xml）
class ZfbFundEditPage extends StatefulWidget {
  const ZfbFundEditPage({super.key});

  @override
  State<ZfbFundEditPage> createState() => _ZfbFundEditPageState();
}

class _ZfbFundEditPageState extends State<ZfbFundEditPage> {
  bool _wealth = false;
  bool _gold = false;
  bool _invest = false;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
                        child: Text('必填',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF060708),
                                fontFamily: 'SourceHanSans')),
                      ),
                      _label('请输入基金代码'),
                      _field(hint: '请输入基金编号'),
                      _label('基金名称'),
                      _field(hint: '请输入基金名称'),
                      _label('资产总金额(元)'),
                      _field(hint: '请输入金额', number: true),
                      _label('持有收益率(%)'),
                      _field(hint: '持有收益率（可为负数）', number: true),
                      _label('昨日收益(元)'),
                      _field(hint: '昨日收益', number: true),
                      Container(height: 14, color: const Color(0xFFEDEDED)),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(10, 18, 10, 0),
                        child: Text('选填',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF060708),
                                fontFamily: 'SourceHanSans')),
                      ),
                      const SizedBox(height: 16),
                      _switchRow('富国基金财富号', _wealth,
                          (v) => setState(() => _wealth = v)),
                      _switchRow('黄金精选', _gold,
                          (v) => setState(() => _gold = v)),
                      _switchRow('基金定投', _invest,
                          (v) => setState(() => _invest = v)),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(10, 19, 10, 0),
                        child: Row(
                          children: [
                            Text('系统消息',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF000000),
                                    fontFamily: 'SourceHanSans')),
                            Text('（二选一）',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF999999),
                                    fontFamily: 'SourceHanSans')),
                          ],
                        ),
                      ),
                      _label('产品月报'),
                      _field(hint: '产品月报（与市场解读只能选其一）'),
                      _label('市场解读'),
                      _field(hint: '市场解读（与产品月报只能选其一）'),
                      Container(
                        margin: const EdgeInsets.fromLTRB(19, 20, 19, 20),
                        height: 38,
                        width: double.infinity,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF217DFF),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text('保存',
                            style: TextStyle(
                                fontSize: 19,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      ),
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

  Widget _titleBar() {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(RImg.icBack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('基金',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 19, 10, 0),
      child: Text(text,
          style: const TextStyle(
              fontSize: 13, color: Color(0xFF000000), fontFamily: 'SourceHanSans')),
    );
  }

  Widget _field({required String hint, bool number = false}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: TextField(
            keyboardType: number ? TextInputType.number : TextInputType.text,
            style: const TextStyle(
                fontSize: 13, color: Colors.black, fontFamily: 'SourceHanSans'),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: const TextStyle(
                  fontSize: 13, color: Color(0xFF999999), fontFamily: 'SourceHanSans'),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: const Color(0xFFF1F2F6),
        ),
      ],
    );
  }

  Widget _switchRow(String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Container(
            width: 15,
            height: 15,
            decoration: BoxDecoration(
              color: const Color(0xFFEBEBEB),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF000000), fontFamily: 'SourceHanSans')),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF217DFF),
          ),
        ],
      ),
    );
  }
}

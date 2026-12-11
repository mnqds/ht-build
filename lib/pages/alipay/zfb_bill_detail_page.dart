import 'dart:math';

import 'package:flutter/material.dart';
import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxTimeSelect;
import '../../widgets/common/wx_edit_dialog.dart' show showWxEditTextDialog;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/app_transitions.dart';

/// 账单详情（zfb_act_bill_detail.xml + ZfbBillDetailActivity）
/// 收入：时间标签=创建时间、隐藏付款方式行、金额前缀+；支出：支付时间、显示付款方式、前缀-
/// 底部服务条 2 列网格（item_zfb_bill_detail_sever：icon15 + 13sp #0b3c80）
class ZfbBillDetailPage extends StatefulWidget {
  final ZfbBill bill;
  const ZfbBillDetailPage({super.key, required this.bill});

  @override
  State<ZfbBillDetailPage> createState() => _ZfbBillDetailPageState();
}

class _ZfbBillDetailPageState extends State<ZfbBillDetailPage> {
  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _black = Color(0xFF222222);

  late int _money = widget.bill.money; // 分
  late int _time = widget.bill.transferTime; // ms
  late String _payNote = widget.bill.payNote.isEmpty
      ? '转账红包'
      : widget.bill.payNote; // u0 账单分类
  String _remark = '转账'; // H0 转账备注
  String _account = '123'; // p0 对方账户（原 masking 异常始终回落 XML 默认 123）
  bool _include = true; // U 计入收支
  late final String _orderNumber = _genOrder(); // E0

  bool get _income => widget.bill.changeType == 1;

  /// 原 E0：transactionNumber 空 → getMillon17(time)=yyyyMMdd + getRandom(24)
  String _genOrder() {
    final d = DateTime.fromMillisecondsSinceEpoch(widget.bill.transferTime);
    final p = (int v) => v.toString().padLeft(2, '0');
    final head = '${d.year}${p(d.month)}${p(d.day)}';
    final rnd = Random(widget.bill.transferTime);
    final sb = StringBuffer(head);
    for (var i = 0; i < 24; i++) {
      sb.write(rnd.nextInt(10));
    }
    return sb.toString();
  }

  /// 原 initData：底部服务条按 type/changeType 组合
  List<(String, String)> get _servers {
    const t1 = RImg.iconAlipayBillDetailTip1,
        t2 = RImg.iconAlipayBillDetailTip2,
        t3 = RImg.iconAlipayBillDetailTip3,
        t4 = RImg.iconAlipayBillDetailTip4,
        t5 = RImg.iconAlipayBillDetailTip5;
    if (widget.bill.type == 2) {
      return _income
          ? [(t1, '查看往来记录'), (t3, '往来流水证明'), (t4, '申请电子回单'), (t5, '对此订单有疑问')]
          : [
              (t1, '查看往来记录'),
              (t3, '往来流水证明'),
              (t4, '申请电子回单'),
              (t5, '对此订单有疑问'),
              (t2, '转账凭证')
            ];
    }
    if (widget.bill.type == 1) {
      return _income
          ? [(t1, '查看往来记录'), (t3, '往来流水证明'), (t4, '申请电子回单'), (t5, '对此订单有疑问')]
          : [(t5, '对此订单有疑问')];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFF5F5F5)),
              _titleBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _infoCard(),
                      _manageCard(),
                      const SizedBox(height: 30),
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

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(RImg.icAlipayLeftArrow,
                  width: 10, height: 30, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 5),
          const Text('账单详情',
              style: TextStyle(
                  fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _infoCard() {
    final b = widget.bill;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.only(bottom: 27),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // P：type1→hongbao；type2→billHead 圆形（空→默认图）
          b.type == 1
              ? Image.asset(RImg.hongbao, width: 38, height: 38, fit: BoxFit.contain)
              : (b.head.isEmpty
                  ? Image.asset(RImg.iconMainLoginDefaultImage,
                      width: 38, height: 38, fit: BoxFit.contain)
                  : ClipOval(child: avatarImage(b.head, width: 38, height: 38))),
          const SizedBox(height: 10),
          Text(b.title,
              style: const TextStyle(
                  fontSize: 15, color: _black, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 12),
          // D0：±金额（点击编辑）
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showZfbMoneyEdit(context,
                title: '金额',
                hint: '请输入金额',
                onSure: (fen) => setState(() => _money = fen)),
            child: Text(
                '${_income ? '+' : '-'}${ZfbThemeStore.fmtMoney(_money)}',
                style: const TextStyle(
                    fontSize: 31, color: Colors.black, fontFamily: 'AlipayNumber')),
          ),
          const SizedBox(height: 5),
          const Text('交易成功',
              style: TextStyle(
                  fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 24),
          // 时间行：支出=支付时间 / 收入=创建时间（点击时间选择）
          _kvTap(_income ? '创建时间' : '支付时间', ZfbBillStore.fmtFull(_time),
              onTap: () => showWxTimeSelect(context,
                  title: '发送时间',
                  onSelected: (dt) =>
                      setState(() => _time = dt.millisecondsSinceEpoch))),
          // 付款方式行：仅支出显示（t0/r0/s0 VISIBLE）
          if (!_income) ...[
            const SizedBox(height: 16),
            _kvArrow('付款方式', '余额'),
          ],
          const SizedBox(height: 18),
          // 转账备注（H0 点击编辑备注）
          _kvTap('转账备注', _remark, onTap: () async {
            final r = await showWxEditTextDialog(context,
                title: '备注', initial: _remark, hint: '请输入备注', appendColon: false);
            if (r != null && r.isNotEmpty) setState(() => _remark = r);
          }),
          const SizedBox(height: 18),
          _kvTap('对方账户', _account, onTap: () async {
            final r = await showWxEditTextDialog(context,
                title: '对方账户', initial: _account, hint: '请输入对方账户', appendColon: false);
            if (r != null && r.isNotEmpty) setState(() => _account = r);
          }),
          // 服务推荐：type1/2 显示（P0/R0 VISIBLE）
          if (b.type == 1 || b.type == 2) ...[
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('服务推荐',
                      style: TextStyle(
                          fontSize: 13, color: _gray, fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 9),
                  Container(
                    height: 40,
                    margin: const EdgeInsets.only(right: 3),
                    padding: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F7FA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('恭喜你有6元转账保障福利待领取！',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF144174),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ColorFiltered(
                            colorFilter: const ColorFilter.mode(
                                Color(0xFF144174), BlendMode.srcIn),
                            child: Image.asset(RImg.iconArrawRight,
                                width: 10, height: 10, fit: BoxFit.contain),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          // 订单号（E0，lineSpacingExtra 5）
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                    width: 88,
                    child: Text('订单号',
                        style: TextStyle(
                            fontSize: 13,
                            color: _gray,
                            fontFamily: 'SourceHanSans'))),
                Expanded(
                    child: Text(_orderNumber,
                        style: const TextStyle(
                            fontSize: 13,
                            color: _black,
                            height: 1.6,
                            fontFamily: 'SourceHanSans'))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 88,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: _gray, fontFamily: 'SourceHanSans'))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, color: _black, fontFamily: 'SourceHanSans'))),
        ],
      ),
    );
  }

  Widget _kvTap(String label, String value, {required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: _kv(label, value),
    );
  }

  Widget _kvArrow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 88,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: _gray, fontFamily: 'SourceHanSans'))),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, color: _black, fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Image.asset(RImg.iconArrawRight,
                width: 10, height: 10, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _manageCard() {
    final servers = _servers;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 12, top: 10),
            child: Text('账单管理',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF313131),
                    fontFamily: 'SourceHanSans')),
          ),
          Container(
            height: 40,
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F6ED),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text('为您统计了最近的花费趋势，去看看分析吧~',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB3924F),
                          fontFamily: 'SourceHanSans')),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                        Color(0xFFB3924F), BlendMode.srcIn),
                    child: Image.asset(RImg.iconArrawRight,
                        width: 10, height: 10, fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
          // 账单分类（z0 点击 → 账单类型 wheel 选择）
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _choosePayNote,
            child: _cell('账单分类', _payNote),
          ),
          _cell('标签和备注', '添加'),
          // 计入收支（U 点击切换开关图）
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _include = !_include),
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('计入收支',
                        style: TextStyle(
                            fontSize: 13, color: _black, fontFamily: 'SourceHanSans')),
                  ),
                  Image.asset(
                      _include
                          ? RImg.icAlipayBillDetailIncludeSwitchOpen
                          : RImg.icAlipayBillDetailIncludeSwitchClose,
                      width: 32,
                      height: 40,
                      fit: BoxFit.contain),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.only(left: 12, right: 12, top: 10),
            color: const Color(0xFFF1F1F1),
          ),
          // recycle_view：GridLayoutManager(2)，item 34h
          if (servers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 160 / 34,
                padding: EdgeInsets.zero,
                children: [
                  for (final s in servers)
                    SizedBox(
                      height: 34,
                      child: Row(
                        children: [
                          Image.asset(s.$1,
                              width: 15, height: 15, fit: BoxFit.contain),
                          const SizedBox(width: 8),
                          Text(s.$2,
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF0B3C80),
                                  fontFamily: 'SourceHanSans')),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 原 dialog_zfb_bill_type_choice：wheel 100dp + 取消/确定
  Future<void> _choosePayNote() async {
    const types = [
      '转账红包', '餐饮美食', '服饰美容', '生活日用', '日常缴费', '交通出行', '通讯物流', '休闲娱乐',
      '住房物业', '医疗保健', '文教娱乐', '汽车用品', '金融保险', '运动户外', '母婴亲子',
      '宠物生活', '旅游度假', '数码家电', '生活服务', '其他',
    ];
    var idx = types.indexOf(_payNote);
    if (idx < 0) idx = 0;
    final ctrl = FixedExtentScrollController(initialItem: idx);
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 100,
              child: ListWheelScrollView.useDelegate(
                controller: ctrl,
                itemExtent: 34,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (i) => idx = i,
                childDelegate: ListWheelChildListDelegate(
                  children: [
                    for (final t in types)
                      Center(
                        child: Text(t,
                            style: const TextStyle(
                                fontSize: 15,
                                color: Colors.black,
                                fontFamily: 'SourceHanSans')),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(ctx, false),
                    child: const SizedBox(
                      height: 50,
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.pop(ctx, true),
                    child: const SizedBox(
                      height: 50,
                      child: Center(
                        child: Text('确定',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok == true) setState(() => _payNote = types[idx]);
  }

  Widget _cell(String label, String value) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: _black, fontFamily: 'SourceHanSans')),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, color: _gray, fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          Image.asset(RImg.iconArrawRight, width: 10, height: 12, fit: BoxFit.contain),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}

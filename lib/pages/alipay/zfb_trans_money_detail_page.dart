import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_scale.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 转账-账单详情（zfb_act_trans_money_detail.xml + ZfbTransMoneyDetailActivity）
class ZfbTransMoneyDetailPage extends StatefulWidget {
  final bool myself; // 原 myself：senderId == ownerId
  final String amount; // 元（原始字符串）
  final String note; // msgContent
  final Contact peer;
  final DateTime createTime;
  final String orderNo; // linkTitle，空=自动生成
  final String payMethod; // linkPic，空=余额
  final String billType; // msgContent2，空=转账红包

  /// 仅传本次确实修改的字段（null=未改动，原 updateInfo 逐列 update）
  final void Function(String? note, String? orderNo, String? payMethod,
      String? billType, DateTime? time)? onUpdate;

  /// mn2 弹窗确定：更新对方账号+手机号
  final void Function(String name, String phone)? onAccountUpdate;

  const ZfbTransMoneyDetailPage({
    super.key,
    required this.myself,
    required this.amount,
    required this.note,
    required this.peer,
    required this.createTime,
    required this.orderNo,
    required this.payMethod,
    required this.billType,
    this.onUpdate,
    this.onAccountUpdate,
  });

  static const Color _gray = Color(0xFF8A8A8A);
  static const Color _black = Color(0xFF222222);

  @override
  State<ZfbTransMoneyDetailPage> createState() =>
      _ZfbTransMoneyDetailPageState();
}

class _ZfbTransMoneyDetailPageState extends State<ZfbTransMoneyDetailPage> {
  /// 原随机账户池（nextInt(9) 取前 9 个）
  static const List<String> _randomAccounts = [
    '13100000001', '13200000002', '13300000003', '13400000004',
    '13500000005', '13600000006', '13700000007', '13800000008',
    '13900000009', '15100000010',
  ];

  /// pn2 账单分类滚轮
  static const List<String> _billTypes = [
    '转账红包', '餐饮美食', '服饰美容', '生活日用', '日常缴费',
    '交通出行', '通讯物流', '休闲娱乐', '医疗保健', '住房物业',
    '文体教育', '金融保险', '信用借还', '人情往来', '公益慈善',
    '经营所得', '职业酬劳', '奖金红包', '其他',
  ];

  late String _name;
  late String _phone;
  late String _note;
  late String _orderNo;
  late String _payMethod;
  late String _billType;
  DateTime _time = DateTime.now();
  bool _isInclude = true; // 原 isInclude 默认 true
  late final String _accountTip; // 对方账户掩码（初始化后固定）

  @override
  void initState() {
    super.initState();
    _name = widget.peer.displayName;
    _phone = widget.peer.phone ?? '';
    _note = _initNote();
    _orderNo = widget.orderNo.isNotEmpty
        ? widget.orderNo
        : _genOrderNo();
    _payMethod =
        widget.payMethod.isNotEmpty ? widget.payMethod : '余额';
    _billType =
        widget.billType.isNotEmpty ? widget.billType : '转账红包';
    _accountTip = _maskAccount();
  }

  String _initNote() {
    if (widget.note.isNotEmpty) return widget.note;
    // b runnable L133-142：无备注时 自己→转账给{userName}，对方→转账给你
    return widget.myself ? '转账给${widget.peer.displayName}' : '转账给你';
  }

  /// 原订单号：yyyyMMdd + 24 位随机数字
  String _genOrderNo() {
    final now = DateTime.now();
    final p = (int v) => v.toString().padLeft(2, '0');
    final head =
        '${now.year}${p(now.month)}${p(now.day)}';
    final r = Random();
    final tail = List.generate(24, (_) => r.nextInt(10)).join();
    return head + tail;
  }

  /// L143-149：有手机号用手机号 3******2，否则随机账户池
  String _maskAccount() {
    String src = _phone;
    if (src.isEmpty) {
      src = _randomAccounts[Random().nextInt(9)];
    }
    return '${widget.peer.displayName} '
        '${src.substring(0, 3)}******${src.substring(src.length - 2)}';
  }

  /// DecimalFormat("###,###,###,##0.00")，L116-127：<=0 → +0.00
  String get _amountText {
    final v = double.tryParse(widget.amount) ?? 0;
    if (v <= 0) return '+0.00';
    final f = v.toStringAsFixed(2);
    final parts = f.split('.');
    final digits = parts[0];
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      buf.write(digits[i]);
      final rem = digits.length - i - 1;
      if (rem > 0 && rem % 3 == 0) buf.write(',');
    }
    return '${widget.myself ? '-' : '+'}${buf.toString()}.${parts[1]}';
  }

  /// k12.f = yyyy-MM-dd HH:mm:ss
  String _fmtTime(DateTime t) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${p(t.month)}-${p(t.day)} '
        '${p(t.hour)}:${p(t.minute)}:${p(t.second)}';
  }

  void _pushUpdate({
    String? note,
    String? orderNo,
    String? payMethod,
    String? billType,
    DateTime? time,
  }) {
    widget.onUpdate?.call(note, orderNo, payMethod, billType, time);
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
                      if (widget.myself) const SizedBox(height: 50),
                    ],
                  ),
                ),
              ),
              // rl_bottom：仅自己发出的转账显示「再转一笔」（原无点击事件）
              if (widget.myself) _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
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
                child: SecureImage.asset(RImg.icAlipayLeftArrow,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 35),
              child: Text('账单详情',
                  style: TextStyle(
                      fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
            ),
          ),
          const Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: 12),
              child: Text('全部账单',
                  style: TextStyle(
                      fontSize: 17, color: Colors.black, fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.fromLTRB(10, 20, 10, 27),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          // Glide circleCrop 圆形头像
          ClipOval(
            child: avatarImage(widget.peer.avatar,
                width: 38, height: 38, fit: BoxFit.cover),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_name,
                  style: const TextStyle(
                      fontSize: 15,
                      color: ZfbTransMoneyDetailPage._black,
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 3),
              SecureImage.asset(RImg.iconArrawRight,
                  width: 6, height: 10, fit: BoxFit.contain),
            ],
          ),
          const SizedBox(height: 12),
          Text(_amountText,
              style: const TextStyle(
                  fontSize: 31,
                  color: Colors.black,
                  fontFamily: 'AlipayNumber')),
          const SizedBox(height: 5),
          const Text('交易成功',
              style: TextStyle(
                  fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 24),
          // 创建时间 → TimeSelectDialog「转账时间」
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickTime,
            child: _kv('创建时间', _fmtTime(_time)),
          ),
          const SizedBox(height: 13),
          // 付款方式行：仅自己转账显示（对方 R GONE）
          if (widget.myself)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pickPayMethod,
              child: _kvArrow('付款方式', _payMethod),
            ),
          if (widget.myself) const SizedBox(height: 18),
          // 转账备注 → EditNameDialog「备注」
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _editNote,
            child: _kv('转账备注', _note),
          ),
          const SizedBox(height: 18),
          // 对方账户 → mn2 账号信息编辑弹窗
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _editAccount,
            child: _kv('对方账户', _accountTip),
          ),
          const SizedBox(height: 18),
          _recommendService(),
          const SizedBox(height: 18),
          // 订单号 → EditNameDialog type1 数字键盘
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _editOrderNo,
            child: _kv('订单号', _orderNo),
          ),
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
            width: 88,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    color: ZfbTransMoneyDetailPage._gray,
                    fontFamily: 'SourceHanSans'))),
        Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    color: ZfbTransMoneyDetailPage._black,
                    fontFamily: 'SourceHanSans'))),
      ],
    );
  }

  Widget _kvArrow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
            width: 88,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    color: ZfbTransMoneyDetailPage._gray,
                    fontFamily: 'SourceHanSans'))),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                color: ZfbTransMoneyDetailPage._black,
                fontFamily: 'SourceHanSans')),
        const SizedBox(width: 8),
        SecureImage.asset(RImg.iconArrawRight,
            width: 10, height: 12, fit: BoxFit.contain),
      ],
    );
  }

  Widget _recommendService() {
    // ll_recommend_1：label 行 + 9dp + 通栏信息框（非并排）
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('推荐服务',
            style: TextStyle(
                fontSize: 13,
                color: ZfbTransMoneyDetailPage._gray,
                fontFamily: 'SourceHanSans')),
        const SizedBox(height: 9),
        Container(
          height: 40,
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
                child: SecureImage.asset(RImg.iconArrawRight,
                    width: 10, height: 10, fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _manageCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text('账单管理',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF313131),
                    fontFamily: 'SourceHanSans')),
          ),
          Container(
            height: 40,
            margin: const EdgeInsets.only(top: 12),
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
                  child: SecureImage.asset(RImg.iconArrawRight,
                      width: 10, height: 10, fit: BoxFit.contain),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 账单分类 → pn2 滚轮选择
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickBillType,
            child: _cell('账单分类', _billType),
          ),
          _cell('标签和备注', '添加'),
          _switchCell(),
          Container(height: 1, color: const Color(0xFFF1F1F1)),
          const SizedBox(height: 10),
          _serviceGrid(),
        ],
      ),
    );
  }

  Widget _cell(String label, String value) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    color: ZfbTransMoneyDetailPage._black,
                    fontFamily: 'SourceHanSans')),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  color: ZfbTransMoneyDetailPage._gray,
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 5),
          SecureImage.asset(RImg.iconArrawRight,
              width: 10, height: 12, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _switchCell() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _isInclude = !_isInclude),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            const Expanded(
              child: Text('计入收支',
                  style: TextStyle(
                      fontSize: 13,
                      color: ZfbTransMoneyDetailPage._black,
                      fontFamily: 'SourceHanSans')),
            ),
            SecureImage.asset(
              _isInclude
                  ? RImg.icAlipayBillDetailIncludeSwitchOpen
                  : RImg.icAlipayBillDetailIncludeSwitchClose,
              width: 32,
              height: 45,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  /// initRecy：自己 [1,3,4,5,2]，对方 [1,3,4,5]；2 列网格行高 34
  Widget _serviceGrid() {
    final items = widget.myself ? const [1, 3, 4, 5, 2] : const [1, 3, 4, 5];
    const icons = <int, String>{
      1: RImg.iconAlipayBillDetailTip1,
      2: RImg.iconAlipayBillDetailTip2,
      3: RImg.iconAlipayBillDetailTip3,
      4: RImg.iconAlipayBillDetailTip4,
      5: RImg.iconAlipayBillDetailTip5,
      6: RImg.iconAlipayBillDetailTip6,
    };
    const texts = <int, String>{
      1: '查看往来记录',
      2: '转账凭证',
      3: '往来流水证明',
      4: '申请电子回单',
      5: '对此订单有疑问',
      6: '投诉',
    };
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 34,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final n = items[i];
        return Row(
          children: [
            SecureImage.asset(icons[n]!, width: 15, height: 15, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Text(texts[n]!,
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF0B3C80),
                    fontFamily: 'SourceHanSans')),
          ],
        );
      },
    );
  }

  Widget _bottomBar() {
    return Container(
      color: Colors.white,
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF0F75FB),
          borderRadius: BorderRadius.circular(19),
        ),
        alignment: Alignment.center,
        child: const Text('再转一笔',
            style: TextStyle(
                fontSize: 17, color: Colors.white, fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ---------------- 交互 ----------------

  /// TimeSelectDialog type1 标题「转账时间」→ updateInfo 时间
  void _pickTime() {
    showWxTimeSelect(context, title: '转账时间', onSelected: (dt) {
      setState(() => _time = dt);
      _pushUpdate(time: dt);
    });
  }

  /// BottomMenuDialog [余额, 余额宝, 银行卡, 自定义]
  void _pickPayMethod() {
    showWxBottomMenu(context,
        items: const ['余额', '余额宝', '银行卡', '自定义'], onSelected: (i) {
      void apply(String v) {
        setState(() => _payMethod = v);
        _pushUpdate(payMethod: v);
      }

      if (i == 0) {
        apply('余额');
      } else if (i == 1) {
        apply('余额宝');
      } else if (i == 2) {
        // SelectBankDialog → onKeyDoneClicked(bank, num)
        showWxBankSelect(context, onConfirm: (bank, num) {
          apply('$bank储蓄卡($num)');
        });
      } else if (i == 3) {
        showZfbEditDialog(context,
                title: '付款方式',
                hint: '请输入自定义付款方式',
                initial: _payMethod,
                appendColon: false)
            .then((v) {
          if (v == null) return;
          apply(v);
        });
      }
    });
  }

  /// EditNameDialog type0「备注」
  void _editNote() {
    showZfbEditDialog(context,
            title: '备注', hint: '请输入备注', initial: _note, appendColon: false)
        .then((v) {
      if (v == null) return;
      setState(() => _note = v);
      _pushUpdate(note: v);
    });
  }

  /// EditNameDialog type1 数字键盘「订单号」
  void _editOrderNo() {
    showZfbEditDialog(context,
            title: '订单号',
            hint: '请输入订单号',
            initial: _orderNo,
            appendColon: false,
            keyboardType: TextInputType.number)
        .then((v) {
      if (v == null) return;
      setState(() => _orderNo = v);
      _pushUpdate(orderNo: v);
    });
  }

  /// pn2 账单分类滚轮（dialog_zfb_bill_type_choice.xml）
  void _pickBillType() {
    var sel = _billTypes.indexOf(_billType);
    if (sel < 0) sel = 0;
    final ctrl = FixedExtentScrollController(initialItem: sel);
    var current = _billTypes[sel];
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 100,
              child: RotatedBox(
                quarterTurns: 0,
                child: ListWheelScrollView.useDelegate(
                  controller: ctrl,
                  itemExtent: 33,
                  diameterRatio: 1.5,
                  perspective: 0.003,
                  onSelectedItemChanged: (i) => current = _billTypes[i],
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: (_, i) => Center(
                      child: Text(_billTypes[i],
                          style: const TextStyle(
                              fontSize: 17,
                              color: Color(0xFF333333),
                              fontFamily: 'SourceHanSans')),
                    ),
                    childCount: _billTypes.length,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 50,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: const Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.pop(ctx);
                        setState(() => _billType = current);
                        _pushUpdate(billType: current);
                      },
                      child: const Center(
                        child: Text('确定',
                            style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// mn2 账号信息编辑（dialog_zfb_bill_account_info.xml）
  void _editAccount() {
    final nameCtrl = TextEditingController(text: _name);
    final phoneCtrl = TextEditingController(text: _phone);
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _accountField('账 号:', '请输入账号', nameCtrl),
              const SizedBox(height: 10),
              _accountField('手机号或邮箱:', '请输入手机号或邮箱', phoneCtrl),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F6F6),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            alignment: Alignment.center,
                            child: const Text('取消',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7B7B7B),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Navigator.pop(ctx);
                            setState(() {
                              _name = nameCtrl.text.trim();
                              _phone = phoneCtrl.text.trim();
                            });
                            widget.onAccountUpdate?.call(_name, _phone);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2DA9E0),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            alignment: Alignment.center,
                            child: const Text('确定',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _accountField(
      String label, String hint, TextEditingController ctrl) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      constraints: const BoxConstraints(minHeight: 35),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF707070), width: 0.5),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: ctrl,
              style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                    fontFamily: 'SourceHanSans'),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

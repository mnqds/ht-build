import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/wx_chat_store.dart';
import '../../data/wx_wallet_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信-添加账单（对标 wei_act_bill_create.xml + BillCreateActivity）
///
/// 行序严格对齐 XML：
///   ll_choose_type0 选择类型 / ll_choose_image 选择图片 / ll_choose_title 账单标题
///   ll_choose_time 选择时间 / ll_choose_time2 gone 选择收款时间 / ll_choose_money 输入金额
///   ll_choose_type1 收支类型 / ll_choose_b_money gone 退款金额 / cl_pay_type 支付方式
///   cl_product gone 商品 / cl_business gone 商户全称 / cl_acquirer gone 收单机构
///   cl_account gone 商户单号 / cl_scan_refund gone 是否可扫码退款
///   cl_collection gone 是否显示收款清算服务 / cl_payment gone 是否显示付款清算服务
///   cl_pay_illustrate gone 支付说明 / cl_applet gone 小程序名 / ll_leave_message gone 留言
///   cl_business_phone gone 是否可显示商家电话 / cl_business_service gone 是否可显示商家公众号
class WxBillCreatePage extends StatefulWidget {
  /// 对标 ARouter @Autowired jumpType（微信支付页「带详情页」传入「商家消费」）
  final String jumpType;
  const WxBillCreatePage({super.key, this.jumpType = ''});

  @override
  State<WxBillCreatePage> createState() => _WxBillCreatePageState();
}

class _WxBillCreatePageState extends State<WxBillCreatePage> {
  // ---------------- 账单类型（tv_type0，8 项） ----------------
  /// 对标 BillCreateActivity 各分支 setType 的值
  static const Map<String, int> _kBillTypeMap = {
    '红包': 1,
    '转账': 2,
    '群收款': 3,
    '二维码收付款': 4,
    '商家消费': 5,
    '自定义': 6,
    '经营支付': 7,
    '零钱通': 21,
  };

  /// 对标 BillTypeCreateDialog.setData 的 8 项（BillCreateActivity$i）
  static const List<String> kBillTypeList = [
    '红包',
    '转账',
    '群收款',
    '二维码收付款',
    '商家消费',
    '经营支付',
    '零钱通',
    '自定义',
  ];

  /// 对标 BillCreateActivity$p 的 3 项
  static const List<String> kFlowTypeList = ['收入', '支出', '有退款'];

  String _billType = ''; // tv_type0
  String _flowType = ''; // tv_type1
  String _title = ''; // tv_title / et_title
  DateTime? _time; // ll_choose_time
  DateTime? _time2; // ll_choose_time2（商家消费可见）
  String _money = ''; // edt_money（元）
  String _backMoney = ''; // edt_b_money（退款金额，元）
  int? _payMethod; // cl_pay_type
  String _payBank = '';
  String _payBankNum = '';
  String _product = ''; // et_product 商品
  String _business = ''; // et_business 商户全称
  String _acquirer = ''; // et_acquirer 收单机构
  String _account = ''; // et_account 商户单号
  String _payIllustrate = ''; // et_pay_illustrate 支付说明
  String _applet = ''; // et_applet 小程序名
  String _leaveMessage = ''; // edt_leave_message 留言
  String _scanRefund = '否'; // tv_scan_refund
  String _collection = '否'; // tv_collection
  String _payment = '否'; // tv_payment
  String _businessPhone = '否'; // tv_business_phone
  String _businessService = '否'; // tv_business_service
  String? _billHead; // img_pic

  /// jumpType == 商家消费 时 initData 直接进商家消费分支（对标 L4480-4608）
  @override
  void initState() {
    super.initState();
    if (widget.jumpType == '商家消费') {
      _applyBillType('商家消费');
    }
  }

  int get _billTypeValue => _kBillTypeMap[_billType] ?? 0;

  // ---------------- 显隐表（对标 hideNormal() + 各分支 setVisibility） ----------------
  /// hideNormal()：P0(tv_title) VISIBLE、t0(et_title) GONE、W/P/M/L/X/S/V/T/N/D0 全 GONE
  void _hideNormal() {
    setState(() {
      _showTitleText = true;
      _showTitleInput = false;
      _showBmoney = false;
      _showProduct = false;
      _showBusiness = false;
      _showAcquirer = false;
      _showAccount = false;
      _showScanRefund = false;
      _showCollection = false;
      _showPayType = false;
      _showPayment = false;
      _showApplet = false;
      _showTime2 = false;
      _showBusinessPhone = false;
      _showBusinessService = false;
    });
  }

  bool _showTitleText = true; // P0 tv_title
  bool _showTitleInput = false; // t0 et_title
  bool _showBmoney = false; // z0 ll_choose_b_money
  bool _showProduct = false; // W cl_product
  bool _showBusiness = false; // P cl_business
  bool _showAcquirer = false; // M cl_acquirer
  bool _showAccount = false; // L cl_account
  bool _showScanRefund = false; // X cl_scan_refund
  bool _showCollection = false; // S cl_collection
  bool _showPayType = false; // V cl_pay_type
  bool _showPayment = false; // T cl_payment
  bool _showApplet = false; // N cl_applet
  bool _showTime2 = false; // D0 ll_choose_time2
  bool _showLeaveMessage = false; // y0 ll_leave_message
  bool _showPayIllustrate = false; // U cl_pay_illustrate
  bool _showBusinessPhone = false; // Q cl_business_phone
  bool _showBusinessService = false; // R cl_business_service

  /// 对标 lambda$showBillTypeDialog$0 的 8 分支
  void _applyBillType(String name) {
    _hideNormal();
    setState(() {
      _billType = name;
      switch (name) {
        case '红包': // L1988-2198：z0/w0/A0 VISIBLE + 默认图标 hongbao
          _showBmoney = true;
          _billHead ??= RImg.iconWechatDialog2;
          break;
        case '转账': // L2200-2414
          _showBmoney = true;
          _billHead ??= RImg.iconWechatDialog3;
          break;
        case '群收款': // L2416-2628
          _showBmoney = true;
          _billHead ??= RImg.iconWechatDialog4;
          break;
        case '二维码收付款': // L2630-2825：P0 VISIBLE / t0 VISIBLE / z0 / w0 / A0 / D0
          _showTitleText = false;
          _showTitleInput = true;
          _showBmoney = true;
          _showTime2 = true;
          _billHead ??= RImg.iconWechatDialog5;
          break;
        case '商家消费': // L4488-4608：全量展开
          _showTitleText = false;
          _showTitleInput = true;
          _showProduct = true;
          _showBusiness = true;
          _showAcquirer = true;
          _showAccount = true;
          _showScanRefund = true;
          _showCollection = true;
          _showPayType = true;
          _showPayment = true;
          _showApplet = true; // N cl_applet，L4611 VISIBLE
          _showBusinessPhone = true; // Q cl_business_phone
          _showBusinessService = true; // R cl_business_service
          break;
        case '经营支付': // L3116-3353
          _showBmoney = true;
          _billHead ??= RImg.iconWechatDialog6;
          break;
        case '零钱通': // L3355-3544
          _showTitleText = false;
          _showTitleInput = true;
          _showBmoney = true;
          _showTime2 = true;
          break;
        case '自定义': // L3546-3730
          _showTitleText = false;
          _showTitleInput = true;
          _showBmoney = true;
          _showTime2 = true;
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEEEEEE),
        body: Column(
          children: [
            AppTitleBar(
              title: '添加账单',
              bg: dc(0xFFEEEEEE),
              backIcon: da(RImg.icBack),
              titleColor: const Color(0xFF4B2D09),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8, bottom: 14),
                child: Column(
                  children: [
                    // 顶部：账单类型标签 + Spinner 下拉框（ll_bill_type_tabs，padding 12）
                    _panel(
                      vertical: 12,
                      child: _billTypeRow(),
                    ),
                    const SizedBox(height: 12),
                    _panel(
                      child: Column(
                        children: [
                          _imageRow(),
                          _innerDivider(),
                          _titleRow(),
                          _innerDivider(),
                          _timeRow(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _panel(
                      child: Column(
                        children: [
                          if (_showTime2) ...[
                            _time2Row(),
                            _innerDivider(),
                          ],
                          _moneyRow(),
                          _innerDivider(),
                          _flowTypeRow(),
                          if (_showBmoney) ...[
                            _innerDivider(),
                            _backMoneyRow(),
                          ],
                          if (_showPayType) ...[
                            _innerDivider(),
                            _payTypeRow(),
                          ],
                          if (_showProduct) ...[
                            _innerDivider(),
                            _inputRow('商品名称', hint: '请输入', value: _product,
                                onChanged: (v) => _product = v),
                          ],
                          if (_showBusiness) ...[
                            _innerDivider(),
                            _inputRow('商户名称', hint: '请输入', value: _business,
                                onChanged: (v) => _business = v),
                          ],
                          if (_showAcquirer) ...[
                            _innerDivider(),
                            _inputRow('收单机构', hint: '请输入', value: _acquirer,
                                onChanged: (v) => _acquirer = v),
                          ],
                          if (_showAccount) ...[
                            _innerDivider(),
                            _inputRow('商户单号', hint: '请输入', value: _account,
                                onChanged: (v) => _account = v),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _panel(
                      child: Column(
                        children: [
                          if (_showScanRefund) ...[
                            _switchRow('扫码退款', _scanRefund == '是',
                                (v) => setState(() => _scanRefund = v ? '是' : '否')),
                            _innerDivider(),
                          ],
                          if (_showCollection) ...[
                            _valueRow('收款清算服务', _collection,
                                onTap: _toggleCollection, valueSize: 16),
                            _innerDivider(),
                          ],
                          if (_showPayment) ...[
                            _valueRow('付款清算服务', _payment,
                                onTap: _togglePayment, valueSize: 16),
                            _innerDivider(),
                          ],
                          if (_showLeaveMessage) ...[
                            _inputRow('留言', hint: '请输入留言', value: _leaveMessage,
                                onChanged: (v) => _leaveMessage = v),
                            _innerDivider(),
                          ],
                          if (_showBusinessPhone) ...[
                            _switchRow('商家电话', _businessPhone == '是',
                                (v) => setState(() => _businessPhone = v ? '是' : '否')),
                            _innerDivider(),
                          ],
                          if (_showBusinessService) ...[
                            _switchRow('商家公众号', _businessService == '是',
                                (v) => setState(() => _businessService = v ? '是' : '否')),
                            _innerDivider(),
                          ],
                          if (_showPayIllustrate) ...[
                            _inputRow('支付说明', hint: '选填', value: _payIllustrate,
                                onChanged: (v) => _payIllustrate = v),
                            _innerDivider(),
                          ],
                          if (_showApplet) ...[
                            _inputRow('小程序名', hint: '选填', value: _applet,
                                onChanged: (v) => _applet = v),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 底部按钮区（bottom_actions：高 96dp，paddingBottom 10，左右 24）
            SafeArea(
              top: false,
              child: Container(
                color: dc(0xFFEEEEEE),
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 38,
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.maybePop(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2DBB6B),
                                fontFamily: kWxSans)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _confirm,
                      child: Container(
                        height: 44,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2DBB6B),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: const Text('确定',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontFamily: kWxSans)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 行构建 ----------------

  String _timeText(DateTime? t) {
    if (t == null) return '';
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${t.year}年${p2(t.month)}月${p2(t.day)}日 ${p2(t.hour)}:${p2(t.minute)}';
  }

  String get _payTypeText {
    if (_payMethod == null) return '零钱';
    if (_payMethod == 2) return '$_payBank储蓄卡($_payBankNum)';
    return '零钱';
  }

  // ---------------- 行构建（对标 wei_act_bill_create.xml） ----------------

  static const Color _labelBrown = Color(0xFF4B2D09);
  static Color get _valueDark => dc(0xFF202020);
  static Color get _dividerGreen => dc(0xFFE4ECE1);

  /// 面板容器：白底圆角 16dp，左右内边距 16dp
  /// [vertical] 上下内边距：ll_bill_type_tabs 用 12，其余面板用 4
  Widget _panel({required Widget child, double vertical = 4}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: vertical),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  /// 面板内行间分割线：#ffe4ece1
  Widget _innerDivider() {
    return Container(height: 0.5, color: _dividerGreen);
  }

  /// 顶部账单类型行：标签 + 右侧 Spinner 下拉框（190×44dp）
  Widget _billTypeRow() {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const Text('账单类型',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _labelBrown,
                  fontFamily: kWxSans)),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickBillType,
            child: Container(
              width: 190,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: _dividerGreen),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_billType.isEmpty ? '请选择' : _billType,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _valueDark,
                          fontFamily: kWxSans)),
                  const SizedBox(width: 8),
                  SecureImage.asset(RImg.iconArrawRight,
                      width: 14, height: 14, fit: BoxFit.contain),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 选择图片行（62dp）：标签 + 44×44 方形封面 + 箭头
  Widget _imageRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickImage,
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            const Text('选择图片',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _labelBrown,
                    fontFamily: kWxSans)),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(right: 34),
              child: SizedBox(
                width: 44,
                height: 44,
                child: _billHead == null
                    ? ColoredBox(color: dc(0xFFEEEEEE))
                    : Image(
                        image: _billHead!.startsWith('assets/')
                            ? SecureAssetImage(_billHead!)
                            : FileImage(File(_billHead!)) as ImageProvider,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            SecureImage.asset(RImg.iconArrawRight,
                width: 14, height: 14, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  /// 账单标题行（54dp）：标签 + 右侧文本或输入框
  Widget _titleRow() {
    if (_showTitleText) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _editTitle,
        child: _valueCell('账单标题', _title.isEmpty ? '账单标题' : _title,
            color: _valueDark),
      );
    }
    return _inputCell('账单标题',
        hint: '请输入', value: _title, onChanged: (v) => _title = v);
  }

  /// 选择时间行：标签 15sp，值 14sp（对标 ll_choose_time）
  Widget _timeRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pickTime(false),
      child: _valueCell('选择时间', _timeText(_time),
          color: _valueDark, labelSize: 15, valueSize: 14),
    );
  }

  /// 选择收款时间行：值 14sp（对标 ll_choose_time2）
  Widget _time2Row() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pickTime(true),
      child: _valueCell('选择收款时间', _timeText(_time2),
          color: _valueDark, valueSize: 14),
    );
  }

  /// 输入金额行：输入框 16sp（对标 edt_money）
  Widget _moneyRow() {
    return _inputCell('输入金额',
        hint: '请输入',
        value: _money,
        inputSize: 16,
        keyboard: TextInputType.numberWithOptions(decimal: true),
        onChanged: (v) => _money = v);
  }

  /// 收支类型行
  Widget _flowTypeRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickFlowType,
      child: _valueCell('收支类型', _flowType, color: _valueDark),
    );
  }

  /// 退款金额行：输入框 16sp（对标 edt_b_money）
  Widget _backMoneyRow() {
    return _inputCell('退款金额',
        hint: '请输入',
        value: _backMoney,
        inputSize: 16,
        keyboard: TextInputType.numberWithOptions(decimal: true),
        onChanged: (v) => _backMoney = v);
  }

  /// 支付方式行
  Widget _payTypeRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickPayType,
      child: _valueCell('支付方式', _payTypeText, color: _valueDark),
    );
  }

  /// 通用标签+右值+箭头单元格（54dp）
  /// [labelSize] 对标各 label 的 textSize；[valueSize] 对标各 tv 的 textSize
  Widget _valueCell(String label, String value,
      {Color? color, double labelSize = 16, double valueSize = 15}) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: labelSize,
                  fontWeight: FontWeight.bold,
                  color: _labelBrown,
                  fontFamily: kWxSans)),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: valueSize,
                    fontWeight: FontWeight.bold,
                    color: color ?? _valueDark,
                    fontFamily: kWxSans)),
          ),
          const SizedBox(width: 24),
          SecureImage.asset(RImg.iconArrawRight,
              width: 14, height: 14, fit: BoxFit.contain),
        ],
      ),
    );
  }

  /// 通用可点击行：左标签 + 右值 + 箭头
  Widget _valueRow(String label, String value,
      {VoidCallback? onTap, double labelSize = 16, double valueSize = 15}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: _valueCell(label, value,
          labelSize: labelSize, valueSize: valueSize),
    );
  }

  /// 通用输入行：左标签 + 右侧输入框
  Widget _inputRow(
    String label, {
    required String hint,
    required String value,
    required ValueChanged<String> onChanged,
    double labelSize = 16,
  }) {
    return _inputCell(label,
        hint: hint, value: value, onChanged: onChanged, labelSize: labelSize);
  }

  static Color get _fieldBg => dc(0xFFF4F7F3);
  static Color get _fieldBorder => dc(0xFFE2E8DF);

  Widget _inputCell(
    String label, {
    required String hint,
    required String value,
    required ValueChanged<String> onChanged,
    TextInputType keyboard = TextInputType.text,
    double labelSize = 16,
    double inputSize = 15,
  }) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: TextStyle(
                    fontSize: labelSize,
                    fontWeight: FontWeight.bold,
                    color: _labelBrown,
                    fontFamily: kWxSans)),
          ),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: _fieldBg,
                border: Border.all(color: _fieldBorder, width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerRight,
              child: TextField(
                controller: TextEditingController(text: value),
                textAlign: TextAlign.right,
                keyboardType: keyboard,
                inputFormatters: keyboard == TextInputType.text
                    ? null
                    : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                style: TextStyle(
                    fontSize: inputSize,
                    fontWeight: FontWeight.bold,
                    color: _valueDark,
                    fontFamily: kWxSans),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  hintText: hint,
                  hintStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF8A8A8A),
                      fontFamily: kWxSans),
                ),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 开关行：左标签 + 右侧 Switch（对标 SwitchButton）
  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _labelBrown,
                    fontFamily: kWxSans)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF2DBB6B),
          ),
        ],
      ),
    );
  }

  // ---------------- 交互辅助 ----------------

  void _toggleCollection() {
    setState(() => _collection = _collection == '是' ? '否' : '是');
  }

  void _togglePayment() {
    setState(() => _payment = _payment == '是' ? '否' : '是');
  }

  // ---------------- 交互 ----------------

  /// ll_choose_type0 → BillTypeCreateDialog("选择账单类型", 8 项)
  void _pickBillType() {
    showWxBottomMenu(
      context,
      items: kBillTypeList,
      onSelected: (i) => _applyBillType(kBillTypeList[i]),
    );
  }

  /// ll_choose_type1 → BillTypeCreateDialog("选择流水类型", 收入/支出/有退款)
  void _pickFlowType() {
    showWxBottomMenu(
      context,
      items: kFlowTypeList,
      onSelected: (i) => setState(() => _flowType = kFlowTypeList[i]),
    );
  }

  // ---------------- 交互 ----------------

  /// ll_choose_type0 → BillTypeCreateDialog("选择账单类型", 8 项)
  void _pickTime(bool isTime2) {
    showWxTimeSelect(
      context,
      title: '发送时间',
      initial: (isTime2 ? _time2 : _time) ?? DateTime.now(),
      onSelected: (t) => setState(() {
        if (isTime2) {
          _time2 = t;
        } else {
          _time = t;
        }
      }),
    );
  }

  /// tv_title 点击 → 原 APK 是 TextView + et_title 切换，此处直接聚焦输入
  void _editTitle() {
    setState(() {
      _showTitleText = false;
      _showTitleInput = true;
    });
  }

  /// ll_choose_image 点击（对标 BillCreateActivity$k + $t）：
  /// - 商家消费(type=5) → 底部菜单「从手机相册选择」→ 相册
  /// - 其余类型 → 常用图标选择（对标通讯录选好友头像，此处无好友页用内置图标替代）
  void _pickImage() {
    if (_billType == '商家消费') {
      showWxBottomMenu(
        context,
        items: const ['从手机相册选择'],
        onSelected: (_) => _pickFromGallery(),
      );
      return;
    }
    _pickOfficialIcon();
  }

  void _pickOfficialIcon() {
    const icons = [
      RImg.iconWechatPayDetailTop,
      RImg.icInputPayTwo,
      RImg.iconWechatDialog1,
      RImg.iconWechatDialog2,
      RImg.iconWechatDialog3,
      RImg.iconWechatDialog4,
    ];
    showAppSheet<void>(
      context: context,
      backgroundColor: dcCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              for (final ic in icons)
                GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _billHead = ic);
                  },
                  child: SecureImage.asset(ic, width: 48, height: 48, fit: BoxFit.contain),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
      if (picked == null || !mounted) return;
      setState(() => _billHead = picked.path);
    } catch (_) {
      // 无相册权限等场景忽略
    }
  }

  /// cl_pay_type → 零钱 / 零钱通 / 银行卡（银行卡再开 SelectBankDialog）
  void _pickPayType() {
    showWxBottomMenu(
      context,
      items: const ['零钱', '零钱通', '银行卡'],
      onSelected: (i) {
        if (i == 2) {
          showWxBankSelect(context, onConfirm: (bank, num) {
            setState(() {
              _payMethod = 2;
              _payBank = bank;
              _payBankNum = num;
            });
          });
          return;
        }
        setState(() {
          _payMethod = i;
          _payBank = '';
          _payBankNum = '';
        });
      },
    );
  }

  /// tv_create 确定（对标 L791-1645 的校验顺序）
  void _confirm() {
    // 1. 没有选择流水类型~（收支类型 tv_type1 为空）
    if (_flowType.isEmpty) {
      showAppToast(context, '没有选择流水类型~');
      return;
    }
    // 2. 退款金额校验（仅 ll_choose_b_money 可见时）
    final backCents = _showBmoney ? _toHundredLong(_backMoney) : null;
    if (_showBmoney) {
      if (_backMoney.trim().isEmpty) {
        showAppToast(context, '退款金额不正确~');
        return;
      }
      if (backCents == null) {
        showAppToast(context, '退款金额不正确~');
        return;
      }
      if (backCents > (_moneyCents ?? 0)) {
        showAppToast(context, '退款金额异常~');
        return;
      }
    }
    // 3. 没有选择时间~
    if (_time == null) {
      showAppToast(context, '没有选择时间~');
      return;
    }
    // 4. 没有选择账单类型~（tv_type0 为空）
    if (_billType.isEmpty) {
      showAppToast(context, '没有选择账单类型~');
      return;
    }
    // 5. 标题：商家消费等类型走 et_title，空则「请输入标题~」
    if (_showTitleInput && _title.trim().isEmpty) {
      showAppToast(context, '请输入标题~');
      return;
    }
    // 6. 商家消费分支：商品 / 收单机构 / 商户单号
    if (_billType == '商家消费') {
      if (_product.trim().isEmpty) {
        showAppToast(context, '请输入商品名称~');
        return;
      }
      if (_acquirer.trim().isEmpty) {
        showAppToast(context, '请输入收单机构~');
        return;
      }
      if (_account.trim().isEmpty) {
        showAppToast(context, '请输入商户单号~');
        return;
      }
    }
    // 7. 金额
    final cents = _moneyCents;
    if (cents == null || cents <= 0) {
      showAppToast(context, '金额不正确~');
      return;
    }

    // 对标 BillCreateActivity.doCreateBill → dbOperate.insert("bill_detail", billDetail)
    // 写入账单列表，BillListActivity 下次 getData() 即可看到
    final changeType = _flowType == '收入' ? 1 : 0; // 收入=1，支出/有退款=0
    WxWalletStore.instance.addBill(
      _billTypeValue,
      _title.trim().isEmpty ? _billType : _title.trim(),
      cents,
      changeType,
      time: _time,
    );

    Navigator.pop(
      context,
      WxPayMsg(
        type: _billTypeValue,
        transferTime: _time,
        collectionTime: _time2,
        money: '$cents',
        backMoney: backCents == null ? null : '$backCents',
        payMethod: _payMethod,
        payBank: _payBank,
        payBankNum: _payBankNum,
        billHead: (_billHead == null || _billHead!.isEmpty)
            ? RImg.iconWechatPayDetailTop
            : _billHead,
        billTitle: _title.trim().isEmpty ? _billType : _title.trim(),
        acquirer: _acquirer.trim(),
        goodsName: _product.trim(),
        shopAccount: _business.trim(),
        payeeName: _leaveMessage.trim(),
      ),
    );
  }

  int? get _moneyCents => _toHundredLong(_money);

  /// 元 → 分（对标 tz0.toHundredLong）
  int? _toHundredLong(String s) {
    if (s.trim().isEmpty) return null;
    final v = double.tryParse(s.trim());
    if (v == null) return null;
    return (v * 100).round();
  }
}
import 'dart:math';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/wx_chat_store.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_select_address_book_page.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信-支付消息创建页（对标 wei_act_wechat_pay_create.xml + WechatPayCreateActivity）
///
/// payType 仅 12 / 4 / 14 / 5（原 APK 无 21）：
///  - 12 零钱提现发起   title="零钱提现发起"
///  - 4  支付凭证       title="添加支付"
///  - 14 收款到账通知   title="添加支付"
///  - 5  商家消费       title="添加支付"
class WxWechatPayCreatePage extends StatefulWidget {
  final int payType;
  const WxWechatPayCreatePage({super.key, required this.payType});

  @override
  State<WxWechatPayCreatePage> createState() => _WxWechatPayCreatePageState();
}

class _WxWechatPayCreatePageState extends State<WxWechatPayCreatePage> {
  // ---------------- 各字段状态（对标 BillDetailEntity 字段） ----------------
  String _money = ''; // edt_money（元，确定时转分）
  DateTime? _transferTime; // 选择的时间
  DateTime? _collectionTime; // type 12 到账时间
  String _beneficiary = ''; // ed_beneficiary 收款方
  int? _payMethod; // 0 零钱 / 1 零钱通 / 2 银行卡
  String _payBank = '';
  String _payBankNum = '';
  String _number = ''; // edt_number 到账笔数
  String _totalMoney = ''; // edt_total_money 到账总额（元）
  String _leaveMessage = ''; // edt_leave_message 留言 / 收单机构
  String? _billHead; // img_pic 选择到的图片资源

  // ---------------- 显隐表（对标 initData() 的 setVisibility） ----------------
  bool get _showMoney => true;
  bool get _showTime => true;
  bool get _showImage => widget.payType == 4 || widget.payType == 5;
  bool get _showBeneficiary => widget.payType == 4 || widget.payType == 5;
  bool get _showPayType => widget.payType == 4 || widget.payType == 5;
  bool get _showBank => widget.payType == 12;
  bool get _showNumber => widget.payType == 14;
  bool get _showTotal => widget.payType == 14;
  bool get _showLeave => widget.payType == 4 || widget.payType == 5;

  String get _moneyTitle => widget.payType == 12
      ? '提现金额'
      : (widget.payType == 14 ? '收款金额' : '支付金额');
  String get _timeTitle => widget.payType == 12 ? '提现时间' : '支付时间';

  String get _leaveLabel => widget.payType == 5 ? '收单机构' : '留言';
  String get _leaveHint => widget.payType == 5 ? '请输入收单机构' : '请输入留言';

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: widget.payType == 12 ? '零钱提现发起' : '添加支付',
              bg: dcCard,
              titleColor: dc(0xFF000000),
            ),
            Container(height: 0.33, color: dc(0xFFBCBCBC)),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (_showMoney) ...[
                      _rowMoney(),
                      _divider(),
                    ],
                    if (_showTime) ...[
                      _rowTime(),
                      _divider(),
                    ],
                    if (_showImage) ...[
                      // v_image 分隔线 + ll_choose_image（选择图片 + 30×30 白圆 + 箭头）
                      Container(
                        height: 0.33,
                        margin: const EdgeInsets.only(left: 12),
                        color: dc(0xFFBCBCBC),
                      ),
                      _rowImage(),
                      _divider(),
                    ],
                    if (_showBeneficiary) ...[
                      _rowBeneficiary(),
                      _divider(),
                    ],
                    if (_showPayType) ...[
                      _rowPayType(),
                      _divider(),
                    ],
                    if (_showBank) ...[
                      _rowBank(),
                      _divider(),
                    ],
                    if (_showNumber) ...[
                      _rowNumber(),
                      _divider(),
                    ],
                    if (_showTotal) ...[
                      _rowTotal(),
                      _divider(),
                    ],
                    if (_showLeave) ...[
                      _rowLeave(),
                      // 留言行底部内嵌 #ff000000 分隔线（ll_leave_message 内嵌 View）
                      Container(
                        height: 0.33,
                        margin: const EdgeInsets.only(left: 12),
                        color: dc(0xFF000000),
                      ),
                    ],
                    const SizedBox(height: 20),
                    GestureDetector(onTap: _confirm, child: _confirmBtn()),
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

  Widget _rowMoney() {
    return _row(
      label: _moneyTitle,
      arrow: true,
      child: _input(
        hint: '未选择',
        keyboard: TextInputType.numberWithOptions(decimal: true),
        value: _money,
        onChanged: (v) => setState(() => _money = v),
      ),
    );
  }

  Widget _rowTime() {
    return _row(
      label: _timeTitle,
      arrow: true,
      onTap: _pickTime,
      child: _valueText(_timeDisplay),
    );
  }

  String get _timeDisplay {
    if (_transferTime == null) return '';
    final t = _transferTime!;
    String p2(int v) => v.toString().padLeft(2, '0');
    return '${t.year}年${p2(t.month)}月${p2(t.day)}日 '
        '${p2(t.hour)}:${p2(t.minute)}';
  }

  Widget _rowImage() {
    return _row(
      label: '选择图片',
      arrow: true,
      onTap: _pickImage,
      child: Padding(
        padding: const EdgeInsets.only(right: 32),
        child: ClipOval(
          child: SizedBox(
            width: 30,
            height: 30,
            child: _billHead == null
                ? ColoredBox(color: dcCard)
                : Image(
                    image: _billHead!.startsWith('assets/')
                        ? SecureAssetImage(_billHead!)
                        : FileImage(File(_billHead!)),
                    fit: BoxFit.cover,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _rowBeneficiary() {
    return _row(
      label: '收款方',
      arrow: true,
      child: _input(
        hint: '',
        value: _beneficiary,
        textAlign: TextAlign.right,
        onChanged: (v) => setState(() => _beneficiary = v),
      ),
    );
  }

  Widget _rowPayType() {
    return _row(
      label: '支付方式',
      arrow: true,
      onTap: _pickPayType,
      child: _valueText(_payTypeDisplay),
    );
  }

  String get _payTypeDisplay {
    if (_payMethod == null) return '零钱';
    if (_payMethod == 1) return '零钱通';
    if (_payMethod == 2) return '$_payBank($_payBankNum)';
    return '零钱';
  }

  Widget _rowBank() {
    return _row(
      label: '提现银行',
      arrow: true,
      onTap: _pickBank,
      child: _valueText(
          (_payBank.isEmpty && _payBankNum.isEmpty) ? '' : '$_payBank($_payBankNum)'),
    );
  }

  Widget _rowNumber() {
    return _row(
      label: '到账笔数',
      arrow: true,
      child: _input(
        hint: '未选择',
        keyboard: TextInputType.number,
        value: _number,
        onChanged: (v) => setState(() => _number = v),
      ),
    );
  }

  Widget _rowTotal() {
    return _row(
      label: '到账总额',
      arrow: true,
      child: _input(
        hint: '未选择',
        keyboard: TextInputType.numberWithOptions(decimal: true),
        value: _totalMoney,
        onChanged: (v) => setState(() => _totalMoney = v),
      ),
    );
  }

  Widget _rowLeave() {
    return _row(
      label: _leaveLabel,
      arrow: true,
      child: _input(
        hint: _leaveHint,
        textAlign: TextAlign.right,
        value: _leaveMessage,
        onChanged: (v) => setState(() => _leaveMessage = v),
      ),
    );
  }

  // ---------------- 通用行骨架 ----------------

  Widget _row({
    required String label,
    required Widget child,
    bool arrow = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        color: dcCard,
        padding: const EdgeInsets.only(left: 12, right: 12),
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(width: 12),
            Expanded(child: child),
            if (arrow)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: SecureImage.asset(RImg.iconAlipayMineBackBlack,
                    width: 7.38, height: 12.89, fit: BoxFit.contain),
              ),
          ],
        ),
      ),
    );
  }

  Widget _valueText(String text) {
    return Text(
      text,
      textAlign: TextAlign.right,
      style: TextStyle(
          fontSize: 15,
          color: dc(0xFF000000),
          fontFamily: 'SourceHanSans'),
    );
  }

  Widget _input({
    required String hint,
    required String value,
    required ValueChanged<String> onChanged,
    TextInputType keyboard = TextInputType.text,
    TextAlign textAlign = TextAlign.right,
  }) {
    return TextField(
      controller: TextEditingController(text: value),
      textAlign: textAlign,
      keyboardType: keyboard,
      style: TextStyle(
          fontSize: 15,
          color: dc(0xFF000000),
          fontFamily: 'SourceHanSans'),
      decoration: InputDecoration(
        border: InputBorder.none,
        isDense: true,
        hintText: hint,
        hintStyle: TextStyle(
            fontSize: 15,
            color: dc(0xFF000000),
            fontFamily: 'SourceHanSans'),
      ),
      onChanged: onChanged,
    );
  }

  Widget _divider() {
    return Container(
        height: 0.33,
        margin: const EdgeInsets.only(left: 12),
        color: dc(0xFFBCBCBC));
  }

  Widget _confirmBtn() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF3FB838),
        borderRadius: BorderRadius.circular(2),
      ),
      child: const Text('确定',
          style: TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontFamily: 'SourceHanSans')),
    );
  }

  // ---------------- 交互（对标 5 个点击监听器 $a/$b/$c/$d/$e） ----------------

  /// $a ll_choose_time → TimeSelectDialog
  void _pickTime() {
    showWxTimeSelect(
      context,
      title: '发送时间',
      initial: _transferTime ?? DateTime.now(),
      onSelected: (dt) {
        setState(() {
          _transferTime = dt;
          // type 12：同时写 collectionTime = transferTime + random(0~4000)ms
          if (widget.payType == 12) {
            _collectionTime =
                dt.add(Duration(milliseconds: (Random().nextDouble() * 4000).floor()));
          }
        });
      },
    );
  }

  /// $b ll_choose_bank → SelectBankDialog，onKeyDoneClicked(bank, num)
  void _pickBank() {
    showWxBankSelect(
      context,
      onConfirm: (bank, num) {
        setState(() {
          _payMethod = 2;
          _payBank = bank;
          _payBankNum = num;
        });
      },
    );
  }

  /// $c ll_choose_pay_type → BottomMenuDialog ["零钱","零钱通","银行卡"]
  void _pickPayType() {
    showWxBottomMenu(
      context,
      items: const ['零钱', '零钱通', '银行卡'],
      onSelected: (i) {
        switch (i) {
          case 0: // 零钱
            setState(() {
              _payMethod = 0;
              _payBank = '';
              _payBankNum = '';
            });
            break;
          case 1: // 零钱通
            setState(() {
              _payMethod = 1;
              _payBank = '';
              _payBankNum = '';
            });
            break;
          case 2: // 银行卡 → 再开 SelectBankDialog
            _pickBank();
            break;
        }
      },
    );
  }

  /// $d ll_choose_image → BottomMenu（payType 5: 常用图标/从手机相册选择；否则 系统图标/通讯录）
  /// 原版 WechatPayCreateActivity$d：系统图标 → billHead = icon_qr_pay；通讯录 → 选择好友取头像
  void _pickImage() {
    final is5 = widget.payType == 5;
    showWxBottomMenu(
      context,
      items: is5 ? const ['常用图标', '从手机相册选择'] : const ['系统图标', '通讯录'],
      onSelected: (i) async {
        if (is5) {
          if (i == 0) {
            _pickOfficialIcon();
          } else {
            _pickFromGallery();
          }
        } else {
          if (i == 0) {
            // 系统图标：直接使用 icon_qr_pay
            setState(() => _billHead = RImg.iconQrPay);
          } else {
            // 通讯录：选择好友后取其头像
            final c = await Navigator.of(context).push<Contact>(
              AppPageRoute(builder: (_) => const WxSelectAddressBookPage()),
            );
            if (c != null && mounted) {
              setState(() => _billHead = c.avatar);
            }
          }
        }
      },
    );
  }

  /// OfficialIconActivity 精简版：底部图标选择，选中的资源写入 billHead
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

  /// 从手机相册选择：调系统相册真实选图
  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
      if (picked == null || !mounted) return;
      setState(() => _billHead = picked.path);
    } catch (_) {
      // 模拟器无相册等异常场景忽略
    }
  }

  /// $e tv_create 确定：按 payType 分支校验 + 构造 WxPayMsg
  void _confirm() {
    final moneyCents = _toHundredLong(_money);
    if (moneyCents == null || moneyCents <= 0) {
      showAppToast(context, '金额不正确~');
      return;
    }

    switch (widget.payType) {
      case 12: // 零钱提现发起
        if (_transferTime == null) {
          showAppToast(context, '请选择时间');
          return;
        }
        if (_payMethod == null || _payMethod != 2) {
          showAppToast(context, '请选择银行');
          return;
        }
        Navigator.pop(
          context,
          WxPayMsg(
            type: 12,
            transferTime: _transferTime,
            collectionTime: _collectionTime,
            money: '$moneyCents',
            payMethod: _payMethod,
            payBank: _payBank,
            payBankNum: _payBankNum,
          ),
        );
        return;

      case 4: // 支付凭证
        if (_transferTime == null) {
          showAppToast(context, '请选择时间');
          return;
        }
        if (_beneficiary.trim().isEmpty) {
          showAppToast(context, '请输入收款方');
          return;
        }
        Navigator.pop(
          context,
          WxPayMsg(
            type: 4,
            transferTime: _transferTime,
            money: '$moneyCents',
            billHead:
                (_billHead == null || _billHead!.isEmpty) ? RImg.iconWechatPayDetailTop : _billHead,
            billTitle: _beneficiary.trim(),
            payMethod: _payMethod,
            payBank: _payBank,
            payBankNum: _payBankNum,
          ),
        );
        return;

      case 14: // 收款到账通知
        if (_transferTime == null) {
          showAppToast(context, '请选择时间');
          return;
        }
        if (_number.trim().isEmpty) {
          showAppToast(context, '请输入到账笔数');
          return;
        }
        final count = int.tryParse(_number.trim());
        if (count == null || count < 0) {
          showAppToast(context, '请输入到账笔数');
          return;
        }
        if (_totalMoney.trim().isEmpty) {
          showAppToast(context, '请输入到账总额');
          return;
        }
        final totalCents = _toHundredLong(_totalMoney);
        if (totalCents == null || totalCents <= 0) {
          showAppToast(context, '请输入到账总额');
          return;
        }
        Navigator.pop(
          context,
          WxPayMsg(
            type: 14,
            transferTime: _transferTime,
            money: '$moneyCents',
            backCount: _number.trim(),
            backMoney: '$totalCents',
            payMethod: count, // 原 APK：到账笔数复用 payMethod 字段
          ),
        );
        return;

      case 5: // 商家消费
        if (_transferTime == null) {
          showAppToast(context, '请选择时间');
          return;
        }
        if (_beneficiary.trim().isEmpty) {
          showAppToast(context, '请输入收款方');
          return;
        }
        if (_leaveMessage.trim().isEmpty) {
          showAppToast(context, '请输入收单机构');
          return;
        }
        Navigator.pop(
          context,
          WxPayMsg(
            type: 5,
            transferTime: _transferTime,
            money: '$moneyCents',
            billHead:
                (_billHead == null || _billHead!.isEmpty) ? RImg.iconWechatPayDetailTop : _billHead,
            billTitle: _beneficiary.trim(),
            acquirer: _leaveMessage.trim(),
            payMethod: _payMethod,
            payBank: _payBank,
            payBankNum: _payBankNum,
          ),
        );
        return;
    }
  }

  /// 元 → 分（对标 tz0.toHundredLong：金额字符串 ×100 取整）
  int? _toHundredLong(String s) {
    if (s.trim().isEmpty) return null;
    final v = double.tryParse(s.trim());
    if (v == null) return null;
    return (v * 100).round();
  }
}

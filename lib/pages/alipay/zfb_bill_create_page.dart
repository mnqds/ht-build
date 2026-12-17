import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/zfb_bill_store.dart';
import '../../models/chat.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart'
    show showWxBottomMenu, showWxTimeSelect;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import 'zfb_select_address_book_page.dart';
import '../../res/app_transitions.dart';

/// 添加账单（zfb_act_bill_create.xml + ZfbBillCreateActivity）：
/// 选择类型/图片(好友/相册)/标题/时间/金额(行内直输)/收支类型/账单类型(Spinner 20项)/
/// 备注/是否显示扫码退款(type4/5 可见) + 确定（canCreate 校验序对标原 Activity）。
class ZfbBillCreatePage extends StatefulWidget {
  /// createType==2 → 插入余额页账单（br.q/zfb_balance_bill）
  final bool isBalance;
  const ZfbBillCreatePage({super.key, this.isBalance = false});

  @override
  State<ZfbBillCreatePage> createState() => _ZfbBillCreatePageState();
}

class _ZfbBillCreatePageState extends State<ZfbBillCreatePage> {
  static const List<String> _typeNames = ['红包', '转账', '群收款', '二维码收付款', '自定义'];

  /// Spinner entries=@array/aliBillType（20 项，默认选中第一项）
  static const List<String> _aliBillTypes = [
    '转账红包',
    '餐饮美食',
    '服饰美容',
    '生活日用',
    '日常缴费',
    '交通出行',
    '通讯物流',
    '休闲娱乐',
    '医疗保健',
    '住房物业',
    '文体教育',
    '投资理财',
    '金融保险',
    '信用借还',
    '人情往来',
    '公益慈善',
    '经营所得',
    '职业酬劳',
    '奖金红包',
    '其他',
  ];

  int? _type; // 1红包 2转账 3群收款 4二维码收付款 5自定义
  String _typeName = '';
  String _head = '';
  String _titleQ = ''; // q0：type 1/2/3 标题（选好友回填）
  final TextEditingController _titlePCtrl =
      TextEditingController(); // P：type4/5 标题
  int? _timeMs;
  final TextEditingController _moneyCtrl = TextEditingController(); // M
  int? _changeType; // 1收入 0支出
  String _changeTypeName = '';
  String _payNote = _defaultPayNote;
  final TextEditingController _remarkCtrl = TextEditingController();
  int _isShowCode = 0;

  static const String _defaultPayNote = '转账红包';

  bool get _isType45 => _type == 4 || _type == 5;

  @override
  void dispose() {
    _titlePCtrl.dispose();
    _moneyCtrl.dispose();
    _remarkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _row('选择类型', value: _typeName, onTap: _chooseType),
                      _divider(),
                      _row('选择图片', onTap: _chooseImage, head: _head),
                      _divider(),
                      _isType45
                          ? _titleEditRow()
                          : _row('账单标题', value: _titleQ, onTap: _chooseTitle),
                      _divider(),
                      _row('选择时间', value: _timeText, onTap: _chooseTime),
                      _divider(),
                      _moneyRow(),
                      _divider(),
                      _row('收支类型',
                          value: _changeTypeName, onTap: _chooseChangeType),
                      _divider(),
                      _row('账单类型', value: _payNote, onTap: _chooseAliBillType),
                      _divider(),
                      _remarkRow(),
                      _divider(),
                      if (_isType45) ...[
                        _scanRefundRow(),
                        _divider(),
                      ],
                      _confirmBtn(),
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

  // ------------------------------------------------------------- 行为

  /// 原 e/V：showBillTypeDialog("选择账单类型", 5 项)；type4/5 显示扫码退款行
  Future<void> _chooseType() async {
    await showZfbBillTypeDialog(context, title: '选择账单类型', items: _typeNames,
        onSelected: (i) {
      setState(() {
        _type = i + 1;
        _typeName = _typeNames[i];
      });
    });
  }

  /// 原 h/R：type5 → 相册选图；其余（含未选类型）→ 选好友并回填头像与标题
  Future<void> _chooseImage() async {
    if (_type == 5) {
      final x = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (x == null) return;
      setState(() => _head = x.path);
      return;
    }
    final f = await ZfbSelectAddressBookPage.pick(context);
    if (f == null) return;
    setState(() {
      _head = f.avatar;
      _applyTitle(f);
    });
  }

  /// 原 i/U：type 1/2/3（或未选）→ 选好友
  Future<void> _chooseTitle() async {
    if (_type != null && _type! > 3) return;
    final f = await ZfbSelectAddressBookPage.pick(context);
    if (f == null) return;
    setState(() {
      _head = f.avatar;
      _applyTitle(f);
    });
  }

  /// 原 b.OnActivityRequestResult：type 4/5 → P（EditText），否则 q0
  void _applyTitle(Contact f) {
    final name = (f.nickName?.isNotEmpty ?? false) ? f.nickName! : f.name;
    if (_isType45) {
      _titlePCtrl.text = name;
    } else {
      _titleQ = name;
    }
  }

  /// 原 j/T：TimeSelectDialog type1 标题「发送时间」，显示 yyyy-MM-dd HH:mm
  void _chooseTime() {
    showWxTimeSelect(context, title: '发送时间', onSelected: (d) {
      setState(() => _timeMs = d.millisecondsSinceEpoch);
    });
  }

  /// 原 k/W：showBillTypeDialog("选择流水类型", 收入/支出)
  Future<void> _chooseChangeType() async {
    await showZfbBillTypeDialog(context,
        title: '选择流水类型', items: const ['收入', '支出'], onSelected: (i) {
      setState(() {
        _changeType = i == 0 ? 1 : 0;
        _changeTypeName = i == 0 ? '收入' : '支出';
      });
    });
  }

  /// 原 Z：Spinner aliBillType，onItemSelected → payNote
  Future<void> _chooseAliBillType() async {
    await showAppSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in _aliBillTypes)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _payNote = t);
                },
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.centerLeft,
                  child: Text(t,
                      style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 原 m/L：BottomMenuDialog 是/否 → isShowCode
  void _chooseShowCode() {
    showWxBottomMenu(context, items: const ['是', '否'], onSelected: (i) {
      setState(() => _isShowCode = i == 0 ? 1 : 0);
    });
  }

  /// 原 doCreateBill：canCreate → 标题 → 金额（BigDecimal*100 longValue）→ 插库 → finish
  Future<void> _create() async {
    if (_type == null || _type == 0) {
      showAppToast(context, '没有选择账单类型~');
      return;
    }
    if (_changeType == null) {
      showAppToast(context, '没有选择流水类型~');
      return;
    }
    if (_timeMs == null) {
      showAppToast(context, '没有选择时间~');
      return;
    }
    final String title;
    if (_isType45) {
      title = _titlePCtrl.text;
    } else {
      title = _titleQ;
    }
    if (title.isEmpty) {
      showAppToast(context, '请输入标题~');
      return;
    }
    if (_moneyCtrl.text.isEmpty) {
      showAppToast(context, '金额不正确~');
      return;
    }
    final int money;
    try {
      money = (double.parse(_moneyCtrl.text) * 100).truncate();
    } catch (_) {
      showAppToast(context, '金额异常~');
      return;
    }
    ZfbBillStore.instance.add(ZfbBill(
      type: _type!,
      changeType: _changeType!,
      title: title,
      head: _head,
      transferTime: _timeMs!,
      money: money,
      payNote: _payNote,
      isShowCode: _isShowCode,
      isBalance: widget.isBalance,
    ));
    Navigator.maybePop(context);
  }

  // ------------------------------------------------------------- 视图

  String get _timeText {
    final ms = _timeMs;
    if (ms == null) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final p = (int v) => v.toString().padLeft(2, '0');
    return '${d.year}-${p(d.month)}-${p(d.day)} ${p(d.hour)}:${p(d.minute)}';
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
                padding: const EdgeInsets.all(13),
                child: Image.asset(RImg.iconWechatClose,
                    width: 18, height: 18, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('添加账单',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _row(String title,
      {String value = '', VoidCallback? onTap, String head = ''}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 12),
            Text(title,
                style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            if (value.isNotEmpty)
              Text(value,
                  style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black,
                      fontFamily: 'SourceHanSans')),
            if (head.isNotEmpty) ...[
              const SizedBox(width: 12),
              ClipOval(child: avatarImage(head, width: 30, height: 30)),
            ],
            const SizedBox(width: 12),
            Image.asset(RImg.iconAlipayMineBackBlack,
                width: 7.38, height: 12.89, fit: BoxFit.contain),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }

  /// 原账单标题行 type4/5 态：et_title 150dp 可编辑
  Widget _titleEditRow() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Text('账单标题',
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          SizedBox(
            width: 150,
            child: TextField(
              controller: _titlePCtrl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Image.asset(RImg.iconAlipayMineBackBlack,
              width: 7.38, height: 12.89, fit: BoxFit.contain),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  /// 原输入金额行：ClearEditTextView 14sp 黑，gravity 居右，minWidth 200dp，hint 未选择
  Widget _moneyRow() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Text('输入金额',
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200, maxWidth: 200),
            child: TextField(
              controller: _moneyCtrl,
              textAlign: TextAlign.right,
              textAlignVertical: TextAlignVertical.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: '未选择',
                hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Image.asset(RImg.iconAlipayMineBackBlack,
              width: 7.38, height: 12.89, fit: BoxFit.contain),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  /// 原备注行：et_b_remark weight1 ml12 mr12 单行
  Widget _remarkRow() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Text('备注',
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontFamily: 'SourceHanSans')),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _remarkCtrl,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans'),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Image.asset(RImg.iconAlipayMineBackBlack,
              width: 7.38, height: 12.89, fit: BoxFit.contain),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  /// 原是否显示扫码退款行（cl_scan_refund，默认「否」）
  Widget _scanRefundRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _chooseShowCode,
      child: SizedBox(
        height: 50,
        child: Stack(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text('是否显示扫码退款',
                    style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 32),
                child: Text(_isShowCode == 1 ? '是' : '否',
                    style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Image.asset(RImg.iconAlipayMineBackBlack,
                    width: 7.38, height: 12.89, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 0.33,
      margin: const EdgeInsets.only(left: 12),
      color: const Color(0xFFBCBCBC),
    );
  }

  Widget _confirmBtn() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _create,
        child: Container(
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
        ),
      ),
    );
  }
}

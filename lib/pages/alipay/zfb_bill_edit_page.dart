import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/zfb_bill_store.dart';
import '../../data/zfb_theme_store.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_bill_detail_page.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

const _blue = Color(0xFF1677FF);
const _ink = Color(0xFF222222);
const _gray = Color(0xFF8A8A8A);
const _cardBg = Colors.white;
const _pageBgEdit = Color(0xFFF7F8FA);

const _statusOptions = ['交易成功', '退款成功', '已退款', '等待确认收货'];
const _categoryOptions = [
  '转账红包',
  '餐饮美食',
  '生活服务',
  '服饰装扮',
  '充值缴费',
  '退款',
  '收入',
  '其他',
];
const _allBottomFeatures = [
  '联系收款方',
  '查看往来记录',
  '往来流水证明',
  '申请电子回单',
  '对此订单有疑问',
  '给TA发转账信息',
  '去分期',
  '联系付款方',
  '转账凭证',
  '联系商家',
  'AA收款',
  '开发票',
  '投诉',
];

String billStatusText(ZfbBill b) {
  if (b.tradeStatus.isNotEmpty) return b.tradeStatus;
  final t = b.customTitle;
  if (t.startsWith('发红包-退款') || t.startsWith('退款-商品售后') || b.payNote == '退款') {
    return '退款成功';
  }
  if (t.startsWith('红包-发给')) return '已退款';
  if (t.startsWith('Xingu/')) return '等待确认收货';
  return '交易成功';
}

String billListTitleText(ZfbBill b) {
  if (b.listTitleOverride.isNotEmpty) return b.listTitleOverride;
  return b.customTitle.isNotEmpty ? b.customTitle : ZfbBillStore.listTitle(b);
}

String billListSubtitleText(ZfbBill b) {
  if (b.listSubtitleOverride.isNotEmpty) return b.listSubtitleOverride;
  return b.payNote;
}

/// 长按账单行弹出的原版操作面板：查看账单详情 / 编辑账单 / 编辑标签 / 编辑备注 / 删除账单 / 取消。
Future<void> showZfbBillActionSheet(BuildContext context, int billIndex) async {
  final store = ZfbBillStore.instance;
  if (billIndex < 0 || billIndex >= store.bills.length) return;
  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      Widget item(String text, String value, {Color color = _ink}) => InkWell(
            onTap: () => Navigator.of(ctx).pop(value),
            child: SizedBox(
              height: 58,
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 16,
                    color: color,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
          );
      Widget line() =>
          const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE));
      return Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 6),
              item('查看账单详情', 'view'),
              line(),
              item('编辑账单', 'edit'),
              line(),
              item('编辑标签', 'tag'),
              line(),
              item('编辑备注', 'note'),
              line(),
              item('删除账单', 'delete', color: Color(0xFF333333)),
              Container(height: 6, color: const Color(0xFFF5F5F5)),
              item('取消', 'cancel'),
            ],
          ),
        ),
      );
    },
  );
  if (action == null || action == 'cancel') return;
  if (action == 'view') {
    if (!context.mounted) return;
    Navigator.of(context).push(
      ZfbSlideRoute<void>(
        builder: (_) => ZfbBillDetailPage(
          bill: store.bills[billIndex],
          billIndex: billIndex,
        ),
      ),
    );
  } else if (action == 'edit') {
    if (!context.mounted) return;
    Navigator.of(context).push(
      ZfbSlideRoute<void>(
          builder: (_) => ZfbBillEditPage(billIndex: billIndex)),
    );
  } else if (action == 'tag') {
    if (!context.mounted) return;
    final r = await showZfbEditDialog(
      context,
      title: '编辑标签',
      initial: store.bills[billIndex].tag,
      hint: '请输入标签',
      appendColon: false,
    );
    if (r != null) {
      store.patch(billIndex, (b) => b.copyWith(tag: r.trim()));
    }
  } else if (action == 'note') {
    if (!context.mounted) return;
    final r = await showZfbEditDialog(
      context,
      title: '编辑备注',
      initial: store.bills[billIndex].remark,
      hint: '请输入备注',
      appendColon: false,
    );
    if (r != null) {
      store.updateRemark(billIndex, r.trim());
    }
  } else if (action == 'delete') {
    store.removeAt(billIndex);
  }
}

class ZfbBillEditPage extends StatefulWidget {
  final int billIndex;
  const ZfbBillEditPage({super.key, required this.billIndex});

  @override
  State<ZfbBillEditPage> createState() => _ZfbBillEditPageState();
}

class _ZfbBillEditPageState extends State<ZfbBillEditPage> {
  int _tab = 0;

  ZfbBillStore get _store => ZfbBillStore.instance;

  void _patch(ZfbBill Function(ZfbBill) f) {
    setState(() => _store.patch(widget.billIndex, f));
  }

  Future<String?> _askText(String title, String initial,
      {TextInputType? keyboard, String? hint}) {
    return showZfbEditDialog(
      context,
      title: title,
      initial: initial,
      hint: hint ?? '',
      appendColon: false,
      keyboardType: keyboard,
    );
  }

  Future<void> _editMoney(ZfbBill b) async {
    final r = await _askText('交易金额', ZfbThemeStore.fmtMoney(b.money),
        keyboard: const TextInputType.numberWithOptions(decimal: true),
        hint: '0.00');
    if (r == null) return;
    final fen = double.tryParse(r.replaceAll(',', '').trim());
    if (fen == null) return;
    _store.updateMoney(widget.billIndex, (fen * 100).round());
    setState(() {});
  }

  Future<void> _editTime(ZfbBill b) async {
    final old = DateTime.fromMillisecondsSinceEpoch(b.transferTime);
    final date = await showDatePicker(
      context: context,
      initialDate: old,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: old.hour, minute: old.minute),
    );
    if (time == null) return;
    final next = DateTime(
        date.year, date.month, date.day, time.hour, time.minute, old.second);
    _store.updateTime(widget.billIndex, next.millisecondsSinceEpoch);
    setState(() {});
  }

  Future<void> _pickOption(String title, List<String> options, String current,
      ValueChanged<String> onPick) async {
    final r = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(title,
                    style: const TextStyle(fontSize: 15, color: _gray)),
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              for (final o in options)
                InkWell(
                  onTap: () => Navigator.of(ctx).pop(o),
                  child: SizedBox(
                    height: 50,
                    child: Center(
                      child: Text(
                        o,
                        style: TextStyle(
                          fontSize: 16,
                          color: o == current ? _blue : _ink,
                          fontWeight:
                              o == current ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (r != null) onPick(r);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    double D(num v) => v * w / 1080;
    return Scaffold(
      backgroundColor: _pageBgEdit,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            final idx = widget.billIndex;
            if (idx < 0 || idx >= _store.bills.length) {
              return const SizedBox.shrink();
            }
            final b = _store.bills[idx];
            return Column(
              children: [
                _tabs(D),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(D(30), D(24), D(30), D(60)),
                    child: switch (_tab) {
                      0 => _mainTab(D, b),
                      1 => _basicTab(D, b),
                      _ => _bottomTab(D, b),
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tabs(double Function(double) D) {
    const names = ['主要信息', '基本信息', '底部信息'];
    return SizedBox(
      height: D(150),
      child: Stack(
        children: [
          Positioned(
            left: D(20),
            top: 0,
            bottom: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: SizedBox(
                width: D(100),
                child: Center(
                  child: Icon(Icons.arrow_back_ios_new,
                      size: D(48), color: const Color(0xFF333333)),
                ),
              ),
            ),
          ),
          for (int i = 0; i < names.length; i++)
            Positioned(
              left: D(140 + i * 280.0),
              width: D(250),
              top: 0,
              height: D(150),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _tab = i),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      names[i],
                      style: TextStyle(
                        fontSize: D(42),
                        fontFamily: 'SourceHanSans',
                        fontWeight:
                            i == _tab ? FontWeight.w600 : FontWeight.w400,
                        color: i == _tab ? _blue : const Color(0xFF999999),
                      ),
                    ),
                    if (i == _tab)
                      Positioned(
                        bottom: D(18),
                        child: Container(
                          width: D(56),
                          height: D(8),
                          decoration: BoxDecoration(
                            color: _blue,
                            borderRadius: BorderRadius.circular(D(4)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(double Function(double) D, {required List<Widget> children}) {
    return Container(
      margin: EdgeInsets.only(bottom: D(24)),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(D(24)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _cardTitle(double Function(double) D, String text) {
    return Padding(
      padding: EdgeInsets.fromLTRB(D(32), D(30), D(32), D(12)),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontSize: D(42),
            fontWeight: FontWeight.w600,
            color: _ink,
            fontFamily: 'SourceHanSans',
          ),
        ),
      ),
    );
  }

  Widget _row(
    double Function(double) D, {
    required String label,
    required String value,
    VoidCallback? onTap,
    Widget? trailing,
    String? helper,
    bool divider = true,
    bool boldLabel = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(D(32), D(22), D(32), D(22)),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: D(40),
                      color: const Color(0xFF333333),
                      fontWeight: boldLabel ? FontWeight.w600 : FontWeight.w400,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                ),
                if (value.isNotEmpty)
                  Flexible(
                    flex: 5,
                    child: Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: D(40),
                        color: _ink,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                if (trailing != null) ...[
                  SizedBox(width: D(16)),
                  trailing,
                ] else if (onTap != null) ...[
                  SizedBox(width: D(8)),
                  Icon(Icons.chevron_right,
                      size: D(44), color: const Color(0xFFCCCCCC)),
                ],
              ],
            ),
          ),
        ),
        if (helper != null)
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(20)),
            child: Text(
              helper,
              style: TextStyle(
                fontSize: D(30),
                color: const Color(0xFF999999),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        if (divider)
          Divider(
            height: 1,
            thickness: 1,
            indent: D(32),
            color: const Color(0xFFF0F0F0),
          ),
      ],
    );
  }

  Widget _switch(
      double Function(double) D, bool value, ValueChanged<bool> onChanged) {
    return SizedBox(
      width: D(100),
      height: D(60),
      child: Transform.scale(
        scale: D(1.15),
        child: CupertinoSwitch(
          value: value,
          activeTrackColor: _blue,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _pillButton(
      double Function(double) D, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: D(116),
        height: D(58),
        decoration: BoxDecoration(
          color: _blue,
          borderRadius: BorderRadius.circular(D(12)),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: D(34),
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontFamily: 'SourceHanSans',
          ),
        ),
      ),
    );
  }

  Widget _billIcon(double Function(double) D, ZfbBill b) {
    String path;
    if (b.type == 1) {
      path = b.changeType == 1
          ? 'assets/img/ali_bl_icon_rp_green.png'
          : 'assets/img/ali_bl_icon_rp_orange.png';
    } else {
      path = b.changeType == 1
          ? 'assets/img/ali_bl_avatar_testbz.png'
          : 'assets/img/ali_bl_avatar_testbz2.png';
    }
    return SecureImage.asset(path,
        width: D(82),
        height: D(82),
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none);
  }

  Widget _mainTab(double Function(double) D, ZfbBill b) {
    final sign = b.changeType == 1 ? '+' : '-';
    return Column(
      children: [
        _card(D, children: [
          _cardTitle(D, '收单人信息'),
          _row(
            D,
            label: '交易方头像',
            value: '',
            onTap: () async {
              final opts = ['红包(绿)', '红包(橙)', '转账头像1', '转账头像2'];
              await _pickOption('交易方头像', opts, opts.first, (v) {
                setState(() {
                  _store.patch(widget.billIndex, (x) {
                    if (v == '红包(绿)') return x.copyWith(type: 1, changeType: 1);
                    if (v == '红包(橙)') return x.copyWith(type: 1, changeType: 0);
                    return x.copyWith(type: 2);
                  });
                });
              });
            },
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _billIcon(D, b),
                SizedBox(width: D(10)),
                Icon(Icons.chevron_right,
                    size: D(44), color: const Color(0xFFCCCCCC)),
              ],
            ),
          ),
          _row(
            D,
            label: '交易方名称',
            value: b.title,
            onTap: () async {
              final r = await _askText('交易方名称', b.title, hint: '请输入交易方名称');
              if (r != null && r.trim().isNotEmpty) {
                _store.updatePartyName(widget.billIndex, r.trim());
                setState(() {});
              }
            },
          ),
          _row(
            D,
            label: '名称右箭头',
            value: '',
            onTap: null,
            trailing: _switch(D, b.showNameArrow,
                (v) => _patch((x) => x.copyWith(showNameArrow: v))),
          ),
          _row(
            D,
            label: '交易金额',
            value: '$sign${ZfbThemeStore.fmtMoney(b.money)}',
            onTap: () => _editMoney(b),
          ),
          _row(
            D,
            label: '交易状态',
            value: billStatusText(b),
            onTap: () =>
                _pickOption('交易状态', _statusOptions, billStatusText(b), (v) {
              _patch((x) => x.copyWith(tradeStatus: v));
            }),
          ),
          _row(
            D,
            label: '状态右箭头',
            value: '',
            onTap: null,
            divider: false,
            trailing: _switch(D, b.showStatusArrow,
                (v) => _patch((x) => x.copyWith(showStatusArrow: v))),
          ),
        ]),
        _card(D, children: [
          _cardTitle(D, '账单列表信息'),
          _row(
            D,
            label: '显示交易状态',
            value: '',
            onTap: null,
            trailing: _switch(D, b.showListStatus,
                (v) => _patch((x) => x.copyWith(showListStatus: v))),
          ),
          _row(
            D,
            label: '列表显示标题',
            value: billListTitleText(b),
            helper: '个别账单列表显示的标题和交易方名称不一样',
            onTap: () async {
              final r = await _askText('列表显示标题', billListTitleText(b),
                  hint: '请输入列表显示标题');
              if (r != null && r.trim().isNotEmpty) {
                _patch((x) => x.copyWith(listTitleOverride: r.trim()));
              }
            },
          ),
          _row(
            D,
            label: '列表分类文字',
            value: billListSubtitleText(b),
            helper: '账单列表标题下方的灰色文字，如“转账红包”“充值缴费”',
            onTap: () async {
              final r = await _askText('列表分类文字', billListSubtitleText(b),
                  hint: '请输入列表分类文字');
              if (r != null && r.trim().isNotEmpty) {
                _patch((x) => x.copyWith(listSubtitleOverride: r.trim()));
              }
            },
          ),
          _row(
            D,
            label: '账单分类',
            value: b.payNote,
            onTap: () => _pickOption('账单分类', _categoryOptions, b.payNote, (v) {
              _store.updatePayNote(widget.billIndex, v);
              setState(() {});
            }),
          ),
          _row(
            D,
            label: '账单创建时间',
            value: ZfbBillStore.fmtFull(b.transferTime),
            helper: '用于账单列表的时间排序，与基本信息无关',
            divider: false,
            onTap: () => _editTime(b),
          ),
        ]),
        SizedBox(height: D(20)),
        Text(
          '修改后自动保存',
          style: TextStyle(
            fontSize: D(34),
            color: const Color(0xFFAAAAAA),
            fontFamily: 'SourceHanSans',
          ),
        ),
        SizedBox(height: D(20)),
      ],
    );
  }

  Widget _basicTab(double Function(double) D, ZfbBill b) {
    return Column(
      children: [
        _card(D, children: [
          _cardTitle(D, '基本内容'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(16)),
            child: Text(
              '点右侧“文字/时间”可设置右箭头、并入上一项（组合支付第二行）、灰色文字；详情页默认显示前三项，其余收进“更多”',
              style: TextStyle(
                fontSize: D(30),
                color: const Color(0xFF999999),
                height: 1.35,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
          _row(
            D,
            label: '创建时间',
            value: ZfbBillStore.fmtFull(b.transferTime),
            trailing: _pillButton(D, '时间', () => _editTime(b)),
          ),
          _row(
            D,
            label: '转账备注',
            value: b.remark,
            trailing: _pillButton(D, '文字', () async {
              final r = await _askText('转账备注', b.remark, hint: '请输入转账备注');
              if (r != null) {
                _store.updateRemark(widget.billIndex, r.trim());
                setState(() {});
              }
            }),
          ),
          _row(
            D,
            label: '对方账户',
            value: b.title,
            trailing: _pillButton(D, '文字', () async {
              final r = await _askText('对方账户', b.title, hint: '请输入对方账户');
              if (r != null && r.trim().isNotEmpty) {
                _store.updateAccount(widget.billIndex, r.trim());
                setState(() {});
              }
            }),
          ),
          _row(
            D,
            label: '收款方式',
            value: b.payMethod,
            trailing: _pillButton(D, '文字', () async {
              final r = await _askText('收款方式', b.payMethod, hint: '余额');
              if (r != null && r.trim().isNotEmpty) {
                _patch((x) => x.copyWith(payMethod: r.trim()));
              }
            }),
          ),
          _row(
            D,
            label: '订单号',
            value: ZfbBillStore.txnOf(b, widget.billIndex),
            trailing: _pillButton(D, '文字', () async {
              final r = await _askText(
                  '订单号', ZfbBillStore.txnOf(b, widget.billIndex),
                  hint: '请输入订单号');
              if (r != null) {
                _store.updateTxn(widget.billIndex, r.trim());
                setState(() {});
              }
            }),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), D(10), D(32), D(24)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: D(116),
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _BarcodePainter(b.transferTime + b.money),
                        ),
                      ),
                      SizedBox(height: D(8)),
                      Text(
                        'XXXX ****** 点击查看订单号',
                        style: TextStyle(
                          fontSize: D(28),
                          color: const Color(0xFF999999),
                          fontFamily: 'SourceHanSans',
                        ),
                      ),
                    ],
                  ),
                ),
                _switch(D, b.showOrderCode,
                    (v) => _patch((x) => x.copyWith(showOrderCode: v))),
              ],
            ),
          ),
        ]),
        _card(D, children: [
          _cardTitle(D, '商家小程序'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(30)),
            child: Row(
              children: [
                Container(
                  width: D(76),
                  height: D(76),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFDDE3EA)),
                    borderRadius: BorderRadius.circular(D(12)),
                  ),
                  child: Icon(Icons.article_outlined,
                      size: D(50), color: const Color(0xFF3B5BDB)),
                ),
                SizedBox(width: D(24)),
                Expanded(
                  child: Text('星图外卖',
                      style: TextStyle(
                          fontSize: D(40),
                          color: _ink,
                          fontWeight: FontWeight.w600)),
                ),
                _switch(D, b.showMiniProgram,
                    (v) => _patch((x) => x.copyWith(showMiniProgram: v))),
              ],
            ),
          ),
        ]),
        _card(D, children: [
          _cardTitle(D, '订单详情'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(30)),
            child: Row(
              children: [
                Container(
                  width: D(76),
                  height: D(76),
                  decoration: const BoxDecoration(
                    color: Color(0xFF32A8FF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person, size: D(52), color: Colors.white),
                ),
                SizedBox(width: D(24)),
                Expanded(
                  child: Text('订单商品名称',
                      style: TextStyle(
                          fontSize: D(40),
                          color: _ink,
                          fontWeight: FontWeight.w600)),
                ),
                _switch(D, b.showOrderDetail,
                    (v) => _patch((x) => x.copyWith(showOrderDetail: v))),
              ],
            ),
          ),
        ]),
        _card(D, children: [
          _cardTitle(D, '交易详情'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(30)),
            child: Row(
              children: [
                Container(
                  width: D(76),
                  height: D(76),
                  decoration: const BoxDecoration(
                    color: Color(0xFF32A8FF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person, size: D(52), color: Colors.white),
                ),
                SizedBox(width: D(24)),
                Expanded(
                  child: Text('交易名称',
                      style: TextStyle(
                          fontSize: D(40),
                          color: _ink,
                          fontWeight: FontWeight.w600)),
                ),
                _switch(D, b.showTradeDetail,
                    (v) => _patch((x) => x.copyWith(showTradeDetail: v))),
              ],
            ),
          ),
        ]),
        SizedBox(height: D(20)),
        Center(
          child: Text(
            '修改后自动保存',
            style: TextStyle(
              fontSize: D(34),
              color: const Color(0xFFAAAAAA),
              fontFamily: 'SourceHanSans',
            ),
          ),
        ),
        SizedBox(height: D(20)),
      ],
    );
  }

  Widget _bottomTab(double Function(double) D, ZfbBill b) {
    final selected = b.bottomFeatures;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(D, children: [
          _cardTitle(D, '预览效果'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(30)),
            child: Wrap(
              runSpacing: D(18),
              children: [
                for (final f in selected)
                  Container(
                    width: D(480),
                    height: D(64),
                    margin: EdgeInsets.only(right: D(20)),
                    child: Row(
                      children: [
                        Icon(Icons.widgets_outlined,
                            size: D(40), color: const Color(0xFF2F5DA8)),
                        SizedBox(width: D(12)),
                        Expanded(
                          child: Text(f,
                              style: TextStyle(
                                  fontSize: D(36),
                                  color: const Color(0xFF2F5DA8),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              _patch((x) => x.copyWith(bottomFeatures: [
                                    for (final e in x.bottomFeatures)
                                      if (e != f) e
                                  ])),
                          child: Padding(
                            padding: EdgeInsets.all(D(10)),
                            child: Icon(Icons.close,
                                size: D(36), color: const Color(0xFF333333)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: const Color(0xFFF0F0F0)),
          _cardTitle(D, '添加功能'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(30)),
            child: Wrap(
              runSpacing: D(18),
              children: [
                for (final f in _allBottomFeatures)
                  Container(
                    width: D(480),
                    height: D(64),
                    margin: EdgeInsets.only(right: D(20)),
                    child: Row(
                      children: [
                        Icon(Icons.widgets_outlined,
                            size: D(40), color: const Color(0xFF2F5DA8)),
                        SizedBox(width: D(12)),
                        Expanded(
                          child: Text(f,
                              style: TextStyle(
                                  fontSize: D(36),
                                  color: const Color(0xFF2F5DA8),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (selected.contains(f)) return;
                            _patch((x) => x.copyWith(
                                bottomFeatures: [...x.bottomFeatures, f]));
                          },
                          child: Padding(
                            padding: EdgeInsets.all(D(10)),
                            child: Icon(
                              selected.contains(f) ? Icons.check : Icons.add,
                              size: D(40),
                              color: selected.contains(f)
                                  ? _blue
                                  : const Color(0xFFCCCCCC),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ]),
        _card(D, children: [
          _cardTitle(D, '账单管理右侧入口'),
          _row(
            D,
            label: '我的消费图鉴',
            value: '',
            divider: false,
            onTap: null,
            trailing: _switch(D, b.showConsumeFootprint,
                (v) => _patch((x) => x.copyWith(showConsumeFootprint: v))),
          ),
        ]),
        _card(D, children: [
          _cardTitle(D, '标签“为您推荐”'),
          Padding(
            padding: EdgeInsets.fromLTRB(D(32), 0, D(32), D(30)),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('按账单分类自动推荐',
                  style: TextStyle(
                      fontSize: D(38),
                      color: _ink,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
        _card(D, children: [
          _row(
            D,
            label: '显示消费满意度评分',
            value: '',
            divider: false,
            onTap: null,
            trailing: _switch(D, b.showSatisfaction,
                (v) => _patch((x) => x.copyWith(showSatisfaction: v))),
          ),
        ]),
      ],
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final int seed;
  const _BarcodePainter(this.seed);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final paint = Paint()..color = const Color(0xFF111111);
    double x = size.width * 0.02;
    final end = size.width * 0.98;
    while (x < end) {
      final wBar = size.width * (0.006 + rnd.nextDouble() * 0.018);
      canvas.drawRect(
        Rect.fromLTWH(x, 0, wBar, size.height),
        paint,
      );
      x += wBar + size.width * (0.008 + rnd.nextDouble() * 0.02);
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter oldDelegate) => oldDelegate.seed != seed;
}

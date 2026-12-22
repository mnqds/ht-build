import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/trans_helper.dart';
import '../../res/dark_colors.dart';
import '../../res/fonts.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_trans_helper_upload_page.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信转账助手管理页（对标竞品截图复刻）：
/// 导航「微信转账助手」+ 右上人形图标（弹加数据菜单）；
/// 内容区为生成的卡片列表（汇总通知/日报/周报/月报）；
/// 底部白条：圆盘图标 + 我的账本/查收转账/经营指南；
/// 点卡片进编辑面板；菜单「进入转账助手」打开截图上传页。
class WxTransHelperManagePage extends StatefulWidget {
  const WxTransHelperManagePage({super.key});

  @override
  State<WxTransHelperManagePage> createState() =>
      _WxTransHelperManagePageState();
}

class _WxTransHelperManagePageState extends State<WxTransHelperManagePage> {
  static const Color _orange = Color(0xFFFFAA4F); // 截图实测 ¥盘/详情橙

  TransHelperCard? _editing; // 正在编辑的卡片（非空显示编辑面板）

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dc(0xFFEDEDED),
      body: Column(
          children: [
            WxNavBar(
              title: '微信转账助手',
              showBack: true,
              actions: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _openMenuSheet,
                  child: Container(
                    width: 44,
                    height: 43,
                    padding: const EdgeInsets.only(left: 10, right: 15),
                    alignment: Alignment.centerRight,
                    child: SecureImage.asset(RImg.thNavPerson, width: 18, height: 17),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Stack(
                children: [
                  Column(
                    children: [
                      Expanded(child: _buildCardList()),
                      const _BottomTabBar(),
                    ],
                  ),
                  // 编辑面板：盖住内容+底部白条，导航栏保持不暗
                  if (_editing != null)
                    Positioned.fill(
                      child: Column(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _closeEditor,
                              child: Container(color: Colors.black38),
                            ),
                          ),
                          _EditPanel(
                            card: _editing!,
                            orange: _orange,
                            onDone: _closeEditor,
                          ),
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

  Widget _buildCardList() {
    return AnimatedBuilder(
      animation: TransHelperStore.instance,
      builder: (_, __) {
        final cards = TransHelperStore.instance.cards;
        if (cards.isEmpty) return const SizedBox.expand();
        return ListView.builder(
          padding: const EdgeInsets.only(top: 28, bottom: 12),
          itemCount: cards.length,
          itemBuilder: (_, i) {
            final c = cards[i];
            if (c.type == TransHelperCardType.time) return _TimeDivider(card: c);
            return c.type == TransHelperCardType.summary
                ? _SummaryCard(card: c, orange: _orange, onTap: () => _edit(c))
                : _ReportCard(card: c, orange: _orange, onTap: () => _edit(c));
          },
        );
      },
    );
  }

  void _edit(TransHelperCard c) => setState(() => _editing = c);

  void _closeEditor() {
    TransHelperStore.instance.update();
    setState(() => _editing = null);
  }

  // ---------------- 右上人形图标：加数据菜单 ----------------

  void _openMenuSheet() {
    showAppSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black38,
      builder: (sheetCtx) => _MenuSheet(
        onItem: (index) {
          Navigator.pop(sheetCtx);
          switch (index) {
            case 0: // 新增转账收款汇总通知
              _addCard(TransHelperCard(type: TransHelperCardType.summary));
            case 1: // 新增昨日日报
              _addCard(TransHelperCard(
                  type: TransHelperCardType.daily,
                  scope: TransHelperDailyScope.yesterday));
            case 2: // 新增今日日报
              _addCard(TransHelperCard(
                  type: TransHelperCardType.daily,
                  scope: TransHelperDailyScope.today));
            case 3: // 新增周报
              _addCard(TransHelperCard(type: TransHelperCardType.weekly));
            case 4: // 新增月报
              _addCard(TransHelperCard(type: TransHelperCardType.monthly));
            case 5: // 新增时间：同微信支付页（TimeSelectDialog「发送时间」→ 时间条）
              showWxTimeSelect(
                context,
                title: '发送时间',
                onSelected: (t) => TransHelperStore.instance.add(
                    TransHelperCard(
                        type: TransHelperCardType.time, sendTime: t)),
              );
            case 6: // 进入转账助手
              Navigator.of(context).push(AppPageRoute(
                  builder: (_) => const WxTransHelperUploadPage()));
          }
        },
      ),
    );
  }

  void _addCard(TransHelperCard c) {
    TransHelperStore.instance.add(c);
    setState(() => _editing = c);
  }
}

// ================= 底部白条 =================

class _BottomTabBar extends StatelessWidget {
  const _BottomTabBar();

  static const _tabs = ['我的账本', '查收转账', '经营指南'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: dcCard,
        border: Border(top: BorderSide(color: dc(0xFFDDDDDD), width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              const SizedBox(width: 12),
              SecureImage.asset(RImg.thDial, width: 24, height: 26),
              const SizedBox(width: 6),
              for (final t in _tabs)
                Expanded(
                  child: Center(
                    child: Text(
                      t,
                      style: TextStyle(
                          fontSize: 15, color: dc(0xFF000000), fontFamily: F.wx.first),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= 时间条（同微信支付页「新增时间」） =================

/// 时间条：11sp 灰字居中，上 8 下 6（间距已按反馈调小）
class _TimeDivider extends StatelessWidget {
  final TransHelperCard card;
  const _TimeDivider({required this.card});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Center(
        child: Text(
          weChatTimeFormat2(card.sendTime),
          style: TextStyle(
              fontSize: 11, color: dc(0xFF878889), fontFamily: F.wx.first),
        ),
      ),
    );
  }
}

// ================= 汇总通知卡片 =================

class _SummaryCard extends StatelessWidget {
  final TransHelperCard card;
  final Color orange;
  final VoidCallback onTap;

  const _SummaryCard(
      {required this.card, required this.orange, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(card.title),
          const SizedBox(height: 4),
          Text(card.timeLabel,
              style: _s(13, dc(0xFF999999))),
          const SizedBox(height: 18),
          Center(
              child: Text('${card.totalLabel}:',
                  style: _s(13, dc(0xFF888888)))),
          const SizedBox(height: 6),
          Center(child: _bigMoney(card.total)),
          const SizedBox(height: 16),
          const _HairLine(),
          const SizedBox(height: 12),
          _kv('汇总:', card.summaryLine),
          const SizedBox(height: 8),
          _kv('详情:', card.detailLine, valueColor: orange),
          const SizedBox(height: 10),
          const _HairLine(),
          SizedBox(
            height: 46,
            child: Row(
              children: [
                Text('查看详情', style: _s(15, dc(0xFF000000))),
                const Spacer(),
                SecureImage.asset(RImg.thChevron, width: 8, height: 12.5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= 日报/周报/月报卡片 =================

class _ReportCard extends StatelessWidget {
  final TransHelperCard card;
  final Color orange;
  final VoidCallback onTap;

  const _ReportCard(
      {required this.card, required this.orange, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(card.title),
          const SizedBox(height: 18),
          Center(
              child: Text('${card.totalLabel}:',
                  style: _s(13, dc(0xFF888888)))),
          const SizedBox(height: 6),
          Center(child: _bigMoney(card.total)),
          const SizedBox(height: 16),
          const _HairLine(),
          const SizedBox(height: 12),
          _kv('说明:', card.note),
          const SizedBox(height: 8),
          _kv('更多:', '点击查看收入分析、顾客消费排行', valueColor: orange),
          const SizedBox(height: 10),
          const _HairLine(),
          SizedBox(
            height: 46,
            child: Row(
              children: [
                // 橙色转出图标（截图抠图）
                SecureImage.asset(RImg.thDisc, width: 19, height: 19),
                const SizedBox(width: 8),
                Text('转账助手', style: _s(15, dc(0xFF000000))),
                const Spacer(),
                SecureImage.asset(RImg.thMiniProgram, width: 15.5, height: 15.5),
                const SizedBox(width: 3),
                Text('小程序', style: _s(14, dc(0xFF576B95))),
                SecureImage.asset(RImg.thChevron, width: 8, height: 12.5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= 通用小部件 =================

class _CardShell extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _CardShell({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      decoration: BoxDecoration(
        color: dcCard,
        borderRadius: BorderRadius.circular(8),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

class _HairLine extends StatelessWidget {
  const _HairLine();

  @override
  Widget build(BuildContext context) =>
      Container(height: 0.5, color: dc(0xFFEEEEEE));
}

TextStyle _s(double size, Color color, [FontWeight? w]) => TextStyle(
    fontSize: size, color: color, fontWeight: w, fontFamily: F.wx.first);

Text _title(String t) => Text(t, style: _s(16, dc(0xFF000000), FontWeight.w500));

/// ¥100.00：¥ 小一号，数字大号加粗
Widget _bigMoney(double v) {
  return Text.rich(
    TextSpan(children: [
      TextSpan(text: '¥', style: _s(17, dc(0xFF000000), FontWeight.w500)),
      TextSpan(
          text: v.toStringAsFixed(2),
          style: _s(27, dc(0xFF000000), FontWeight.w700)),
    ]),
  );
}

/// 「说明:  xxx」键值行
Widget _kv(String label, String value, {Color? valueColor}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 50,
        child: Text(label, style: _s(14, dc(0xFF888888))),
      ),
      Expanded(
        child: Text(value, style: _s(14, valueColor ?? dc(0xFF000000))),
      ),
    ],
  );
}

// ================= 加数据菜单（iOS 样式底部弹层） =================

class _MenuSheet extends StatelessWidget {
  final ValueChanged<int> onItem;
  const _MenuSheet({required this.onItem});

  static const _items = [
    '新增转账收款汇总通知',
    '新增昨日日报',
    '新增今日日报',
    '新增周报',
    '新增月报',
    '新增时间',
    '进入转账助手',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < _items.length; i++) ...[
              if (i > 0)
                Container(height: 0.5, color: dc(0xFFE5E5E5)),
              InkWell(
                onTap: () => onItem(i),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  child: Text(_items[i], style: _s(17, dc(0xFF000000))),
                ),
              ),
            ],
            Container(height: 0.5, color: dc(0xFFE5E5E5)),
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 52,
                alignment: Alignment.center,
                child: Text('取消', style: _s(17, dc(0xFF000000))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= 编辑面板（字段 tab + 输入/滚轮 + 完成） =================

class _EditPanel extends StatefulWidget {
  final TransHelperCard card;
  final Color orange;
  final VoidCallback onDone;

  const _EditPanel(
      {required this.card, required this.orange, required this.onDone});

  @override
  State<_EditPanel> createState() => _EditPanelState();
}

class _EditPanelState extends State<_EditPanel> {
  static const Color _green = Color(0xFF5ABE74); // 截图实测选中tab绿（非微信绿）

  late List<({String label, String value})> _tabs;
  int _tab = 0;
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();

  // 发送时间滚轮当前值
  late DateTime _pickerDt;

  TransHelperCard get _card => widget.card;

  @override
  void initState() {
    super.initState();
    _tabs = _buildTabs();
    _pickerDt = _card.sendTime;
    _ctrl = TextEditingController();
    _syncCtrl();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<({String label, String value})> _buildTabs() {
    if (_card.type == TransHelperCardType.summary) {
      return [
        (label: '发送时间', value: ''),
        (label: '收款总额', value: _card.total.toStringAsFixed(2)),
        (label: '收款笔数', value: '${_card.count}'),
        (label: '转账人', value: _card.person),
        (label: '转账金额', value: _card.amount.toStringAsFixed(2)),
      ];
    }
    return [
      (label: '月份', value: '${_card.month}'),
      (label: '总额', value: _card.total.toStringAsFixed(2)),
      (label: '收款', value: _card.received.toStringAsFixed(2)),
    ];
  }

  bool get _isDateTab =>
      _card.type == TransHelperCardType.summary && _tab == 0;

  /// 当前 tab 的输入类型
  TextInputType get _kbType {
    if (_card.type == TransHelperCardType.summary) {
      switch (_tab) {
        case 1:
          return const TextInputType.numberWithOptions(decimal: true);
        case 2:
          return TextInputType.number;
        case 3:
          return TextInputType.text;
        case 4:
          return const TextInputType.numberWithOptions(decimal: true);
      }
    } else {
      switch (_tab) {
        case 0:
          return TextInputType.number;
        case 1:
        case 2:
          return const TextInputType.numberWithOptions(decimal: true);
      }
    }
    return TextInputType.text;
  }

  void _syncCtrl() {
    if (_isDateTab) {
      _ctrl.text = _card.sendTimeFull;
      return;
    }
    _ctrl.text = _tabs[_tab].value;
  }

  void _apply() {
    if (_isDateTab) {
      _card.sendTime = _pickerDt;
    } else {
      final t = _ctrl.text.trim();
      if (_card.type == TransHelperCardType.summary) {
        switch (_tab) {
          case 1:
            _card.total = double.tryParse(t) ?? _card.total;
          case 2:
            _card.count = int.tryParse(t) ?? _card.count;
          case 3:
            if (t.isNotEmpty) _card.person = t;
          case 4:
            _card.amount = double.tryParse(t) ?? _card.amount;
        }
      } else {
        switch (_tab) {
          case 0:
            _card.month = int.tryParse(t) ?? _card.month;
          case 1:
            _card.total = double.tryParse(t) ?? _card.total;
          case 2:
            _card.received = double.tryParse(t) ?? _card.received;
        }
      }
    }
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: dcCard,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTabsRow(),
            _buildInputRow(),
            if (_isDateTab) _buildWheelPicker(),
          ],
        ),
      ),
    );
  }

  // ---- 字段 tab 行 ----
  Widget _buildTabsRow() {
    final children = <Widget>[];
    for (int i = 0; i < _tabs.length; i++) {
      if (i > 0) {
        children.add(Container(width: 0.5, color: dc(0xFFE5E5E5)));
      }
      final selected = i == _tab;
      children.add(
        Expanded(
          child: InkWell(
            onTap: () {
              if (_tab == i) return;
              // 先提交上一个 tab 的文本，避免丢改动
              _applyTabSilently();
              setState(() {
                _tab = i;
                _syncCtrl();
              });
            },
            child: Container(
              height: 52,
              color: selected ? _green : dcCard,
              child: selected
                  ? Center(
                      child: Text(_tabs[i].label, style: _s(15, Colors.white)))
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_tabs[i].label, style: _s(14, dc(0xFF000000))),
                        if (_tabs[i].value.isNotEmpty)
                          Text(_tabs[i].value,
                              style: _s(12, dc(0xFF999999))),
                      ],
                    ),
            ),
          ),
        ),
      );
    }
    return Row(children: children);
  }

  /// 切 tab 前把文本框内容写回卡片（不关面板）
  void _applyTabSilently() {
    if (_isDateTab) return;
    final t = _ctrl.text.trim();
    if (_card.type == TransHelperCardType.summary) {
      switch (_tab) {
        case 1:
          _card.total = double.tryParse(t) ?? _card.total;
        case 2:
          _card.count = int.tryParse(t) ?? _card.count;
        case 3:
          if (t.isNotEmpty) _card.person = t;
        case 4:
          _card.amount = double.tryParse(t) ?? _card.amount;
      }
    } else {
      switch (_tab) {
        case 0:
          _card.month = int.tryParse(t) ?? _card.month;
        case 1:
          _card.total = double.tryParse(t) ?? _card.total;
        case 2:
          _card.received = double.tryParse(t) ?? _card.received;
      }
    }
    _tabs = _buildTabs();
  }

  // ---- 输入行 + 完成 ----
  Widget _buildInputRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: dc(0xFFEFEFEF),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: _isDateTab
                  ? Row(
                      children: [
                        Expanded(
                          child: Text(_pickerFull(_pickerDt),
                              style: _s(15, dc(0xFF000000))),
                        ),
                      ],
                    )
                  : TextField(
                      controller: _ctrl,
                      focusNode: _focus,
                      keyboardType: _kbType,
                      style: _s(15, dc(0xFF000000)),
                      cursorColor: _green,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        suffixIcon: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _ctrl,
                          builder: (_, v, __) => v.text.isEmpty
                              ? const SizedBox.shrink()
                              : GestureDetector(
                                  onTap: () {
                                    _ctrl.clear();
                                    setState(() {});
                                  },
                                  child: Icon(Icons.cancel,
                                      size: 16, color: dc(0xFFBBBBBB)),
                                ),
                        ),
                        suffixIconConstraints:
                            const BoxConstraints(minWidth: 20, minHeight: 20),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: _apply,
            child: Container(
              width: 84,
              height: 44,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: Text('完成', style: _s(16, Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // ---- 发送时间滚轮（年/月/日/时/分/秒） ----
  Widget _buildWheelPicker() {
    Widget col(int count, int initial, ValueChanged<int> onChanged) {
      return Expanded(
        child: SizedBox(
          height: 180,
          child: CupertinoPicker(
            itemExtent: 34,
            scrollController:
                FixedExtentScrollController(initialItem: initial),
            onSelectedItemChanged: onChanged,
            children: [
              for (int i = 0; i < count; i++)
                Center(
                  child: Text(
                    '$i'.padLeft(2, '0'),
                    style: _s(17, dc(0xFF000000)),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    Widget yearCol() {
      final years = List<int>.generate(11, (i) => 2020 + i);
      return Expanded(
        child: SizedBox(
          height: 180,
          child: CupertinoPicker(
            itemExtent: 34,
            scrollController: FixedExtentScrollController(
                initialItem: (_pickerDt.year - 2020)
                    .clamp(0, years.length - 1)),
            onSelectedItemChanged: (i) =>
                setState(() => _pickerDt = DateTime(years[i], _pickerDt.month,
                    _pickerDt.day, _pickerDt.hour, _pickerDt.minute, _pickerDt.second)),
            children: [
              for (final y in years)
                Center(child: Text('$y', style: _s(17, dc(0xFF000000)))),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 180,
      child: Row(
        children: [
          yearCol(),
          col(12, _pickerDt.month - 1,
              (i) => setState(() => _pickerDt = _with(m: i + 1))),
          col(31, _pickerDt.day - 1,
              (i) => setState(() => _pickerDt = _with(d: i + 1))),
          col(24, _pickerDt.hour,
              (i) => setState(() => _pickerDt = _with(h: i))),
          col(60, _pickerDt.minute,
              (i) => setState(() => _pickerDt = _with(min: i))),
          col(60, _pickerDt.second,
              (i) => setState(() => _pickerDt = _with(sec: i))),
        ],
      ),
    );
  }

  DateTime _with(
          {int? y, int? m, int? d, int? h, int? min, int? sec}) =>
      DateTime(y ?? _pickerDt.year, m ?? _pickerDt.month, d ?? _pickerDt.day,
          h ?? _pickerDt.hour, min ?? _pickerDt.minute, sec ?? _pickerDt.second);

  static String _pickerFull(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}-'
      '${dt.day.toString().padLeft(2, '0')} '
      '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}:'
      '${dt.second.toString().padLeft(2, '0')}';
}

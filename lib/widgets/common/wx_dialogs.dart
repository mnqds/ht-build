import 'package:flutter/material.dart';

import '../../data/wx_bank_list.dart';
import '../../data/font_scale_store.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import 'ui.dart';
import '../../res/app_transitions.dart';

/// 原 APK 通用弹窗集合（对标 module_comm/weight/dialog 下的三个 Dialog）
/// - BottomMenuDialog  → dialog_bottom_menu.xml + item_bottom_menu.xml
/// - TimeSelectDialog  → dialog_time_select.xml
/// - SelectBankDialog  → dialog_select_bank.xml + item_select_bank.xml

const String kWxSans = 'SourceHanSans';

// ---------------------------------------------------------------- BottomMenu

/// 底部选择菜单（BottomMenuDialog，window gravity = BOTTOM）
/// 列表项 18sp #0076ff；项间 1dp #dedede；取消项与列表间距 10dp。
void showWxBottomMenu(
  BuildContext context, {
  required List<String> items,
  required ValueChanged<int> onSelected,
  String cancelText = '取消',
}) {
  showAppDialog<void>(
    context: context,
    barrierColor: const Color(0x00000000),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.pop(ctx);
                  onSelected(i);
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: dcCard,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                  alignment: Alignment.center,
                  child: Text(items[i],
                      style: const TextStyle(
                          fontSize: 18,
                          color: Color(0xFF0076FF),
                          fontFamily: kWxSans)),
                ),
              ),
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(ctx),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: dcCard,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(8)),
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                margin: const EdgeInsets.only(top: 10),
                alignment: Alignment.center,
                child: Text(cancelText,
                    style: const TextStyle(
                        fontSize: 18,
                        color: Color(0xFF0076FF),
                        fontFamily: kWxSans)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- ModernMenu

/// 现代风格底部菜单（BottomMenuDialog#setModernStyle + setShowSelectedMark）
/// 实证：遮罩 #66000000；面板 #F6F7F9 顶圆角22；标题 68dp/20sp bold 强调色；
/// 右侧 × 钮 34dp 椭圆 #E9EAEC，字 24sp #5E6166；项为白底圆角14卡片，
/// 52dp/15sp bold #222222，当前项文本前缀「✓ 」且字色 #10C46A；
/// 取消项独立卡片，列表上 margin12、下 margin20。
void showWxModernMenu(
  BuildContext context, {
  required String title,
  required List<String> items,
  required ValueChanged<int> onSelected,
  int selectedIndex = -1,
  Color accent = const Color(0xFF07C160),
}) {
  showAppDialog<void>(
    context: context,
    barrierColor: const Color(0x66000000),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: dc(0xFFF6F7F9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏 68dp
            SizedBox(
              height: 68,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 16),
                child: Row(
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: accent,
                            fontFamily: kWxSans)),
                    const Spacer(),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dc(0xFFE9EAEC),
                          shape: BoxShape.circle,
                        ),
                        child: Text('×',
                            style: TextStyle(
                                fontSize: 24,
                                color: dc(0xFF5E6166),
                                height: 1.0,
                                fontFamily: kWxSans)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 20),
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          Navigator.pop(ctx);
                          onSelected(i);
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dcCard,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(i == selectedIndex ? '✓ ${items[i]}' : items[i],
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: i == selectedIndex
                                      ? const Color(0xFF10C46A)
                                      : dc(0xFF222222),
                                  fontFamily: kWxSans)),
                        ),
                      ),
                    ),
                  // 取消独立卡片
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: double.infinity,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dcCard,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: dc(0xFF222222),
                                fontFamily: kWxSans)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------- MultiInputTabs

/// 多标签输入弹窗（MultiInputTabsDialog → dialog_multi_input_tabs.xml）
/// 底部对齐、全宽、白底顶圆角16，遮罩 #33000000。
/// 标签行高55：选中格整格填充 #18C16C、标题 14sp bold 白色居中；
/// 未选中白底：标题 14sp bold #333333 贴中线偏上、当前数值 13sp #666666 贴中线偏下。
/// 标签数 ≤3 时等分屏宽，否则每格 112dp 可横向滚动（最小总宽 375dp）。
/// 输入框高48、左右边距24、上下边距20、底 #F6F6F6 圆角22、字号16 #333333、
/// hint #BDBDBD，右端 clear 图标（input_del）。
/// 确认方式与原版一致：键盘「下一项」切到下一个标签，最后一格回车即提交全部数值。
Future<List<String>?> showWxMultiInputTabsDialog(
  BuildContext context, {
  required List<String> tabs,
  required List<String> values,
  String hint = '请输入金额',
}) {
  return showAppDialog<List<String>>(
    context: context,
    barrierColor: const Color(0x33000000),
    builder: (ctx) => _WxMultiInputTabsDialog(
      tabs: tabs,
      values: values,
      hint: hint,
    ),
  );
}

class _WxMultiInputTabsDialog extends StatefulWidget {
  const _WxMultiInputTabsDialog({
    required this.tabs,
    required this.values,
    required this.hint,
  });

  final List<String> tabs;
  final List<String> values;
  final String hint;

  @override
  State<_WxMultiInputTabsDialog> createState() =>
      _WxMultiInputTabsDialogState();
}

class _WxMultiInputTabsDialogState extends State<_WxMultiInputTabsDialog> {
  late final List<String> _values =
      List<String>.from(widget.values.take(widget.tabs.length));
  late final TextEditingController _ctrl = TextEditingController(
      text: _values.isEmpty ? '' : _values[0]);
  final FocusNode _focus = FocusNode();
  int _selected = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _valueAt(int i) => i >= 0 && i < _values.length ? _values[i] : '';

  /// 未选中格显示的数值（空则显示 "0"，对标 getTabDisplayValue）
  String _display(int i) {
    final v = _valueAt(i);
    return v.isEmpty ? '0' : v;
  }

  void _saveCurrent() {
    if (_selected >= 0 && _selected < _values.length) {
      _values[_selected] = _ctrl.text;
    }
  }

  void _selectTab(int i) {
    if (i == _selected || i < 0 || i >= widget.tabs.length) return;
    _saveCurrent();
    setState(() => _selected = i);
    _ctrl.text = _valueAt(i);
    _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    _focus.requestFocus();
  }

  void _submit() {
    _saveCurrent();
    Navigator.pop(context, List<String>.from(_values));
  }

  /// 对标 selectNextOrSubmit：非末项切下一项，末项提交
  void _nextOrSubmit() {
    _saveCurrent();
    if (_selected < widget.tabs.length - 1) {
      _selectTab(_selected + 1);
    } else {
      _submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final n = widget.tabs.length;
    final tabW = (n > 0 && n <= 3) ? screenW / n : 112.0;
    final isLast = _selected >= n - 1;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标签行（hsv_tabs 55dp，最小宽 375dp）
            SizedBox(
              height: 55,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: screenW, maxWidth: 375),
                  child: Row(
                    children: [
                      for (var i = 0; i < n; i++)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _selectTab(i),
                          child: Container(
                            width: tabW,
                            height: 55,
                            color: i == _selected
                                ? const Color(0xFF18C16C)
                                : dcCard,
                            child: i == _selected
                                ? Center(
                                    child: Text(widget.tabs[i],
                                        style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                            fontFamily: kWxSans)),
                                  )
                                : Column(
                                    children: [
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: Text(widget.tabs[i],
                                              style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: dc(0xFF333333),
                                                  fontFamily: kWxSans)),
                                        ),
                                      ),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.topCenter,
                                          child: Text(_display(i),
                                              style: TextStyle(
                                                  fontSize: 13,
                                                  color: dc(0xFF666666),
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
              ),
            ),
            // 输入框（edt_value：48dp / 边距24·20 / #F6F6F6 圆角22 / 16sp）
            Padding(
              padding:
                  const EdgeInsets.only(left: 24, right: 24, top: 20, bottom: 20),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: dc(0xFFF6F6F6),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        textInputAction: isLast
                            ? TextInputAction.done
                            : TextInputAction.next,
                        onSubmitted: (_) => _nextOrSubmit(),
                        style: TextStyle(
                            fontSize: 17,
                            color: dc(0xFF333333),
                            fontFamily: kWxSans),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: widget.hint,
                          hintStyle: TextStyle(
                              fontSize: 17,
                              color: dc(0xFFBDBDBD),
                              fontFamily: kWxSans),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    // clear 图标（ClearEditTextView 的 input_del，有内容时显示）
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _ctrl,
                      builder: (_, v, __) => v.text.isEmpty
                          ? const SizedBox.shrink()
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                _ctrl.text = '';
                                _ctrl.selection =
                                    const TextSelection.collapsed(offset: 0);
                              },
                              child: Image.asset(RImg.inputDel,
                                  width: 16, height: 16, fit: BoxFit.contain),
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
}

// ------------------------------------------------------------- EditDouble

/// 「柱状图金额」弹窗（对标 dialog_edit_double.xml + 参考图实测）：
/// 卡片宽 326.7dp、圆角 6、顶部距屏 119.7dp（宽高按 1206×2622 dpr3 实测）；
/// 标题区 60dp（16sp #1a1a1a 居中）；每行 = 215×43.7dp 输入框（1px #8a8a8a 描边、
/// 圆角 8），行距 6.5dp，框内左「MM月」标签 15sp + 10dp + 数值 15sp；
/// 底部 47dp：上方 1px #e5e5e5 分隔线（左右内缩 10.7dp）+ 中间竖分隔线，
/// 「取消」16sp #8e8e8e /「确定」16sp #1a1a1a。
Future<List<String>?> showWxEditDoubleDialog(
  BuildContext context, {
  required String title,
  required List<String> labels,
  required List<String> values,
}) {
  final ctrls = [
    for (final v in values) TextEditingController(text: v),
  ];
  return showAppDialog<List<String>>(
    context: context,
    barrierColor: const Color(0x4D000000),
    builder: (ctx) => Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.only(top: 120, left: 37.7, right: 37.7),
      alignment: Alignment.topCenter,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 60,
              child: Center(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 17,
                        color: dc(0xFF1A1A1A),
                        fontFamily: kWxSans)),
              ),
            ),
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 6.5),
                child: Container(
                  width: 215,
                  height: 43.7,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: dc(0xFF8A8A8A)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(labels[i],
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF1A1A1A),
                              fontFamily: kWxSans)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: ctrls[i],
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                          style: TextStyle(
                              fontSize: 15,
                              color: dc(0xFF1A1A1A),
                              fontFamily: kWxSans),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.7),
              child: Container(height: 1, color: dc(0xFFE5E5E5)),
            ),
            SizedBox(
              height: 47,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx),
                      child: Center(
                        child: Text('取消',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF8E8E8E),
                                fontFamily: kWxSans)),
                      ),
                    ),
                  ),
                  Container(
                      width: 1, height: 47, color: dc(0xFFE5E5E5)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.pop(ctx, [
                        for (final c in ctrls) c.text,
                      ]),
                      child: Center(
                        child: Text('确定',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF1A1A1A),
                                fontFamily: kWxSans)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- TimeSelect

/// 时间滚轮选择（TimeSelectDialog，window gravity = BOTTOM）
/// 6 列滚轮：年 2014~2114 / 月 1~12 / 日 1~当月天数 / 时 / 分 / 秒。
/// [mode]：'all'=6 列全显（type 1）；'ym'=仅年月（type 2）；'y'=仅年（type 3）。
/// 「完成」等价于原 SimpleDateFormat("yyyy.MM.dd HH:mm:ss") 解析出的时间。
void showWxTimeSelect(
  BuildContext context, {
  String title = '发送时间',
  String mode = 'all',
  DateTime? initial,
  required ValueChanged<DateTime> onSelected,
}) {
  showAppDialog<void>(
    context: context,
    barrierColor: const Color(0x66000000),
    builder: (ctx) => _WxTimeSelectDialog(
      title: title,
      mode: mode,
      initial: initial ?? DateTime.now(),
      onDone: (dt) {
        Navigator.pop(ctx);
        onSelected(dt);
      },
    ),
  );
}

class _WxTimeSelectDialog extends StatefulWidget {
  final String title;

  /// 'all'=6 列全显；'ym'=仅年月；'y'=仅年（对应原 setType(1/2/3)）
  final String mode;
  final DateTime initial;
  final ValueChanged<DateTime> onDone;
  const _WxTimeSelectDialog(
      {required this.title,
      this.mode = 'all',
      required this.initial,
      required this.onDone});

  @override
  State<_WxTimeSelectDialog> createState() => _WxTimeSelectDialogState();
}

class _WxTimeSelectDialogState extends State<_WxTimeSelectDialog> {
  static const _minYear = 2014;
  static const _maxYear = 2114;

  late int _year, _month, _day, _hour, _minute, _second;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _year = t.year.clamp(_minYear, _maxYear);
    _month = t.month;
    _day = t.day;
    _hour = t.hour;
    _minute = t.minute;
    _second = t.second;
    _fixDay();
  }

  void _fixDay() {
    final max = DateTime(_year, _month + 1, 0).day;
    if (_day > max) _day = max;
  }

  // 原版星图实测（2026-12-19，MuMu 原版长按时间→中文时间）：
  // 白色底部弹层高 314.7dp，顶部圆角 10；标题 16sp #111 左 15 上 22；
  // 6 列中文滚轮（2026年/12月/19日/18时/48分/36秒），行距 36.3dp，
  // 选中行 #F7F7F7 圆角 6 高 41.3dp、左右 13.7dp；选中字 16sp w500 #111，其余 #999；
  // 底部绿色「确定」按钮左右 14.7、高 40.7、圆角 5、#07C160，白字 16sp。
  @override
  Widget build(BuildContext context) {
    final days = DateTime(_year, _month + 1, 0).day;
    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        height: 314.7,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15, top: 22),
              child: Text(widget.title,
                  style: TextStyle(
                      fontSize: 16,
                      height: 1.25,
                      fontWeight: FontWeight.w500,
                      color: dc(0xFF111111),
                      fontFamily: kWxSans)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 181.5,
              child: Stack(
                children: [
                  Positioned(
                    left: 13.7,
                    right: 13.7,
                    top: 72.6,
                    height: 41.3,
                    child: Container(
                      decoration: BoxDecoration(
                        color: dc(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                            flex: 68,
                            child: _wheel(
                                count: _maxYear - _minYear + 1,
                                initial: _year - _minYear,
                                labels: List.generate(
                                    _maxYear - _minYear + 1,
                                    (i) => '${_minYear + i}年'),
                                onChanged: (i) {
                              setState(() => _year = _minYear + i);
                              _fixDay();
                            })),
                        if (widget.mode != 'y')
                          Expanded(
                              flex: 52,
                              child: _wheel(
                                  count: 12,
                                  initial: _month - 1,
                                  labels: List.generate(
                                      12, (i) => '${i + 1}月'),
                                  onChanged: (i) {
                                setState(() => _month = i + 1);
                                _fixDay();
                              })),
                        if (widget.mode == 'all') ...[
                          Expanded(
                              flex: 52,
                              child: _wheel(
                                  count: days,
                                  initial: _day - 1,
                                  labels: List.generate(
                                      days, (i) => '${i + 1}日'),
                                  onChanged: (i) =>
                                      setState(() => _day = i + 1))),
                          Expanded(
                              flex: 52,
                              child: _wheel(
                                  count: 24,
                                  initial: _hour,
                                  labels: List.generate(24, (i) => '${i}时'),
                                  onChanged: (i) => setState(() => _hour = i))),
                          Expanded(
                              flex: 52,
                              child: _wheel(
                                  count: 60,
                                  initial: _minute,
                                  labels: List.generate(60, (i) => '${i}分'),
                                  onChanged: (i) =>
                                      setState(() => _minute = i))),
                          Expanded(
                              flex: 52,
                              child: _wheel(
                                  count: 60,
                                  initial: _second,
                                  labels: List.generate(60, (i) => '${i}秒'),
                                  onChanged: (i) =>
                                      setState(() => _second = i))),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.7),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onDone(DateTime(
                    _year, _month, _day, _hour, _minute, _second)),
                child: Container(
                  height: 40.7,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF07C160),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: const Text('确定',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFamily: kWxSans)),
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  static String p2(int v) => v.toString().padLeft(2, '0');

  Widget _wheel({
    required int count,
    required int initial,
    required List<String> labels,
    required ValueChanged<int> onChanged,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: FixedExtentScrollController(initialItem: initial),
      itemExtent: 36.3,
      diameterRatio: 1.6,
      perspective: 0.002,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (i) {
        if (i >= 0 && i < count) onChanged(i);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, i) {
          final selected = i == initial;
          return Center(
            child: Text(labels[i],
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                    fontSize: 16,
                    height: 1.0,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    color: selected
                        ? dc(0xFF111111)
                        : dc(0xFF999999),
                    fontFamily: kWxSans)),
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------- SelectBank

/// 选择银行卡（SelectBankDialog，window gravity = BOTTOM）
/// 两种状态由顶部两个块切换：黄色「选择银行」= 银行列表态；黄色「银行卡号」= 键盘态。
void showWxBankSelect(
  BuildContext context, {
  String title = '选择银行',
  String numTitle = '银行卡号',
  required void Function(String bank, String cardNo) onConfirm,
}) {
  showAppDialog<void>(
    context: context,
    barrierColor: const Color(0x00000000),
    builder: (ctx) => _WxBankSelectDialog(
      title: title,
      numTitle: numTitle,
      onConfirm: (b, n) {
        Navigator.pop(ctx);
        onConfirm(b, n);
      },
    ),
  );
}

class _WxBankSelectDialog extends StatefulWidget {
  final String title;
  final String numTitle;
  final void Function(String bank, String cardNo) onConfirm;
  const _WxBankSelectDialog(
      {required this.title,
      required this.numTitle,
      required this.onConfirm});

  @override
  State<_WxBankSelectDialog> createState() => _WxBankSelectDialogState();
}

class _WxBankSelectDialogState extends State<_WxBankSelectDialog> {
  static const _placeholder = '----';

  bool _keyboard = false; // false = 列表态，true = 键盘态
  String _bank = _placeholder;
  String _cardNo = '';

  /// 原 tv_show 文本 = String.format("%s(%s)", tvBank, tvBankNumber)
  /// tvBankNumber 被清空时原代码置回 "----"
  String get _showText => '$_bank(${_cardNo.isEmpty ? _placeholder : _cardNo})';

  void _tapBank() {
    setState(() => _keyboard = false);
  }

  void _tapNum() {
    setState(() => _keyboard = true);
  }

  void _pickBank(String name) {
    setState(() => _bank = name);
  }

  void _pressNum(String digit) {
    setState(() => _cardNo = _cardNo.replaceAll('-', '') + digit);
  }

  void _pressDelete() {
    if (_cardNo.isEmpty || _cardNo == _placeholder) return;
    setState(() => _cardNo = _cardNo.substring(0, _cardNo.length - 1));
  }

  void _done() {
    if (_bank.isEmpty || _bank == _placeholder) {
      showAppToast(context, '请选择银行');
      return;
    }
    if (_cardNo.isEmpty || _cardNo == _placeholder) {
      showAppToast(context, '请输入银行卡后四位数字');
      return;
    }
    widget.onConfirm(_bank, _cardNo);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: dcCard,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        height: 294,
        color: dcCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 顶部两个切换块
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _headerBlock(
                  title: widget.title,
                  value: _bank,
                  active: !_keyboard,
                  onTap: _tapBank,
                  showValue: _keyboard,
                ),
                _headerBlock(
                  title: widget.numTitle,
                  value: _placeholder,
                  active: _keyboard,
                  onTap: _tapNum,
                  showValue: !_keyboard,
                ),
              ],
            ),
            const _HairLine(),
            // 银行卡展示行
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _tapNum,
              child: Padding(
                padding: const EdgeInsets.only(left: 30),
                child: Row(
                  children: [
                    Image.asset(RImg.icEyes,
                        width: 15, height: 15, fit: BoxFit.contain),
                    Container(
                      margin: const EdgeInsets.only(left: 15),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(_showText,
                          style: TextStyle(
                              fontSize: 13,
                              color: dc(0xFF000000),
                              fontFamily: kWxSans)),
                    ),
                  ],
                ),
              ),
            ),
            const _HairLine(),
            Expanded(
              child: _keyboard ? _buildKeyboard() : _buildBankList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerBlock({
    required String title,
    required String value,
    required bool active,
    required VoidCallback onTap,
    required bool showValue,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 87,
        height: 42,
        color: active ? const Color(0xFFFFDA43) : dcCard,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: TextStyle(
                    fontSize: 13,
                    color: active ? const Color(0xFF000000) : dc(0xFF333333),
                    fontFamily: kWxSans)),
            if (showValue)
              Text(value,
                  style: TextStyle(
                      fontSize: 12,
                      color: dc(0xFF999999),
                      fontFamily: kWxSans)),
          ],
        ),
      ),
    );
  }

  Widget _buildBankList() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: kWxBankList.length,
      itemBuilder: (_, i) {
        final b = kWxBankList[i];
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _pickBank(b.$1),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 50),
            color: dcCard,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(b.$2, width: 30, height: 30, fit: BoxFit.contain),
                Text(b.$1,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: dc(0xFF000000),
                        fontFamily: kWxSans)),
              ],
            ),
          ),
        );
      },
    );
  }

  static const _keys = [
    ['7', '8', '9'],
    ['4', '5', '6'],
    ['1', '2', '3'],
    ['', '0', 'del'],
  ];

  Widget _buildKeyboard() {
    // 左侧 3 列数字 + 小数点占位（bt_point 无 tag，点击无操作），右侧「下一项」「完成」
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    for (final row in _keys)
                      Expanded(
                        child: Row(
                          children: [
                            for (final k in row)
                              Expanded(child: _key(k)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    Expanded(
                      child: _key('下一项', onTap: _done),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _done,
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          color: dc(0xFF283149),
                          child: const Text('完成',
                              style: TextStyle(
                                  fontSize: 17,
                                  color: Color(0xFFFFFFFF),
                                  fontFamily: kWxSans)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _key(String tag, {VoidCallback? onTap}) {
    if (tag == 'del') {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _pressDelete,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          alignment: Alignment.center,
          child: Image.asset(RImg.iconWechatKeyboardDelete,
              fit: BoxFit.contain),
        ),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? (() {
        if (tag.isEmpty) return; // bt_point 无 tag：点击无操作
        _pressNum(tag);
      }),
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        child: Text(tag,
            style: TextStyle(
                fontSize: 17,
                color: dc(0xFF000000),
                fontFamily: kWxSans)),
      ),
    );
  }
}

class _HairLine extends StatelessWidget {
  const _HairLine();
  @override
  Widget build(BuildContext context) => Container(
        height: 0.33,
        color: dc(0xFF999999),
      );
}

// ---------------------------------------------------------------- SaveMoney

/// 金额输入弹窗（SaveMoneyDialog，window gravity = BOTTOM，对标 dialog_save_money.xml）
/// 橙色标题 + 金额显示 + 数字键盘（右列「下一项 / 完成」）。
/// 返回输入金额字符串（如 "1.66"），取消返回 null。
Future<String?> showWxSaveMoneyDialog(
  BuildContext context, {
  String title = '充值金额',
  String hint = '输入充值金额',
  int maxDecimal = 2,
}) {
  return showAppSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x00000000),
    builder: (ctx) => _WxSaveMoneyDialog(
      title: title,
      hint: hint,
      maxDecimal: maxDecimal,
    ),
  );
}

class _WxSaveMoneyDialog extends StatefulWidget {
  final String title;
  final String hint;
  final int maxDecimal;
  const _WxSaveMoneyDialog({
    required this.title,
    required this.hint,
    required this.maxDecimal,
  });

  @override
  State<_WxSaveMoneyDialog> createState() => _WxSaveMoneyDialogState();
}

class _WxSaveMoneyDialogState extends State<_WxSaveMoneyDialog> {
  String _money = '';

  void _pressNum(String digit) {
    if (_money.contains('.')) {
      final dec = _money.split('.')[1];
      if (dec.length >= widget.maxDecimal) return;
    }
    setState(() => _money += digit);
  }

  void _pressPoint() {
    if (_money.contains('.')) return;
    setState(() {
      _money = _money.isEmpty ? '0.' : '$_money.';
    });
  }

  void _pressDelete() {
    if (_money.isEmpty) return;
    setState(() => _money = _money.substring(0, _money.length - 1));
  }

  /// 原「完成」：以 "." 开头时补 "0"
  String _normalize() => _money.startsWith('.') ? '0$_money' : _money;

  void _done() {
    Navigator.of(context).pop(_normalize());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: dcCard,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题 + 金额显示
          SizedBox(
            height: 44,
            child: Row(
              children: [
                Container(
                  width: 94,
                  height: 44,
                  color: const Color(0xFFF77624),
                  alignment: Alignment.center,
                  child: Text(widget.title,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: kWxSans)),
                ),
                Expanded(
                  child: Container(
                    height: 44,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 5),
                    child: Row(
                      children: [
                        Image.asset(RImg.iconWechatChangeDialog,
                            width: 20, height: 20, fit: BoxFit.contain),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _money.isEmpty ? widget.hint : _money,
                            style: TextStyle(
                                fontSize: 13,
                                color: _money.isEmpty
                                    ? dc(0xFFBBBBBB)
                                    : dc(0xFF000000),
                                fontFamily: kWxSans),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 键盘
          SizedBox(
            height: 250,
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      for (final row in [
                        ['7', '8', '9'],
                        ['4', '5', '6'],
                        ['1', '2', '3'],
                      ])
                        Expanded(
                          child: Row(
                            children: [
                              for (final k in row)
                                Expanded(
                                  child: _key(k, () => _pressNum(k)),
                                ),
                            ],
                          ),
                        ),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: _key('.', _pressPoint)),
                            Expanded(child: _key('0', () => _pressNum('0'))),
                            Expanded(child: _key('del', _pressDelete)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _done,
                          child: Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            color: dc(0xFFF1F1F1),
                            child: Text('下一项',
                                style: TextStyle(
                                    fontSize: 17,
                                    color: dc(0xFF000000),
                                    fontFamily: kWxSans)),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _done,
                          child: Container(
                            width: double.infinity,
                            alignment: Alignment.center,
                            color: dc(0xFF283149),
                            child: const Text('完成',
                                style: TextStyle(
                                    fontSize: 17,
                                    color: Color(0xFFFFFFFF),
                                    fontFamily: kWxSans)),
                          ),
                        ),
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

  Widget _key(String tag, VoidCallback onTap) {
    if (tag == 'del') {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.all(0.5),
          color: dc(0xFFF7F7F7),
          child: Image.asset(RImg.iconWechatKeyboardDelete,
              width: 24, height: 24, fit: BoxFit.contain),
        ),
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        margin: const EdgeInsets.all(0.5),
        color: const Color(0xFFF7F7F7),
        child: Text(tag,
            style: TextStyle(
                fontSize: 17,
                color: dc(0xFF000000),
                fontFamily: kWxSans)),
      ),
    );
  }
}

// ---------------------------------------------------------------- 字体大小

/// 字体大小调节弹窗（「+」菜单 → 字体大小，位于面容支付验证下方）。
/// 拖动滑杆实时预览，全 App 文字缩放（FontScaleStore，持久化）。
void showWxFontSizeDialog(BuildContext context) {
  showAppDialog<void>(
    context: context,
    builder: (ctx) => ListenableBuilder(
      listenable: FontScaleStore.instance,
      builder: (_, __) {
        final s = FontScaleStore.instance.value;
        return Dialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('字体大小',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111111),
                        fontFamily: kWxSans)),
                const SizedBox(height: 14),
                // 预览气泡（弹窗也在 AppScale 内，字体随滑杆实时变化）
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF95EC69),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('预览文字',
                      style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF000000),
                          fontFamily: kWxSans)),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('A',
                        style:
                            TextStyle(fontSize: 12, color: Color(0xFF666666))),
                    Expanded(
                      child: Slider(
                        value: s,
                        min: FontScaleStore.min,
                        max: FontScaleStore.max,
                        activeColor: const Color(0xFF07C160),
                        onChanged: FontScaleStore.instance.setScale,
                      ),
                    ),
                    const Text('A',
                        style:
                            TextStyle(fontSize: 20, color: Color(0xFF666666))),
                  ],
                ),
                Center(
                  child: Text('${(s * 100).round()}%',
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF999999),
                          fontFamily: kWxSans)),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('完成',
                        style: TextStyle(
                            fontSize: 15,
                            color: Color(0xFF07C160),
                            fontFamily: kWxSans)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
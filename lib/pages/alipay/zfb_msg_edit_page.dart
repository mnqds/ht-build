import 'package:flutter/material.dart';

import '../../data/zfb_service_msg_store.dart';
import '../../res/secure_assets.dart';

// 原版「修改支付/服务消息」整页设置：分组行 + 开关 + 删除/添加行 + 删除消息
// 全部尺寸/字号/颜色按原版截图逐像素量测（1080x2344, density 3.0 → 1dp=3px）：
//   页头 46.7dp(#F4F4F4) 标题 20sp/w500/#111111 x=44dp
//   分组带 28dp(#F4F4F4)，标题 14sp/#888888 x=14dp，右侧动作 15sp 红#FF3B30/绿#08AD58
//   行高 48.83dp + 0.5dp 全宽分割线 #E9E9E9；图标行 57.2dp；两行值行自适应
//   标签 18sp/w500/#111111 x=16dp；右侧值 17sp/#666666 行高1.33，右缘距右 35.7dp
//   箭头 4.3x7dp 1.15dp 描边 #B8B8B8，距右 18.3dp
const _cPageBg = Color(0xFFF4F4F4);
const _cInk = Color(0xFF111111);
const _cVal = Color(0xFF666666);
const _cGroup = Color(0xFF888888);
const _cRed = Color(0xFFFF3B30);
const _cGreen = Color(0xFF08AD58);
const _cLine = Color(0xFFE9E9E9);
const _cChev = Color(0xFFB8B8B8);
const _cBlue = Color(0xFF1677FF);

TextStyle _f(double s, Color c,
        {FontWeight w = FontWeight.w400, double? h}) =>
    TextStyle(
        fontSize: s, color: c, fontWeight: w, fontFamily: 'Roboto', height: h);

class ZfbMsgEditPage extends StatefulWidget {
  const ZfbMsgEditPage({super.key, required this.m, required this.isPay});

  final Map<String, String> m;
  final bool isPay;

  @override
  State<ZfbMsgEditPage> createState() => _ZfbMsgEditPageState();
}

class _ZfbMsgEditPageState extends State<ZfbMsgEditPage> {
  final _st = ZfbServiceMsgStore.instance;

  Map<String, String> get m => widget.m;

  // 可选图标（点击「自定义图标」循环切换）
  static const _iconList = [
    'assets/img/zfb_msg_huabei.png',
    'assets/img/zfb_msg_forest.png',
    'assets/img/zfb_msg_forest_energy.png',
    'assets/img/zfb_msg_farm_chick.png',
    'assets/img/me_merchant.png',
    'assets/img/zfb_msg_mobile.png',
    'assets/img/zfb_msg_withdraw.png',
    'assets/img/zfb_msg_shop.png',
    'assets/img/zfb_service_wealth.png',
    'assets/img/icon_alipay_ant.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cPageBg,
      body: Column(
        children: [
          _topBar(),
          Expanded(
              child: ListView(
                  padding: EdgeInsets.zero, children: _body())),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Container(
      color: _cPageBg,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      child: SizedBox(
        height: 46.7,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context),
              child: const SizedBox(
                width: 44,
                height: 46.7,
                child: Center(
                    child: Padding(
                        padding: EdgeInsets.only(left: 0.7),
                        child: _BackArrow())),
              ),
            ),
            const SizedBox(width: 2.7),
            Transform.translate(
              offset: const Offset(0, 0.6),
              child: Text(widget.isPay ? '修改支付消息' : '修改服务消息',
                  style: _f(20, _cInk, w: FontWeight.w500)),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body() {
    final t = m['type'] ?? 'simple';
    final g = <Widget>[];
    if (t == 'center') {
      g.addAll(_group('顶部头像', [
        _valueRow('自定义昵称', m['csName'] ?? '', () => _ask('自定义昵称', 'csName')),
        _valueRow('自定义时间', m['csTime'] ?? '', () => _ask('自定义时间', 'csTime')),
      ]));
      g.addAll(_group('头部内容', [
        _valueRow('修改标题', m['csTitle'] ?? '', () => _ask('修改标题', 'csTitle')),
      ]));
      g.addAll(_group('中间内容', [
        _valueRow('正文标签', m['csLabel'] ?? '', () => _ask('正文标签', 'csLabel')),
        _valueRow('正文内容', m['csBody'] ?? '', () => _ask('正文内容', 'csBody')),
      ]));
      g.addAll(_group('底部内容', [
        _valueRow('查看详情文字', m['csLink'] ?? '',
            () => _ask('查看详情文字', 'csLink')),
      ]));
    } else if (t == 'wealth') {
      g.addAll(_group('顶部头像', [
        _valueRow('自定义图标', '', _cycleIcon,
            trailing: _avatarThumb(), iconRow: true),
        _valueRow('自定义昵称', m['wName'] ?? '', () => _ask('自定义昵称', 'wName')),
        _valueRow('自定义时间', m['wTime'] ?? '', () => _ask('自定义时间', 'wTime')),
      ]));
      g.addAll(_group('头部内容', [
        _valueRow('收益标签', m['wLabel'] ?? '', () => _ask('收益标签', 'wLabel')),
        _valueRow('总收益', m['wTotal'] ?? '', () => _ask('总收益', 'wTotal')),
        _valueRow('收益日期', m['wDate'] ?? '', () => _ask('收益日期', 'wDate')),
        _valueRow('奖励内容', m['wBonus'] ?? '', () => _ask('奖励内容', 'wBonus')),
        for (var i = 1; i <= 3; i++) ...[
          _valueRow('第$i项名称', m['w${i}n'] ?? '',
              () => _ask('第$i项名称', 'w${i}n')),
          _valueRow('第$i项金额', m['w${i}v'] ?? '',
              () => _ask('第$i项金额', 'w${i}v')),
        ],
      ]));
      g.addAll(_group('底部内容', [
        _valueRow('查看详情文字', m['link'] ?? '', () => _ask('查看详情文字', 'link')),
        _valueRow('奖励文字', m['reward'] ?? '', () => _ask('奖励文字', 'reward')),
      ]));
    } else if (t == 'star') {
      g.addAll(_group('顶部头像', [
        _valueRow('自定义昵称', m['xName'] ?? '', () => _ask('自定义昵称', 'xName')),
        _valueRow('自定义时间', m['xTime'] ?? '', () => _ask('自定义时间', 'xTime')),
      ]));
      g.addAll(_group('头部内容', [
        _valueRow('金额上方提示', m['xLabel'] ?? '', () => _ask('金额上方提示', 'xLabel')),
        _valueRow('修改金额', m['xMoney'] ?? '', () => _ask('修改金额', 'xMoney')),
      ]));
      g.addAll(_group('中间内容', [
        _valueRow('中间第1行标题', m['xk1'] ?? '', () => _ask('中间第1行标题', 'xk1')),
        _valueRow('中间第1行内容', m['xv1'] ?? '', () => _ask('中间第1行内容', 'xv1')),
        _valueRow('中间第2行标题', m['xk2'] ?? '', () => _ask('中间第2行标题', 'xk2')),
        _valueRow('中间第2行内容', m['xv2'] ?? '', () => _ask('中间第2行内容', 'xv2')),
      ]));
      g.addAll(_group('底部内容', [
        _valueRow('查看详情文字', m['xHint'] ?? '', () => _ask('查看详情文字', 'xHint')),
        _valueRow('奖励文字', m['xReward'] ?? '', () => _ask('奖励文字', 'xReward')),
      ]));
    } else {
      final rows = int.tryParse(m['rows'] ?? '0') ?? 0;
      final hintOn = (m['hint'] ?? '').isNotEmpty;
      g.addAll(_group('顶部头像', [
        _valueRow('自定义图标', '', _cycleIcon,
            trailing: _avatarThumb(), iconRow: true),
        _valueRow('自定义昵称', m['name'] ?? '', () => _ask('自定义昵称', 'name')),
        _valueRow('自定义时间', m['time'] ?? '', () => _ask('自定义时间', 'time')),
      ]));
      g.addAll(_group('头部内容', [
        _valueRow('金额上方提示', m['label'] ?? '', () => _ask('金额上方提示', 'label')),
        _valueRow('修改金额', m['money'] ?? '', () => _ask('修改金额', 'money')),
        _switchRow('显示查看详情', hintOn, () {
          setState(() {
            if (hintOn) {
              m['_hintBak'] = m['hint'] ?? '';
              _st.setMsg(m, 'hint', '');
            } else {
              final bak = m['_hintBak'] ?? '';
              _st.setMsg(m, 'hint', bak.isEmpty ? '查看详情' : bak);
            }
          });
        }),
      ]));
      final mid = <Widget>[];
      for (var i = 1; i <= rows; i++) {
        mid.add(_valueRow('中间第$i行标题', m['r${i}k'] ?? '',
            () => _ask('中间第$i行标题', 'r${i}k')));
        mid.add(_valueRow('中间第$i行内容', m['r${i}v'] ?? '',
            () => _ask('中间第$i行内容', 'r${i}v')));
      }
      g.addAll(_group('中间内容', mid,
          actions: Transform.translate(
            offset: const Offset(0, -2),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _removeRow,
                child: Text('删除指定行', style: _f(14.5, _cRed)),
              ),
              const SizedBox(width: 19),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _addRow,
                child: Text('添加一行', style: _f(14.5, _cGreen)),
              ),
            ]),
          )));
      g.addAll(_group('底部内容', [
        _valueRow('查看详情文字', m['link'] ?? '', () => _ask('查看详情文字', 'link')),
        _valueRow('奖励文字', m['reward'] ?? '', () => _ask('奖励文字', 'reward')),
      ]));
    }
    g.add(_deleteButton());
    return g;
  }

  List<Widget> _group(String title, List<Widget> rows, {Widget? actions}) => [
        Container(
          height: 28,
          color: _cPageBg,
          padding: const EdgeInsets.only(left: 13.3, right: 13.3, top: 6.5, bottom: 1.4),
          child: Row(
            children: [
              Text(title, style: _f(13.5, _cGroup)),
              const Spacer(),
              if (actions != null) actions,
            ],
          ),
        ),
        ...rows,
      ];

  Widget _valueRow(String label, String value, VoidCallback onTap,
      {Widget? trailing, bool iconRow = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: iconRow ? 57.2 : 48.83),
              child: Padding(
                padding: const EdgeInsets.only(left: 13.3, right: 18.3),
                child: Row(
                  children: [
                    Text(label,
                        style: _f(18, _cInk, w: FontWeight.w500)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.7),
                        child: trailing != null
                            ? Align(
                                alignment: Alignment.centerRight, child: trailing)
                            : (value.isEmpty
                                ? const SizedBox.shrink()
                                : Text(value,
                                    textAlign: TextAlign.right,
                                    style: _f(17, _cVal, h: 1.33))),
                      ),
                    ),
                    const SizedBox(width: 12.4),
                    const _Chevron(),
                  ],
                ),
              ),
            ),
            Container(height: 0.5, color: _cLine),
          ],
        ),
      ),
    );
  }

  Widget _avatarThumb() {
    final a = m['avatar'] ?? '';
    if (a.isEmpty) return const SizedBox.shrink();
    if (a == 'transfer') {
      return const Icon(Icons.swap_horiz, size: 36, color: _cBlue);
    }
    return ClipOval(
      child: SecureImage.asset(a,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox(width: 36, height: 36)),
    );
  }

  Widget _switchRow(String label, bool value, VoidCallback onChanged) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48.83),
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 22.1),
              child: Row(
                children: [
                  Text(label, style: _f(18, _cInk, w: FontWeight.w500)),
                  const Spacer(),
                  _Toggle(value: value, onChanged: onChanged),
                ],
              ),
            ),
          ),
          Container(height: 0.5, color: _cLine),
        ],
      ),
    );
  }

  Widget _deleteButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 10.7),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          _st.removeMsg(m);
          Navigator.pop(context);
        },
        child: Container(
          height: 45,
          color: Colors.white,
          alignment: Alignment.center,
          child: Text('删除该条消息', style: _f(14.5, _cRed)),
        ),
      ),
    );
  }

  void _cycleIcon() {
    final cur = m['avatar'] ?? '';
    final i = _iconList.indexOf(cur);
    final next = _iconList[(i + 1) % _iconList.length];
    setState(() => _st.setMsg(m, 'avatar', next));
  }

  void _addRow() {
    final rows = int.tryParse(m['rows'] ?? '0') ?? 0;
    if (rows >= 4) return;
    setState(() => _st.setMsg(m, 'rows', '${rows + 1}'));
  }

  void _removeRow() {
    final rows = int.tryParse(m['rows'] ?? '0') ?? 0;
    if (rows <= 1) return;
    setState(() {
      m.remove('r${rows}k');
      m.remove('r${rows}v');
      m.remove('r${rows}c');
      m.remove('r${rows}pill');
      _st.setMsg(m, 'rows', '${rows - 1}');
    });
  }

  Future<void> _ask(String title, String key) async {
    final c = TextEditingController(text: m[key] ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title, style: _f(17, _cInk, w: FontWeight.w500)),
        content: TextField(
          controller: c,
          autofocus: true,
          style: _f(17, _cInk),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('取消', style: _f(16, _cVal))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('确定', style: _f(16, _cBlue))),
        ],
      ),
    );
    if (ok == true) {
      setState(() => _st.setMsg(m, key, c.text.trim()));
    }
    Future.delayed(const Duration(milliseconds: 400), c.dispose);
  }
}

/// 原版返回箭头：12x23dp、1.1dp 圆头描边、#111111
class _BackArrow extends StatelessWidget {
  const _BackArrow();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(12, 23),
      painter: _BackArrowPainter(),
    );
  }
}

class _BackArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _cInk
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width - 0.55, 0.55)
      ..lineTo(0.55, size.height / 2)
      ..lineTo(size.width - 0.55, size.height - 0.55);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 原版行尾箭头：4.3x7dp
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(4.3, 7),
      painter: _ChevronPainter(),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _cChev
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(0.6, 0.6)
      ..lineTo(size.width - 0.6, size.height / 2)
      ..lineTo(0.6, size.height - 0.6);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 原版开关：轨道 23.3x13.3dp（#1677FF），白色拇指 17.5dp（带阴影），
/// 拇指圆心压在轨道端点，整体 32.1dp 宽
class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    const w = 32.1, h = 17.5, tw = 23.3, th = 13.3, dw = 17.5;
    final trackLeft = value ? 0.0 : (w - tw);
    final thumbLeft = value ? (tw - dw / 2) : (w - tw - dw / 2);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged,
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 150),
              left: trackLeft,
              top: (h - th) / 2,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: tw,
                height: th,
                decoration: BoxDecoration(
                  color: value ? _cBlue : const Color(0xFFE5E5E5),
                  borderRadius: BorderRadius.circular(th / 2),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 150),
              left: thumbLeft,
              top: (h - dw) / 2,
              child: Container(
                width: dw,
                height: dw,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 2,
                        offset: Offset(0, 0.5)),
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

import 'package:flutter/material.dart';

import '../../data/zfb_theme_store.dart';
import '../../data/zfb_xiaohebao_store.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_edit_dialog.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 支付宝小荷包（原版 星图自媒体 · 商家版，实测 1080×2344 @3x）
/// 白底 + 黄色荷包卡片（标题/成员/金额/兑换设置）+ 底部悬浮三段导航
class ZfbMerchantXiaohebaoPage extends StatefulWidget {
  const ZfbMerchantXiaohebaoPage({super.key});

  @override
  State<ZfbMerchantXiaohebaoPage> createState() =>
      _ZfbMerchantXiaohebaoPageState();
}

class _ZfbMerchantXiaohebaoPageState extends State<ZfbMerchantXiaohebaoPage> {
  static const Color _text = Color(0xFF222222);
  static const String _font = 'SourceHanSans';

  bool _visible = true;
  int _nav = 0;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFFCFCFD),
          body: Stack(
            children: [
              Column(
                children: [
                  SizedBox(height: MediaQuery.paddingOf(context).top),
                  _header(context),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: ZfbXiaohebaoStore.instance,
                      builder: (_, __) {
                        final list = ZfbXiaohebaoStore.instance.list;
                        return SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 100),
                          child: Column(
                            children: [
                              for (var i = 0; i < list.length; i++) ...[
                                _card(list[i], i),
                                const SizedBox(height: 12),
                              ],
                              _rowEntry('压箱底的小荷包'),
                              const SizedBox(height: 10),
                              _rowEntry('附近荷包', down: true, bold: true),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 18,
                child: Center(child: _bottomNav()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 40,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Padding(
                padding: EdgeInsets.only(left: 18, top: 11),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: CustomPaint(
                    size: Size(11, 20),
                    painter: _Chevron(color: _text, left: true, stroke: 1.8),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 39.7,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text('支付宝小荷包',
                  style: TextStyle(
                      fontSize: 19.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: _text,
                      fontFamily: _font)),
            ),
          ),
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: Row(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _create,
                    child: Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F2F3),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: const [
                          Text('+',
                              style: TextStyle(
                                  fontSize: 17,
                                  height: 1.0,
                                  color: _text,
                                  fontFamily: _font)),
                          SizedBox(width: 4),
                          Text('新建荷包',
                              style: TextStyle(
                                  fontSize: 14.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w500,
                                  color: _text,
                                  fontFamily: _font)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _moreMenu,
                    child: Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F2F3),
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.more_horiz, size: 18, color: _text),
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

  Future<void> _create() async {
    final name =
        await showWxEditTextDialog(context, title: '新建荷包', hint: '给荷包起个名字');
    if (name == null) return;
    ZfbXiaohebaoStore.instance.addHebao(name);
  }

  Widget _card(Hebao h, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _cardMenu(index),
      onLongPress: () => _deleteCard(index),
      child: Container(
        height: 172,
        margin: const EdgeInsets.fromLTRB(12.7, 8, 12.7, 0),
        decoration: BoxDecoration(
          color: const Color(0xFFEFC21C),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // 装饰：左上斜向浅色带
            Positioned(
              left: -40,
              top: -46,
              child: Transform.rotate(
                angle: -0.32,
                child: Container(
                  width: 320,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0x1AFFFFFF),
                    borderRadius: BorderRadius.circular(35),
                  ),
                ),
              ),
            ),
            // 装饰：右下浅色圆弧
            Positioned(
              right: -46,
              bottom: -60,
              child: Container(
                width: 190,
                height: 130,
                decoration: BoxDecoration(
                  color: const Color(0x14FFFFFF),
                  borderRadius: BorderRadius.circular(65),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editEmoji(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(h.emoji,
                              style:
                                  const TextStyle(fontSize: 14, height: 1.0)),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editName(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(h.name,
                              style: const TextStyle(
                                  fontSize: 15.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: _font)),
                        ),
                      ),
                      const Spacer(),
                      ..._members(h, index),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _editMoney(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text('¥${ZfbThemeStore.fmtMoney(h.cents)}',
                              style: const TextStyle(
                                  fontSize: 24,
                                  height: 1.1,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'WeChatSans')),
                        ),
                      ),
                      const SizedBox(width: 7),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _visible = !_visible),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: Center(
                            child: CustomPaint(
                              size: const Size(20, 15),
                              painter: _EyePainter(visible: _visible),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const CustomPaint(
                          size: Size(22, 22), painter: _ScanPainter()),
                      const SizedBox(width: 12),
                      const CustomPaint(
                          size: Size(22, 22), painter: _AppsPainter()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _members(Hebao h, int index) {
    final list = <Widget>[];
    for (var i = 0; i < h.avatars.length && i < 2; i++) {
      if (i > 0) {
        list.add(const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: Icon(Icons.favorite, size: 13, color: Color(0xFFFF5568)),
        ));
      }
      list.add(GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _avatarMenu(index, i),
        child: ClipOval(
          child: avatarImage(h.avatars[i], width: 26, height: 26),
        ),
      ));
    }
    return list;
  }

  // ---------- 编辑动作 ----------

  void _editMoney(int index) {
    showZfbMoneyEdit(
      context,
      title: '修改金额',
      hint: '请输入金额',
      onSure: (fen) {
        final yuan = (fen / 100.0).toStringAsFixed(2);
        ZfbXiaohebaoStore.instance.setMoney(index, yuan);
      },
    );
  }

  Future<void> _editName(int index) async {
    final h = ZfbXiaohebaoStore.instance.list[index];
    final name = await showWxEditTextDialog(context,
        title: '修改荷包名称', hint: '给荷包起个名字', initial: h.name);
    if (name == null) return;
    ZfbXiaohebaoStore.instance.rename(index, name);
  }

  Future<void> _editEmoji(int index) async {
    final h = ZfbXiaohebaoStore.instance.list[index];
    final e = await showWxEditTextDialog(context,
        title: '修改图标', hint: '输入一个 emoji', initial: h.emoji);
    if (e == null) return;
    ZfbXiaohebaoStore.instance.setEmoji(index, e);
  }

  void _avatarMenu(int index, int slot) {
    showWxBottomMenu(
      context,
      items: const ['更换头像', '移除该成员'],
      onSelected: (i) {
        if (i == 0) {
          _pickAvatar(index, slot);
        } else if (i == 1) {
          ZfbXiaohebaoStore.instance.removeAvatarAt(index, slot);
          showAppToast(context, '已移除');
        }
      },
    );
  }

  void _pickAvatar(int index, int slot) {
    final items = [
      for (var i = 0; i < kHebaoAvatarOptions.length; i++) '头像 ${i + 1}',
    ];
    showWxBottomMenu(
      context,
      items: items,
      onSelected: (i) {
        if (i < 0 || i >= kHebaoAvatarOptions.length) return;
        ZfbXiaohebaoStore.instance
            .setAvatar(index, slot, kHebaoAvatarOptions[i]);
      },
    );
  }

  void _cardMenu(int index) {
    showWxBottomMenu(
      context,
      items: const ['修改金额', '修改名称', '修改图标', '删除该荷包'],
      onSelected: (i) {
        switch (i) {
          case 0:
            _editMoney(index);
            break;
          case 1:
            _editName(index);
            break;
          case 2:
            _editEmoji(index);
            break;
          case 3:
            _deleteCard(index);
            break;
        }
      },
    );
  }

  void _deleteCard(int index) {
    showWxBottomMenu(
      context,
      items: const ['删除该荷包'],
      onSelected: (i) {
        if (i != 0) return;
        ZfbXiaohebaoStore.instance.removeAt(index);
        showAppToast(context, '已删除');
      },
    );
  }

  void _moreMenu() {
    showWxBottomMenu(
      context,
      items: const ['清空全部荷包'],
      onSelected: (i) {
        if (i != 0) return;
        ZfbXiaohebaoStore.instance.clearAll();
        showAppToast(context, '已清空');
      },
    );
  }

  Widget _rowEntry(String label, {bool down = false, bool bold = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, '开发中'),
      child: Container(
        height: 34,
        padding: const EdgeInsets.only(left: 16, right: 16),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: bold ? 15.5 : 14,
                    height: 1.2,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
                    color: _text,
                    fontFamily: _font)),
            const SizedBox(width: 3),
            CustomPaint(
              size: const Size(7, 5),
              painter: _Chevron(
                  color: const Color(0xFF999999), down: down, stroke: 1.2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNav() {
    return Container(
      width: 300,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          _navItem(0, Icons.home_rounded, '首页'),
          _navItem(1, Icons.grid_view_rounded, '插件广场'),
          _navItem(2, Icons.explore_outlined, '荷包圈'),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _nav == index;
    final color = active ? const Color(0xFFFF7A00) : const Color(0xFF333333);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _nav = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 10.5,
                    height: 1.1,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                    fontFamily: _font)),
          ],
        ),
      ),
    );
  }
}

class _Chevron extends CustomPainter {
  final Color color;
  final bool left;
  final bool down;
  final double stroke;
  const _Chevron({
    required this.color,
    this.left = false,
    this.down = false,
    this.stroke = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    if (down) {
      path.moveTo(0, size.height * 0.15);
      path.lineTo(size.width / 2, size.height * 0.85);
      path.lineTo(size.width, size.height * 0.15);
    } else if (left) {
      path.moveTo(size.width * 0.85, 0);
      path.lineTo(size.width * 0.15, size.height / 2);
      path.lineTo(size.width * 0.85, size.height);
    } else {
      path.moveTo(size.width * 0.15, 0);
      path.lineTo(size.width * 0.85, size.height / 2);
      path.lineTo(size.width * 0.15, size.height);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _Chevron oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.left != left ||
      oldDelegate.down != down ||
      oldDelegate.stroke != stroke;
}

/// 荷包卡右下角「扫一扫」图标：四角括号 + 中间横线（白色描边）
class _ScanPainter extends CustomPainter {
  const _ScanPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;
    final h = size.height;
    final a = w * 0.32; // 角长
    final p = Path()
      // 左上
      ..moveTo(0, a)
      ..lineTo(0, 0)
      ..lineTo(a, 0)
      // 右上
      ..moveTo(w - a, 0)
      ..lineTo(w, 0)
      ..lineTo(w, a)
      // 左下
      ..moveTo(0, h - a)
      ..lineTo(0, h)
      ..lineTo(a, h)
      // 右下
      ..moveTo(w - a, h)
      ..lineTo(w, h)
      ..lineTo(w, h - a);
    canvas.drawPath(p, paint);
    canvas.drawLine(
        Offset(w * 0.04, h / 2), Offset(w * 0.96, h / 2), paint);
  }

  @override
  bool shouldRepaint(covariant _ScanPainter oldDelegate) => false;
}

/// 荷包卡右下角「插件」图标：圆角方块 + 圆 + 圆角方块 + 加号（白色描边）
class _AppsPainter extends CustomPainter {
  const _AppsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;
    final cell = w * 0.42; // 单格边长
    final gap = w - cell * 2; // 间隙
    final r = Radius.circular(cell * 0.28);
    // 左上：圆角方块
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, cell, cell), r), paint);
    // 右上：圆
    canvas.drawCircle(
        Offset(cell + gap + cell / 2, cell / 2), cell / 2, paint);
    // 左下：圆角方块
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(0, cell + gap, cell, cell), r),
        paint);
    // 右下：加号
    final cx = cell + gap + cell / 2;
    final cy = cell + gap + cell / 2;
    final arm = cell * 0.42;
    canvas.drawLine(Offset(cx - arm, cy), Offset(cx + arm, cy), paint);
    canvas.drawLine(Offset(cx, cy - arm), Offset(cx, cy + arm), paint);
  }

  @override
  bool shouldRepaint(covariant _AppsPainter oldDelegate) => false;
}

/// 荷包卡「眼睛」图标：六边形眼形 + 同心圆瞳孔（原版样式，非 Material 椭圆眼）
class _EyePainter extends CustomPainter {
  final bool visible;
  const _EyePainter({required this.visible});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = const Color(0xE6FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final p = Path()
      ..moveTo(0, h / 2)
      ..lineTo(w * 0.32, 0)
      ..lineTo(w * 0.68, 0)
      ..lineTo(w, h / 2)
      ..lineTo(w * 0.68, h)
      ..lineTo(w * 0.32, h)
      ..close();
    canvas.drawPath(p, stroke);
    final c = Offset(w / 2, h / 2);
    if (visible) {
      canvas.drawCircle(c, h * 0.30, stroke);
      final dot = Paint()
        ..color = const Color(0xE6FFFFFF)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(c, h * 0.13, dot);
    } else {
      canvas.drawLine(Offset(w * 0.30, h * 0.72), Offset(w * 0.70, h * 0.28),
          stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _EyePainter oldDelegate) =>
      oldDelegate.visible != visible;
}

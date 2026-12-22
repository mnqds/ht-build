import 'package:flutter/material.dart';

import 'package:flutter/cupertino.dart';

import '../../data/zfb_service_msg_store.dart';
import '../../res/app_transitions.dart';
import '../../widgets/common/ui.dart';
import 'zfb_msg_edit_page.dart';
import '../../res/secure_assets.dart';

const _cBg = Color(0xFFF4F4F4);
const _cInk = Color(0xFF333333);
const _cBody = Color(0xFF555555);
const _cSub = Color(0xFF666666);
const _cMeta = Color(0xFF999999);
const _cBlue = Color(0xFF1677FF);
const _cRed = Color(0xFFF83B49);
const _cOrange = Color(0xFFFF6A2B);
const _cDivider = Color(0xFFF5F5F5);
const _cPillBg = Color(0xFFFFF5E8);

/// 原版为 Android 系统字体（Roboto + 思源黑体中文回退），粗体由系统合成。
/// 这里直接用系统字族 + 真字重，避免投影模拟 Bold 造成的发虚。
TextStyle _ts(
  double size,
  Color c, {
  FontWeight w = FontWeight.normal,
  double h = 1.2,
  bool bold = false,
}) =>
    TextStyle(
      fontSize: size,
      color: c,
      fontWeight: bold ? FontWeight.w700 : w,
      height: h,
      fontFamily: 'Roboto',
    );

/// 服务消息页（原版 zfb 消息盒子 → 服务消息 / 支付消息）
class ZfbBlackServiceMsgPage extends StatefulWidget {
  const ZfbBlackServiceMsgPage({super.key});

  @override
  State<ZfbBlackServiceMsgPage> createState() => _ZfbBlackServiceMsgPageState();
}

class _ZfbBlackServiceMsgPageState extends State<ZfbBlackServiceMsgPage> {
  final _st = ZfbServiceMsgStore.instance;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _st.addListener(_refresh);
  }

  @override
  void dispose() {
    _st.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final padTop = MediaQuery.paddingOf(context).top;
    // 原版该页顶部留白 19.7dp（比 Android 状态栏 24dp 矮 4.3dp），
    // iOS 异形屏按安全区同步下移，避免页头压进刘海/状态栏
    final topInset = padTop - 4.3 > 19.7 ? padTop - 4.3 : 19.7;
    return Scaffold(
      backgroundColor: _cBg,
      body: Column(
        children: [
          SizedBox(height: topInset),
          _header(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              child: _tab == 0 ? _serviceBody() : _payBody(),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ 顶部导航

  Widget _header() {
    return Container(
      height: 43,
      color: _cBg,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              width: 40,
              height: 43,
              child: Center(
                child: Icon(Icons.arrow_back_ios_new,
                    size: 17, color: _cInk),
              ),
            ),
          ),
          const SizedBox(width: 64),
          _tabItem('服务消息', 0),
          const SizedBox(width: 28),
          _tabItem('支付消息', 1),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '搜索'),
            child: const SizedBox(
              width: 30,
              height: 43,
              child: Center(child: Icon(Icons.search, size: 20, color: _cInk)),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showMoreMenu,
            child: const SizedBox(
              width: 30,
              height: 43,
              child: Center(child: Icon(Icons.menu, size: 19, color: _cInk)),
            ),
          ),
          const SizedBox(width: 8.2),
        ],
      ),
    );
  }

  Widget _tabItem(String text, int i) {
    final active = _tab == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tab = i),
      child: SizedBox(
        width: 62,
        height: 43,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 17.2,
              child: Text(
                text,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: _ts(15.3, active ? _cBlue : _cInk,
                    w: FontWeight.w500, h: 1.15),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 61.3,
                  height: 2,
                  color: active ? _cBlue : Colors.transparent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ 右上角菜单

  /// 原版右上角 ☰：添加单个 / 批量添加10条 / 清空 / 取消
  Future<void> _showMoreMenu() async {
    final tab = _tab;
    final addText = tab == 0 ? '添加单个服务消息' : '添加单个支付消息';
    final clearText = tab == 0 ? '清空服务消息' : '清空支付消息';
    final idx = await showAppDialog<int>(
      context: context,
      scaleFrom: 1,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: EdgeInsets.zero,
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _menuItem(addText, () => Navigator.pop(ctx, 0)),
                  _menuItem('批量添加10条消息', () => Navigator.pop(ctx, 1)),
                  _menuItem(clearText, () => Navigator.pop(ctx, 2), red: true),
                ],
              ),
            ),
            const SizedBox(height: 8.2),
            Container(
              color: Colors.white,
              child: _menuItem('取消', () => Navigator.pop(ctx, -1)),
            ),
          ],
        ),
      ),
    );
    if (idx == null || idx < 0) return;
    if (idx == 0) {
      final tpl = await _pickMsgType(tab);
      if (tpl == null) return;
      _st.addFrom(tab, tpl);
    } else if (idx == 1) {
      _st.addBatch(tab);
    } else {
      _st.clearTab(tab);
    }
  }

  /// 原版「选择消息类型」面板：白底圆角 + 标题/× + 图标·名称·描述·箭头列表
  Future<Map<String, String>?> _pickMsgType(int tab) async {
    final bank =
        tab == 0 ? ZfbServiceMsgStore.svcBank : ZfbServiceMsgStore.payBank;
    final order = tab == 0
        ? ZfbServiceMsgStore.svcPickOrder
        : ZfbServiceMsgStore.payPickOrder;
    final picked = await showAppSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        child: Container(
          height: MediaQuery.of(ctx).size.height * 0.68,
          color: Colors.white,
          child: Column(
            children: [
              SizedBox(
                height: 53,
                child: Stack(
                  children: [
                    const Positioned(
                      left: 14.33,
                      top: 19.9,
                      child: Text(
                        '选择消息类型',
                        style: TextStyle(
                          fontSize: 15.3,
                          height: 1,
                          color: Color(0xFF222222),
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      top: 9,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: const SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(Icons.close,
                              size: 21, color: Color(0xFF8C8C8C)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: order.length,
                  itemBuilder: (_, i) => _typeItem(tab, order[i],
                      onTap: () => Navigator.pop(ctx, order[i])),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return null;
    return bank[picked];
  }

  /// 原版图标为 32dp 方图，左上角 13.3dp、相对行中心上移约 3.7dp
  static const Map<int, int> _payIconAlias = {2: 5, 9: 0, 10: 5, 11: 5};

  Widget _typeItem(int tab, int idx, {required VoidCallback onTap}) {
    final m = (tab == 0
        ? ZfbServiceMsgStore.svcBank
        : ZfbServiceMsgStore.payBank)[idx];
    final name = m['name'] ?? m['csName'] ?? m['wName'] ?? m['xName'] ?? '';
    final title = m['title'] ?? m['csTitle'] ?? '';
    final label = m['label'] ??
        m['csLabel'] ??
        m['wLabel'] ??
        m['xLabel'] ??
        '';
    final desc = title.isNotEmpty ? title : label;
    final iconIdx = tab == 1 ? (_payIconAlias[idx] ?? idx) : idx;
    final icon = 'assets/img/zfb_pick_${tab == 0 ? 'svc' : 'pay'}_$iconIdx.png';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 64.8,
        child: Stack(
          children: [
            Positioned(
              left: 13.3333,
              top: 10.3333,
              width: 32,
              height: 32,
              child: SecureImage.asset(icon, fit: BoxFit.fill),
            ),
            Positioned(
              left: 64.6,
              top: 13.1667,
              right: 40,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.3,
                        height: 1,
                        color: Color(0xFF222222),
                        fontFamily: 'Roboto',
                      )),
                  const SizedBox(height: 5.7),
                  Text(desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1,
                        color: Color(0xFF757575),
                        fontFamily: 'Roboto',
                      )),
                ],
              ),
            ),
            const Positioned(
              right: 14.25,
              top: 18.67,
              child: Icon(Icons.chevron_right,
                  size: 21.5, color: Color(0xFFBDBDBD)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(String text, VoidCallback onTap, {bool red = false}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 51.3,
        alignment: Alignment.center,
        child: Text(text,
            style: _ts(18, red ? const Color(0xFFF4333C) : _cInk)),
      ),
    );
  }

  // ------------------------------------------------------------ 公共块

  Widget _card({
    required List<Widget> children,
    required VoidCallback onLongPress,
    VoidCallback? onTap,
    EdgeInsets padding = const EdgeInsets.fromLTRB(14, 14, 14, 14),
    Gradient? gradient,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: padding,
        decoration: BoxDecoration(
          color: gradient == null ? Colors.white : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0F000000), blurRadius: 9, offset: Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }

  /// 卡片头部：头像 + 名称/时间 + 免打扰铃铛 + 退订 + ···
  Widget _msgHead({
    required Widget avatar,
    required String name,
    required String time,
    bool showUnsub = true,
    bool showDots = true,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 30, height: 30, child: avatar),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ts(14.3, _cInk, w: FontWeight.w500, bold: true)),
              const SizedBox(height: 1.5),
              Text(time, style: _ts(11, _cMeta)),
            ],
          ),
        ),
        if (showUnsub) ...[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _unsub(),
            child: Padding(
              padding: const EdgeInsets.only(top: 4.2),
              child: Icon(Icons.notifications_off_outlined,
                  size: 12.5, color: _cMeta),
            ),
          ),
          const SizedBox(width: 5.7),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _unsub(),
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text('退订', style: _ts(11, _cMeta)),
            ),
          ),
          const SizedBox(width: 29.7),
        ],
        if (showDots) const _Dots(),
      ],
    );
  }

  Widget _linkRow(String text, {required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Text(text, style: _ts(14, _cInk, w: FontWeight.w500)),
          const Spacer(),
          const Icon(Icons.chevron_right, size: 15, color: Color(0xFFBBBBBB)),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return SizedBox(
      height: 24.3,
      child: Row(
        children: [
          SizedBox(width: 65, child: Text(k, style: _ts(13.2, _cMeta))),
          Expanded(child: Text(v, style: _ts(13.3, _cBody))),
        ],
      ),
    );
  }

  /// 金额：¥ 小一号，数字大一号
  Widget _money(String s, double big, double small) {
    var sym = '';
    var rest = s;
    if (rest.startsWith('¥')) {
      sym = '¥';
      rest = rest.substring(1);
    }
    // 原版渲染为「¥ 数字」，¥ 与数字间有空格；¥ 略小于数字
    var body = rest;
    if (sym.isNotEmpty && !body.startsWith(' ')) body = ' $body';
    // 原版未打包金额字体 → 用 Flutter 默认 Roboto Bold（数字宽体粗黑），与原版同源
    TextStyle ms(double sz) => TextStyle(
          fontSize: sz,
          color: _cInk,
          fontWeight: FontWeight.w700,
          height: 1.0,
          fontFamily: 'Roboto',
        );
    return RichText(
      text: TextSpan(
        children: [
          if (sym.isNotEmpty) TextSpan(text: sym, style: ms(big * 0.82)),
          TextSpan(text: body, style: ms(big)),
        ],
      ),
    );
  }

  Widget _orangePill(String text,
      {required VoidCallback onTap, bool chev = true}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 25,
        padding: const EdgeInsets.symmetric(horizontal: 10.5),
        decoration: BoxDecoration(
          color: _cPillBg,
          borderRadius: BorderRadius.circular(12.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: _ts(14, _cOrange)),
            if (chev) ...[
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right, size: 14, color: _cOrange),
            ],
          ],
        ),
      ),
    );
  }

  Widget _hint(String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: _ts(12, _cMeta)),
          const Icon(Icons.chevron_right, size: 13, color: _cMeta),
        ],
      );

  void _unsub() => showAppToast(context, '已退订该消息');

  // ------------------------------------------------------------ 服务消息

  Widget _serviceBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12.3, top: 11.3),
          child: Row(
            children: [
              Text('常看', style: _ts(10.4, _cMeta, h: 1.4)),
              const SizedBox(width: 6.7),
              Container(width: 1, height: 10, color: const Color(0xFFCCCCCC)),
              const SizedBox(width: 5.3),
              Text('需关注', style: _ts(10.4, _cMeta, h: 1.4)),
            ],
          ),
        ),
        const SizedBox(height: 10.3),
        _cardTag(),
        const SizedBox(height: 28),
        for (final m in _st.svc) ...[
          _svcCard(m),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _svcCard(Map<String, String> m) {
    switch (m['type']) {
      case 'center':
        return _cardService(m);
      case 'wealth':
        return _cardWealth(m);
      default:
        return _cardSimple(m);
    }
  }

  /// 需关注 · 支付宝卡包
  Widget _cardTag() {
    return _card(
      padding: EdgeInsets.zero,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF7E4E3), Color(0xFFFFFFFF)],
        stops: [0, 0.42],
      ),
      onLongPress: () => _menu(
        '修改卡包消息',
        ['修改标签1', '修改标签2', '修改右上角文字', '修改标题', '修改副标题1', '修改副标题2', '修改按钮文字'],
        ['svcTag1', 'svcTag2', 'svcMore', 'svcTitle', 'svcSub1', 'svcSub2', 'svcBtn'],
      ),
      children: [
        SizedBox(
          height: 142,
          child: Stack(
            children: [
              Positioned(
                left: 16.7,
                right: 16.7,
                top: 20.7,
                child: Row(
                  children: [
                    Text(_st['svcTag1'],
                        style: _ts(14.3, _cRed,
                            w: FontWeight.w500)),
                    Container(
                      width: 1,
                      height: 10.5,
                      margin: const EdgeInsets.symmetric(horizontal: 8.7),
                      color: const Color(0xFFF7A6AC),
                    ),
                    Text(_st['svcTag2'],
                        style: _ts(14.3, _cRed,
                            w: FontWeight.w500)),
                    const Spacer(),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => showAppToast(context, '查看更多'),
                      child: Row(
                        children: [
                          Text(_st['svcMore'], style: _ts(12, _cSub)),
                          const Icon(Icons.chevron_right,
                              size: 14, color: _cMeta),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 16.7,
                top: 66.7,
                child: Text(_st['svcTitle'],
                    style: _ts(16, _cInk, w: FontWeight.w500, bold: true)),
              ),
              Positioned(
                right: 13.4,
                top: 75.3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showAppToast(context, _st['svcBtn']),
                  child: Container(
                    height: 29,
                    padding: const EdgeInsets.symmetric(horizontal: 10.5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.5),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 6,
                            offset: Offset(0, 1)),
                      ],
                    ),
                    child: Text(_st['svcBtn'], style: _ts(12.5, _cInk)),
                  ),
                ),
              ),
              Positioned(
                left: 16.7,
                top: 98,
                child: Row(
                  children: [
                    Text(_st['svcSub1'], style: _ts(13.3, _cMeta)),
                    const SizedBox(width: 16),
                    Text(_st['svcSub2'], style: _ts(13.3, _cMeta)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 支付宝服务中心
  Widget _cardService(Map<String, String> m) {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 17.3, 14, 10.5),
      onTap: () => _openEdit(m),
      onLongPress: () => _menu(
        '修改服务消息',
        ['修改名称', '修改时间', '修改标题', '修改正文标签', '修改正文', '修改链接文字'],
        ['csName', 'csTime', 'csTitle', 'csLabel', 'csBody', 'csLink'],
        m: m,
      ),
      children: [
        _msgHead(
          avatar: ClipOval(
            child: Container(
              color: const Color(0xFFF2F2F2),
              child: SecureImage.asset('assets/img/icon_alipay_ant.jpg',
                  fit: BoxFit.cover),
            ),
          ),
          name: m['csName'] ?? '',
          time: m['csTime'] ?? '',
        ),
        const SizedBox(height: 24),
        Text(m['csTitle'] ?? '',
            style: _ts(16, _cInk, w: FontWeight.w500, bold: true)),
        const SizedBox(height: 15.7),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 65,
                child: Text(m['csLabel'] ?? '',
                    style: _ts(12.5, _cMeta, h: 2.0))),
            Expanded(
                child: Text(m['csBody'] ?? '',
                    style: _ts(12.5, _cBody, h: 2.0))),
          ],
        ),
        const SizedBox(height: 14),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 14.6),
        _linkRow(m['csLink'] ?? '',
            onTap: () => showAppToast(context, m['csLink'] ?? '')),
      ],
    );
  }

  /// 蚂蚁财富
  Widget _cardWealth(Map<String, String> m) {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 17.3, 14, 8.4),
      onTap: () => _openEdit(m),
      onLongPress: () => _menu(
        '修改蚂蚁财富消息',
        [
          '修改名称', '修改时间', '修改收益标签', '修改总收益',
          '修改第1项名称', '修改第1项金额', '修改第2项名称', '修改第2项金额',
          '修改第3项名称', '修改第3项金额', '修改收益日期', '修改奖励文字',
        ],
        [
          'wName', 'wTime', 'wLabel', 'wTotal',
          'w1n', 'w1v', 'w2n', 'w2v', 'w3n', 'w3v', 'wDate', 'wBonus',
        ],
        m: m,
      ),
      children: [
        _msgHead(
          avatar: Align(
            alignment: Alignment.bottomCenter,
            child: SecureImage.asset('assets/img/zfb_service_wealth.png',
                height: 27, fit: BoxFit.contain),
          ),
          name: m['wName'] ?? '',
          time: m['wTime'] ?? '',
        ),
        const SizedBox(height: 11.3),
        Center(child: Text(m['wLabel'] ?? '', style: _ts(13, _cMeta))),
        const SizedBox(height: 11.3),
        Center(
          child: Text(m['wTotal'] ?? '',
              style: _ts(27, _cInk, w: FontWeight.w500, h: 1.1, bold: true)),
        ),
        const SizedBox(height: 10.3),
        Row(
          children: [
            _wealthCol(m['w1n'] ?? ''),
            _wealthCol(m['w2n'] ?? ''),
            _wealthCol(m['w3n'] ?? ''),
          ],
        ),
        const SizedBox(height: 6.5),
        Row(
          children: [
            _wealthCol(m['w1v'] ?? '', value: true),
            _wealthCol(m['w2v'] ?? '', value: true),
            _wealthCol(m['w3v'] ?? '', value: true),
          ],
        ),
        const SizedBox(height: 28.5),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '收益日期', style: _ts(13, _cMeta)),
              TextSpan(text: '    ', style: _ts(13, _cMeta)),
              TextSpan(text: m['wDate'] ?? '', style: _ts(13, _cBody)),
            ],
          ),
        ),
        const SizedBox(height: 8.4),
        Row(
          children: [
            Text('本次奖励', style: _ts(13, _cMeta)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(m['wBonus'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ts(13, _cOrange)),
            ),
          ],
        ),
        const SizedBox(height: 13.9),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 16.3),
        _linkRow(m['link'] ?? '查看详情',
            onTap: () => showAppToast(context, m['link'] ?? '查看详情')),
        const SizedBox(height: 13.9),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 9.9),
        Row(
          children: [
            Text(m['rewardTitle'] ?? '本次奖励',
                style: _ts(14.3, _cInk, w: FontWeight.w500, bold: true)),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: _orangePill(m['reward'] ?? '去领取',
                    onTap: () => showAppToast(
                        context, m['reward'] ?? '去领取')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _wealthCol(String text, {bool value = false}) => Expanded(
        child: Center(
          child: Text(text,
              style: value
                  ? _ts(16.5, _cInk, w: FontWeight.w500, bold: true)
                  : _ts(11.5, _cMeta)),
        ),
      );

  // ------------------------------------------------------------ 支付消息

  Widget _payBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8.7),
        _cardStats(),
        const SizedBox(height: 8),
        for (final m in _st.pay) ...[
          _payCard(m),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _payCard(Map<String, String> m) {
    switch (m['type']) {
      case 'merchant':
        return _cardMerchant(m);
      case 'transfer':
        return _cardTransfer(m);
      case 'star':
        return _cardStar(m);
      default:
        return _cardSimple(m);
    }
  }

  Widget _cardStats() {
    const numKeys = ['st1v', 'st2v', 'st3v', 'st4v'];
    const nameKeys = ['st1n', 'st2n', 'st3n', 'st4n'];
    return _card(
      padding: const EdgeInsets.fromLTRB(11, 12.7, 11, 8.3),
      onLongPress: () => _menu(
        '修改支出统计',
        [
          '修改标题', '修改右侧文字',
          '修改第1项数字', '修改第1项标签', '修改第2项数字', '修改第2项标签',
          '修改第3项数字', '修改第3项标签', '修改第4项数字', '修改第4项标签',
        ],
        [
          'stTitle', 'stRight',
          'st1v', 'st1n', 'st2v', 'st2n', 'st3v', 'st3n', 'st4v', 'st4n',
        ],
      ),
      children: [
        Row(
          children: [
            Text(_st['stTitle'],
                style: _ts(13.5, _cInk, w: FontWeight.w500, bold: true)),
            const Spacer(),
            Text(_st['stRight'], style: _ts(13, _cMeta)),
            const Icon(Icons.chevron_right, size: 13, color: _cMeta),
          ],
        ),
        const SizedBox(height: 11.5),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 6.8),
        Row(
          children: [
            for (final k in numKeys)
              Expanded(
                child: Center(
                  child: Text(_st[k],
                      style: _ts(22, const Color(0xFF111111),
                          w: FontWeight.w500, h: 1.1, bold: true)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8.5),
        Row(
          children: [
            for (final k in nameKeys)
              Expanded(
                child: Center(
                  child: Text(_st[k],
                      style: _ts(13.3, _cInk, w: FontWeight.w500)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// 支付宝商家服务
  Widget _cardMerchant(Map<String, String> m) {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 17.3, 14, 7),
      onLongPress: () => _menu(
        '修改商家服务消息',
        [
          '修改名称', '修改时间', '修改金额标签', '修改金额',
          '修改第1项名称', '修改第1项内容', '修改第2项名称', '修改第2项内容',
          '修改第3项名称', '修改第3项内容', '修改链接文字', '修改奖励文字',
        ],
        [
          'mName', 'mTime', 'mLabel', 'mMoney',
          'mk1', 'mv1', 'mk2', 'mv2', 'mk3', 'mv3', 'mLink', 'mReward',
        ],
        m: m,
      ),
      children: [
        _msgHead(
          avatar: Align(
            alignment: Alignment.bottomCenter,
            child: SecureImage.asset('assets/img/me_merchant.png',
                height: 21, fit: BoxFit.contain),
          ),
          name: m['mName'] ?? '',
          time: m['mTime'] ?? '',
        ),
        const SizedBox(height: 12.1),
        Center(child: Text(m['mLabel'] ?? '', style: _ts(13, _cMeta))),
        const SizedBox(height: 16.6),
        Center(child: _money(m['mMoney'] ?? '', 30, 20)),
        const SizedBox(height: 17),
        _kv(m['mk1'] ?? '', m['mv1'] ?? ''),
        _kv(m['mk2'] ?? '', m['mv2'] ?? ''),
        _kv(m['mk3'] ?? '', m['mv3'] ?? ''),
        const SizedBox(height: 13),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 14),
        _linkRow(m['mLink'] ?? '',
            onTap: () => showAppToast(context, m['mLink'] ?? '')),
        const SizedBox(height: 13.9),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 9.9),
        Row(
          children: [
            Text('收款奖励',
                style: _ts(14.3, _cInk, w: FontWeight.w500, bold: true)),
            const Spacer(),
            _orangePill(m['mReward'] ?? '',
                onTap: () => showAppToast(context, m['mReward'] ?? '')),
          ],
        ),
      ],
    );
  }

  /// 转账
  Widget _cardTransfer(Map<String, String> m) {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 15.3, 14, 8.4),
      onLongPress: () => _menu(
        '修改转账消息',
        ['修改名称', '修改时间', '修改金额标签', '修改金额', '修改付款人标签', '修改付款人', '修改奖励文字'],
        ['tName', 'tTime', 'tLabel', 'tMoney', 'tPayerLabel', 'tPayer', 'tReward'],
        m: m,
      ),
      children: [
        _msgHead(
          avatar: _transferAvatar(),
          name: m['tName'] ?? '',
          time: m['tTime'] ?? '',
          showUnsub: false,
        ),
        const SizedBox(height: 13),
        Center(child: Text(m['tLabel'] ?? '', style: _ts(13, _cMeta))),
        const SizedBox(height: 16.9),
        Center(child: _money(m['tMoney'] ?? '', 30, 20)),
        const SizedBox(height: 1),
        Center(child: _hint(m['tHint'] ?? '')),
        const SizedBox(height: 20),
        Row(
          children: [
            SizedBox(
                width: 65,
                child: Text(m['tPayerLabel'] ?? '',
                    style: _ts(13.2, _cMeta))),
            Expanded(
                child: Text(m['tPayer'] ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _ts(13.3, _cBody))),
          ],
        ),
        const SizedBox(height: 16),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 11.9),
        Row(
          children: [
            Text('支付奖励',
                style: _ts(14.3, _cInk, w: FontWeight.w500, bold: true)),
            const Spacer(),
            _orangePill(m['tReward'] ?? '',
                onTap: () => showAppToast(context, m['tReward'] ?? '')),
          ],
        ),
      ],
    );
  }

  /// 转账蓝圆￥图标
  Widget _transferAvatar() => Container(
        decoration:
            const BoxDecoration(color: _cBlue, shape: BoxShape.circle),
        padding: const EdgeInsets.all(2.6),
        child: SecureImage.asset(
          'assets/img/zfb_chat_transfer.png',
          fit: BoxFit.contain,
          color: Colors.white,
          colorBlendMode: BlendMode.srcIn,
        ),
      );

  /// 星图优选（付款成功）
  Widget _cardStar(Map<String, String> m) {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 15.3, 14, 8),
      onLongPress: () => _menu(
        '修改星图优选消息',
        [
          '修改名称', '修改时间', '修改金额标签', '修改金额',
          '修改第1项名称', '修改第1项内容', '修改第2项名称', '修改第2项内容',
          '修改奖励文字',
        ],
        ['xName', 'xTime', 'xLabel', 'xMoney', 'xk1', 'xv1', 'xk2', 'xv2', 'xReward'],
        m: m,
      ),
      children: [
        _msgHead(
          avatar: const Padding(
            padding: EdgeInsets.only(top: 1.6),
            child: Center(
              child: CustomPaint(
                size: Size(19, 20.5),
                painter: _DocPainter(),
              ),
            ),
          ),
          name: m['xName'] ?? '',
          time: m['xTime'] ?? '',
          showUnsub: false,
        ),
        const SizedBox(height: 13),
        Center(child: Text(m['xLabel'] ?? '', style: _ts(13, _cMeta))),
        const SizedBox(height: 16.9),
        Center(child: _money(m['xMoney'] ?? '', 30, 20)),
        const SizedBox(height: 1),
        Center(child: _hint(m['xHint'] ?? '')),
        const SizedBox(height: 16.7),
        _kv(m['xk1'] ?? '', m['xv1'] ?? ''),
        _kv(m['xk2'] ?? '', m['xv2'] ?? ''),
        const SizedBox(height: 12.1),
        Container(height: 0.5, color: _cDivider),
        const SizedBox(height: 11.9),
        Row(
          children: [
            Text('支付奖励',
                style: _ts(14.3, _cInk, w: FontWeight.w500, bold: true)),
            const Spacer(),
            _orangePill(m['xReward'] ?? '',
                onTap: () => showAppToast(context, m['xReward'] ?? '')),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------ 通用消息卡

  /// 通用消息卡（花呗 / 蚂蚁庄园 / 蚂蚁森林 / 支付宝就业 / 卡包 / 余额宝 /
  /// 提现 / 支付宝红包 / 商家 / 中国移动 / 转账成功 …）
  Widget _cardSimple(Map<String, String> m) {
    final rows = int.tryParse(m['rows'] ?? '0') ?? 0;
    final title = m['title'] ?? '';
    final label = m['label'] ?? '';
    final money = m['money'] ?? '';
    final hint = m['hint'] ?? '';
    final link = m['link'] ?? '';
    final reward = m['reward'] ?? '';
    final right = m['right'] ?? '';
    // 金额字号：默认 30dp（原版 AlipayNumber 实测）；商家服务周报卡原版用 20dp
    final moneySz = double.tryParse(m['msz'] ?? '') ?? 30.0;
    // 行标签列宽：默认 65dp；有长标签（≥6 字）或显式 lk 时加宽，避免换行
    var labelW = 65.0;
    for (var i = 1; i <= rows; i++) {
      if ((m['r${i}k'] ?? '').length >= 6) labelW = 100;
    }
    labelW = double.tryParse(m['lk'] ?? '') ?? labelW;
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 15.3, 14, 8.4),
      onTap: () => _openEdit(m),
      onLongPress: () => _editSimple(m),
      children: [
        _msgHead(
          avatar: _avatar(m),
          name: m['name'] ?? '',
          time: m['time'] ?? '',
          showUnsub: m['unsub'] != '0',
          showDots: m['dots'] != '0',
        ),
        if (title.isNotEmpty) ...[
          SizedBox(height: right.isNotEmpty ? 20 : 25.3),
          if (right.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(title,
                      style: _ts(16, _cInk,
                          w: FontWeight.w500, h: 1.4, bold: true)),
                ),
                const SizedBox(width: 10),
                SecureImage.asset(right, width: 56, height: 56, fit: BoxFit.contain),
              ],
            )
          else
            Text(title,
                style: _ts(16, _cInk, w: FontWeight.w500, bold: true)),
        ],
        if (label.isNotEmpty) ...[
          const SizedBox(height: 12.1),
          Center(child: Text(label, style: _ts(13, _cMeta))),
        ],
        if (money.isNotEmpty) ...[
          SizedBox(height: hint.isNotEmpty ? 16.6 : 9.5),
          Center(child: _money(money, moneySz, moneySz * 2 / 3)),
        ],
        if (hint.isNotEmpty) ...[
          const SizedBox(height: 1),
          Center(child: _hint(hint)),
        ],
        if (rows > 0) ...[
          SizedBox(
              height: hint.isNotEmpty
                  ? 19.3
                  : (title.isNotEmpty
                      ? (right.isNotEmpty ? 20 : 22)
                      : 17.8)),
          for (var i = 1; i <= rows; i++) _simpleRow(m, i, labelW),
        ],
        if (link.isNotEmpty) ...[
          // 有行时：最后一行盒子偏高，缩小分隔线上方间距、加大下方间距，使链接行对齐原版
          SizedBox(height: rows > 0 ? 9 : 14),
          Container(height: 0.5, color: _cDivider),
          SizedBox(height: rows > 0 ? 15 : 14.6),
          _linkRow(link, onTap: () => showAppToast(context, link)),
        ],
        if (reward.isNotEmpty) ...[
          const SizedBox(height: 13.9),
          Container(height: 0.5, color: _cDivider),
          const SizedBox(height: 9.9),
          Row(
            children: [
              Text(m['rewardTitle'] ?? '支付奖励',
                  style: _ts(14.3, _cInk, w: FontWeight.w500, bold: true)),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _orangePill(reward,
                      onTap: () => showAppToast(context, reward)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _simpleRow(Map<String, String> m, int i, double labelW) {
    final k = m['r${i}k'] ?? '';
    final v = m['r${i}v'] ?? '';
    final c = m['r${i}c'] ?? '';
    final pill = m['r${i}pill'] ?? '';
    final color = c == 'orange'
        ? _cOrange
        : c == 'blue'
            ? _cBlue
            : _cBody;
    final wrap = v.length > 18 && pill.isEmpty;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: labelW, child: Text(k, style: _ts(13.2, _cMeta))),
        Expanded(
          child: Text(v,
              maxLines: 1,
              overflow: TextOverflow.visible,
              style: _ts(wrap ? 11.7 : 12.7, color, h: 1.35)),
        ),
        if (pill.isNotEmpty) ...[
          const SizedBox(width: 8),
          _orangePill(pill,
              chev: m['r${i}chev'] != '0',
              onTap: () => showAppToast(context, pill)),
        ],
      ],
    );
    if (wrap) {
      return SizedBox(height: 24.3, child: row);
    }
    return SizedBox(height: pill.isEmpty ? 24.3 : 26, child: row);
  }

  Widget _avatar(Map<String, String> m) {
    final a = m['avatar'] ?? '';
    if (a == 'transfer') return _transferAvatar();
    if (a == 'merchant') {
      return Align(
        alignment: Alignment.bottomCenter,
        child: SecureImage.asset('assets/img/me_merchant.png',
            height: 21, fit: BoxFit.contain),
      );
    }
    if (a.isNotEmpty) return SecureImage.asset(a, fit: BoxFit.contain);
    if (m['type'] == 'farm') {
      return SecureImage.asset('assets/img/zfb_msg_farm.png', fit: BoxFit.contain);
    }
    return ClipOval(
      child: Container(
        color: const Color(0xFFF2F2F2),
        child: SecureImage.asset('assets/img/icon_alipay_ant.jpg',
            fit: BoxFit.cover),
      ),
    );
  }

  Future<void> _editSimple(Map<String, String> m) async {
    final labels = <String>[];
    final keys = <String>[];
    void add(String l, String k) {
      labels.add(l);
      keys.add(k);
    }

    add('修改名称', 'name');
    add('修改时间', 'time');
    add('金额上方提示', 'title');
    add('金额标签', 'label');
    add('修改金额', 'money');
    add('查看详情提示', 'hint');
    final rows = int.tryParse(m['rows'] ?? '0') ?? 0;
    for (var i = 1; i <= rows; i++) {
      add('第$i行标题', 'r${i}k');
      add('第$i行内容', 'r${i}v');
    }
    add('查看详情文字', 'link');
    add('奖励标题', 'rewardTitle');
    add('奖励文字', 'reward');
    await _menu('修改${m['name'] ?? ''}消息', labels, keys, m: m);
  }

  // ------------------------------------------------------------ 修改数据

  /// 原版交互：点卡片进入整页设置
  void _openEdit(Map<String, String> m) {
    Navigator.of(context).push(CupertinoPageRoute(
      builder: (_) => ZfbMsgEditPage(m: m, isPay: _tab == 1),
    ));
  }

  Future<void> _menu(
      String title, List<String> labels, List<String> keys,
      {Map<String, String>? m}) async {
    final ctrls = [
      for (final k in keys) TextEditingController(text: m == null ? _st[k] : (m[k] ?? '')),
    ];
    final ok = await showAppDialog<bool>(
      context: context,
      scaleFrom: 0.9,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
              child: Text(title,
                  style: _ts(15, _cInk, w: FontWeight.w500, bold: true)),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      _fieldRow(labels[i], ctrls[i]),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: _dlgBtn('取消', const Color(0xFFF4F4F4), _cBody,
                        () => Navigator.pop(ctx, false)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dlgBtn(
                        '确定', _cBlue, Colors.white, () => Navigator.pop(ctx, true)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      for (var i = 0; i < keys.length; i++) {
        if (m == null) {
          _st.set(keys[i], ctrls[i].text.trim());
        } else {
          _st.setMsg(m, keys[i], ctrls[i].text.trim());
        }
      }
    }
    // 等弹窗退场动画结束、TextField 卸载后再释放控制器，否则会触发 _dependents.isEmpty 断言
    Future.delayed(const Duration(milliseconds: 500), () {
      for (final c in ctrls) {
        c.dispose();
      }
    });
  }

  Widget _fieldRow(String label, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 84, child: Text(label, style: _ts(12.5, _cMeta))),
          Expanded(
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.centerLeft,
              child: TextField(
                controller: c,
                style: _ts(12.5, _cBody),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dlgBtn(String text, Color bg, Color fg, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(19)),
        child: Text(text, style: _ts(13, fg)),
      ),
    );
  }
}

/// 星图优选头像：单据线条图标
class _DocPainter extends CustomPainter {
  const _DocPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = const Color(0xFF5C6B85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.2, 1.2, w - 2.4, h - 2.4),
      const Radius.circular(1.6),
    );
    canvas.drawRRect(rrect, stroke);
    final bar = Paint()
      ..color = const Color(0xFF7C8CA8)
      ..style = PaintingStyle.fill;
    final left = w * 0.24;
    canvas.drawRect(
        Rect.fromLTWH(left, h * 0.30, w * 0.52, 1.9), bar);
    canvas.drawRect(
        Rect.fromLTWH(left, h * 0.48, w * 0.52, 1.9), bar);
    canvas.drawRect(
        Rect.fromLTWH(left, h * 0.66, w * 0.30, 1.9), bar);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Dots extends StatelessWidget {
  const _Dots();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 3.3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 2.3),
            Container(
              width: 2.7,
              height: 2.7,
              decoration: const BoxDecoration(
                  color: _cMeta, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
    );
  }
}

/// 供其它页面跳转
Future<void> pushZfbBlackServiceMsg(BuildContext context) {
  return Navigator.of(context)
      .push(AppPageRoute(builder: (_) => const ZfbBlackServiceMsgPage()));
}

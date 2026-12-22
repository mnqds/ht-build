import 'package:flutter/material.dart';

import 'package:flutter/cupertino.dart';

import '../../widgets/common/ui.dart';
import 'zfb_add_bank_card_page.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 银行卡（我的页「银行卡」胶囊 / 服务网格「银行卡」进入）
class ZfbBankCardsPage extends StatefulWidget {
  const ZfbBankCardsPage({super.key});

  @override
  State<ZfbBankCardsPage> createState() => _ZfbBankCardsPageState();
}

class _ZfbBankCardsPageState extends State<ZfbBankCardsPage> {
  static const _img = 'assets/img/ali_bank_';

  String _cardCount = '26';
  String _saved = '116.59';
  String _offer1 = '10.0';
  String _offer2 = '6.0';
  String _notice1 = '浦发银行(2281) 有收入';
  String _notice2 = '光大银行信用卡(9368)需重新绑定后恢复使用';
  int _lottery = 1;
  bool _expanded = false;
  bool _amountVisible = true;

  final List<Map<String, dynamic>> _cards = [
    {
      'bank': '交通银行',
      'logo': 'jiaotongyh-hd.png',
      'type': '储蓄卡',
      'tail': '6666',
      'default': true,
      'colors': const [Color(0xFF3478C6), Color(0xFF2261A8)],
    },
    {
      'bank': '工商银行',
      'logo': 'gongshangyh-hd.png',
      'type': '信用卡',
      'tail': '8888',
      'default': false,
      'colors': const [Color(0xFFD15550), Color(0xFFB43F3B)],
    },
    {
      'bank': '工商银行',
      'logo': 'gongshangyh-hd.png',
      'type': '信用卡',
      'tail': '8877',
      'default': false,
      'colors': const [Color(0xFFD15550), Color(0xFFB43F3B)],
    },
  ];

  /// 原版弹窗：白色圆角 14、标题 19 加粗、灰底输入框（预填 + 右侧清除 x）、
  /// 取消(黑) / 确认(#2196F3)
  Future<String?> _edit(String title, String value) async {
    final ctrl = TextEditingController(text: value);
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 26),
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: SizedBox(
            width: 308,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(title,
                    style: const TextStyle(
                        fontSize: 19,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111111),
                        fontFamily: 'PingFangSC')),
                const SizedBox(height: 20),
                Container(
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.only(left: 10, right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F4F5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          style: const TextStyle(
                              fontSize: 16.5,
                              height: 1.0,
                              color: Color(0xFF111111),
                              fontFamily: 'SourceHanSans'),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setSt(() {}),
                        ),
                      ),
                      if (ctrl.text.isNotEmpty)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            ctrl.clear();
                            setSt(() {});
                          },
                          child: Container(
                            width: 17,
                            height: 17,
                            decoration: const BoxDecoration(
                              color: Color(0xFFBDBDBD),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                size: 12, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(height: 0.6, color: const Color(0xFFE8E8E8)),
                SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.pop(ctx),
                          child: const Center(
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF111111),
                                    fontFamily: 'PingFangSC')),
                          ),
                        ),
                      ),
                      Container(
                          width: 0.6,
                          height: 52,
                          color: const Color(0xFFE8E8E8)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              Navigator.pop(ctx, ctrl.text.trim()),
                          child: const Center(
                            child: Text('确认',
                                style: TextStyle(
                                    fontSize: 18,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2196F3),
                                    fontFamily: 'PingFangSC')),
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
      }),
    );
    return result;
  }

  Future<void> _editAndSave(String title, String value, ValueChanged<String> onSave) async {
    final v = await _edit(title, value);
    if (v != null && v.isNotEmpty && mounted) setState(() => onSave(v));
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFF07051C),
          body: Stack(
            children: [
              Positioned.fill(child: _background(context)),
              DraggableScrollableSheet(
                initialChildSize: 0.228,
                minChildSize: 0.228,
                maxChildSize: 0.70,
                snap: true,
                builder: (context, controller) => _sheet(context, controller),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _background(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 470,
          child: SecureImage.asset('${_img}header-bg.jpg',
              fit: BoxFit.cover, alignment: Alignment.topCenter),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 470,
          bottom: 0,
          child: const ColoredBox(color: Color(0xFF07051C)),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: top,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 18),
              const Padding(
                padding: EdgeInsets.only(left: 9),
                child: Text('推荐银行服务',
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.0,
                        color: Color(0xE6FFFFFF),
                        fontFamily: 'SourceHanSans')),
              ),
              const SizedBox(height: 11),
              SizedBox(
                height: 56,
                child: Transform.translate(
                  offset: const Offset(-4, 0),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    children: [
                      _bankEntry('nongyeyh-hd.png', '农业银行'),
                      _bankEntry('jiansheyh-hd.png', '建设银行'),
                      _bankEntry('guangfayh-hd.png', '广发银行'),
                      _bankEntry('zhongxinyh-hd.png', '中信银行'),
                      _bankEntry('xingyeyh-hd.png', '兴业银行'),
                      _bankEntry('zhaoshangyh-hd.png', '招商银行'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 1.7),
              _panel(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(10, 10, 6, 10),
              child: Icon(Icons.arrow_back_ios_new_rounded,
                  size: 22, color: Colors.white),
            ),
          ),
          const Text('银行卡',
              style: TextStyle(
                  fontSize: 17.5,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontFamily: 'PingFangSC')),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ZfbAddBankCardPage())),
            child: Container(
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: const Color(0x1FFFFFFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x33FFFFFF), width: 0.7),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SecureImage.asset('${_img}add-circle.png',
                      width: 11, height: 11, fit: BoxFit.contain),
                  const SizedBox(width: 3),
                  const Text('添加卡',
                      style: TextStyle(
                          fontSize: 11.5,
                          height: 1.0,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => showAppToast(context, '更多'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 14, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bankEntry(String icon, String name) {
    return SizedBox(
      width: 78.7,
      child: Column(
        children: [
          // 原版：33.3dp 白色圆底 + 24.6dp 银行彩色 Logo 居中
          Container(
            width: 33.3,
            height: 33.3,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SecureImage.asset('$_img$icon',
                width: 24.6, height: 24.6, fit: BoxFit.contain),
          ),
          const SizedBox(height: 8.5),
          Text(name,
              style: const TextStyle(
                  fontSize: 13,
                  height: 1.0,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFF040D4C))),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 194.2,
              child: SecureImage.asset('${_img}panel-bg.jpg', fit: BoxFit.fill),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9.5, 21.4, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 26 张银行卡（点击展开/收起全部卡片）
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            setState(() => _expanded = !_expanded),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(_cardCount,
                                style: const TextStyle(
                                    fontSize: 45,
                                    height: 1.0,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFEEACF),
                                    fontFamily: 'PingFangSC')),
                            const Padding(
                              padding: EdgeInsets.only(left: 4, bottom: 8),
                              child: Text('张银行卡',
                                  style: TextStyle(
                                      fontSize: 15.5,
                                      height: 1.0,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'PingFangSC')),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(left: 2, bottom: 7),
                              child: Icon(Icons.chevron_right,
                                  size: 16, color: Color(0xCCFFFFFF)),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(
                            () => _amountVisible = !_amountVisible),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: SecureImage.asset(
                              '${_img}${_amountVisible ? 'eye-open.png' : 'eye-closed.png'}',
                              width: 18, height: 18, fit: BoxFit.contain),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 110,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('储蓄卡可查余额',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xD9FEEACF),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 8),
                            const Text('查看',
                                style: TextStyle(
                                    fontSize: 15.5,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFFEEACF),
                                    fontFamily: 'SourceHanSans')),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 110,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('信用卡还款',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xD9FEEACF),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 13,
                                  height: 13,
                                  padding: const EdgeInsets.all(1.3),
                                  decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle),
                                  child: SecureImage.asset('${_img}pufayh-hd.png',
                                      fit: BoxFit.contain),
                                ),
                                const SizedBox(width: 3),
                                const Text('查看',
                                    style: TextStyle(
                                        fontSize: 15.5,
                                        height: 1.0,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFFEEACF),
                                        fontFamily: 'SourceHanSans')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('本月累计支出',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xD9FEEACF),
                                    fontFamily: 'SourceHanSans')),
                            const SizedBox(height: 8),
                            Text(_amountVisible ? '3,268.50' : '****',
                                style: const TextStyle(
                                    fontSize: 15,
                                    height: 1.0,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.5,
                                    color: Color(0xFFFEEACF))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 29),
                  const _DashedLine(),
                  const SizedBox(height: 12),
                  _notice(
                    'pufayh-hd.png',
                    _notice1,
                    onTap: () => _editAndSave(
                        '修改收入提醒', _notice1, (v) => _notice1 = v),
                    rightText: '11-01',
                  ),
                  const SizedBox(height: 6),
                  _notice(
                    'ios-CEB.png',
                    _notice2,
                    onTap: () => _editAndSave(
                        '修改银行卡提醒', _notice2, (v) => _notice2 = v),
                    badge: '3',
                  ),
                  const SizedBox(height: 6),
                  _bankCards(context),
                  const SizedBox(height: 5),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 1.5),
                      child: Text(_expanded ? '收起' : '展开全部(26)',
                          style: const TextStyle(
                              fontSize: 13,
                              height: 1.0,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Container(
                        width: 54,
                        height: 16,
                        decoration: BoxDecoration(
                          color: const Color(0x59000000),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.expand_more,
                            size: 14, color: Color(0xCCFFFFFF)),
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

  Widget _notice(String icon, String text,
      {String? rightText, String? badge, VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 21,
        child: Row(
          children: [
            // 光大银行原版为「Eank」彩色字标，无白色圆底
            if (icon == 'ios-CEB.png')
              SizedBox(
                width: 21,
                height: 14,
                child: SecureImage.asset('$_img$icon', fit: BoxFit.contain),
              )
            else
              Container(
                width: 14,
                height: 14,
                alignment: Alignment.center,
                padding: icon.isEmpty ? null : const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: icon.isEmpty
                    ? Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFF8A5B),
                              Color(0xFFC56BFF),
                              Color(0xFF5B8CFF),
                            ],
                          ),
                        ),
                        child: const Center(
                            child: Text('光',
                                style: TextStyle(
                                    fontSize: 7,
                                    height: 1.0,
                                    color: Colors.white))),
                      )
                    : SecureImage.asset('$_img$icon', fit: BoxFit.contain),
              ),
            const SizedBox(width: 9.5),
            Expanded(
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13.2,
                      height: 1.0,
                      color: Color(0xD9FFFFFF),
                      fontFamily: 'SourceHanSans')),
            ),
            if (rightText != null)
              Text(rightText,
                  style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.0,
                      color: Color(0x61FFFFFF),
                      fontFamily: 'SourceHanSans')),
            if (badge != null)
              Container(
                width: 13.5,
                height: 13.5,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Color(0xFF2F7DFF), shape: BoxShape.circle),
                child: Text(badge,
                    style: const TextStyle(
                        fontSize: 9.5,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            const SizedBox(width: 2),
            SecureImage.asset('${_img}arrow-dim.png',
                width: 9, height: 9, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  Widget _bankCards(BuildContext context) {
    final visible = <Map<String, dynamic>>[
      _cards[0],
      _cards[1],
      if (_expanded && _cards.length > 2) ..._cards.sublist(2),
    ];
    final first = visible[0];
    final rest = visible.sublist(1);
    return SizedBox(
      height: _expanded ? 258 : 198,
      child: Stack(
        children: [
          // 第一张（储蓄卡）
          _cardFace(
            card: first,
            height: 100,
            showDefault: true,
            onTap: () => _cardSheet(0),
            topRow: Padding(
              padding: const EdgeInsets.only(top: 13.5),
              child: _tailBoxes(first),
            ),
          ),
          // 其余卡片叠压
          Transform.translate(
            offset: const Offset(0, 60),
            child: Container(
              height: 78 + rest.length * 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFD15550), Color(0xFFB43F3B)],
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rest.length; i++)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _cardSheet(_cards.indexOf(rest[i])),
                      child: SizedBox(
                        height: 60,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(9, 4, 12, 0),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle),
                                child: SecureImage.asset(
                                    '$_img${rest[i]['logo'] as String}',
                                    fit: BoxFit.contain),
                              ),
                              const SizedBox(width: 9),
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Text(rest[i]['bank'] as String,
                                    style: const TextStyle(
                                        fontSize: 17.5,
                                        height: 1.0,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        fontFamily: 'PingFangSC')),
                              ),
                              const Spacer(),
                              _tailBoxes(rest[i]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0x26000000),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        _cardAction('查余额',
                            () => showAppToast(context, '余额查询')),
                        _cardDivider(),
                        _cardAction('查卡号',
                            () => _cardSheet(1, editOnly: true)),
                        _cardDivider(),
                        _cardAction('查账单', () => _cardSheet(1)),
                      ],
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

  Widget _cardFace({
    required Map<String, dynamic> card,
    required double height,
    required bool showDefault,
    required VoidCallback onTap,
    required Widget topRow,
  }) {
    final colors = card['colors'] as List<Color>;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(9, 4, 12, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: SecureImage.asset('$_img${card['logo'] as String}',
                      fit: BoxFit.contain),
                ),
                const SizedBox(width: 9),
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text(card['bank'] as String,
                      style: const TextStyle(
                          fontSize: 17.5,
                          height: 1.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFamily: 'PingFangSC')),
                ),
              ],
            ),
            const Spacer(),
            topRow,
          ],
        ),
      ),
    );
  }

  Widget _tailBoxes(Map<String, dynamic> card) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${card['type']} ${card['tail']}',
            style: const TextStyle(
                fontSize: 15,
                height: 1.0,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'SourceHanSans')),
        if (card['default'] == true) ...[
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(3),
            ),
            child: const Text('当前默认',
                style: TextStyle(
                    fontSize: 10,
                    height: 1.0,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ],
    );
  }

  /// 卡片操作菜单：设为默认支付方式 / 修改卡号 / 修改银行名称 / 修改卡类型 /
  /// 删除此银行卡 / 取消
  Future<void> _cardSheet(int index, {bool editOnly = false}) async {
    if (index < 0 || index >= _cards.length) return;
    if (editOnly) {
      await _editAndSave('修改卡号', _cards[index]['tail'] as String,
          (v) => _cards[index]['tail'] = v);
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _sheetRow('设为默认支付方式', 'default',
                      bold: true, onTap: () => Navigator.pop(ctx, 'default')),
                  _sheetRow('修改卡号', 'no',
                      onTap: () => Navigator.pop(ctx, 'no')),
                  _sheetRow('修改银行名称', 'bank',
                      onTap: () => Navigator.pop(ctx, 'bank')),
                  _sheetRow('修改卡类型', 'type',
                      onTap: () => Navigator.pop(ctx, 'type')),
                  _sheetRow('删除此银行卡', 'del',
                      red: true, onTap: () => Navigator.pop(ctx, 'del')),
                ],
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(ctx),
              child: Container(
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: const Text('取消',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: Color(0xE6111111),
                        fontFamily: 'PingFangSC')),
              ),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    final card = _cards[index];
    switch (action) {
      case 'default':
        setState(() {
          for (final c in _cards) {
            c['default'] = false;
          }
          card['default'] = true;
        });
        break;
      case 'no':
        await _editAndSave('修改卡号', card['tail'] as String,
            (v) => card['tail'] = v);
        break;
      case 'bank':
        await _editAndSave('修改银行名称', card['bank'] as String,
            (v) => card['bank'] = v);
        break;
      case 'type':
        await _editAndSave('修改卡类型', card['type'] as String,
            (v) => card['type'] = v);
        break;
      case 'del':
        setState(() {
          _cards.removeAt(index);
          final n = int.tryParse(_cardCount);
          if (n != null && n > 0) _cardCount = '${n - 1}';
        });
        break;
    }
  }

  Widget _sheetRow(String label, String value,
      {bool bold = false,
      bool red = false,
      required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Center(
          child: Text(label,
              style: TextStyle(
                  fontSize: 17,
                  height: 1.0,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
                  color: red ? const Color(0xFFFF3B30) : const Color(0xFF111111),
                  fontFamily: 'PingFangSC')),
        ),
      ),
    );
  }

  Widget _cardAction(String text, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Text(text,
              style: const TextStyle(
                  fontSize: 15,
                  height: 1.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans')),
        ),
      ),
    );
  }

  Widget _cardDivider() {
    return Container(width: 0.7, height: 16, color: const Color(0x33FFFFFF));
  }

  Widget _sheet(BuildContext context, ScrollController controller) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFEFF3F5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.only(bottom: 30),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 10),
            child: Row(
              children: [
                const Text('用卡支付有优惠',
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                        fontFamily: 'PingFangSC')),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editAndSave(
                      '修改累计已省金额', _saved, (v) => _saved = v),
                  child: Text('累计已省 ¥ $_saved',
                      style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.0,
                          color: Color(0xFF555555),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right,
                    size: 17, color: Color(0xFF999999)),
              ],
            ),
          ),
          // 银行卡立减金
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('银行卡立减金',
                        style: TextStyle(
                            fontSize: 16,
                            height: 1.0,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A),
                            fontFamily: 'PingFangSC')),
                    const Spacer(),
                    const Text('更多',
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.0,
                            color: Color(0xFF8A8A8A),
                            fontFamily: 'SourceHanSans')),
                    const Icon(Icons.chevron_right,
                        size: 16, color: Color(0xFF999999)),
                  ],
                ),
                const SizedBox(height: 10),
                _offer(
                    _offer1,
                    'xingyeyh-hd.png',
                    '兴业银行储蓄卡',
                    '满1.0元可享',
                    '通用场景（部分场景除外）',
                    onTapAmount: () => _editAndSave(
                        '修改立减金额', _offer1, (v) => _offer1 = v)),
                const SizedBox(height: 8),
                _offer(
                    _offer2,
                    'jiansheyh-hd.png',
                    '建设银行信用卡',
                    '满5.0元可享',
                    null,
                    onTapAmount: () => _editAndSave(
                        '修改立减金额', _offer2, (v) => _offer2 = v)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Text('支付宝特色活动',
                style: TextStyle(
                    fontSize: 16,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'PingFangSC')),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('银行卡天天抽奖',
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                        fontFamily: 'PingFangSC')),
                const SizedBox(height: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _editAndSave(
                      '修改抽奖次数', '$_lottery',
                      (v) => _lottery = int.tryParse(v) ?? _lottery),
                  child: Row(
                    children: [
                      SecureImage.asset('${_img}lottery.png',
                          width: 64, height: 64, fit: BoxFit.contain),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text.rich(TextSpan(children: [
                          const TextSpan(
                              text: '你',
                              style: TextStyle(
                                  fontSize: 14.5,
                                  color: Color(0xFF1A1A1A),
                                  fontFamily: 'SourceHanSans')),
                          TextSpan(
                              text: '有$_lottery次',
                              style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFFF6A00),
                                  fontFamily: 'SourceHanSans')),
                          const TextSpan(
                              text: '抽奖机会',
                              style: TextStyle(
                                  fontSize: 14.5,
                                  color: Color(0xFF1A1A1A),
                                  fontFamily: 'SourceHanSans')),
                        ])),
                      ),
                      _goButton('去抽奖'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Text('更多活动',
                style: TextStyle(
                    fontSize: 16,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                    fontFamily: 'PingFangSC')),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SecureImage.asset('${_img}invite.png',
                      width: 58, height: 58, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('8元红包等你来领',
                          style: TextStyle(
                              fontSize: 14.5,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A1A1A),
                              fontFamily: 'SourceHanSans')),
                      SizedBox(height: 6),
                      Text('邀请好友首次绑卡可得',
                          style: TextStyle(
                              fontSize: 12,
                              height: 1.0,
                              color: Color(0xFF8A8A8A),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
                _goButton('去邀请'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _offer(String amount, String logo, String bank, String line1,
      String? line2,
      {VoidCallback? onTapAmount}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF4FB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 66,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('最多减',
                    style: TextStyle(
                        fontSize: 11,
                        height: 1.0,
                        color: Color(0xFFE8402A),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 4),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTapAmount,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(amount,
                          style: const TextStyle(
                              fontSize: 23,
                              height: 1.0,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFE8402A),
                              fontFamily: 'PingFangSC')),
                      const Text('元',
                          style: TextStyle(
                              fontSize: 11,
                              height: 1.0,
                              color: Color(0xFFE8402A),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SecureImage.asset('$_img$logo',
                        width: 15, height: 15, fit: BoxFit.contain),
                    const SizedBox(width: 4),
                    Text(bank,
                        style: const TextStyle(
                            fontSize: 14,
                            height: 1.0,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A1A1A),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
                const SizedBox(height: 5),
                Text(line1,
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.0,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
                if (line2 != null) ...[
                  const SizedBox(height: 4),
                  Text(line2,
                      style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.0,
                          color: Color(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          _goButton('去看看'),
        ],
      ),
    );
  }

  Widget _goButton(String text) {
    return Container(
      width: 56,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: const LinearGradient(
          colors: [Color(0xFFC1833D), Color(0xFFB06E24)],
        ),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 13,
              height: 1.0,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              fontFamily: 'SourceHanSans')),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final count = (constraints.maxWidth / 8).floor();
      return Row(
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: 4,
              height: 1,
              margin: const EdgeInsets.only(right: 4),
              color: const Color(0x3DFFFFFF),
            ),
        ],
      );
    });
  }
}

import 'package:flutter/material.dart';

import 'package:flutter/cupertino.dart';

import '../../widgets/common/ui.dart';
import 'zfb_add_bank_card_page.dart';
import 'zfb_scale.dart';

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
  String _jtTail = '6666';
  String _gsTail = '8888';
  String _offer1 = '10.0';
  String _offer2 = '6.0';
  String _notice1 = '浦发银行(2281) 有收入';
  String _notice2 = '光大银行信用卡(9368)需重新绑定后恢复使用';

  Future<void> _edit(String title, String value, ValueChanged<String> onSave) async {
    final ctrl = TextEditingController(text: value);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                fontFamily: 'SourceHanSans')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(fontSize: 16, fontFamily: 'SourceHanSans'),
          decoration: const InputDecoration(hintText: '请输入内容'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
              child: const Text('确定')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => onSave(result));
    }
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
          child: Image.asset('${_img}header-bg.jpg',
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
                  Image.asset('${_img}add-circle.png',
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
          ClipOval(
            child: Container(
              width: 33.3,
              height: 33.3,
              color: Colors.white,
              child: Transform.scale(
                scale: 1.5,
                child: Image.asset('$_img$icon', fit: BoxFit.contain),
              ),
            ),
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

  Future<void> _showCardTypeSheet() async {
    final type = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(ctx).bottom),
        decoration: const BoxDecoration(
          color: Color(0xFFF2F3F5),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                children: [
                  _sheetOption(ctx, '储蓄卡', 'saving'),
                  _sheetDivider(),
                  _sheetOption(ctx, '信用卡', 'credit'),
                  _sheetDivider(),
                  _sheetOption(ctx, '借记卡', 'debit'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              color: Colors.white,
              child: _sheetOption(ctx, '取消', null),
            ),
          ],
        ),
      ),
    );
    if (type != null && mounted) {
      await _edit('$type数量', _cardCount, (v) => _cardCount = v);
    }
  }

  Widget _sheetOption(BuildContext ctx, String label, String? value) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(ctx, value),
      child: SizedBox(
        height: 56,
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 17.5,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111111),
                  fontFamily: 'PingFangSC')),
        ),
      ),
    );
  }

  Widget _sheetDivider() {
    return Container(height: 0.7, color: const Color(0xFFEAEBEE));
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
              child: Image.asset('${_img}panel-bg.jpg', fit: BoxFit.fill),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9.5, 21.4, 10, 10),
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 26 张银行卡
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onLongPress: _showCardTypeSheet,
                child: Text(_cardCount,
                    style: const TextStyle(
                        fontSize: 45,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFEEACF),
                        fontFamily: 'PingFangSC')),
              ),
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
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Image.asset('${_img}eye-closed.png',
                    width: 18, height: 18, fit: BoxFit.contain),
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
                              color: Colors.white, shape: BoxShape.circle),
                          child: Image.asset('${_img}pufayh-hd.png',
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('本月累计支出',
                        style: TextStyle(
                            fontSize: 12.5,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: Color(0xD9FEEACF),
                            fontFamily: 'SourceHanSans')),
                    SizedBox(height: 8),
                    Text('****',
                        style: TextStyle(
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
            onLongPress: () =>
                _edit('到账提醒', _notice1, (v) => _notice1 = v),
            rightText: '11-01',
          ),
          const SizedBox(height: 6),
          _notice(
            'nongyeyh-hd.png',
            _notice2,
            onLongPress: () =>
                _edit('卡片提醒', _notice2, (v) => _notice2 = v),
            badge: '3',
          ),
          const SizedBox(height: 6),
          _bankCards(context),
          const SizedBox(height: 5),
          const Padding(
            padding: EdgeInsets.only(left: 1.5),
            child: Text('展开全部(26)',
                style: TextStyle(
                    fontSize: 13,
                    height: 1.0,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          const SizedBox(height: 1),
          Center(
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
        ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notice(String icon, String text,
      {String? rightText, String? badge, VoidCallback? onLongPress}) {
    return SizedBox(
      height: 21,
      child: Row(
        children: [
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
                : Image.asset('$_img$icon', fit: BoxFit.contain),
          ),
          const SizedBox(width: 9.5),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: onLongPress,
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13.2,
                      height: 1.0,
                      color: Color(0xD9FFFFFF),
                      fontFamily: 'SourceHanSans')),
            ),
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
          Image.asset('${_img}arrow-dim.png',
              width: 9, height: 9, fit: BoxFit.contain),
        ],
      ),
    );
  }

  Widget _bankCards(BuildContext context) {
    return SizedBox(
      height: 198,
      child: Stack(
        children: [
          // 交通银行 储蓄卡
          Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3478C6), Color(0xFF2261A8)],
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
                      child: Image.asset('${_img}jiaotongyh-hd.png',
                          fit: BoxFit.contain),
                    ),
                    const SizedBox(width: 9),
                    const Padding(
                      padding: EdgeInsets.only(top: 9),
                      child: Text('交通银行',
                          style: TextStyle(
                              fontSize: 17.5,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontFamily: 'PingFangSC')),
                    ),
                  ],
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(top: 13.5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onLongPress: () =>
                            _edit('储蓄卡尾号', _jtTail, (v) => _jtTail = v),
                        child: Text('储蓄卡 $_jtTail',
                            style: const TextStyle(
                                fontSize: 15,
                                height: 1.0,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans')),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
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
                  ),
                ),
              ],
            ),
          ),
          // 工商银行 信用卡（向上叠压交通卡）
          Transform.translate(
            offset: const Offset(0, 60),
            child: Container(
              height: 138,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(9, 4, 12, 0),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: Image.asset('${_img}gongshangyh-hd.png',
                              fit: BoxFit.contain),
                        ),
                        const SizedBox(width: 9),
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Text('工商银行',
                              style: TextStyle(
                                  fontSize: 17.5,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'PingFangSC')),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onLongPress: () =>
                              _edit('信用卡尾号', _gsTail, (v) => _gsTail = v),
                          child: Text('信用卡 $_gsTail',
                              style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ],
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
                        _cardAction('查余额'),
                        _cardDivider(),
                        _cardAction('查卡号'),
                        _cardDivider(),
                        _cardAction('查账单'),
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

  Widget _cardAction(String text) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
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
                  onLongPress: () =>
                      _edit('累计已省金额', _saved, (v) => _saved = v),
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
                    onLongPressAmount: () =>
                        _edit('优惠金额', _offer1, (v) => _offer1 = v),
                    onTap: () => showAppToast(context, '去看看')),
                const SizedBox(height: 8),
                _offer(
                    _offer2,
                    'jiansheyh-hd.png',
                    '建设银行信用卡',
                    '满5.0元可享',
                    null,
                    onLongPressAmount: () =>
                        _edit('优惠金额', _offer2, (v) => _offer2 = v),
                    onTap: () => showAppToast(context, '去看看')),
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
                Row(
                  children: [
                    Image.asset('${_img}lottery.png',
                        width: 64, height: 64, fit: BoxFit.contain),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text.rich(TextSpan(children: [
                        TextSpan(
                            text: '你',
                            style: TextStyle(
                                fontSize: 14.5,
                                color: Color(0xFF1A1A1A),
                                fontFamily: 'SourceHanSans')),
                        TextSpan(
                            text: '有1次',
                            style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFF6A00),
                                fontFamily: 'SourceHanSans')),
                        TextSpan(
                            text: '抽奖机会',
                            style: TextStyle(
                                fontSize: 14.5,
                                color: Color(0xFF1A1A1A),
                                fontFamily: 'SourceHanSans')),
                      ])),
                    ),
                    _goButton('去抽奖',
                        () => showAppToast(context, '去抽奖')),
                  ],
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
                  child: Image.asset('${_img}invite.png',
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
                _goButton('去邀请', () => showAppToast(context, '去邀请')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _offer(String amount, String logo, String bank, String line1,
      String? line2,
      {VoidCallback? onTap, VoidCallback? onLongPressAmount}) {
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
                  onLongPress: onLongPressAmount,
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
                    Image.asset('$_img$logo',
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
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: _goButton('去看看', null),
          ),
        ],
      ),
    );
  }

  Widget _goButton(String text, VoidCallback? onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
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
      ),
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

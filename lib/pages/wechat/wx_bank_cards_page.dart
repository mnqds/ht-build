import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/app_transitions.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import '../../widgets/common/wx_new_edit_dialog.dart';
import '../../res/secure_assets.dart';

/// 银行卡（原版星图 MuMu 实测 2026-12-19）：
/// 导航 #EAEAEA 高 71.7，标题「银行卡」18sp Medium，右「…」；
/// 页面 bg #EDEDED；卡片 330.3×121dp（左右 14.7，圆角 8，顶部起 84.7，间隔 13.3）：
/// 白色银行徽标 23dp（左上 14.7/13）、银行名 17sp Medium（左 47.7）、类型 15sp（白 85%）、
/// 卡号 17sp（后四位 19.5sp）；首卡右上「当前默认」15sp；下方白色「＋ 添加银行卡」块高 74.7dp。
class WxBankCardsPage extends StatefulWidget {
  const WxBankCardsPage({super.key});

  @override
  State<WxBankCardsPage> createState() => _WxBankCardsPageState();
}

class _BankCardData {
  String bank;
  String type;
  String last4;
  String logo;
  int topColor;
  int bottomColor;
  bool isDefault;
  _BankCardData(this.bank, this.type, this.last4, this.logo, this.topColor,
      this.bottomColor,
      {this.isDefault = false});
}

class _WxBankCardsPageState extends State<WxBankCardsPage> {
  List<_BankCardData> _defaultCards() => [
        _BankCardData('交通银行', '储蓄卡', '6666', RImg.wxBankLogo1, 0xFF2E6DA8,
            0xFF1F5E99,
            isDefault: true),
        _BankCardData('工商银行', '信用卡', '8218', RImg.wxBankLogo2, 0xFFC95154,
            0xFFBB484B),
        _BankCardData('农业银行', '信用卡', '0000', RImg.wxBankLogo3, 0xFF1E8B7F,
            0xFF14727C),
      ];

  late List<_BankCardData> _cards = _defaultCards();

  List<dynamic> _styleFor(String bank) {
    if (bank.contains('工商')) {
      return [RImg.wxBankLogo2, 0xFFC95154, 0xFFBB484B];
    }
    if (bank.contains('农业')) {
      return [RImg.wxBankLogo3, 0xFF1E8B7F, 0xFF14727C];
    }
    if (bank.contains('交通')) {
      return [RImg.wxBankLogo1, 0xFF2E6DA8, 0xFF1F5E99];
    }
    // 原版：招商银行及未匹配银行使用默认招商徽标 + 蓝色卡面
    return [RImg.wxBankLogo4, 0xFF2C6DA8, 0xFF1F5E99];
  }

  Future<void> _addCard() async {
    HapticFeedback.selectionClick();
    final v = await showWxSimpleEditDialog(
      context,
      title: '添加银行卡',
      initial: '',
      hint: '请输入银行卡号',
      keyboardType: TextInputType.number,
      maxLength: 19,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (t) => t.trim().length >= 4,
    );
    if (v == null || !mounted) return;
    final d = v.trim();
    final last4 = d.substring(d.length - 4);
    final bank = await showWxSimpleEditDialog(
      context,
      title: '银行名称',
      initial: '招商银行',
      maxLength: 12,
      validator: (t) => t.trim().isNotEmpty,
    );
    if (bank == null || !mounted) return;
    final type = await showWxSimpleEditDialog(
      context,
      title: '卡类型',
      initial: '储蓄卡',
      maxLength: 6,
      validator: (t) => t.trim().isNotEmpty,
    );
    if (type == null || !mounted) return;
    final st = _styleFor(bank.trim());
    setState(() {
      _cards.add(_BankCardData(bank.trim(), type.trim(), last4, st[0] as String,
          st[1] as int, st[2] as int));
    });
  }

  Future<void> _editCard(int i) async {
    HapticFeedback.selectionClick();
    final idx = await showAppDialog<int>(
      context: context,
      barrierColor: const Color(0x66000000),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 22, bottom: 10),
                  child: Text('修改银行卡数据',
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                for (final e in const [
                  [0, '修改银行卡信息'],
                  [1, '设为当前默认'],
                  [2, '删除该卡'],
                ])
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(ctx).pop(e[0]),
                    child: Container(
                      height: 47,
                      alignment: Alignment.center,
                      color: dcCard,
                      child: Text(e[1] as String,
                          style: TextStyle(
                              fontSize: 16,
                              color: e[0] == 2
                                  ? dc(0xFFFA5151)
                                  : dc(0xFF111111),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                Container(height: 0.5, color: dc(0xFFEEEEEE)),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(ctx).pop(),
                  child: SizedBox(
                    height: 50,
                    child: Center(
                      child: Text('取消',
                          style: TextStyle(
                              fontSize: 16,
                              color: dc(0xFF576B95),
                              fontFamily: 'SourceHanSans')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (idx == null || !mounted || i >= _cards.length) return;
    if (idx == 0) {
      final c = _cards[i];
      final bank = await showWxSimpleEditDialog(context,
          title: '银行名称',
          initial: c.bank,
          maxLength: 12,
          validator: (t) => t.trim().isNotEmpty);
      if (bank == null || !mounted) return;
      final type = await showWxSimpleEditDialog(context,
          title: '卡类型',
          initial: c.type,
          maxLength: 6,
          validator: (t) => t.trim().isNotEmpty);
      if (type == null || !mounted) return;
      final last4 = await showWxSimpleEditDialog(context,
          title: '卡号后四位',
          initial: c.last4,
          keyboardType: TextInputType.number,
          maxLength: 4,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (t) => t.trim().length == 4);
      if (last4 == null || !mounted) return;
      final st = _styleFor(bank.trim());
      setState(() {
        c.bank = bank.trim();
        c.type = type.trim();
        c.last4 = last4.trim();
        c.logo = st[0] as String;
        c.topColor = st[1] as int;
        c.bottomColor = st[2] as int;
      });
    } else if (idx == 1) {
      setState(() {
        for (var k = 0; k < _cards.length; k++) {
          _cards[k].isDefault = k == i;
        }
      });
    } else if (idx == 2) {
      setState(() => _cards.removeAt(i));
    }
  }

  void _moreMenu() {
    HapticFeedback.selectionClick();
    showWxBottomMenu(context,
        items: const ['添加银行卡', '恢复默认银行卡'], onSelected: (i) {
      if (i == 0) {
        _addCard();
      } else if (i == 1) {
        setState(() => _cards = _defaultCards());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            ColoredBox(
              color: dc(0xFFEAEAEA),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEAEAEA)),
                  SizedBox(
                    height: 47.7,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('银行卡',
                              style: TextStyle(
                                  fontSize: 18,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: dc(0xFF191919),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.maybePop(context);
                            },
                            child: Container(
                              width: 52,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 16),
                              child: SecureImage.asset(RImg.wxNavBack,
                                  width: 21, height: 21, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _moreMenu,
                            child: Container(
                              alignment: Alignment.center,
                              padding: const EdgeInsets.only(left: 12, right: 15),
                              child: Icon(Icons.more_horiz,
                                  size: 24, color: dc(0xFF191919)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 13, bottom: 30),
                children: [
                  for (int i = 0; i < _cards.length; i++) ...[
                    if (i > 0) const SizedBox(height: 13.3),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _editCard(i),
                      child: _card(_cards[i]),
                    ),
                  ],
                  const SizedBox(height: 8.7),
                  _addCardRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(_BankCardData c) {
    return Container(
      height: 121,
      margin: const EdgeInsets.only(left: 14.7, right: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [dc(c.topColor), dc(c.bottomColor)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 14.7,
            top: 13,
            child: SecureImage.asset(c.logo,
                width: 23, height: 23, fit: BoxFit.contain),
          ),
          Positioned(
            left: 47.7,
            top: 15,
            child: Text(c.bank,
                style: const TextStyle(
                    fontSize: 17,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          Positioned(
            left: 47.7,
            top: 38.5,
            child: Text(c.type,
                style: const TextStyle(
                    fontSize: 15,
                    height: 1.0,
                    fontWeight: FontWeight.w500,
                    color: Color(0xD9FFFFFF),
                    fontFamily: 'SourceHanSans')),
          ),
          Positioned(
            left: 47.7,
            top: 76,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                const Text('**** **** **** ',
                    style: TextStyle(
                        fontSize: 17,
                        height: 1.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        fontFamily: 'WeChatSans')),
                Text(c.last4,
                    style: const TextStyle(
                        fontSize: 19.5,
                        height: 1.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        fontFamily: 'WeChatSans')),
              ],
            ),
          ),
          if (c.isDefault)
            const Positioned(
              right: 15.3,
              top: 17,
              child: Text('当前默认',
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.0,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
        ],
      ),
    );
  }

  Widget _addCardRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _addCard,
      child: Container(
        height: 74.7,
        margin: const EdgeInsets.only(left: 14.7, right: 15),
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.only(left: 17),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(width: 16, height: 1.6, color: dc(0xFF191919)),
                  Container(width: 1.6, height: 16, color: dc(0xFF191919)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text('添加银行卡',
                style: TextStyle(
                    fontSize: 17,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: dc(0xFF191919),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 总资产（新版，zfb_act_total_assets_new.xml）
class ZfbTotalAssetsNewPage extends StatelessWidget {
  const ZfbTotalAssetsNewPage({super.key});

  static const Color _titleBar = Color(0xFFDDEBFE);
  static const Color _title = Color(0xFF333333);
  static const Color _lite = Color(0xFF91CCFF);

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFDDEBFE),
          body: Column(
            children: [
              const StatusBarSpacer(color: _titleBar),
              _titleBarView(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: ListenableBuilder(
                    listenable: ZfbThemeStore.instance,
                    builder: (_, __) => _content(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBarView(BuildContext context) {
    return Container(
      height: 50,
      color: _titleBar,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(RImg.iconBackBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('总资产',
                style: TextStyle(
                    fontSize: 18, color: _title, fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: GestureDetector(
                onTap: () {},
                child: const Text('去理财',
                    style: TextStyle(
                        fontSize: 18, color: _title, fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    return Column(
      children: [
        _topBlock(context),
        _bottomBlock(context),
      ],
    );
  }

  Widget _topBlock(BuildContext context) {
    return SizedBox(
      height: 173,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(RImg.icZfbTotalAssetsTopBg, fit: BoxFit.fill),
          ),
          Positioned(
            left: 19,
            top: 66,
            child: Row(
              children: [
                const Text('资产概览',
                    style: TextStyle(
                        fontSize: 15, color: Colors.white, fontFamily: 'SourceHanSans')),
                const SizedBox(width: 6),
                Image.asset(RImg.icZfbTotalAssetsTag1Bg,
                    width: 79, height: 20, fit: BoxFit.fill),
              ],
            ),
          ),
          Positioned(
            right: 20,
            top: 72,
            child: Image.asset(RImg.icZfbTotalAssetsTag2Bg,
                width: 64, height: 20, fit: BoxFit.fill),
          ),
          // 我的资产 / 昨日收益 / 家庭保障 三列标签
          Positioned(
            left: 19,
            top: 96,
            child: Row(
              children: [
                const Text('我的资产(元)',
                    style: TextStyle(
                        fontSize: 12, color: _lite, fontFamily: 'SourceHanSans')),
                const SizedBox(width: 2),
                Image.asset(RImg.icZfbTotalAssetsRightBg,
                    width: 10, height: 10, fit: BoxFit.contain),
                const SizedBox(width: 14),
                Image.asset(RImg.icZfbTotalAssetsEyeBg,
                    width: 15, height: 12, fit: BoxFit.contain),
              ],
            ),
          ),
          Positioned(
            right: 112,
            top: 96,
            child: Row(
              children: [
                const Text('昨日收益',
                    style: TextStyle(
                        fontSize: 12, color: _lite, fontFamily: 'SourceHanSans')),
                const SizedBox(width: 2),
                Image.asset(RImg.icZfbTotalAssetsRightBg,
                    width: 10, height: 10, fit: BoxFit.contain),
              ],
            ),
          ),
          Positioned(
            right: 29,
            top: 96,
            child: Row(
              children: [
                const Text('家庭保障',
                    style: TextStyle(
                        fontSize: 12, color: _lite, fontFamily: 'SourceHanSans')),
                const SizedBox(width: 2),
                Image.asset(RImg.icZfbTotalAssetsRightBg,
                    width: 10, height: 10, fit: BoxFit.contain),
              ],
            ),
          ),
          // 数值
          Positioned(
            left: 19,
            top: 122,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showZfbMoneyEdit(context,
                  title: '设置总资产',
                  hint: '请输入总资产金额',
                  onSure: (fen) =>
                      ZfbThemeStore.instance.setBlackLicai(moneyTotal: fen)),
              child: Text(
                  ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackMoneyTotal),
                  style: const TextStyle(
                      fontSize: 23,
                      color: Colors.white,
                      fontFamily: 'AlipayNumber')),
            ),
          ),
          Positioned(
            right: 106,
            top: 122,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showZfbMoneyEdit(context,
                  title: '设置昨日收益',
                  hint: '请输入昨日收益金额',
                  onSure: (fen) =>
                      ZfbThemeStore.instance.setBlackLicai(earn: fen)),
              child: Text(
                  '+${ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackEarn)}',
                  style: const TextStyle(
                      fontSize: 23,
                      color: Colors.white,
                      fontFamily: 'AlipayNumber')),
            ),
          ),
          Positioned(
            right: 19,
            top: 122,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showZfbIntEdit(context,
                  title: '设置保单数量',
                  hint: '请输入保单数量',
                  onSure: (v) =>
                      ZfbThemeStore.instance.setBlackLicai(familyNum: v)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${ZfbThemeStore.instance.blackFamilyNum}',
                      style: const TextStyle(
                          fontSize: 23,
                          color: Colors.white,
                          fontFamily: 'AlipayNumber')),
                  const SizedBox(width: 4),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 2),
                    child: Text('份',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBlock(BuildContext context) {
    return SizedBox(
      height: 776, // 原 iv_bottom android:layout_height="776.0dip"
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(RImg.icZfbTotalAssetsBottomBg, fit: BoxFit.fill),
          ),
          // 底部卡片上的数字（按 XML 相对底部图定位）
          Positioned(
            left: 19,
            top: 275,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showZfbMoneyEdit(context,
                  title: '设置余额',
                  hint: '请输入余额金额',
                  onSure: (fen) =>
                      ZfbThemeStore.instance.setBlackFinance(balance: fen)),
              child: Text(
                  ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackBalance),
                  style: const TextStyle(
                      fontSize: 13,
                      color: _title,
                      fontFamily: 'AlipayNumber')),
            ),
          ),
          Positioned(
            left: 192,
            top: 275,
            child: Text(
                ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackYueBao),
                style: const TextStyle(
                    fontSize: 13, color: _title, fontFamily: 'AlipayNumber')),
          ),
          Positioned(
            right: 20,
            top: 275,
            child: Text(
                '+${ZfbThemeStore.fmtMoney(ZfbThemeStore.instance.blackEarn)}',
                style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFCE3646),
                    fontFamily: 'AlipayNumber')),
          ),
          Positioned(
            left: 19,
            top: 494,
            child: Text('${ZfbThemeStore.instance.blackFamilyNum}',
                style: const TextStyle(
                    fontSize: 26, color: _title, fontFamily: 'AlipayNumber')),
          ),
          Positioned(
            left: 40,
            top: 504,
            child: const Text('份免费保单',
                style: TextStyle(
                    fontSize: 13, color: _title, fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 总资产（zfb_act_total_assets.xml）
class ZfbTotalAssetsPage extends StatelessWidget {
  const ZfbTotalAssetsPage({super.key});

  static const Color _blue = Color(0xFF1578FF);
  static const Color _line = Color(0xFFEDF0F3);
  static const Color _title = Color(0xFF000000);
  static const Color _sub = Color(0xFF98999A);
  static const Color _main = Color(0xFF323334);
  static const Color _earn = Color(0xFFE65520);

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Column(
            children: [
              const StatusBarSpacer(color: _blue),
              _titleBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _topBg(),
                      _assetCard(),
                      _guaranteeCard(),
                      _creditCard(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Container(color: _blue),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: SecureImage.asset(RImg.iconAlipayTitlebarBackBtnWhite,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('总资产',
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: GestureDetector(
                onTap: () {},
                child: const Text('服务',
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBg() {
    return SizedBox(
      height: 190,
      child: Stack(
        children: [
          Positioned.fill(
            child: SecureImage.asset(RImg.iconAlipayTotalAssetsBg, fit: BoxFit.fill),
          ),
          Positioned(
            left: 15,
            top: 5,
            child: SecureImage.asset(RImg.iconAlipayTotalAssetsTop,
                width: 211, height: 53, fit: BoxFit.fill),
          ),
        ],
      ),
    );
  }

  Widget _assetCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.only(bottom: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 0),
            child: Row(
              children: [
                const Text('我的资产',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _title,
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 10),
                const Text('账户保障免费升级',
                    style: TextStyle(
                        fontSize: 12, color: Color(0xFF24A499), fontFamily: 'SourceHanSans')),
                const SizedBox(width: 6),
                SecureImage.asset(RImg.iconAlipayLeftTotalAssetsGreen,
                    width: 5, height: 9, fit: BoxFit.contain),
                const Spacer(),
                SecureImage.asset(RImg.iconAlipayTotalAssetsThree,
                    width: 16, height: 15, fit: BoxFit.contain),
                const SizedBox(width: 4),
                const Text('三笔钱新概念',
                    style: TextStyle(
                        fontSize: 15, color: Color(0xFF000001), fontFamily: 'SourceHanSans')),
                const SizedBox(width: 6),
                SecureImage.asset(RImg.iconAlipayLeftTotalAssets,
                    width: 5, height: 9, fit: BoxFit.contain),
              ],
            ),
          ),
          Container(height: 1, color: _line, margin: const EdgeInsets.only(top: 8)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 15, 0),
            child: Row(
              children: [
                const Text('总资产(元)',
                    style: TextStyle(
                        fontSize: 15, color: Color(0xFF999999), fontFamily: 'SourceHanSans')),
                const SizedBox(width: 3),
                SecureImage.asset(RImg.iconAlipayTotalAssetsEye,
                    width: 16, height: 11, fit: BoxFit.contain),
                const Spacer(),
                const Text('昨日收益',
                    style: TextStyle(
                        fontSize: 15, color: Color(0xFF999999), fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 15, 8),
            child: Row(
              children: const [
                Text('0.00',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                        fontFamily: 'AlipayNumber')),
                Spacer(),
                Text('+',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _earn,
                        fontFamily: 'AlipayNumber')),
                Text('0.00',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _earn,
                        fontFamily: 'AlipayNumber')),
              ],
            ),
          ),
          Container(height: 1, color: _line),
          _assetRow('余额', '0.00', '余额宝', '能赚又能花', 0),
          _assetRow('理财', '稳健理财', '基金', '10元试试', 1),
          _assetRow('黄金', '买入0费率', '余利宝', '随时存随时花', 2),
          Container(
            height: 46,
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('去看看更多理财产品',
                    style: TextStyle(
                        fontSize: 15, color: _sub, fontFamily: 'SourceHanSans')),
                const SizedBox(width: 7),
                SecureImage.asset(RImg.iconAlipayLeftTotalAssets,
                    width: 7, height: 13, fit: BoxFit.contain),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _assetRow(String t1, String v1, String t2, String v2, int row) {
    final first = Container(
      height: 65,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t1,
              style: const TextStyle(
                  fontSize: 15, color: _sub, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 2),
          Text(v1,
              style: const TextStyle(
                  fontSize: 15, color: _main, fontFamily: 'AlipayNumber')),
        ],
      ),
    );
    final second = Container(
      height: 65,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t2,
              style: const TextStyle(
                  fontSize: 15, color: _sub, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 1),
          Text(v2,
              style: const TextStyle(
                  fontSize: 15, color: _main, fontFamily: 'SourceHanSans')),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _line, width: row == 2 ? 0 : 0.33)),
      ),
      child: Row(
        children: [
          Expanded(child: first),
          Container(width: 0.33, height: 65, color: _line),
          Expanded(child: second),
        ],
      ),
    );
  }

  Widget _guaranteeCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(15, 14, 15, 0),
            child: Text('我的保障',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _title,
                    fontFamily: 'SourceHanSans')),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Text('保险',
                style: TextStyle(
                    fontSize: 15, color: _sub, fontFamily: 'SourceHanSans')),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(14, 1, 14, 0),
            child: Text('1位家人保障中',
                style: TextStyle(
                    fontSize: 15, color: Color(0xFF000001), fontFamily: 'SourceHanSans')),
          ),
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 0.33,
            color: _line,
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _creditCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(15, 14, 15, 0),
            child: Text('我的额度',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _title,
                    fontFamily: 'SourceHanSans')),
          ),
          Row(
            children: [
              Expanded(child: _creditCell('花呗', '这月买，下月还', true)),
              Expanded(child: _creditCell('借呗', '去使用', false)),
            ],
          ),
          Container(height: 1, color: const Color(0xFFF4F7F7)),
          Expanded(child: Container()), // 保持高度占位
          Row(children: [
            Expanded(child: _creditCell('备用金', '1位家人保障中', true)),
            const Expanded(child: SizedBox()),
          ]),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _creditCell(String t, String v, bool divider) {
    return Container(
      height: 65,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      decoration: BoxDecoration(
        border: divider
            ? const Border(right: BorderSide(color: _line, width: 0.33))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t,
              style: const TextStyle(
                  fontSize: 15, color: _sub, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 1),
          Text(v,
              style: const TextStyle(
                  fontSize: 15, color: _main, fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 7, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
      child: child,
    );
  }
}

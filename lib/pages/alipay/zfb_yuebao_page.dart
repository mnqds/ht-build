import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showWxEditTextDialog;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';

/// 余额宝（新版整图模式：zfb_act_yuebao.xml）
/// 根 bg #f4f4f4，NestedScrollView[yuebao_top(iv_top fitXY) + iv_bottom fitXY]
/// + yuebao_back 48×48 返回区
class ZfbYuebaoPage extends StatefulWidget {
  const ZfbYuebaoPage({super.key});

  @override
  State<ZfbYuebaoPage> createState() => _ZfbYuebaoPageState();
}

class _ZfbYuebaoPageState extends State<ZfbYuebaoPage> {
  static const _heikaLogos = [
    RImg.heika0,
    RImg.heika1,
    RImg.heika2,
    RImg.iconAlipayYuebaoBlackcardLogo,
  ];

  /// 财富黑卡角标档位（默认 V3，点击循环切换 成长版→V1→V2→V3）
  int _cardLv = 3;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ZfbThemeStore.instance,
      builder: (context, _) => PageAnnotated(
        darkIcons: false,
        child: ZfbScale(
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F4F4),
            body: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      _topImage(context),
                      Image.asset(
                        RImg.zfbYuebaoDetailBottom,
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                      ),
                    ],
                  ),
                ),
                // 返回点击区（对标 yuebao_back 48×48）
                Positioned(
                  top: MediaQuery.paddingOf(context).top,
                  left: 0,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.maybePop(context),
                    child: const SizedBox(width: 48, height: 48),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topImage(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        const srcW = 3792.0;
        const srcH = 5649.0;
        final topH = w * srcH / srcW;
        final s = ZfbThemeStore.instance;

        return SizedBox(
          width: w,
          height: topH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                RImg.zfbYuebaoDetailTop,
                width: w,
                height: topH,
                fit: BoxFit.fill,
              ),
              // 七日年化 0.8180% >（pill 为空，需叠加，居中，可点击修改）
              Positioned(
                left: 0,
                right: 0,
                top: topH * 0.128,
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      final r = await showWxEditTextDialog(context,
                          title: '七日年化',
                          initial: s.yuebaoRate,
                          hint: '请输入七日年化收益率',
                          appendColon: false);
                      if (r != null && r.isNotEmpty) {
                        s.setYuebaoRate(r.trim());
                      }
                    },
                    child: Text(
                      '七日年化 ${s.yuebaoRate}% >',
                      style: TextStyle(
                        fontSize: w * 0.032,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ),
              ),
              // 总金额 0.00（原 tv_total）
              Positioned(
                left: w * 0.075,
                top: topH * 0.29,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZfbMoneyEdit(
                    context,
                    title: '设置总金额',
                    hint: '请输入总金额',
                    onSure: (fen) => s.setBlackLicai(yueBao: fen),
                  ),
                  child: Text(
                    ZfbThemeStore.fmtMoney(s.blackYueBao),
                    style: TextStyle(
                      fontSize: w * 0.09,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF333438),
                      fontFamily: 'AlipayNumber',
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              // 总金额(元) 右侧眼睛图标（顶部整图未含该图标，按参考截图叠加）
              // 参考图实测（402pt 基准）：标签右缘 98.0pt，眼睛 107.0~125.7pt（宽 18.7）、
              // 高 149.7~163.0pt（高 13.3）；顶图 pt 高 = 402*5649/3792 = 598.7pt
              // → left 107/402 = 0.2662w；top 149.7/598.7 = 0.2501topH；
              //   height 13.3/598.7 = 0.0222topH；素材 68:47 → width = height*1.447
              Positioned(
                left: w * 0.2662,
                top: topH * 0.2420,
                child: Image.asset(
                  RImg.iconAlipayYuEBaoEye,
                  width: topH * 0.0321,
                  height: topH * 0.0222,
                  fit: BoxFit.contain,
                ),
              ),
              // 财富黑卡 V3 角标（对标原IPA截图：x 291.0-387.0pt、y 147.7-167.7pt；
              // 点击循环切换 成长版/V1/V2/V3 四档角标）
              Positioned(
                right: w * 0.0266,
                top: topH * 0.2466,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _cardLv = (_cardLv + 1) % 4),
                  child: Image.asset(
                    _heikaLogos[_cardLv],
                    width: w * 0.2396,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              // 可用 0.00（原 tv_available，「可用」标签右侧）
              Positioned(
                left: w * 0.21,
                top: topH * 0.414,
                child: Text(
                  ZfbThemeStore.fmtMoney(s.blackYueBao),
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF333333),
                    fontFamily: 'AlipayNumber',
                  ),
                ),
              ),
              // 攒着（「攒着」标签右侧，点击编辑）
              Positioned(
                left: w * 0.62,
                top: topH * 0.414,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZfbMoneyEdit(
                    context,
                    title: '设置攒着金额',
                    hint: '请输入攒着金额',
                    onSure: (fen) => s.setBlackFinance(yuebaoZan: fen),
                  ),
                  child: Text(
                    ZfbThemeStore.fmtMoney(s.blackYuebaoZan),
                    style: TextStyle(
                      fontSize: w * 0.04,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF333333),
                      fontFamily: 'AlipayNumber',
                    ),
                  ),
                ),
              ),
              // 昨日收益 暂无收益（红）
              Positioned(
                left: w * 0.075,
                top: topH * 0.555,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZfbMoneyEdit(
                    context,
                    title: '设置昨日收益',
                    hint: '请输入昨日收益金额',
                    onSure: (fen) => s.setBlackLicai(yueBaoEarn: fen),
                  ),
                  child: Text(
                    s.blackYueBaoEarn == 0
                        ? '暂无收益'
                        : ZfbThemeStore.fmtMoney(s.blackYueBaoEarn),
                    style: TextStyle(
                      fontSize: w * 0.048,
                      color: const Color(0xFFEF7043),
                      fontFamily: 'AlipayNumber',
                    ),
                  ),
                ),
              ),
              // 累计收益 0.00
              Positioned(
                left: w * 0.395,
                top: topH * 0.555,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZfbMoneyEdit(
                    context,
                    title: '设置累计收益',
                    hint: '请输入累计收益金额',
                    onSure: (fen) => s.setBlackFinance(yuebaoTotalEarn: fen),
                  ),
                  child: Text(
                    ZfbThemeStore.fmtMoney(s.blackYuebaoTotalEarn),
                    style: TextStyle(
                      fontSize: w * 0.048,
                      color: const Color(0xFF333333),
                      fontFamily: 'AlipayNumber',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

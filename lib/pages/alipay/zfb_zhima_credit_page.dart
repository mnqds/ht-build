import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 芝麻信用（新版整图模式：zfb_act_zhima_credit.xml）
/// 根 bg #f0f2f5，NestedScrollView[zhima_top(iv_top fitXY) + iv_middle fitXY]
/// + zhima_back 48×48 返回区 + iv_bottom 底部导航
class ZfbZhimaCreditPage extends StatefulWidget {
  const ZfbZhimaCreditPage({super.key});

  @override
  State<ZfbZhimaCreditPage> createState() => _ZfbZhimaCreditPageState();
}

class _ZfbZhimaCreditPageState extends State<ZfbZhimaCreditPage> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ZfbThemeStore.instance,
      builder: (context, _) => PageAnnotated(
        darkIcons: false,
        child: ZfbScale(
          child: Scaffold(
            backgroundColor: const Color(0xFFF0F2F5),
            body: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _topImage(context),
                            SecureImage.asset(
                              RImg.zfbZhimaDetailMiddle,
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SecureImage.asset(
                      RImg.zfbZhimaDetailBottom,
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                    ),
                  ],
                ),
                // 返回点击区（对标 zhima_back 48×48）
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
        const srcH = 3015.0;
        final topH = w * srcH / srcW;
        final s = ZfbThemeStore.instance;
        final score = s.blackZhimaScore;

        return SizedBox(
          width: w,
          height: topH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SecureImage.asset(
                RImg.zfbZhimaDetailTop,
                width: w,
                height: topH,
                fit: BoxFit.fill,
              ),
              // 芝麻分大数字（原 tv_zhi_ma_credit，图中左侧空白区；
              // 「信用极好」标签与「芝麻分」小字已烘焙在图内，不叠加）
              Positioned(
                left: w * 0.043,
                top: topH * 0.40,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => showZfbIntEdit(
                    context,
                    title: '芝麻分',
                    hint: '请输入芝麻分',
                    onSure: (v) {
                      if (v < 350) {
                        showAppToast(context, '芝麻分不得少于350分');
                      } else if (v > 950) {
                        showAppToast(context, '芝麻分不能大于950');
                      } else {
                        s.setBlackFinance(zhimaScore: v);
                      }
                    },
                  ),
                  child: Text(
                    '$score',
                    style: TextStyle(
                      fontSize: w * 0.12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'WeChatSans',
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              // 可用额度（点击可修改）
              Positioned(
                left: w * 0.061,
                top: topH * 0.76,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final v = await showZfbEditDialog(context,
                        title: '可用额度',
                        initial: s.blackZhimaQuota,
                        hint: '请输入可用额度');
                    if (v != null && v.trim().isNotEmpty) {
                      s.setBlackFinance(zhimaQuota: v.trim());
                    }
                  },
                  child: Text(
                    s.blackZhimaQuota,
                    style: TextStyle(
                      fontSize: w * 0.065,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF333333),
                      fontFamily: 'WeChatSans',
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              // 可享优惠（点击可修改）
              Positioned(
                left: w * 0.38,
                top: topH * 0.76,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final v = await showZfbEditDialog(context,
                        title: '可享优惠',
                        initial: s.blackZhimaDiscount,
                        hint: '请输入可享优惠');
                    if (v != null && v.trim().isNotEmpty) {
                      s.setBlackFinance(zhimaDiscount: v.trim());
                    }
                  },
                  child: Text(
                    s.blackZhimaDiscount,
                    style: TextStyle(
                      fontSize: w * 0.065,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF333333),
                      fontFamily: 'WeChatSans',
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              // 可用特权（点击可修改）
              Positioned(
                left: w * 0.70,
                top: topH * 0.76,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final v = await showZfbEditDialog(context,
                        title: '可用特权',
                        initial: s.blackZhimaPrivilege,
                        hint: '请输入可用特权');
                    if (v != null && v.trim().isNotEmpty) {
                      s.setBlackFinance(zhimaPrivilege: v.trim());
                    }
                  },
                  child: Text(
                    s.blackZhimaPrivilege,
                    style: TextStyle(
                      fontSize: w * 0.065,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF333333),
                      fontFamily: 'WeChatSans',
                      height: 1.0,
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

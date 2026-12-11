import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/ios_preview_flag.dart';
import '../../../data/wx_profile_store.dart';
import '../../../res/dark_assets.dart';
import '../../../res/dark_colors.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../wx_moments_list_page.dart';
import '../wx_personal_info_page.dart';
import '../wx_service_page.dart';

class WxMinePage extends StatelessWidget {
  const WxMinePage({super.key});

  /// iOS（含预览）：名字/列表标题更小更浅（对标原IPA）；安卓保持原APK样式
  static final bool _isIos = Platform.isIOS || kIosPreview;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Container(
        color: dcPageBg,
        child: Column(
          children: [
            ListenableBuilder(
              listenable: WxProfileStore.instance,
              builder: (context, _) => _header(context),
            ),
            CellGroup(
              topGap: 8,
              children: [
                CellRow(
                  icon: RImg.icWxMinePay,
                  iconLeft: 14,
                  title: '服务',
                  titleSize: _isIos ? 14 : 15,
                  titleColor: _isIos
                      ? dc(0xFF333333)
                      : dc(0xFF000000),
                  onTap: () => Navigator.of(context).push(
                    AppPageRoute(
                        builder: (_) => const WxServicePage()),
                  ),
                  showDivider: false,
                ),
              ],
            ),
            CellGroup(
              children: [
                CellRow(
                    icon: RImg.icWxMineCollect,
                    title: '收藏',
                    titleSize: _isIos ? 14 : 15,
                    titleColor: _isIos
                        ? dc(0xFF333333)
                        : dc(0xFF000000),
                    onTap: () => _todo(context, '收藏')),
                CellRow(
                    icon: RImg.icWxMinePhotos,
                    title: '朋友圈',
                    titleSize: _isIos ? 14 : 15,
                    titleColor: _isIos
                        ? dc(0xFF333333)
                        : dc(0xFF000000),
                    onTap: () => Navigator.of(context).push(
                      AppPageRoute(
                          builder: (_) => const WxMomentsListPage()),
                    )),
                CellRow(
                    icon: RImg.icWxMineWorks,
                    title: '作品',
                    titleSize: _isIos ? 14 : 15,
                    titleColor: _isIos
                        ? dc(0xFF333333)
                        : dc(0xFF000000),
                    onTap: () => _todo(context, '作品')),
                CellRow(
                    icon: RImg.icWxMineCards2,
                    title: '小店与卡包',
                    titleSize: _isIos ? 14 : 15,
                    titleColor: _isIos
                        ? dc(0xFF333333)
                        : dc(0xFF000000),
                    onTap: () => _todo(context, '小店与卡包')),
                CellRow(
                    icon: RImg.icWxMineFace,
                    title: '表情',
                    titleSize: _isIos ? 14 : 15,
                    titleColor: _isIos
                        ? dc(0xFF333333)
                        : dc(0xFF000000),
                    showDivider: false,
                    onTap: () => _todo(context, '表情')),
              ],
            ),
            CellGroup(
              children: [
                CellRow(
                    icon: RImg.icWxMineSettings,
                    title: '设置',
                    titleSize: _isIos ? 14 : 15,
                    titleColor: _isIos
                        ? dc(0xFF333333)
                        : dc(0xFF000000),
                    showDivider: false,
                    onTap: () => _todo(context, '设置')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final p = WxProfileStore.instance;
    return Container(
      color: dcCard,
      child: Column(
        children: [
          StatusBarSpacer(color: dcCard),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).push(
              AppPageRoute(builder: (_) => const WxPersonalInfoPage()),
            ),
            child: Container(
              color: dcCard,
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 15),
              margin: const EdgeInsets.only(top: 58),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      avatarImage(p.avatar,
                          width: 55, height: 55, fit: BoxFit.cover),
                      const SizedBox(width: 15),
                      Expanded(
                        child: SizedBox(
                          height: 55,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w500,
                                            color: dc(0xFF333333),
                                            fontFamily: 'SourceHanSans')),
                                  ),
                                  const SizedBox(width: 10),
                                  Image.asset(RImg.iconWechatQrCode,
                                      width: 16, height: 16, fit: BoxFit.contain),
                                ],
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text('微信号：${p.wxId}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: dc(0xFF868686),
                                            fontFamily: 'SourceHanSans')),
                                  ),
                                  Image.asset(RImg.iconArrawRight,
                                      width: 6, height: 12, fit: BoxFit.contain),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const SizedBox(width: 68),
                      Image.asset(RImg.iconMineStateBtn,
                          width: 53, height: 22, fit: BoxFit.contain),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Image.asset(da(RImg.iconWechatMineMoreBtn),
                            width: 21, height: 21, fit: BoxFit.contain),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _todo(BuildContext context, String t) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟页面）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

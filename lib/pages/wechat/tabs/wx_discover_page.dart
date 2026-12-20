import 'dart:io';
import '../../../data/ios_preview_flag.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/wx_chat_store.dart';
import '../../../res/colors.dart';
import '../../../res/dark_assets.dart';
import '../../../res/dark_colors.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../wx_moments_page.dart';

class WxDiscoverPage extends StatelessWidget {
  const WxDiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Container(
        color: dcPageBg,
        child: Column(
          children: [
            Container(
              color: dc(0xFFEFEFEF),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEFEFEF)),
                  SizedBox(
                    // 原IPA标题行36pt，安卓43dp
                    height: (Platform.isIOS || kIosPreview) ? 32 : 43,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('发现',
                              style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w500,
                                  color: dc(0xFF333333),
                                  fontFamily: 'WeChatSans',
                                  fontFamilyFallback: ['SourceHanSans'])),
                        ),
                        // 原IPA发现页：去除搜索和加号图标，仅保留标题
                        if (!(Platform.isIOS || kIosPreview))
                          Positioned(
                            right: 13,
                            top: 0,
                            bottom: 0,
                            child: Row(
                              children: [
                                Container(
                                  width: 27,
                                  height: 27,
                                  padding: const EdgeInsets.all(5),
                                  margin: const EdgeInsets.only(right: 10),
                                  child: Image.asset(da(RImg.iconSearch),
                                      fit: BoxFit.contain),
                                ),
                                Container(
                                  width: 27,
                                  height: 27,
                                  padding: const EdgeInsets.all(5),
                                  child: Image.asset(RImg.iconAdd,
                                      fit: BoxFit.contain),
                                ),
                              ],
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
                padding: EdgeInsets.zero,
                children: [
                  _group(context, [
                    _D(RImg.icWxFriendCircle, '朋友圈',
                        onTap: () => _goMoments(context)),
                  ]),
                  _group(context, [
                    _D(RImg.iconVideo, '视频号', showArrow: false),
                    _D(RImg.iconFindLiveBg, '直播'),
                  ]),
                  _group(context, [
                    _D(RImg.icWxScan, '扫一扫'),
                    _D(RImg.icWxFindShake, '听一听'),
                  ]),
                  _group(context, [
                    _D(RImg.icWxFindLook, '看一看'),
                    _D(RImg.icWxFindSearch, '搜一搜'),
                  ]),
                  _group(context, [
                    _D(RImg.icWxFindNear, '附近的人'),
                  ]),
                  _group(context, [
                    _D(RImg.iconEshop, '购物'),
                    _D(RImg.icWxFindGames, '游戏'),
                  ]),
                  _group(context, [
                    _D(RImg.icWxFindProgram, '小程序'),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(BuildContext context, List<_D> items) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        color: dcCard,
        child: Column(
          children: [
            for (var i = 0; i < items.length; i++)
              _DiscoverRow(
                data: items[i],
                showDivider: i < items.length - 1,
              ),
          ],
        ),
      ),
    );
  }

  void _goMoments(BuildContext context) {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const WxMomentsPage()));
  }
}

class _D {
  final String icon;
  final String label;
  final VoidCallback? onTap;
  final bool showArrow;
  _D(this.icon, this.label, {this.onTap, this.showArrow = true});
}

class _DiscoverRow extends StatelessWidget {
  final _D data;
  final bool showDivider;
  const _DiscoverRow({required this.data, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: data.onTap ??
          () {
            HapticFeedback.selectionClick();
            showAppToast(context, data.label);
          },
      child: SizedBox(
        height: 50,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                const SizedBox(width: 15),
                if (data.label == '听一听')
                  const Icon(Icons.music_note,
                      size: 20, color: Color(0xFFFA5151))
                else
                  Image.asset(data.icon,
                      width: 18, height: 18, fit: BoxFit.contain),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(data.label,
                      style: TextStyle(
                          fontSize: 15,
                          color: dc(0xFF000000),
                          fontFamily: 'WeChatSans',
                          fontFamilyFallback: ['SourceHanSans'])),
                ),
                // 朋友圈行红点（no1.c.k，仅 no1.c.i=true 时显示）
                if (data.label == '朋友圈')
                  ListenableBuilder(
                    listenable: WxChatStore.instance,
                    builder: (context, _) {
                      if (!WxChatStore.instance.momentsRedOn) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                            color: C.wxRed, shape: BoxShape.circle),
                      );
                    },
                  ),
                if (data.showArrow)
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Image.asset(RImg.iconArrawRight,
                        width: 6, height: 12, fit: BoxFit.contain),
                  )
                else
                  const SizedBox(width: 14),
              ],
            ),
            if (showDivider)
              Positioned(
                left: 50,
                right: 0,
                bottom: 0,
                child: SizedBox(
                    height: 0.5, child: ColoredBox(color: dc(0xFFD5D5D5))),
              ),
          ],
        ),
      ),
    );
  }
}

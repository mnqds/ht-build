import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../home/my_wallet_page.dart';
import '../home/video_watermark_page.dart';
import '../wechat/wx_moments_page.dart';

/// 星图外层「工具」Tab。
/// 参考 APK 未采集到该页完整截图，暂沿用首页「常用功能」卡片形态，
/// 待补采后按原页像素级重排。
class OuterToolsTab extends StatelessWidget {
  const OuterToolsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StatusBarSpacer(color: Color(0xFFF5F5F5)),
          const SizedBox(height: 50),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _card(RImg.saiFuncWallet, '装逼零钱', '自定义钱包余额',
                      () => _open(context, const MyWalletPage())),
                  _card(RImg.saiFuncLikes, '朋友圈集赞', '制作点赞效果',
                      () => _open(context, const WxMomentsPage())),
                  _card(RImg.saiFuncVideo, '视频去水印', '解析链接并保存',
                      () => _open(context, const VideoWatermarkPage())),
                  _card(RImg.saiFuncCall, '模拟来电', '自定义来电界面',
                      () => showAppToast(context, '模拟来电（待实现）')),
                  _card(RImg.saiFuncBattery, '模拟没电关机', '',
                      () => showAppToast(context, '模拟没电关机（待实现）')),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 54,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.only(left: 8, right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Image.asset(icon, width: 28, height: 28, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF171717),
                          fontFamily: 'SourceHanSans')),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2.5),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 11.3,
                            color: Color(0xFF9E9E9E),
                            fontFamily: 'SourceHanSans')),
                  ],
                ],
              ),
            ),
            Image.asset(RImg.saiPfChevron,
                width: 7, height: 13, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }
}

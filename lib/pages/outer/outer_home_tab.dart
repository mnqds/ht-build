import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../alipay/zfb_ant_credit_pay_page.dart';
import '../alipay/zfb_balance_page.dart';
import '../alipay/zfb_main_page.dart';
import '../alipay/zfb_xiao_he_bao_page.dart';
import '../alipay/zfb_xiao_zhi_page.dart';
import '../home/my_wallet_page.dart';
import '../home/video_watermark_page.dart';
import '../wechat/wx_add_friend_page.dart';
import '../wechat/wx_moments_page.dart';
import '../wechat/wx_xiao_wei_page.dart';

/// 星图外层「首页」Tab：游客行 + 星图 banner + 场景入口 + 快捷入口 + 常用功能
class OuterHomeTab extends StatefulWidget {
  final VoidCallback onOpenTools;

  const OuterHomeTab({super.key, required this.onOpenTools});

  @override
  State<OuterHomeTab> createState() => _OuterHomeTabState();
}

class _OuterHomeTabState extends State<OuterHomeTab> {
  bool _wechat = true;

  static const _green = Color(0xFF12B86B);
  static const _greenBorder = Color(0xFFD3E9DD);
  static const _greenBg = Color(0xFFEAF8F0);
  static const _blue = Color(0xFF1777FD);
  static const _blueBorder = Color(0xFFD4E1F3);
  static const _blueBg = Color(0xFFEDF4FF);
  static const _bg = Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StatusBarSpacer(color: _bg),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 5.3),
                  _header(),
                  const SizedBox(height: 5.3),
                  _banner(),
                  const SizedBox(height: 8.3),
                  _sectionTitle('场景入口'),
                  const SizedBox(height: 7.3),
                  _sceneCards(),
                  const SizedBox(height: 8.3),
                  _quickEntries(),
                  const SizedBox(height: 14.3),
                  _toolsTitleRow(),
                  const SizedBox(height: 7.3),
                  _toolsGrid(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 顶部游客 ----------------
  Widget _header() {
    return SizedBox(
      height: 23.3,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Image.asset(RImg.saiGuestAvatar,
              width: 24, height: 24, fit: BoxFit.contain),
          const SizedBox(width: 8),
          const Text('游客',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF171717),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  // ---------------- banner ----------------
  Widget _banner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(RImg.saiBannerXingtu,
            height: 147.7, width: double.infinity, fit: BoxFit.cover),
      ),
    );
  }

  // ---------------- 标题 ----------------
  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 9.3),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text,
            style: const TextStyle(
                fontSize: 17,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: Color(0xFF171717),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _toolsTitleRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 9.3, right: 9.3),
      child: Row(
        children: [
          const Text('常用功能',
              style: TextStyle(
                  fontSize: 17,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF171717),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onOpenTools,
            child: Row(
              children: [
                const Text('全部工具',
                    style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF1677FF),
                        fontFamily: 'SourceHanSans')),
                const SizedBox(width: 4),
                Image.asset(RImg.saiPfChevron,
                    width: 6, height: 11, fit: BoxFit.contain),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 场景卡 ----------------
  Widget _sceneCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9.3),
      child: Row(
        children: [
          Expanded(
            child: _sceneCard(
              selected: _wechat,
              color: _green,
              border: _wechat ? _green : _greenBorder,
              bg: _greenBg,
              icon: RImg.saiSceneWechat,
              title: '小微工具',
              subtitle: '聊天 · 钱包 · 朋友圈',
              onTap: () => setState(() => _wechat = true),
            ),
          ),
          const SizedBox(width: 7.3),
          Expanded(
            child: _sceneCard(
              selected: !_wechat,
              color: _blue,
              border: !_wechat ? const Color(0xFF287CFF) : _blueBorder,
              bg: _blueBg,
              icon: RImg.saiSceneAlipay,
              title: '小支工具',
              subtitle: '余额 · 资产 · 消息',
              onTap: () => setState(() => _wechat = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sceneCard({
    required bool selected,
    required Color color,
    required Color border,
    required Color bg,
    required String icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 77,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 10,
              top: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(icon, width: 28, height: 28),
              ),
            ),
            Positioned(
              left: 10,
              top: 44,
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF171717),
                      fontFamily: 'SourceHanSans')),
            ),
            Positioned(
              left: 10,
              top: 62.5,
              child: Text(subtitle,
                  style: const TextStyle(
                      fontSize: 10.7,
                      color: Color(0xFF7F7F7F),
                      fontFamily: 'SourceHanSans')),
            ),
            Positioned(
              right: 12,
              top: 48,
              child: Icon(Icons.expand_more,
                  size: 15, color: const Color(0xFF2B2B2B)),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 快捷入口 ----------------
  Widget _quickEntries() {
    final items = _wechat
        ? const [
            ['小微主页', RImg.saiQwHome],
            ['装逼零钱', RImg.saiQwWallet],
            ['朋友圈集赞', RImg.saiQwLikes],
            ['新的朋友', RImg.saiQwNewFriends],
            ['小微账号', RImg.saiQwAccounts],
          ]
        : const [
            ['小支主页', RImg.saiQaHome],
            ['装逼余额', RImg.saiQaBalance],
            ['花呗扮穷', RImg.saiQaHuabei],
            ['小荷包', RImg.saiQaBag],
            ['小支账号', RImg.saiQaAccounts],
          ];
    final color = _wechat ? _green : _blue;
    return Container(
      height: 59,
      margin: const EdgeInsets.symmetric(horizontal: 9.3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _onQuickTap(items[i][0]),
                child: Column(
                  children: [
                    const SizedBox(height: 9.3),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: items[i][1].endsWith('.svg')
                          ? SvgPicture.asset(items[i][1],
                              fit: BoxFit.contain)
                          : Image.asset(items[i][1], fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 4),
                    Text(items[i][0],
                        style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF3A3A3A),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- 常用功能 ----------------
  Widget _toolsGrid() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: _toolCard(
                          RImg.saiFuncWallet, '装逼零钱', '自定义钱包余额',
                          () => _open(const MyWalletPage()))),
                  const SizedBox(width: 11.7),
                  Expanded(
                      child: _toolCard(
                          RImg.saiFuncLikes, '朋友圈集赞', '制作点赞效果',
                          () => _open(const WxMomentsPage()))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                      child: _toolCard(
                          RImg.saiFuncVideo, '视频去水印', '解析链接并保存',
                          () => _open(const VideoWatermarkPage()))),
                  const SizedBox(width: 11.7),
                  Expanded(
                      child: _toolCard(
                          RImg.saiFuncCall, '模拟来电', '自定义来电界面',
                          () => showAppToast(context, '模拟来电（待实现）'))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9.3),
          child: _wideToolCard(RImg.saiFuncBattery, '模拟没电关机',
              () => showAppToast(context, '模拟没电关机（待实现）')),
        ),
      ],
    );
  }

  Widget _toolCard(
      String icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 46.7,
        padding: const EdgeInsets.only(left: 5.7, right: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Image.asset(icon, width: 24.7, height: 24.7, fit: BoxFit.contain),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF171717),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 2.5),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11.3,
                          height: 1.1,
                          color: Color(0xFF9E9E9E),
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Image.asset(RImg.saiPfChevron,
                width: 7, height: 13, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  Widget _wideToolCard(String icon, String title, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.only(left: 6.7, right: 9.3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Image.asset(icon, width: 28, height: 28, fit: BoxFit.contain),
            const SizedBox(width: 8.3),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF171717),
                      fontFamily: 'SourceHanSans')),
            ),
            Image.asset(RImg.saiPfChevron,
                width: 7, height: 13, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  // ---------------- 交互 ----------------
  void _onQuickTap(String label) {
    switch (label) {
      case '小微主页':
        _open(const WxXiaoWeiPage());
        break;
      case '装逼零钱':
        _open(const MyWalletPage());
        break;
      case '朋友圈集赞':
        _open(const WxMomentsPage());
        break;
      case '新的朋友':
        _open(const WxAddFriendPage());
        break;
      case '小微账号':
        _open(const WxXiaoWeiPage());
        break;
      case '小支主页':
        _open(const ZfbXiaoZhiPage());
        break;
      case '装逼余额':
        _open(const ZfbBalancePage());
        break;
      case '花呗扮穷':
        _open(const ZfbAntCreditPayPage());
        break;
      case '小荷包':
        _open(const ZfbXiaoHeBaoPage());
        break;
      case '小支账号':
        _open(const ZfbMainPage());
        break;
    }
  }

  void _open(Widget page) {
    Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }
}

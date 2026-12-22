import 'package:flutter/material.dart';

import '../../res/app_transitions.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../alipay/zfb_ant_credit_pay_page.dart';
import '../alipay/zfb_balance_page.dart';
import '../alipay/zfb_main_page.dart';
import '../alipay/zfb_xiao_he_bao_page.dart';
import '../alipay/zfb_xiao_zhi_page.dart';
import '../home/daily_template_page.dart';
import '../home/home_setting_page.dart';
import '../home/material_page.dart' as hm;
import '../home/my_wallet_page.dart';
import '../home/video_watermark_page.dart';
import '../wechat/wx_add_friend_page.dart';
import '../wechat/wx_moments_page.dart';
import '../wechat/wx_main_page.dart';
import '../wechat/wx_xiao_wei_page.dart';
import 'outer_ui.dart';
import '../../res/secure_assets.dart';

/// 外层「首页」Tab：品牌渐变头图 + 双场景卡 + 常用功能 + 内容素材。
class OuterHomeTab extends StatefulWidget {
  final VoidCallback onOpenTools;

  const OuterHomeTab({super.key, required this.onOpenTools});

  @override
  State<OuterHomeTab> createState() => _OuterHomeTabState();
}

class _OuterHomeTabState extends State<OuterHomeTab> {
  bool _wechat = true;

  List<List<String>> get _quickItems => _wechat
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

  static const _quickGrads = [
    kOuterGradGreen,
    kOuterGradBlue,
    kOuterGradOrange,
    kOuterGradViolet,
    kOuterGradCyan,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final k = constraints.maxWidth / 390.0;
        return Container(
          color: kOuterBg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, k),
              Expanded(
                child: Transform.translate(
                  offset: Offset(0, -18 * k),
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16 * k, 0, 16 * k, 10 * k),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _sceneCard(context, k),
                        _sectionHead(k, '常用功能',
                            action: '全部工具', onAction: widget.onOpenTools),
                        _toolsGrid(context, k),
                        _wideBatteryCard(context, k),
                        _sectionHead(k, '内容与素材'),
                        _featRow(context, k),
                      ],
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

  // ---------------- 渐变头图 ----------------
  Widget _header(BuildContext context, double k) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28 * k)),
      child: Container(
        decoration: const BoxDecoration(gradient: kOuterBrandGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: OuterHeaderDecor(
                k: k,
                mark: '幻',
                markSize: 150,
                markRight: 16,
                markBottom: -46,
                ringSize: 210,
                ringRight: -70,
                ringTop: 34,
              ),
            ),
            Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top),
                _navBar(context, k),
                SizedBox(height: 10 * k),
                _hero(context, k),
                SizedBox(height: 30 * k),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _navBar(BuildContext context, double k) {
    return SizedBox(
      height: 44 * k,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16 * k),
        child: Row(
          children: [
            Container(
              width: 30 * k,
              height: 30 * k,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(9 * k),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.34), width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                '幻',
                style: TextStyle(
                  fontSize: 17 * k,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            SizedBox(width: 9 * k),
            Text(
              '幻图',
              style: TextStyle(
                fontSize: 19 * k,
                height: 1.0,
                fontWeight: FontWeight.w800,
                letterSpacing: 1 * k,
                color: Colors.white,
                fontFamily: 'SourceHanSans',
              ),
            ),
            const Spacer(),
            outerHeaderIconButton(
              k: k,
              icon: Icons.search,
              onTap: widget.onOpenTools,
            ),
            SizedBox(width: 9 * k),
            outerHeaderIconButton(
              k: k,
              icon: Icons.wb_sunny_outlined,
              onTap: () => _open(const HomeSettingPage()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context, double k) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16 * k),
      height: 114 * k,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18 * k),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x47050E34),
            blurRadius: 22 * k,
            offset: Offset(0, 10 * k),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30 * k,
            top: -60 * k,
            child: Container(
              width: 210 * k,
              height: 210 * k,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF4AD2FF).withValues(alpha: 0.38),
                    const Color(0xFF4AD2FF).withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.66],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(15 * k, 0, 14 * k, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36 * k,
                            height: 36 * k,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(11 * k),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF3E8BFF), Color(0xFF1A4DE0)],
                              ),
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.42),
                                  width: 1),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '幻',
                              style: TextStyle(
                                fontSize: 20 * k,
                                height: 1.0,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                fontFamily: 'SourceHanSans',
                              ),
                            ),
                          ),
                          SizedBox(width: 10 * k),
                          Text(
                            '幻图',
                            style: TextStyle(
                              fontSize: 27 * k,
                              height: 1.0,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 5 * k,
                              color: Colors.white,
                              fontFamily: 'SourceHanSans',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 9 * k),
                      Text(
                        '发现不一样的自己',
                        style: TextStyle(
                          fontSize: 10.5 * k,
                          height: 1.0,
                          letterSpacing: 2.4 * k,
                          color: Colors.white.withValues(alpha: 0.76),
                          fontFamily: 'SourceHanSans',
                        ),
                      ),
                      SizedBox(height: 10 * k),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 9 * k, vertical: 4 * k),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                              width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5 * k,
                              height: 5 * k,
                              decoration: const BoxDecoration(
                                  color: Color(0xFF4CE39A),
                                  shape: BoxShape.circle),
                            ),
                            SizedBox(width: 5 * k),
                            Text(
                              '双场景模拟 · 随时切换',
                              style: TextStyle(
                                fontSize: 9.5 * k,
                                height: 1.0,
                                color: Colors.white.withValues(alpha: 0.86),
                                fontFamily: 'SourceHanSans',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 6 * k),
                Row(
                  children: [
                    _heroMiniCard(k,
                        letter: '微', grad: kOuterGradGreen, title: '小微工具'),
                    SizedBox(width: 8 * k),
                    _heroMiniCard(k,
                        letter: '支', grad: kOuterGradBlue, title: '小支工具'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroMiniCard(double k,
      {required String letter,
      required OuterGrad grad,
      required String title}) {
    return Container(
      width: 64 * k,
      height: 80 * k,
      padding: EdgeInsets.symmetric(horizontal: 8 * k, vertical: 9 * k),
      decoration: BoxDecoration(
        color: const Color(0x85091440),
        borderRadius: BorderRadius.circular(13 * k),
        border: Border.all(color: Colors.white.withValues(alpha: 0.20), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OuterGradientTile(
            size: 21 * k,
            radius: 7 * k,
            grad: grad,
            child: Text(
              letter,
              style: TextStyle(
                fontSize: 11 * k,
                height: 1.0,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
          SizedBox(height: 8 * k),
          Text(
            title,
            maxLines: 1,
            style: TextStyle(
              fontSize: 9 * k,
              height: 1.0,
              color: Colors.white.withValues(alpha: 0.90),
              fontFamily: 'SourceHanSans',
            ),
          ),
          SizedBox(height: 6 * k),
          Container(
            height: 3 * k,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(2 * k),
            ),
          ),
          SizedBox(height: 4 * k),
          FractionallySizedBox(
            widthFactor: 0.56,
            child: Container(
              height: 3 * k,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(2 * k),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 场景切换 + 快捷入口 ----------------
  Widget _sceneCard(BuildContext context, double k) {
    return OuterPanel(
      k: k,
      radius: 18,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12 * k, 12 * k, 12 * k, 13 * k),
        child: Column(
          children: [
            Container(
              height: 40 * k,
              padding: EdgeInsets.all(3 * k),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FA),
                borderRadius: BorderRadius.circular(11 * k),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _sceneSeg(
                      k,
                      label: '小微工具',
                      icon: RImg.saiSceneWechat,
                      active: _wechat,
                      onTap: () => setState(() => _wechat = true),
                    ),
                  ),
                  Expanded(
                    child: _sceneSeg(
                      k,
                      label: '小支工具',
                      icon: RImg.saiSceneAlipay,
                      active: !_wechat,
                      onTap: () => setState(() => _wechat = false),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 13 * k),
            Row(
              children: [
                for (var i = 0; i < _quickItems.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _onQuickTap(_quickItems[i][0]),
                      child: Column(
                        children: [
                          OuterGradientTile(
                            size: 40 * k,
                            radius: 13 * k,
                            grad: _quickGrads[i],
                            child: outerAssetIcon(
                              _quickItems[i][1],
                              22 * k,
                              tint: Colors.white,
                              tintPng: true,
                            ),
                          ),
                          SizedBox(height: 7 * k),
                          Text(
                            _quickItems[i][0],
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 11.5 * k,
                              height: 1.1,
                              color: const Color(0xFF2C3242),
                              fontFamily: 'SourceHanSans',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sceneSeg(double k,
      {required String label,
      required String icon,
      required bool active,
      required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: active
            ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8 * k),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x2E1A5CFF),
                    blurRadius: 8 * k,
                    offset: Offset(0, 2 * k),
                  ),
                ],
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5 * k),
              child: SecureImage.asset(icon, width: 17 * k, height: 17 * k),
            ),
            SizedBox(width: 6 * k),
            Text(
              label,
              style: TextStyle(
                fontSize: 13 * k,
                height: 1.0,
                fontWeight: active ? FontWeight.w800 : FontWeight.w400,
                color: active ? kOuterBlue : const Color(0xFF7A8297),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 分组标题 ----------------
  Widget _sectionHead(double k, String title,
      {String? action, VoidCallback? onAction}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(2 * k, 15 * k, 2 * k, 9 * k),
      child: Row(
        children: [
          Container(
            width: 4 * k,
            height: 16 * k,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2 * k),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF5C97FF), Color(0xFF1A5CFF)],
              ),
            ),
          ),
          SizedBox(width: 8 * k),
          Text(
            title,
            style: TextStyle(
              fontSize: 16 * k,
              height: 1.1,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2 * k,
              color: const Color(0xFF141B2E),
              fontFamily: 'SourceHanSans',
            ),
          ),
          const Spacer(),
          if (action != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Container(
                height: 24 * k,
                padding: EdgeInsets.symmetric(horizontal: 9 * k),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action,
                      style: TextStyle(
                        fontSize: 11.5 * k,
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: kOuterBlue,
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                    SizedBox(width: 2 * k),
                    outerChevron(k: k * 0.8, color: kOuterBlue),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- 常用功能卡 ----------------
  Widget _toolsGrid(BuildContext context, double k) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _toolCard(k,
                  icon: Icons.account_balance_wallet_rounded,
                  grad: kOuterGradGreen,
                  title: '装逼零钱',
                  subtitle: '自定义钱包余额',
                  onTap: () => _open(const MyWalletPage())),
            ),
            SizedBox(width: 10 * k),
            Expanded(
              child: _toolCard(k,
                  icon: Icons.thumb_up_alt_rounded,
                  grad: kOuterGradTeal,
                  title: '朋友圈集赞',
                  subtitle: '制作点赞效果',
                  onTap: () => _open(const WxMomentsPage())),
            ),
          ],
        ),
        SizedBox(height: 10 * k),
        Row(
          children: [
            Expanded(
              child: _toolCard(k,
                  icon: Icons.video_library_rounded,
                  grad: kOuterGradViolet,
                  title: '视频去水印',
                  subtitle: '解析链接并保存',
                  onTap: () => _open(const VideoWatermarkPage())),
            ),
            SizedBox(width: 10 * k),
            Expanded(
              child: _toolCard(k,
                  icon: Icons.phone_in_talk_rounded,
                  grad: kOuterGradBlue,
                  title: '模拟来电',
                  subtitle: '自定义来电界面',
                  onTap: () => showAppToast(context, '模拟来电即将上线')),
            ),
          ],
        ),
      ],
    );
  }

  Widget _toolCard(double k,
      {required IconData icon,
      required OuterGrad grad,
      required String title,
      required String subtitle,
      required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 66 * k,
        padding: EdgeInsets.symmetric(horizontal: 11 * k),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15 * k),
          border: Border.all(color: kOuterLine, width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0F172B63),
              blurRadius: 14 * k,
              offset: Offset(0, 4 * k),
            ),
          ],
        ),
        child: Row(
          children: [
            OuterGradientTile(
              size: 38 * k,
              radius: 12 * k,
              grad: grad,
              child: Icon(icon, size: 20 * k, color: Colors.white),
            ),
            SizedBox(width: 10 * k),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5 * k,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: kOuterInk,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  SizedBox(height: 3 * k),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5 * k,
                      height: 1.1,
                      color: kOuterSub,
                      fontFamily: 'SourceHanSans',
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

  Widget _wideBatteryCard(BuildContext context, double k) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppToast(context, '模拟没电关机即将上线'),
      child: Container(
        margin: EdgeInsets.only(top: 10 * k),
        height: 58 * k,
        padding: EdgeInsets.symmetric(horizontal: 12 * k),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15 * k),
          border: Border.all(color: kOuterLine, width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0F172B63),
              blurRadius: 14 * k,
              offset: Offset(0, 4 * k),
            ),
          ],
        ),
        child: Row(
          children: [
            OuterGradientTile(
              size: 38 * k,
              radius: 12 * k,
              grad: kOuterGradOrange,
              child: Icon(Icons.battery_charging_full_rounded,
                  size: 20 * k, color: Colors.white),
            ),
            SizedBox(width: 10 * k),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '模拟没电关机',
                    style: TextStyle(
                      fontSize: 13.5 * k,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: kOuterInk,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  SizedBox(height: 2 * k),
                  Text(
                    '低电量弹窗',
                    style: TextStyle(
                      fontSize: 10.5 * k,
                      height: 1.1,
                      color: kOuterSub,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8 * k, vertical: 4 * k),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1E9),
                borderRadius: BorderRadius.circular(7 * k),
              ),
              child: Text(
                '即将上线',
                style: TextStyle(
                  fontSize: 10 * k,
                  height: 1.0,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFF6B2C),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            SizedBox(width: 8 * k),
            outerChevCircle(k, bg: const Color(0xFFF2F5FB), color: const Color(0xFF9AA3B5)),
          ],
        ),
      ),
    );
  }

  // ---------------- 内容与素材 ----------------
  Widget _featRow(BuildContext context, double k) {
    return Row(
      children: [
        Expanded(
          child: _featCard(
            k,
            tintA: const Color(0xFFEDF4FF),
            tintB: const Color(0xFFD7E6FF),
            grad: kOuterGradBlue,
            icon: Icons.article_rounded,
            title: '每日模板',
            sub: '热门文案 12 条',
            subColor: const Color(0xFF66718C),
            arrowColor: const Color(0xFF4B6FD0),
            mark: '文',
            onTap: () => _open(const DailyTemplatePage()),
          ),
        ),
        SizedBox(width: 10 * k),
        Expanded(
          child: _featCard(
            k,
            tintA: const Color(0xFFF3EEFF),
            tintB: const Color(0xFFE3D8FF),
            grad: kOuterGradViolet,
            icon: Icons.photo_library_rounded,
            title: '我的素材',
            sub: '已保存 0 个',
            subColor: const Color(0xFF7566A8),
            arrowColor: const Color(0xFF7766C9),
            mark: '素',
            onTap: () => _open(const hm.MaterialPage()),
          ),
        ),
      ],
    );
  }

  Widget _featCard(double k,
      {required Color tintA,
      required Color tintB,
      required OuterGrad grad,
      required IconData icon,
      required String title,
      required String sub,
      required Color subColor,
      required Color arrowColor,
      required String mark,
      required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 108 * k,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17 * k),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tintA, tintB],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0x12172B63),
              blurRadius: 16 * k,
              offset: Offset(0, 5 * k),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -6 * k,
              bottom: -22 * k,
              child: Text(
                mark,
                style: TextStyle(
                  fontSize: 76 * k,
                  height: 1.0,
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withValues(alpha: 0.46),
                  fontFamily: 'SourceHanSans',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12 * k),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OuterGradientTile(
                    size: 34 * k,
                    radius: 11 * k,
                    grad: grad,
                    child: Icon(icon, size: 18 * k, color: Colors.white),
                  ),
                  SizedBox(height: 9 * k),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5 * k,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: kOuterInk,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                  SizedBox(height: 4 * k),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 7 * k, vertical: 2 * k),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.62),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      sub,
                      style: TextStyle(
                        fontSize: 10 * k,
                        height: 1.1,
                        color: subColor,
                        fontFamily: 'SourceHanSans',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 10 * k,
              top: 10 * k,
              child: Container(
                width: 24 * k,
                height: 24 * k,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: outerChevron(k: k * 0.8, color: arrowColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 交互 ----------------
  void _onQuickTap(String label) {
    switch (label) {
      case '小微主页':
        _open(const WxMainPage());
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

import 'package:flutter/material.dart';

import '../../data/font_scale_store.dart';
import '../../license/auth_page.dart';
import '../../license/license_activator_page.dart';
import '../../license/license_repository.dart';
import '../../widgets/common/ui.dart';
import '../home/feedback_page.dart';
import '../home/home_setting_page.dart';
import '../home/material_page.dart' as hm;
import '../home/promotion_code_page.dart';
import '../home/vip_center_page.dart';
import 'outer_option_sheet.dart';
import 'outer_simple_pages.dart';
import 'outer_ui.dart';

/// 外层「我的」Tab：渐变资料头 + 统计卡 + 深色会员卡 + 分组列表。
class OuterMineTab extends StatefulWidget {
  const OuterMineTab({super.key});

  @override
  State<OuterMineTab> createState() => _OuterMineTabState();
}

class _OuterMineTabState extends State<OuterMineTab> {
  String get _fontLabel {
    final v = FontScaleStore.instance.value;
    if (v <= 0.95) return '偏小';
    if (v < 1.08) return '标准';
    if (v < 1.23) return '偏大';
    return '特大';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([licenseRepo, FontScaleStore.instance]),
      builder: (_, __) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final k = constraints.maxWidth / 390.0;
            final logged = licenseRepo.username != null;
            final name = licenseRepo.username ?? '游客';
            final idText = 'ID ${logged ? licenseRepo.deviceIdShort : '100001'}';
            final activated = !licenseRepo.watermarkOn;
            return Container(
              color: kOuterBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context, k, name, idText, logged),
                  Expanded(
                    child: Transform.translate(
                      offset: Offset(0, -20 * k),
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding:
                            EdgeInsets.fromLTRB(16 * k, 0, 16 * k, 4 * k),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _statsCard(k, activated ? '已开通' : '未开通'),
                            _memberCard(context, k, activated),
                            SizedBox(height: 11 * k),
                            OuterPanel(
                              k: k,
                              child: Column(
                                children: [
                                  _cell(context, k,
                                      grad: kOuterGradBlue,
                                      icon: Icons.view_in_ar_rounded,
                                      title: '会员中心',
                                      onTap: () =>
                                          _open(context, const VipCenterPage())),
                                  _cell(context, k,
                                      grad: kOuterGradCyan,
                                      icon: Icons.key_rounded,
                                      title: '激活码开通',
                                      divider: true,
                                      onTap: () => _open(context,
                                          const LicenseActivatorPage())),
                                  _cell(context, k,
                                      grad: kOuterGradGreen,
                                      icon: Icons.support_agent_rounded,
                                      title: '客服联系方式',
                                      divider: true,
                                      onTap: () => _open(
                                          context, const PromotionCodePage())),
                                ],
                              ),
                            ),
                            SizedBox(height: 11 * k),
                            OuterPanel(
                              k: k,
                              child: Column(
                                children: [
                                  _cell(context, k,
                                      grad: kOuterGradViolet,
                                      icon: Icons.image_rounded,
                                      title: '我的素材',
                                      rightText: '0 个',
                                      onTap: () =>
                                          _open(context, const hm.MaterialPage())),
                                  _cell(context, k,
                                      grad: kOuterGradTeal,
                                      icon: Icons.settings_backup_restore_rounded,
                                      title: '备份与恢复',
                                      divider: true,
                                      onTap: () =>
                                          _open(context, const OuterBackupPage())),
                                  _cell(context, k,
                                      grad: kOuterGradOrange,
                                      icon: Icons.format_size_rounded,
                                      title: '字体大小',
                                      rightText: _fontLabel,
                                      divider: true,
                                      onTap: () => _pickFontSize(context)),
                                ],
                              ),
                            ),
                            SizedBox(height: 11 * k),
                            OuterPanel(
                              k: k,
                              child: Column(
                                children: [
                                  _cell(context, k,
                                      grad: kOuterGradIndigo,
                                      icon: Icons.tune_rounded,
                                      title: '更多设置',
                                      onTap: () => _open(
                                          context, const HomeSettingPage())),
                                  _cell(context, k,
                                      grad: kOuterGradAmber,
                                      icon: Icons.chat_bubble_rounded,
                                      title: '意见反馈',
                                      divider: true,
                                      onTap: () =>
                                          _open(context, const FeedbackPage())),
                                  _cell(context, k,
                                      grad: kOuterGradBlue,
                                      icon: Icons.info_rounded,
                                      title: '关于幻图',
                                      rightText: 'v1.0.0',
                                      divider: true,
                                      onTap: () =>
                                          _open(context, const OuterAboutPage())),
                                ],
                              ),
                            ),
                            SizedBox(height: 8 * k),
                            Center(
                              child: Text(
                                '幻图模拟器 v1.0.0',
                                style: TextStyle(
                                  fontSize: 10.5 * k,
                                  height: 1.1,
                                  color: const Color(0xFFA3ABBB),
                                  letterSpacing: 0.3 * k,
                                  fontFamily: 'SourceHanSans',
                                ),
                              ),
                            ),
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
      },
    );
  }

  // ---------------- 渐变资料头 ----------------
  Widget _header(BuildContext context, double k, String name, String idText,
      bool logged) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30 * k)),
      child: Container(
        decoration: const BoxDecoration(gradient: kOuterBrandGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: OuterHeaderDecor(
                k: k,
                mark: '我',
                markSize: 140,
                markRight: 14,
                markBottom: -44,
                ringSize: 200,
                ringRight: -62,
                ringTop: 16,
              ),
            ),
            Column(
              children: [
                SizedBox(height: MediaQuery.of(context).padding.top),
                SizedBox(
                  height: 38 * k,
                  child: Padding(
                    padding: EdgeInsets.only(right: 16 * k),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        outerHeaderIconButton(
                          k: k,
                          icon: Icons.settings_outlined,
                          onTap: () => _open(context, const HomeSettingPage()),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _open(
                      context,
                      logged
                          ? const HomeSettingPage()
                          : const AuthPage(initialMode: AuthMode.login)),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16 * k, 4 * k, 16 * k, 4 * k),
                    child: Row(
                      children: [
                        Container(
                          width: 62 * k,
                          height: 62 * k,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFB9D4FF), Color(0xFF6D9BFF)],
                            ),
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.62),
                                width: 2 * k),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x57040E38),
                                blurRadius: 18 * k,
                                offset: Offset(0, 8 * k),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Icon(Icons.person,
                              size: 38 * k, color: Colors.white),
                        ),
                        SizedBox(width: 12 * k),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 21 * k,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3 * k,
                                  color: Colors.white,
                                  fontFamily: 'SourceHanSans',
                                ),
                              ),
                              SizedBox(height: 6 * k),
                              Row(
                                children: [
                                  Text(
                                    idText,
                                    style: TextStyle(
                                      fontSize: 11 * k,
                                      height: 1.0,
                                      color: Colors.white.withValues(alpha: 0.80),
                                      fontFamily: 'SourceHanSans',
                                    ),
                                  ),
                                  SizedBox(width: 7 * k),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 7 * k, vertical: 2 * k),
                                    decoration: BoxDecoration(
                                      color: (logged
                                              ? const Color(0xFF4CE39A)
                                              : const Color(0xFFFF963C))
                                          .withValues(alpha: 0.24),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: (logged
                                                ? const Color(0xFF7FF2BE)
                                                : const Color(0xFFFFB46E))
                                            .withValues(alpha: 0.34),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      logged ? '已登录' : '未登录',
                                      style: TextStyle(
                                        fontSize: 9.5 * k,
                                        height: 1.0,
                                        color: logged
                                            ? const Color(0xFFC9FFE4)
                                            : const Color(0xFFFFE3C2),
                                        fontFamily: 'SourceHanSans',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8 * k),
                        if (!logged)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _open(context,
                                const AuthPage(initialMode: AuthMode.login)),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12 * k, vertical: 7 * k),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.45),
                                    width: 1),
                              ),
                              child: Text('登录 / 注册',
                                  style: TextStyle(
                                    fontSize: 11.5 * k,
                                    height: 1.0,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSans',
                                  )),
                            ),
                          )
                        else
                          Icon(Icons.chevron_right,
                              size: 22 * k,
                              color: Colors.white.withValues(alpha: 0.72)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30 * k),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- 统计卡 ----------------
  Widget _statsCard(double k, String memberStatus) {
    return Container(
      height: 64 * k,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17 * k),
        border: Border.all(color: Colors.white, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1F112C6E),
            blurRadius: 22 * k,
            offset: Offset(0, 8 * k),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _stat(k, '¥0.00', '钱包余额', const Color(0xFF1A5CFF)),
          ),
          _statDivider(k),
          Expanded(
            child: _stat(k, memberStatus, '会员状态', const Color(0xFFFF7A45)),
          ),
          _statDivider(k),
          Expanded(
            child: _stat(k, '1 天', '使用天数', const Color(0xFF0FA968)),
          ),
        ],
      ),
    );
  }

  Widget _statDivider(double k) => Container(
        width: 1,
        height: 26 * k,
        color: const Color(0xFFEDF0F7),
      );

  Widget _stat(double k, String value, String label, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15 * k,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: color,
            fontFamily: 'SourceHanSans',
          ),
        ),
        SizedBox(height: 4 * k),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5 * k,
            height: 1.1,
            color: kOuterSub,
            fontFamily: 'SourceHanSans',
          ),
        ),
      ],
    );
  }

  // ---------------- 会员卡 ----------------
  Widget _memberCard(BuildContext context, double k, bool activated) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _open(context, const LicenseActivatorPage()),
      child: Container(
        margin: EdgeInsets.only(top: 12 * k),
        height: 82 * k,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18 * k),
          boxShadow: [
            BoxShadow(
              color: const Color(0x4D0C1E60),
              blurRadius: 24 * k,
              offset: Offset(0, 10 * k),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18 * k),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.85, -0.5),
                end: Alignment(0.85, 0.5),
                colors: [
                  Color(0xFF081130),
                  Color(0xFF122566),
                  Color(0xFF1C46D6),
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -24 * k,
                  top: -54 * k,
                  child: Container(
                    width: 170 * k,
                    height: 170 * k,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF4CD2FF).withValues(alpha: 0.48),
                          const Color(0xFF4CD2FF).withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.66],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 44 * k,
                  bottom: -30 * k,
                  child: Text(
                    '幻',
                    style: TextStyle(
                      fontSize: 96 * k,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                      color: Colors.white.withValues(alpha: 0.06),
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14 * k),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '幻图会员',
                                  style: TextStyle(
                                    fontSize: 17 * k,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5 * k,
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSans',
                                  ),
                                ),
                                SizedBox(width: 6 * k),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6 * k, vertical: 2 * k),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5 * k),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF6BE9FF),
                                        Color(0xFF4E8BFF),
                                      ],
                                    ),
                                  ),
                                  child: Text(
                                    'PRO',
                                    style: TextStyle(
                                      fontSize: 8 * k,
                                      height: 1.0,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5 * k,
                                      color: const Color(0xFF06133A),
                                      fontFamily: 'SourceHanSans',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 5 * k),
                            Text(
                              activated
                                  ? '已解锁全部场景与高级工具'
                                  : '解锁全部场景与高级工具',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5 * k,
                                height: 1.1,
                                color: Colors.white.withValues(alpha: 0.72),
                                fontFamily: 'SourceHanSans',
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10 * k),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            _open(context, const LicenseActivatorPage()),
                        child: Container(
                          height: 30 * k,
                          padding: EdgeInsets.symmetric(horizontal: 12 * k),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10 * k),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFFFFFFF), Color(0xFFEAF1FF)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x47040E38),
                                blurRadius: 10 * k,
                                offset: Offset(0, 4 * k),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                activated ? '已激活' : '去激活',
                                style: TextStyle(
                                  fontSize: 11.5 * k,
                                  height: 1.0,
                                  fontWeight: FontWeight.w800,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- 分组列表 ----------------
  Widget _cell(BuildContext context, double k,
      {required OuterGrad grad,
      required IconData icon,
      required String title,
      String? rightText,
      bool divider = false,
      required VoidCallback onTap}) {
    return OuterCell(
      k: k,
      icon: outerCellIcon(k: k, grad: grad, icon: icon),
      title: title,
      rightText: rightText,
      showDivider: divider,
      onTap: onTap,
    );
  }

  Future<void> _pickFontSize(BuildContext context) async {
    final picked = await showOuterOptionSheet(
      context,
      header: '字体大小',
      options: const [
        OuterOption('偏小', '偏小'),
        OuterOption('标准', '标准'),
        OuterOption('偏大', '偏大'),
        OuterOption('特大', '特大'),
      ],
    );
    if (picked == null || !mounted) return;
    FontScaleStore.instance.setScale(
      switch (picked) {
        '偏小' => 0.9,
        '标准' => 1.0,
        '偏大' => 1.15,
        _ => 1.3,
      },
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }
}

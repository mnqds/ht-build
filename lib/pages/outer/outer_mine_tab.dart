import 'package:flutter/material.dart';
import '../../license/license_activator_page.dart';
import '../../license/license_repository.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../home/home_setting_page.dart';

/// 星图外层「我的」Tab（游客模式）
class OuterMineTab extends StatelessWidget {
  const OuterMineTab({super.key});

  static const _ink = Color(0xFF171717);
  static const _sub = Color(0xFF8A8A8A);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: licenseRepo,
      builder: (_, __) => Container(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StatusBarSpacer(color: Colors.white),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _gearRow(context),
                    _profileRow(),
                    _statsRow(),
                    const SizedBox(height: 9.3),
                    _activationRow(context),
                    const SizedBox(height: 7.3),
                    _vipCard(context),
                    const SizedBox(height: 4.3),
                    _menu(context),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gearRow(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context)
                .push(AppPageRoute(builder: (_) => const HomeSettingPage())),
            child: Padding(
              padding: const EdgeInsets.only(right: 16, top: 7),
              child: Image.asset(RImg.saiPfSettings,
                  width: 17, height: 17, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 16),
      child: SizedBox(
        height: 60.7,
        child: Row(
          children: [
            ClipOval(
              child: Image.asset(RImg.saiGuestAvatar,
                  width: 48, height: 48, fit: BoxFit.cover),
            ),
            const SizedBox(width: 7),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(licenseRepo.username ?? '游客',
                    style: const TextStyle(
                        fontSize: 16.5,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 4),
                const Text('游客模式 · 数据仅保存在本机',
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.1,
                        color: _sub,
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statsRow() {
    return SizedBox(
      height: 35,
      child: Row(
        children: [
          Expanded(child: _stat('0.00', '元', '累计收入')),
          Expanded(child: _stat('0', '人', '邀请人数')),
          Expanded(child: _stat('0', '天', '连续签到')),
        ],
      ),
    );
  }

  Widget _stat(String value, String unit, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 20,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                    fontFamily: 'SourceHanSans')),
            Text(unit,
                style: const TextStyle(
                    fontSize: 10.5,
                    height: 1.4,
                    color: _ink,
                    fontFamily: 'SourceHanSans')),
          ],
        ),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                height: 1.1,
                color: _sub,
                fontFamily: 'SourceHanSans')),
      ],
    );
  }

  Widget _activationRow(BuildContext context) {
    return Container(
      height: 30.7,
      margin: const EdgeInsets.symmetric(horizontal: 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: const Color(0xFFB9BDC9), width: 0.8),
      ),
      padding: const EdgeInsets.only(left: 10, right: 3),
      child: Row(
        children: [
          const Text('已有激活码？点此开通',
              style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF3A3A3A),
                  fontFamily: 'SourceHanSans')),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openActivator(context),
            child: Container(
              width: 44,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF3A3C4F),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text('激活',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vipCard(BuildContext context) {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(left: 12.7, right: 8.7),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2C3F),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('VIP · 星图会员',
                  style: TextStyle(
                      fontSize: 15,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFamily: 'SourceHanSans')),
              const SizedBox(height: 3.5),
              Row(
                children: [
                  const Text('当前允许体验，可使用激活码开通',
                      style: TextStyle(
                          fontSize: 10.7,
                          height: 1.1,
                          color: Color(0xFFC9CBD6),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 3),
                  Image.asset(RImg.saiPfVipHelp,
                      width: 11, height: 11, fit: BoxFit.contain),
                ],
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _openActivator(context),
            child: Container(
              height: 22.7,
              padding: const EdgeInsets.only(left: 11, right: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF7E7C3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Text('立即开通',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3D3320),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(width: 2),
                  Image.asset(RImg.saiPfVipArrow,
                      width: 7, height: 11, fit: BoxFit.contain),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final items = <List<Object?>>[
      ['购买会员', RImg.saiPfCustomer, '购买会员（待实现）'],
      ['备份恢复', RImg.saiPfBackup, '备份恢复（待实现）'],
      ['字体大小', RImg.saiPfFont, null],
      ['求新功能', RImg.saiPfFeature, '求新功能（待实现）'],
      ['分享好友', RImg.saiPfShare, '分享好友（待实现）'],
      ['更多设置', RImg.saiPfMore, null],
    ];
    return Column(
      children: [
        for (final item in items)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final action = item[2] as String?;
              if (action == null) {
                Navigator.of(context).push(
                    AppPageRoute(builder: (_) => const HomeSettingPage()));
              } else {
                showAppToast(context, action);
              }
            },
            child: SizedBox(
              height: 33,
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  Image.asset(item[1] as String,
                      width: 17, height: 17, fit: BoxFit.contain),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(item[0] as String,
                        style: const TextStyle(
                            fontSize: 14.5,
                            color: _ink,
                            fontFamily: 'SourceHanSans')),
                  ),
                  Image.asset(RImg.saiPfChevron,
                      width: 6, height: 11, fit: BoxFit.contain),
                  const SizedBox(width: 18),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _openActivator(BuildContext context) {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const LicenseActivatorPage()));
  }
}

import 'package:flutter/material.dart';
import '../data/app_settings_store.dart';
import '../license/announcement.dart';
import '../license/invite_gate_page.dart';
import '../license/license_repository.dart';
import '../pages/alipay/zfb_scale.dart';
import '../pages/alipay/zfb_xiao_zhi_page.dart';
import '../pages/wechat/wx_main_page.dart';
import '../widgets/common/ui.dart';
import 'outer/outer_bottom_nav.dart';
import 'outer/outer_home_tab.dart';
import 'outer/outer_mine_tab.dart';
import 'outer/outer_tools_tab.dart';

/// 星图外层主壳：首页 / 工具 / 我的 三个 Tab。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  bool _autoOpened = false;
  bool _inviteDialogShowing = false;

  @override
  void initState() {
    super.initState();
    licenseRepo.refreshAnnouncement();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncInviteGate();
      _autoOpenFirstPage();
    });
  }

  /// 邀请码门禁：以不可关闭弹窗覆盖当前页，验证通过/后台关闭门禁后自动收起
  void _syncInviteGate() {
    if (!mounted) return;
    if (!licenseRepo.inviteGateOn) {
      _autoOpenFirstPage();
      return;
    }
    if (_inviteDialogShowing) return;
    _inviteDialogShowing = true;
    showInviteGateDialog(context).whenComplete(() {
      _inviteDialogShowing = false;
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _syncInviteGate());
      }
    });
  }

  /// APP第一页面：按 APP设置 中保存的第一页面自动进入对应场景
  void _autoOpenFirstPage() {
    if (_autoOpened || !mounted) return;
    if (licenseRepo.inviteGateOn) return; // 邀请码未通过前不自动进入
    _autoOpened = true;
    final first = AppSettingsStore.instance.firstPage;
    if (first == '小微工具') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const WxMainPage()));
    } else if (first == '小支工具') {
      Navigator.of(context)
          .push(AppPageRoute(builder: (_) => const ZfbXiaoZhiPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: licenseRepo,
      builder: (context, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _syncInviteGate();
          if (!licenseRepo.inviteGateOn) maybeShowAnnouncement(context);
        });
        return PageAnnotated(
          darkIcons: false,
          navBarColor: Colors.white,
          child: Scaffold(
            backgroundColor: Colors.white,
            body: ZfbScale(
              designWidth: 402,
              child: Column(
                children: [
                  Expanded(
                    child: IndexedStack(
                      index: _tab,
                      children: [
                        OuterHomeTab(
                          onOpenTools: () => setState(() => _tab = 1),
                        ),
                        const OuterToolsTab(),
                        const OuterMineTab(),
                      ],
                    ),
                  ),
                  OuterBottomNav(
                    index: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

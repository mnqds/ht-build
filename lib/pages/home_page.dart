import 'package:flutter/material.dart';
import '../license/announcement.dart';
import '../license/license_repository.dart';
import '../pages/alipay/zfb_scale.dart';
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

  @override
  void initState() {
    super.initState();
    licenseRepo.refreshAnnouncement();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: licenseRepo,
      builder: (context, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) maybeShowAnnouncement(context);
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

import 'package:flutter/material.dart' hide MaterialPage;
import '../data/ios_preview_flag.dart';
import '../license/announcement.dart';
import '../license/license_repository.dart';
import '../res/r_img.dart';
import '../widgets/common/ui.dart';
import 'alipay/zfb_bill_list_page.dart';
import 'alipay/zfb_xiao_zhi_page.dart';
import 'home/daily_template_page.dart';
import 'home/material_page.dart';
import 'home/replace_head_home_page.dart';
import 'home/sudoku_page.dart';
import 'home/video_watermark_page.dart';
import 'mine_page.dart';
import 'wechat/wx_xiao_wei_page.dart';

/// 原 App「作图」主页（工具 / 个人中心），对应 home_fm_home.xml。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // 启动后拉一次公告（心跳已在 main 里触发过，但单独拉一次更及时）
    licenseRepo.refreshAnnouncement();
  }

  @override
  Widget build(BuildContext context) {
    // 监听 licenseRepo：公告拉取回来后即时弹窗（解决 initState 时
    // refreshAnnouncement 尚未完成导致 announcement 为 null 不弹的问题）
    return ListenableBuilder(
      listenable: licenseRepo,
      builder: (context, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) maybeShowAnnouncement(context);
        });
        return Scaffold(
          backgroundColor: const Color(0xFFF6F6F8),
          body: _toolsPage(context),
          bottomNavigationBar: _bottomBar(),
        );
      },
    );
  }

  // ---------------- 工具页 ----------------
  Widget _toolsPage(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            StatusBarSpacer(color: const Color(0xFFF6F6F8)),
            _titleBar('工具'),
            Expanded(child: _toolsGrid()),
          ],
        ),
      ],
    );
  }

  Widget _titleBar(String title) {
    return SizedBox(
      height: 50,
      child: Center(
        child: Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _toolsGrid() {
    return Stack(
      children: [
        // 第一行：小微 / 小支
        _vCard(10, 10, 165, 146, RImg.iconXiaoweiBg, RImg.iconXiaowei,
            '小微', () => _open(const WxXiaoWeiPage())),
        _vCard(185, 10, 165, 146, RImg.iconAliBg, RImg.iconAli, '小支',
            () => _open(const ZfbXiaoZhiPage())),
        // 第二行：视频去水印 / 替换头像（记账卡在原包中 visibility=gone，
        // 其 margin 归零后替换头像延伸到屏幕右缘）
        _vCard(10, 166, 170, 200, RImg.iconGoWatermarkBg, RImg.iconGoWatermark,
            '视频去水印', () => _open(const VideoWatermarkPage())),
        _vCard(190, 166, 170, 100, RImg.iconReplaceHeadBg, RImg.iconReplaceHead,
            '替换头像', () => _open(const ReplaceHeadHomePage())),
        // 发圈素材（横向，替换头像下方）
        _hCard(190, 276, 160, 90, RImg.iconMaterialBg, RImg.iconMaterial,
            '发圈素材', () => _open(const MaterialPage())),
        // 第三行：九宫格切图 / 每日文案 / 快速模版
        _vCard(10, 376, 106.67, 90, RImg.iconSudokuBg, RImg.iconSudoku,
            '九宫格切图', () => _open(const SudokuPage())),
        _vCard(126.67, 376, 106.67, 90, RImg.iconSimulatorBg, RImg.iconSimulator,
            '每日文案', () => _open(const DailyTemplatePage())),
        _vCard(243.33, 376, 106.67, 90, RImg.iconCustomerServiceBg,
            RImg.iconTemplateTool, '快速模版', () => _todo('快速模版')),
      ],
    );
  }

  Widget _vCard(double left, double top, double w, double h, String bg,
      String icon, String label, VoidCallback onTap) {
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(bg, fit: BoxFit.fill),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(icon,
                      width: w > 110 ? 40 : 30,
                      height: w > 110 ? 40 : 30,
                      fit: BoxFit.contain),
                  const SizedBox(height: 5),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hCard(double left, double top, double w, double h, String bg,
      String icon, String label, VoidCallback onTap) {
    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(bg, fit: BoxFit.fill),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(icon, width: 40, height: 40, fit: BoxFit.contain),
                  const SizedBox(width: 5),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- 底栏 ----------------
  Widget _bottomBar() {
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 55,
          child: Row(
            children: [
              _tabItem(RImg.iconMainToolsSelected, '工具',
                  active: true, onTap: () {}),
              _tabItem(RImg.iconMainMineUnselect, '个人中心',
                  active: false, onTap: () => _open(const MinePage())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabItem(String icon, String label,
      {required bool active, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1.7),
                child: Image.asset(icon,
                    width: 21, height: 21, fit: BoxFit.contain),
              ),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: active
                        ? const Color(0xFF00BEFF)
                        : const Color(0xFFC9C9C9),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 2.0),
          ],
        ),
      ),
    );
  }

  void _open(Widget page) {
    Navigator.of(context).push(AppPageRoute(builder: (_) => page));
  }

  void _todo(String t) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（待实现）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

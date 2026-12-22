import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../res/platform_branch.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'tabs/zfb_black_home_page.dart';
import 'tabs/zfb_black_licai_page.dart';
import 'tabs/zfb_black_messages_page.dart';
import 'tabs/zfb_black_mine_page.dart';
import 'tabs/zfb_mine_page.dart';
import '../../res/secure_assets.dart';

class ZfbMainPage extends StatefulWidget {
  const ZfbMainPage({super.key, this.initialIndex = 0});

  /// 原 ZhiMainActivity itemPos：进入后定位到的 tab
  final int initialIndex;

  @override
  State<ZfbMainPage> createState() => _ZfbMainPageState();
}

class _ZfbMainPageState extends State<ZfbMainPage> {
  late int _index;
  late final PageController _page;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _page = PageController(initialPage: widget.initialIndex);
    // iOS 底栏消息角标依赖未读会话；若持久化无数据则先写入默认会话
    final msgStore = ZfbBlackMsgStore.instance;
    if (!msgStore.seeded) msgStore.seedIfNeeded();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  bool _tapAnimating = false;

  void _switchTab(int i) {
    setState(() => _index = i);
    // 对标原版 ViewPager setCurrentItem：tab 点击平滑滑动切换页面，
    // 滑动途中的 onPageChanged 忽略（图标点击即变，不随滑动扫过中间页）
    _tapAnimating = true;
    _page
        .animateToPage(i,
            duration: const Duration(milliseconds: 300),
            curve: Curves.fastOutSlowIn)
        .then((_) => _tapAnimating = false);
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: false,
      child: Scaffold(
        body: Stack(
          children: [
            ListenableBuilder(
              listenable: ZfbThemeStore.instance,
              builder: (context, _) {
                final black = ZfbThemeStore.instance.isBlack;
                return PageView(
                  controller: _page,
                  physics: const ClampingScrollPhysics(),
                  onPageChanged: (i) {
                    if (_tapAnimating) return;
                    setState(() => _index = i);
                  },
                  children: [
                    if (black)
                      const ZfbBlackHomePage()
                    else
                      const _ZfbHomeTab(),
                    if (black)
                      const ZfbBlackLicaiPage()
                    else
                      const _ZfbLicaiPage(),
                    const _ZfbVideoTab(),
                    if (black)
                      const ZfbBlackMessagesPage()
                    else
                      const ZfbBlackMessagesPage(black: false),
                    if (black)
                      const ZfbBlackMinePage()
                    else
                      const ZfbMinePage(),
                  ],
                );
              },
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar()),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar() {
    const labels = ['首页', '理财', '视频', '消息', '我的'];
    const uncheck = [
      RImg.iconAlipayAppbarUncheck0,
      RImg.iconAlipayAppbarUncheck1,
      RImg.iconAlipayAppbarUncheck2,
      RImg.iconAlipayAppbarUncheck3,
      RImg.iconAlipayAppbarUncheck4,
    ];
    const checked = [
      RImg.iconAlipayAppbarCheckedBig,
      RImg.iconAlipayAppbarChecked1,
      RImg.iconAlipayAppbarChecked2,
      RImg.iconAlipayAppbarChecked3,
      RImg.iconAlipayAppbarChecked4,
    ];
    final isBlack = ZfbThemeStore.instance.isBlack;
    if (isBlack) return _latestBlackBottomBar();
    final unc = uncheck;
    final chk = checked;
    final ios = isIOS;

    // iOS：白色tab区56dp；下方手势条区与tab栏同色（C.zfbTabBg），消除色差
    if (ios) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            color: C.zfbTabBg,
            height: 56,
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _switchTab(i),
                      child: _tabItem(i, unc[i], chk[i], labels[i]),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            height: MediaQuery.of(context).padding.bottom,
            color: C.zfbTabBg,
          ),
        ],
      );
    }

    return Container(
      color: C.zfbTabBg,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 59,
          child: Row(
            children: [
              for (var i = 0; i < 5; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _switchTab(i),
                    child: _tabItem(
                      i,
                      unc[i],
                      chk[i],
                      labels[i],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _latestBlackBottomBar() {
    // 原版实测（1080x2344，1dp=3px）：白色底栏高 52.7dp、5 等分列，
    // 无 AI 头像/胶囊边框/消息角标；首页选中时仅显示 40.3dp 的支付宝圆标（无文字），
    // 其余 tab 选中时图标放大 1.15 倍且文字变金色。
    final k = MediaQuery.sizeOf(context).width / 360;
    const labels = ['首页', '理财', '视频', '消息', '我的'];
    const icons = [
      RImg.xingtuAliBlackTabHome,
      RImg.xingtuAliBlackTabFortune,
      RImg.xingtuAliBlackTabVideo,
      RImg.xingtuAliBlackTabMessage,
      RImg.xingtuAliBlackTabMe,
    ];
    // iOS：悬浮毛玻璃胶囊底栏（左右留 23dp、底边留 21dp、高 48.7dp、圆角 24.35dp）
    if (isIOS) {
      return _latestBlackBottomBarIos(k, labels, icons);
    }
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 52.67 * k,
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (i == 2) return;
                        _switchTab(i);
                      },
                      child: i == 0 && _index == 0
                          ? Stack(
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 5.85 * k,
                                  child: Center(
                                    child: SecureImage.asset(
                                      icons[0],
                                      width: 40.3 * k,
                                      height: 40.3 * k,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : _latestBlackTab(i, labels[i], icons[i], k),
                    ),
                  ),
              ],
            ),
          ),
          // iOS 异形屏底部横条安全区：白底延伸，内容不贴底
          if (safeBottom > 0) SizedBox(height: safeBottom),
        ],
      ),
    );
  }

  /// iOS 悬浮胶囊底栏：毛玻璃 + 悬浮圆角。
  /// 选中态（按原版录屏逐帧实测）：
  /// - 所有选中项背后都有一枚 60.3×42.1dp 的半透明灰胶囊阴影（黑 13%）；
  /// - 首页选中：40.3dp 支付宝圆标居中且不显示文字；
  /// - 其余 tab 选中：图标放大 1.24 倍（约 26dp 墨迹）+ 文字变金棕色，
  ///   未选中首页显示小号圆标 + 「首页」文字；
  /// - 消息 tab 右上角 15.6dp 红色未读角标。
  Widget _latestBlackBottomBarIos(
      double k, List<String> labels, List<String> icons) {
    const iconDp = [20.7, 21.0, 20.9, 21.0, 20.6];
    final radius = 24.35 * k;
    final unread = ZfbBlackMsgStore.instance.tabUnread;
    Widget selectedShadow() => Positioned(
          left: 0,
          right: 0,
          top: 3.3 * k,
          child: Center(
            child: Container(
              width: 60.3 * k,
              height: 42.1 * k,
              decoration: BoxDecoration(
                // 原版为藏青色柔光阴影（实测叠在白底上约 RGB 216,220,226）
                color: const Color(0x21002048),
                borderRadius: BorderRadius.circular(21.05 * k),
              ),
            ),
          ),
        );
    Widget tab(int i) {
      final selected = _index == i;
      if (i == 0 && selected) {
        return Stack(
          children: [
            selectedShadow(),
            Positioned(
              left: 0,
              right: 0,
              top: 4.2 * k,
              child: Center(
                child: SecureImage.asset(
                  icons[0],
                  width: 40.3 * k,
                  height: 40.3 * k,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        );
      }
      final size = iconDp[i] * k;
      final showBadge = i == 3 && unread > 0;
      return Stack(
        children: [
          if (selected) selectedShadow(),
          Positioned(
            left: 0,
            right: 0,
            top: 18.4 * k - size / 2,
            child: Center(
              child: Transform.scale(
                scale: selected ? 1.24 : 1.0,
                child: SecureImage.asset(icons[i],
                    width: size, height: size, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 29.6 * k,
            child: Text(
              labels[i],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10 * k,
                height: 1.0,
                color: selected
                    ? const Color(0xFF9C7B62)
                    : const Color(0xFF253350),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
          if (showBadge)
            Positioned(
              top: 4.7 * k,
              right: (unread > 9 ? 9.0 : 14.3) * k,
              child: Container(
                constraints: BoxConstraints(
                    minWidth: 16.0 * k, minHeight: 16.0 * k),
                padding: EdgeInsets.symmetric(horizontal: 3 * k),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF3B30),
                  borderRadius: BorderRadius.circular(8.0 * k),
                ),
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: TextStyle(
                    fontSize: 10 * k,
                    height: 1.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans',
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.only(
          left: 23 * k, right: 23 * k, bottom: 21 * k),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 18 * k,
              offset: Offset(0, 6 * k),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 22 * k, sigmaY: 22 * k),
            child: Container(
              height: 48.7 * k,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xD6FFFFFF), Color(0xBDFFFFFF)],
                ),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.65),
                    width: 0.8 * k),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < 5; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (i == 2) return;
                          _switchTab(i);
                        },
                        child: tab(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _latestBlackTab(int i, String label, String asset, double k) {
    // 每个图标资源自带透明留白不同，按原版实测墨迹尺寸换算各自绘制尺寸
    const iconDp = [20.9, 21.5, 20.4, 22.2, 25.4];
    final selected = _index == i;
    final size = iconDp[i] * k;
    return SizedBox(
      height: 52.67 * k,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 19.83 * k - size / 2,
            child: Center(
              child: Transform.scale(
                scale: selected ? 1.15 : 1.0,
                child: SecureImage.asset(asset,
                    width: size, height: size, fit: BoxFit.contain),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 33.8 * k,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10 * k,
                height: 1.0,
                color: selected
                    ? const Color(0xFFA88070)
                    : const Color(0xFF284060),
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(int i, String uncheck, String checked, String label) {
    final selected = _index == i;
    final ios = isIOS;
    if (i == 0 && selected) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: SecureImage.asset(RImg.iconAlipayAppbarCheckedBig,
              width: 35, height: 35, fit: BoxFit.contain),
        ),
      );
    }
    return Column(
      children: [
        const SizedBox(height: 10),
        SecureImage.asset(selected ? checked : uncheck,
            width: 23, height: 23, fit: BoxFit.contain),
        // iOS原IPA实测图标与文字间距约8dp（安卓对标原APK为3）
        SizedBox(height: ios ? 8 : 3),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: selected ? const Color(0xFF1678FF) : C.zfbTabText,
            fontFamily: 'SFProDisplay',
            fontFamilyFallback: const ['SourceHanSans'],
          ),
        ),
      ],
    );
  }
}

/// 视频 tab：对标 ZfbMain2(Black)Fragment + zfb_fm_zfb_main_2.xml。
/// 点击全屏图片区→相册选图→全屏 fitXY 展示；状态栏颜色取图片 (1,1) 像素。
class _ZfbVideoTab extends StatefulWidget {
  const _ZfbVideoTab();

  @override
  State<_ZfbVideoTab> createState() => _ZfbVideoTabState();
}

class _ZfbVideoTabState extends State<_ZfbVideoTab> {
  /// 状态栏底色（原 colorTopLeft），图片加载成功后取 (1,1) 像素
  int _barR = 0x16, _barG = 0x78, _barB = 0xFD;

  ZfbThemeStore get _store => ZfbThemeStore.instance;

  @override
  void initState() {
    super.initState();
    _sampleImage();
  }

  /// 空态状态栏色：黑金 #08173A，普通 #1678FD
  Color get _emptyBarColor =>
      _store.isBlack ? const Color(0xFF08173A) : const Color(0xFF1678FD);

  /// 原 isColorDark：亮度 > 0.82 返回 true（浅色）
  static bool _isDarkColor(int r, int g, int b) =>
      1.0 - ((r * 0.299 + g * 0.587 + b * 0.114) / 255.0) < 0.18;

  Future<void> _sampleImage() async {
    final path = _store.zfbVideoPath;
    if (path.isEmpty) return;
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null || img.width < 2 || img.height < 2) {
        throw StateError('bad image');
      }
      final off = (img.width + 1) * 4; // 像素 (1,1)
      if (!mounted) return;
      setState(() {
        _barR = data.getUint8(off);
        _barG = data.getUint8(off + 1);
        _barB = data.getUint8(off + 2);
      });
    } catch (_) {
      // Glide 加载失败回退 #1678FD
      if (!mounted) return;
      setState(() {
        _barR = 0x16;
        _barG = 0x78;
        _barB = 0xFD;
      });
    }
  }

  Future<void> _pick() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (x == null) return;
    _store.setZfbVideoPath(x.path);
    _sampleImage();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final path = _store.zfbVideoPath;
        final hasImage = path.isNotEmpty;
        final barColor = hasImage
            ? Color.fromARGB(255, _barR, _barG, _barB)
            : _emptyBarColor;
        final iconsDark =
            hasImage ? _isDarkColor(_barR, _barG, _barB) : false; // 蓝/深蓝底均为白色图标
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                iconsDark ? Brightness.dark : Brightness.light,
            statusBarBrightness: iconsDark ? Brightness.light : Brightness.dark,
          ),
          child: Container(
            color: const Color(0xFFF5F5F5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // img：全屏 fitXY（空路径时为空图，仍占满接收点击）
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pick,
                  child: hasImage
                      ? Image.file(File(path),
                          fit: BoxFit.fill,
                          width: double.infinity,
                          height: double.infinity)
                      : const SizedBox.expand(),
                ),
                // ll_add：状态栏以下区域居中
                if (!hasImage)
                  Column(
                    children: [
                      StatusBarSpacer(color: barColor),
                      const Expanded(
                        child: Center(child: _VideoPlaceholder()),
                      ),
                    ],
                  )
                else
                  Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: StatusBarSpacer(color: barColor)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(RImg.iconAlipayAddImage,
            width: 42.19, height: 42.19, fit: BoxFit.contain),
        const SizedBox(height: 20),
        const Text('上传自己口碑截图',
            style: TextStyle(
                fontSize: 12,
                color: Color(0xFF666666),
                fontFamily: 'SourceHanSans')),
      ],
    );
  }
}

/// 蓝色状态栏（首页/理财/视频 Tab 顶部均为蓝色）
class _ZfbBlueStatus extends StatelessWidget {
  const _ZfbBlueStatus();

  @override
  Widget build(BuildContext context) {
    return StatusBarSpacer(color: const Color(0xFF1678FD));
  }
}

/// 正常版首页 tab：对标 ZfbMain0Fragment + zfb_fm_zfb_main_0.xml。
/// 全屏 fitXY 用户截图（SP no1.d.c）；空态显示「上传自己首页截图」占位；
/// 状态栏固定 #1678FD（原 initData 无条件 setBackColor，无取色逻辑）。
class _ZfbHomeTab extends StatefulWidget {
  const _ZfbHomeTab();

  @override
  State<_ZfbHomeTab> createState() => _ZfbHomeTabState();
}

class _ZfbHomeTabState extends State<_ZfbHomeTab> {
  ZfbThemeStore get _store => ZfbThemeStore.instance;

  Future<void> _pick() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (x == null) return;
    _store.setZfbHomePath(x.path);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final path = _store.zfbHomePath;
        final hasImage = path.isNotEmpty;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
          child: Container(
            color: const Color(0xFFF5F5F5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // img：全屏 fitXY（空路径时透明，仍占满接收点击 → 相册选图）
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pick,
                  child: hasImage
                      ? Image.file(File(path),
                          fit: BoxFit.fill,
                          width: double.infinity,
                          height: double.infinity)
                      : const SizedBox.expand(),
                ),
                // ll_add：状态栏以下区域居中（有图时 GONE）
                if (!hasImage)
                  Column(
                    children: [
                      const _ZfbBlueStatus(),
                      Expanded(
                        child: Center(
                          child: _addPlaceholder('上传自己首页截图'),
                        ),
                      ),
                    ],
                  ),
                // status_bar 固定蓝色，盖在图上方
                const Positioned(
                    top: 0, left: 0, right: 0, child: _ZfbBlueStatus()),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ll_add 占位体：42.19dp 图标 + 20dp 间距 + 12sp #666 文案
Widget _addPlaceholder(String title) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SecureImage.asset(RImg.iconAlipayAddImage,
          width: 42.19, height: 42.19, fit: BoxFit.contain),
      const SizedBox(height: 20),
      Text(title,
          style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF666666),
              fontFamily: 'SourceHanSans')),
    ],
  );
}

/// 正常版理财 tab：对标 ZfbMain1Fragment + zfb_fm_zfb_main_1.xml（作图版）。
/// 上、中两张内置长图（zfb_finance_detail_top / middle）竖向拼接滚动展示；
/// 头图数值区为空白，总资产/昨日收益/家庭保障三项数值由代码叠加，点击可编辑；
/// 状态栏取头图 (1,1) 像素色，失败回退 #1678FD。
class _ZfbLicaiPage extends StatefulWidget {
  const _ZfbLicaiPage();

  @override
  State<_ZfbLicaiPage> createState() => _ZfbLicaiPageState();
}

class _ZfbLicaiPageState extends State<_ZfbLicaiPage> {
  /// 头图 / 中图原始像素尺寸
  static const double _topW = 3792, _topH = 3531;
  static const double _midW = 3792, _midH = 8061;

  /// 状态栏底色（原 onResourceReady 取 bitmap(1,1)，失败回退 #1678FD）
  Color _barColor = const Color(0xFF1678FD);

  ZfbThemeStore get _s => ZfbThemeStore.instance;

  @override
  void initState() {
    super.initState();
    _sampleImage();
  }

  Future<void> _sampleImage() async {
    try {
      final bytes = await SecureAssets.loadBytes(RImg.zfbFinanceDetailTop);
      // 仅需 (1,1) 像素，小尺寸解码即可，避免整图解码占用内存
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null || img.width < 2 || img.height < 2) {
        throw StateError('bad image');
      }
      final off = (img.width + 1) * 4; // 像素 (1,1)
      if (!mounted) return;
      setState(() {
        _barColor = Color.fromARGB(255, data.getUint8(off),
            data.getUint8(off + 1), data.getUint8(off + 2));
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _barColor = const Color(0xFF1678FD));
    }
  }

  // ---- 编辑弹窗（对标 EditNameDialog：设置金额/设置收益/设置家庭保障份数）----
  Future<void> _editTotal() async {
    final r = await showZfbEditDialog(
      context,
      title: '设置金额',
      hint: '请输入金额',
      initial: fenComma(_s.blackMoneyTotal),
      appendColon: false,
      emptyToast: '文本不能为空',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      confirmValidator: (t) => parseFen(t) != null,
    );
    if (r == null) return;
    final f = parseFen(r);
    if (f != null) _s.setBlackLicai(moneyTotal: f);
  }

  Future<void> _editEarn() async {
    final r = await showZfbEditDialog(
      context,
      title: '设置收益',
      hint: '请输入收益',
      initial: fenTz0(_s.blackEarn),
      appendColon: false,
      emptyToast: '文本不能为空',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      confirmValidator: (t) => parseTz0(t) != null,
    );
    if (r == null) return;
    final f = parseTz0(r);
    if (f != null) _s.setBlackLicai(earn: f);
  }

  Future<void> _editFamily() async {
    final r = await showZfbEditDialog(
      context,
      title: '设置家庭保障份数',
      hint: '请输入家庭保障份数',
      initial: '${_s.blackFamilyNum}',
      appendColon: false,
      emptyToast: '文本不能为空',
      keyboardType: TextInputType.number,
      confirmValidator: (t) => int.tryParse(t) != null,
    );
    if (r == null) return;
    final n = int.tryParse(r);
    if (n != null) _s.setBlackLicai(familyNum: n);
  }

  /// 叠加数值文字：白色；字号随图宽等比缩放；「份」小一号用中文字体
  TextStyle _numStyle(double size, {bool small = false}) => TextStyle(
        fontSize: small ? size * 0.55 : size,
        height: 1.0,
        color: Colors.white,
        fontFamily: small ? 'SourceHanSans' : 'AlipayNumber',
      );

  // ---- 指数条三列（中图内代码叠加，白块盖原图红字，点击编辑数值+涨跌幅）----
  static const _idxNames = ['上证指数', '深证成指', '创业板指'];
  static const _idxRed = Color(0xFFF04B3E);

  String _idxVal(int i) =>
      [_s.blackIdxVal1, _s.blackIdxVal2, _s.blackIdxVal3][i];
  String _idxChg(int i) =>
      [_s.blackIdxChg1, _s.blackIdxChg2, _s.blackIdxChg3][i];

  Future<void> _editIdx(int i) async {
    final v = await showZfbEditDialog(
      context,
      title: '设置${_idxNames[i]}数值',
      hint: '请输入数值',
      initial: _idxVal(i),
      appendColon: false,
      emptyToast: '文本不能为空',
    );
    if (v == null || !mounted) return;
    final c = await showZfbEditDialog(
      context,
      title: '设置${_idxNames[i]}涨跌幅',
      hint: '如 +0.05%',
      initial: _idxChg(i),
      appendColon: false,
      emptyToast: '文本不能为空',
    );
    if (c == null) return;
    _s.setBlackLicai(
      idxVal1: i == 0 ? v : null,
      idxChg1: i == 0 ? c : null,
      idxVal2: i == 1 ? v : null,
      idxChg2: i == 1 ? c : null,
      idxVal3: i == 2 ? v : null,
      idxChg3: i == 2 ? c : null,
    );
  }

  /// 指数列覆盖层：白块盖住中图原数值，代码重绘可编辑
  Widget _idxOverlay(double w, double midH, int i, double left, double width) {
    // 字号对标中图原红字实测（数字高≈0.0269w ≈ 0.72em）
    final numSize = w * 0.037;
    return Positioned(
      left: w * left,
      top: midH * 0.4317,
      width: w * width,
      height: midH * 0.0199,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _editIdx(i),
        child: Container(
          color: Colors.white,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.only(left: w * 0.008),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(_idxVal(i),
                style: TextStyle(
                    fontSize: numSize,
                    height: 1.0,
                    color: _idxRed,
                    fontFamily: 'AlipayNumber')),
            SizedBox(width: w * 0.012),
            Text(_idxChg(i),
                style: TextStyle(
                    fontSize: numSize * 0.62,
                    height: 1.0,
                    color: _idxRed,
                    fontFamily: 'AlipayNumber')),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _s,
      builder: (context, _) {
        final iconsDark = 1.0 -
                ((_barColor.red * 0.299 +
                        _barColor.green * 0.587 +
                        _barColor.blue * 0.114) /
                    255.0) <
            0.18;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                iconsDark ? Brightness.dark : Brightness.light,
            statusBarBrightness: iconsDark ? Brightness.light : Brightness.dark,
          ),
          child: Container(
            color: const Color(0xFFF0F3F7),
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (ctx, cst) {
                    final w = cst.maxWidth;
                    final dpr = MediaQuery.of(context).devicePixelRatio;
                    final topH = w * _topH / _topW;
                    final midH = w * _midH / _midW;
                    final numSize = w * 0.078;
                    // 数值行中心（头图内比例，依据原图 3792×3531 像素测量）
                    final numTop = topH * 0.386 - numSize * 0.42;
                    final cacheW = (w * dpr).round();
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          // iOS：头图下移状态栏高（设计42dp≈47pt），避免原IPA头图顶部
                          // 搜索框被状态栏遮挡；色块与头图(1,1)同色无缝衔接
                          if (isIOS) Container(height: 42, color: _barColor),
                          Stack(
                            children: [
                              SecureImage.asset(RImg.zfbFinanceDetailTop,
                                  width: w,
                                  height: topH,
                                  fit: BoxFit.fill,
                                  cacheWidth: cacheW),
                              // 总资产数值
                              Positioned(
                                left: w * 0.037,
                                top: numTop,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _editTotal,
                                  child: Text(fenComma(_s.blackMoneyTotal),
                                      style: _numStyle(numSize)),
                                ),
                              ),
                              // 昨日收益数值
                              Positioned(
                                left: w * 0.559,
                                top: numTop,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _editEarn,
                                  child: Text('+${fenTz0(_s.blackEarn)}',
                                      style: _numStyle(numSize)),
                                ),
                              ),
                              // 家庭保障数值
                              Positioned(
                                left: w * 0.860,
                                top: numTop,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _editFamily,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text('${_s.blackFamilyNum}',
                                          style: _numStyle(numSize)),
                                      Text('份',
                                          style:
                                              _numStyle(numSize, small: true)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // 中图：底部指数条三列数值为代码叠加，点击可编辑
                          // （像素定位：红字行y3504-3612/8061，三列x见各列比例）
                          Stack(
                            children: [
                              SecureImage.asset(RImg.zfbFinanceDetailMiddle,
                                  width: w,
                                  height: midH,
                                  fit: BoxFit.fill,
                                  cacheWidth: cacheW),
                              _idxOverlay(w, midH, 0, 0.0885, 0.24),
                              _idxOverlay(w, midH, 1, 0.3918, 0.24),
                              _idxOverlay(w, midH, 2, 0.6908, 0.26),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                // status_bar：固定底色，盖在头图上方
                Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: StatusBarSpacer(color: _barColor)),
              ],
            ),
          ),
        );
      },
    );
  }
}

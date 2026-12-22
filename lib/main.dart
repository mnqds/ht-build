import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/app_persist.dart';
import 'data/app_settings_store.dart';
import 'data/font_scale_store.dart';
import 'data/ios_preview_flag.dart';
import 'data/wx_dark_store.dart';
import 'data/zfb_theme_store.dart';
import 'license/auth_page.dart';
import 'license/invite_gate_page.dart';
import 'license/license_repository.dart';
import 'license/watermark_overlay.dart';
import 'pages/home_page.dart';
import 'pages/alipay/tabs/zfb_black_home_page.dart';
import 'pages/alipay/zfb_chuxing_page.dart';
import 'pages/wechat/wx_create_dialogs.dart';
import 'res/motion.dart';
import 'res/skin.dart';
import 'widgets/common/app_scale.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // iOS 预览模式（Windows 本地预览专用）：整个 App 按 iOS 平台样式渲染
  if (kIosPreview) debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  // 预加载晒一晒 APK 的昵称/真实姓名/地址文本资源
  preloadTextAssets();
  // 授权系统初始化（取设备ID + 加载本地缓存 + 心跳调度）
  await licenseRepo.init();
  // 加载本地持久化数据（profile / 小荷包 / 微信聊天）
  await AppPersist.instance.loadAll();
  // 加载 App 内字体缩放设置（聊天「+」面板 → 字体大小）
  await FontScaleStore.instance.load();
  // 加载 APP 设置（第一页面 / 应用图标 / 禁止修改模式等）
  await AppSettingsStore.instance.load();
  // 首次启动随机初始化「我」的头像/昵称/微信号（已设置过则不覆盖）
  await ensureRandomWxProfile();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  ZfbThemeStore.instance.setBlack(true);
  runApp(const SocialSimulatorApp());
}

class SocialSimulatorApp extends StatelessWidget {
  const SocialSimulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 深色模式：监听 WxDarkStore，切换即全树重建
    //（对标 22.apk setDefaultNightMode 触发 Activity 重建换 values-night 资源）
    return AnimatedBuilder(
      animation: WxDarkStore.instance,
      builder: (context, _) {
        final dark = WxDarkStore.instance.isDark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
            statusBarBrightness:
                dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor:
                dark ? const Color(0xFF101112) : Colors.white,
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
          ),
          child: MaterialApp(
      navigatorKey: appNavigatorKey,
      title: '幻图',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        // ColoredBox 兜底：Transform.scale 未覆盖的区域（如键盘两侧）不显示黑色
        Widget w = ColoredBox(
          color: dark ? const Color(0xFF101112) : const Color(0xFFEDEDED),
          child: AppScale(child: child!),
        );
        // 预览模式按机型注入 iPhone 安全区（刘海屏 47 / 灵动岛 59、
        // 16 Pro 等 402pt 宽机型 62；底部横条 34），使顶部布局与真机一致
        if (kIosPreview) {
          final mq = MediaQuery.of(context);
          final logicalW = mq.size.width;
          final safeTop = logicalW >= 402
              ? 62.0
              : (logicalW >= 393 ? 59.0 : 47.0);
          final inset = EdgeInsets.only(top: safeTop, bottom: 34.0);
          w = MediaQuery(
            data: mq.copyWith(
              padding: inset,
              viewPadding: mq.viewPadding.copyWith(
                top: safeTop,
                bottom: 34.0,
              ),
            ),
            child: w,
          );
        }
        // 全局水印层（授权后隐藏）—— IgnorePointer 不挡操作
        return Stack(children: [w, const WatermarkOverlay()]);
      },
      theme: ThemeData(
        useMaterial3: false,
        primaryColor: const Color(0xFF07C160),
        scaffoldBackgroundColor: Colors.white,
        splashColor: Colors.transparent,
        highlightColor: const Color(0x14000000),
        fontFamily: 'SourceHanSans',
        // 底部菜单统一形态（对标 iOS：12 圆角 + 顶部指示条 + 白底）
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.white,
          showDragHandle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(Skin.sheetRadius)),
          ),
        ),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: const _WxSlideTransitionsBuilder(),
            // iOS 用原生 Cupertino 转场：自带边缘右滑返回手势
            //（自定义 _WxSlideTransitionsBuilder 不含 CupertinoBackGestureDetector，
            //  导致 iOS 全App右滑返回失效）
            TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      // 启动门禁：仅邀请码拦截（账号注册/登录在个人中心入口，不强制）
      home: ListenableBuilder(
        listenable: licenseRepo,
        builder: (_, __) {
          return const HomePage();
        },
      ),
          ),
        );
      },
    );
  }
}

/// 原 APK 页面切换（styles.xml Animation）：
/// 进入 on_activity_open 200ms 新页 100%→0、旧页 0→-100% 同时滑动；
/// 返回 on_activity_close 200ms 反向。4 个 XML 均无 interpolator → 线性。
class _WxSlideTransitionsBuilder extends PageTransitionsBuilder {
  const _WxSlideTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const curve = M.easePage;
    return SlideTransition(
      // 被新页覆盖时，当前页 0 → -100% 向左滑出
      position: Tween<Offset>(begin: Offset.zero, end: const Offset(-1, 0))
          .animate(CurvedAnimation(parent: secondaryAnimation, curve: curve)),
      child: SlideTransition(
        // 当前页进入时 100% → 0 从右滑入
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: curve)),
        child: child,
      ),
    );
  }
}

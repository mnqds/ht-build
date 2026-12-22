import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/app_settings_store.dart';
import '../../data/font_scale_store.dart';
import '../../license/auth_page.dart';
import '../../license/license_repository.dart';
import '../../res/app_transitions.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../alipay/zfb_scale.dart';
import '../outer/outer_option_sheet.dart';
import '../outer/outer_settings_dialogs.dart';
import '../outer/outer_simple_pages.dart';
import '../../res/secure_assets.dart';

/// APP设置页（对标原版 570_more_settings）。
/// 页面坐标按 360dp 设计宽（外层 AppScale 已统一到 360，这里不能再设 402，
/// 否则会二次缩小导致整页偏小）。
class HomeSettingPage extends StatefulWidget {
  const HomeSettingPage({super.key});

  @override
  State<HomeSettingPage> createState() => _HomeSettingPageState();
}

class _HomeSettingPageState extends State<HomeSettingPage> {
  static const _bg = Color(0xFFF5F5F5);
  static const _ink = Color(0xFF171717);
  static const _value = Color(0xFF9A9A9A);
  static const _blue = Color(0xFF176CFC);
  static const MethodChannel _iconChannel = MethodChannel('app_icon');

  static const List<String> _iconLabels = [
    '幻图（默认）',
    '微信',
    '支付宝',
    '支付宝（蓝色）',
  ];
  static const List<String> _iconIosNames = [
    '',
    'AppIcon_wechat',
    'AppIcon_alipay_black',
    'AppIcon_alipay_blue',
  ];

  String _iconAsset(int index) {
    switch (index) {
      case 1:
        return RImg.appIconWechat;
      case 2:
        return RImg.appIconAlipayBlack;
      case 3:
        return RImg.appIconAlipayBlue;
      default:
        return 'assets/img/huantu_logo.png';
    }
  }

  String _fontLabel(double v) {
    if (v <= 0.95) return '偏小';
    if (v < 1.08) return '标准';
    if (v < 1.23) return '偏大';
    return '特大';
  }

  @override
  Widget build(BuildContext context) {
    final store = AppSettingsStore.instance;
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: _bg,
        body: ZfbScale(
          designWidth: 360,
          child: ListenableBuilder(
            listenable: Listenable.merge(
                [store, FontScaleStore.instance, licenseRepo]),
            builder: (context, _) {
              final fontLabel = _fontLabel(FontScaleStore.instance.value);
              final logged = licenseRepo.username != null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StatusBarSpacer(color: _bg),
                  _titleBar(context),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 6),
                          _group([
                            _row('更换邀请码', RImg.saiSetInvite,
                                onTap: () => showAppToast(
                                    context, '请先登录账号再更换邀请码')),
                            _row('APP第一页面', RImg.saiSetFirstPage,
                                value: store.firstPage,
                                onTap: _pickFirstPage),
                            _row('修改应用图标', RImg.saiSetAppIcon,
                                appIcon: _iconAsset(store.appIcon),
                                onTap: _pickAppIcon),
                            _row('图片选择方式', RImg.saiSetPicturePicker,
                                value: store.picker, onTap: _pickPicker),
                            _row('禁止修改模式', RImg.saiSetReadOnly,
                                value: store.forbidMode, onTap: _pickForbid),
                            _row('支付后扣款并记账', RImg.saiSetDeduct,
                                value: store.deduct, onTap: _pickDeduct),
                          ]),
                          const SizedBox(height: 9),
                          _group([
                            _row('字体大小', RImg.saiSetFontSize,
                                value: fontLabel, onTap: _pickFontSize),
                            _row('设置语言', RImg.saiSetLanguage,
                                value: store.language, onTap: _pickLanguage),
                            _row('设置主题', RImg.saiSetTheme,
                                value: store.theme, onTap: _pickTheme),
                            _row('修改状态栏', RImg.saiSetStatusBar,
                                value: store.statusBar, onTap: _pickStatusBar),
                            _row('应用锁密码', RImg.saiSetAppLock,
                                value: store.lock, onTap: _setLock),
                          ]),
                          const SizedBox(height: 9),
                          _group([
                            _row('备份恢复', RImg.saiSetBackup,
                                onTap: _openBackup),
                            _row('清空缓存', RImg.saiSetClearCache,
                                value: '0 B', onTap: _clearCache),
                            _row('关于APP', RImg.saiSetAbout,
                                value: '1.0.0', onTap: _openAbout),
                            _row('检查更新', RImg.saiSetUpdates,
                                onTap: _checkUpdate),
                          ]),
                          const SizedBox(height: 20),
                          _accountButton(context, logged),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text('APP设置',
              style: TextStyle(
                  fontSize: 17.5,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                  fontFamily: 'SourceHanSans')),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: SizedBox(
                width: 48,
                height: 44,
                child: Center(
                  child: Transform.rotate(
                    angle: 3.141592653589793,
                    child: SecureImage.asset(RImg.saiSetChevron,
                        width: 11,
                        height: 19,
                        fit: BoxFit.contain,
                        color: _ink),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(List<Widget> rows) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 11.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }

  Widget _row(String label, String icon,
      {String? value, String? appIcon, VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 15.5),
            SecureImage.asset(icon, width: 22, height: 22, fit: BoxFit.contain),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 16.5,
                      color: _ink,
                      fontFamily: 'SourceHanSans')),
            ),
            if (appIcon != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SecureImage.asset(appIcon, width: 24, height: 24),
              )
            else if (value != null)
              Text(value,
                  style: const TextStyle(
                      fontSize: 14.5,
                      color: _value,
                      fontFamily: 'SourceHanSans')),
            const SizedBox(width: 6),
            SecureImage.asset(RImg.saiSetChevron,
                width: 7, height: 12, fit: BoxFit.contain),
            const SizedBox(width: 13),
          ],
        ),
      ),
    );
  }

  Widget _accountButton(BuildContext context, bool logged) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _logoutNow,
      child: Container(
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 11.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
            logged ? '退出登录' : '登录 / 注册',
            style: TextStyle(
                fontSize: 16.5,
                color: logged ? const Color(0xFFFF3B30) : _blue,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ---------------- 子项弹窗 ----------------
  Future<void> _pickFirstPage() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('幻图', '主页'),
      OuterOption('小微工具', '小微工具'),
      OuterOption('小支工具', '小支工具'),
    ]);
    if (v == null || !mounted) return;
    AppSettingsStore.instance.setFirstPage(v);
    showAppToast(context, '已设置为「$v」，下次启动生效');
  }

  Future<void> _pickAppIcon() async {
    final cur = AppSettingsStore.instance.appIcon;
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 36,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: const Text('将同步修改 Android 桌面图标和名称',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12.5,
                      color: _value,
                      fontFamily: 'SourceHanSans')),
            ),
            for (var i = 0; i < _iconLabels.length; i++)
              InkWell(
                onTap: () => Navigator.of(ctx).pop(i),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: const BoxDecoration(
                    border: Border(
                        top: BorderSide(color: Color(0xFFEDEDED), width: 0.5)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: SecureImage.asset(_iconAsset(i),
                            width: 34, height: 34, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(_iconLabels[i],
                            style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: i == cur
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: i == cur ? _blue : _ink,
                                fontFamily: 'SourceHanSans')),
                      ),
                      if (i == cur)
                        const Icon(Icons.check, size: 18, color: _blue),
                    ],
                  ),
                ),
              ),
            Container(height: 8, color: const Color(0xFFF2F2F2)),
            InkWell(
              onTap: () => Navigator.of(ctx).pop(),
              child: Container(
                height: 50,
                alignment: Alignment.center,
                child: const Text('取消',
                    style: TextStyle(
                        fontSize: 15.5,
                        color: _ink,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            SizedBox(height: MediaQuery.of(ctx).padding.bottom),
          ],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _applyIcon(picked);
  }

  Future<void> _applyIcon(int index) async {
    HapticFeedback.selectionClick();
    try {
      final ok = await _iconChannel.invokeMethod<bool>('set', {
        'index': index,
        'name': _iconIosNames[index],
      });
      if (!mounted) return;
      if (ok == false) {
        _iconFailDialog('当前系统不支持更换桌面图标（supportsAlternateIcons=false）');
        return;
      }
      AppSettingsStore.instance.setAppIcon(index);
      showAppToast(
          context,
          index == 0
              ? '已还原幻图默认图标，请到桌面查看'
              : '已切换为「${_iconLabels[index]}」图标，请到桌面查看');
    } on MissingPluginException {
      if (!mounted) return;
      _iconFailDialog('当前环境不支持更换图标（原生通道未注册）');
    } on PlatformException catch (e) {
      if (!mounted) return;
      _iconFailDialog('更换图标失败：${e.code}\n${e.message ?? ''}');
    }
  }

  void _iconFailDialog(String msg) {
    showAppDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('更换图标未生效', style: TextStyle(fontSize: 17)),
        content: Text(msg, style: const TextStyle(fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPicker() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('方便快捷', '方便快捷',
          subtitle: '类似小微工具效果，选择图片方便快捷，需授权相册权限'),
      OuterOption('系统自带', '系统自带',
          subtitle: '系统自带选择图片，页面简陋但是不需要授权相册权限'),
      OuterOption('测试一下', '测试一下',
          subtitle: '可以点我马上试试效果，当前模式: 方便快捷'),
    ]);
    if (v != null) AppSettingsStore.instance.setPicker(v);
  }

  Future<void> _pickForbid() async {
    final v = await showOuterOptionSheet(context,
        header: '临时开启：重启APP后会自动关闭',
        options: const [
          OuterOption('关闭', '关闭'),
          OuterOption('临时开启', '临时开启'),
          OuterOption('一直开启', '一直开启'),
        ]);
    if (v == null || !mounted) return;
    AppSettingsStore.instance.setForbidMode(v);
    if (v != '关闭') {
      showAppToast(context, '已开启禁止修改模式，修改数据将被拦截');
    }
  }

  Future<void> _pickDeduct() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('开启', '开启',
          subtitle: '微信、支付宝付款后扣对应账户的余额 / 额度，收款进零钱 / 余额，并生成账单'),
      OuterOption('关闭', '关闭', subtitle: '只模拟页面，余额不变、不生成账单'),
    ]);
    if (v != null) AppSettingsStore.instance.setDeduct(v);
  }

  Future<void> _pickFontSize() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('偏小', '偏小'),
      OuterOption('标准', '标准'),
      OuterOption('偏大', '偏大'),
      OuterOption('特大', '特大'),
    ]);
    if (v == null || !mounted) return;
    FontScaleStore.instance.setScale(
      switch (v) {
        '偏小' => 0.9,
        '标准' => 1.0,
        '偏大' => 1.15,
        _ => 1.3,
      },
    );
    showAppToast(context, '字体大小已设置为「$v」');
  }

  Future<void> _pickLanguage() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('跟随系统', '跟随系统'),
      OuterOption('简体中文', '简体中文'),
      OuterOption('繁体中文', '繁体中文'),
      OuterOption('English', 'English'),
    ]);
    if (v != null) AppSettingsStore.instance.setLanguage(v);
  }

  Future<void> _pickTheme() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('跟随系统', '跟随系统'),
      OuterOption('亮白主题', '亮白主题'),
      OuterOption('深色主题', '深色主题', subtitle: '处于内测中，建议使用亮白主题'),
    ]);
    if (v != null) AppSettingsStore.instance.setTheme(v);
  }

  Future<void> _pickStatusBar() async {
    final v = await showOuterOptionSheet(context,
        header: '修改应用顶部状态栏样式',
        options: const [
          OuterOption('默认', '默认'),
          OuterOption('苹果', '苹果'),
        ]);
    if (v != null) AppSettingsStore.instance.setStatusBar(v);
  }

  Future<void> _setLock() async {
    final v = await showOuterAppLockDialog(context);
    if (v != null) AppSettingsStore.instance.setLock('已设置');
  }

  Future<void> _clearCache() async {
    await showOuterConfirmDialog(context,
        title: '谨慎操作',
        message:
            '可重建的图片、声音缓存：0 B。清理后可重新生成；最近使用的文件暂时保留。不删除设置、聊天、订单、已保存媒体、头像及备份。是否继续？',
        confirmText: '确认清空');
  }

  Future<void> _checkUpdate() async {
    await showOuterConfirmDialog(context,
        title: '检查更新',
        message: '当前已是最新版本 1.0.0。',
        confirmText: '确认');
  }

  Future<void> _logoutNow() async {
    if (licenseRepo.username == null) {
      _openAuth(AuthMode.login);
      return;
    }
    final ok = await showOuterLogoutSheet(context);
    if (ok == true) {
      await licenseRepo.logout();
      if (mounted) showAppToast(context, '已退出登录');
    }
  }

  void _openAuth(AuthMode mode) {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => AuthPage(initialMode: mode)));
  }

  void _openAbout() {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const OuterAboutPage()));
  }

  void _openBackup() {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const OuterBackupPage()));
  }
}

import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../alipay/zfb_scale.dart';
import '../outer/outer_option_sheet.dart';
import '../outer/outer_settings_dialogs.dart';
import '../outer/outer_simple_pages.dart';

/// APP设置页（星图 3.6.11），对应 570_more_settings 采集图。
class HomeSettingPage extends StatefulWidget {
  const HomeSettingPage({super.key});

  @override
  State<HomeSettingPage> createState() => _HomeSettingPageState();
}

class _HomeSettingPageState extends State<HomeSettingPage> {
  static const _bg = Color(0xFFF5F5F5);
  static const _ink = Color(0xFF171717);
  static const _value = Color(0xFF9A9A9A);

  String _firstPage = '主页';
  String _picker = '方便快捷';
  String _forbid = '关闭';
  String _deduct = '开启';
  final String _font = '标准';
  String _language = '跟随系统';
  String _theme = '亮白主题';
  String _statusBar = '默认';
  String _lock = '未设置';

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: _bg,
        body: ZfbScale(
          designWidth: 402,
          child: Column(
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
                    const SizedBox(height: 4.3),
                    _group([
                      _row('更换邀请码', RImg.saiSetInvite,
                          onTap: () =>
                              showAppToast(context, '请先登录账号再更换邀请码')),
                      _row('APP第一页面', RImg.saiSetFirstPage,
                          value: _firstPage, onTap: _pickFirstPage),
                      _row('修改应用图标', RImg.saiSetAppIcon,
                          appIcon: true, onTap: _pickAppIcon),
                      _row('图片选择方式', RImg.saiSetPicturePicker,
                          value: _picker, onTap: _pickPicker),
                      _row('禁止修改模式', RImg.saiSetReadOnly,
                          value: _forbid, onTap: _pickForbid),
                      _row('支付后扣款并记账', RImg.saiSetDeduct,
                          value: _deduct, onTap: _pickDeduct),
                    ]),
                    const SizedBox(height: 4.3),
                    _group([
                      _row('字体大小', RImg.saiSetFontSize,
                          value: _font, onTap: () => _todo('字体大小')),
                      _row('设置语言', RImg.saiSetLanguage,
                          value: _language, onTap: _pickLanguage),
                      _row('设置主题', RImg.saiSetTheme,
                          value: _theme, onTap: _pickTheme),
                      _row('修改状态栏', RImg.saiSetStatusBar,
                          value: _statusBar, onTap: _pickStatusBar),
                      _row('应用锁密码', RImg.saiSetAppLock,
                          value: _lock, onTap: _setLock),
                    ]),
                    const SizedBox(height: 4.3),
                    _group([
                      _row('备份恢复', RImg.saiSetBackup, onTap: _openBackup),
                      _row('清空缓存', RImg.saiSetClearCache,
                          value: '0 B', onTap: _clearCache),
                      _row('关于APP', RImg.saiSetAbout,
                          value: '3.6.11', onTap: _openAbout),
                      _row('检查更新', RImg.saiSetUpdates,
                          onTap: _checkUpdate),
                    ]),
                    const SizedBox(height: 17),
                    _logout(context),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 31,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Text('APP设置',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                  fontFamily: 'SourceHanSans')),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: SizedBox(
                width: 44,
                height: 31,
                child: Center(
                  child: Transform.rotate(
                    angle: 3.141592653589793,
                    child: Image.asset(RImg.saiSetChevron,
                        width: 9,
                        height: 15,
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
      margin: const EdgeInsets.symmetric(horizontal: 7.3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
  }

  Widget _row(String label, String icon,
      {String? value, bool appIcon = false, VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 37,
        child: Row(
          children: [
            const SizedBox(width: 15),
            Image.asset(icon, width: 17, height: 17, fit: BoxFit.contain),
            const SizedBox(width: 5),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 14.5,
                      color: _ink,
                      fontFamily: 'SourceHanSans')),
            ),
            if (appIcon)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset(RImg.saiAppLogo, width: 18, height: 18),
              )
            else if (value != null)
              Text(value,
                  style: const TextStyle(
                      fontSize: 13.5,
                      color: _value,
                      fontFamily: 'SourceHanSans')),
            const SizedBox(width: 3),
            Image.asset(RImg.saiSetChevron,
                width: 6, height: 11, fit: BoxFit.contain),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _logout(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _logoutNow,
      child: Container(
        height: 37,
        margin: const EdgeInsets.symmetric(horizontal: 7.3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text('退出登录',
            style: TextStyle(
                fontSize: 14.5,
                color: Color(0xFFFF3B30),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ---------------- 子项弹窗 ----------------
  Future<void> _pickFirstPage() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('星图', '主页'),
      OuterOption('小微工具', '小微工具'),
      OuterOption('小支工具', '小支工具'),
    ]);
    if (v != null && mounted) setState(() => _firstPage = v);
  }

  Future<void> _pickAppIcon() async {
    await showOuterOptionSheet(context,
        header: '将同步修改 Android 桌面图标和名称',
        options: const [
          OuterOption('星图', '星图'),
          OuterOption('小微工具', '小微工具'),
          OuterOption('小支工具', '小支工具'),
          OuterOption('小支工具(黑卡)', '小支工具(黑卡)'),
        ]);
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
    if (v != null && mounted) setState(() => _picker = v);
  }

  Future<void> _pickForbid() async {
    final v = await showOuterOptionSheet(context,
        header: '临时开启：重启APP后会自动关闭',
        options: const [
          OuterOption('关闭', '关闭'),
          OuterOption('临时开启', '临时开启'),
          OuterOption('一直开启', '一直开启'),
        ]);
    if (v != null && mounted) setState(() => _forbid = v);
  }

  Future<void> _pickDeduct() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('开启', '开启',
          subtitle: '微信、支付宝付款后扣对应账户的余额 / 额度，收款进零钱 / 余额，并生成账单'),
      OuterOption('关闭', '关闭', subtitle: '只模拟页面，余额不变、不生成账单'),
    ]);
    if (v != null && mounted) setState(() => _deduct = v);
  }

  Future<void> _pickLanguage() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('跟随系统', '跟随系统'),
      OuterOption('简体中文', '简体中文'),
      OuterOption('繁体中文', '繁体中文'),
      OuterOption('English', 'English'),
    ]);
    if (v != null && mounted) setState(() => _language = v);
  }

  Future<void> _pickTheme() async {
    final v = await showOuterOptionSheet(context, options: const [
      OuterOption('跟随系统', '跟随系统'),
      OuterOption('亮白主题', '亮白主题'),
      OuterOption('深色主题', '深色主题', subtitle: '处于内测中，建议使用亮白主题'),
    ]);
    if (v != null && mounted) setState(() => _theme = v);
  }

  Future<void> _pickStatusBar() async {
    final v = await showOuterOptionSheet(context,
        header: '修改应用顶部状态栏样式',
        options: const [
          OuterOption('默认', '默认'),
          OuterOption('苹果', '苹果'),
        ]);
    if (v != null && mounted) setState(() => _statusBar = v);
  }

  Future<void> _setLock() async {
    final v = await showOuterAppLockDialog(context);
    if (v != null && mounted) setState(() => _lock = '已设置');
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
        message: '当前已是最新版本 3.6.11。',
        confirmText: '确认');
  }

  Future<void> _logoutNow() async {
    await showOuterLogoutSheet(context);
  }

  void _openAbout() {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const OuterAboutPage()));
  }

  void _openBackup() {
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const OuterBackupPage()));
  }

  void _todo(String label) => showAppToast(context, '$label（待实现）');
}

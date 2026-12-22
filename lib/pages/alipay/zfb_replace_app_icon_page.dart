import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 修改应用图标（zfb_act_replace_app_icon.xml）
/// 三套图标可切换：微信（绿）/ 支付宝（黑金）/ 支付宝（蓝）
/// 安卓走 activity-alias，图标与桌面名称一起换；iOS 走 setAlternateIconName，
/// 只换图标，桌面名称由系统装机时决定，无法在运行时修改。
class ZfbReplaceAppIconPage extends StatefulWidget {
  const ZfbReplaceAppIconPage({super.key});

  @override
  State<ZfbReplaceAppIconPage> createState() => _ZfbReplaceAppIconPageState();
}

class _ZfbReplaceAppIconPageState extends State<ZfbReplaceAppIconPage> {
  static const MethodChannel _channel = MethodChannel('app_icon');

  /// 当前生效的图标索引，-1 表示系统默认图标
  int _current = -1;

  static const List<_AppIconOption> _options = [
    _AppIconOption(RImg.appIconWechat, '微信', 'AppIcon_wechat'),
    _AppIconOption(RImg.appIconAlipayBlack, '支付宝', 'AppIcon_alipay_black'),
    _AppIconOption(RImg.appIconAlipayBlue, '支付宝', 'AppIcon_alipay_blue'),
  ];

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F7F7),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFF7F7F7)),
              _titleBar(context),
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    for (var i = 0; i < _options.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(child: _iconBlock(i)),
                    ],
                    const SizedBox(width: 12),
                  ],
                ),
              ),
              _btn('还原默认图标', const Color(0xFFE9EEFF), const Color(0xFF262626),
                  onTap: () => _apply(-1)),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 20, 18, 0),
                child: Text('点击图标后，等待近10秒直至桌面图标变成微信或者支付宝图标即完成\n'
                    '（安卓端桌面名称同步为微信/支付宝，iOS 端仅图标变化）',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFFFD2A4B),
                        fontFamily: 'SourceHanSans')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('修改应用图标',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  /// 单个图标选项：图标 + 桌面名称，点按即切换
  Widget _iconBlock(int index) {
    final opt = _options[index];
    final selected = _current == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _apply(index),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                  color: selected
                      ? const Color(0xFF1678FC)
                      : Colors.transparent,
                  width: 2),
            ),
            child: SecureImage.asset(opt.icon,
                width: 76, height: 76, fit: BoxFit.contain),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(opt.name,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: selected
                          ? const Color(0xFF1678FC)
                          : Colors.black,
                      fontFamily: 'SourceHanSans')),
              if (selected)
                const Padding(
                  padding: EdgeInsets.only(left: 3),
                  child: Icon(Icons.check,
                      size: 13, color: Color(0xFF1678FC)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn(String text, Color bg, Color fg, {required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 44,
        margin: const EdgeInsets.fromLTRB(18, 24, 18, 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 17, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }

  /// index < 0 表示还原默认；安卓用 index(0/1/2/3 对应四个别名)，
  /// iOS 用 name（空串=默认图标）
  Future<void> _apply(int index) async {
    HapticFeedback.selectionClick();
    final name = index < 0 ? '' : _options[index].iosName;
    try {
      final ok = await _channel.invokeMethod<bool>('set', {
        'index': index + 1,
        'name': name,
      });
      if (!mounted) return;
      if (ok == false) {
        _failDialog('当前系统不支持更换桌面图标（supportsAlternateIcons=false）');
        return;
      }
      setState(() => _current = index);
      showAppToast(context,
          index < 0 ? '已还原默认图标，请到桌面查看' : '已切换为「${_options[index].name}」图标，请到桌面查看');
    } on MissingPluginException {
      if (!mounted) return;
      _failDialog('当前环境不支持更换图标（原生通道未注册）');
    } on PlatformException catch (e) {
      if (!mounted) return;
      _failDialog('更换图标失败：${e.code}\n${e.message ?? ''}');
    }
  }

  /// 失败原因弹窗：明确展示错误，便于排查
  void _failDialog(String msg) {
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
}

class _AppIconOption {
  final String icon;
  final String name;
  final String iosName;
  const _AppIconOption(this.icon, this.name, this.iosName);
}

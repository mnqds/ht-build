import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_official_icon_page.dart';

/// 链接结果（原 CreateWechatDetailLinkActivity setResult 的 wechatMsg）
/// 字段映射与原 APK WechatMsgEntity 完全一致：
/// - title → MSG_CONTENT (主标题)
/// - desc → MSG_CONTENT_2 (描述，linkType!=3 时携带)
/// - appIcon → LINK_PIC (45x45 应用图标，仅 linkType=2/3)
/// - appName → LINK_TITLE (app 名称，仅 linkType=2/3)
/// - linkImage → MSG_CONTENT_3 (150x150 链接预览图)
class WxLinkResult {
  /// 1 普通链接 / 2 带app的链接 / 3 小程序链接
  final int linkType;
  final String title;
  final String desc;
  final String? appIcon;
  final String? appName;
  final String? linkImage;
  const WxLinkResult(
    this.linkType,
    this.title,
    this.desc, {
    this.appIcon,
    this.appName,
    this.linkImage,
  });
}

/// 微信「创建链接」页（对应 wei_act_create_wechat_detail_link.xml + CreateWechatDetailLinkActivity）
class WxCreateWechatDetailLinkPage extends StatefulWidget {
  /// 1 普通链接 / 2 带app的链接 / 3 小程序链接
  final int linkType;
  const WxCreateWechatDetailLinkPage({super.key, this.linkType = 1});

  @override
  State<WxCreateWechatDetailLinkPage> createState() =>
      _WxCreateWechatDetailLinkPageState();
}

class _WxCreateWechatDetailLinkPageState
    extends State<WxCreateWechatDetailLinkPage> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _appNameCtrl = TextEditingController();

  /// 45x45 应用图标：原 ne2.S 的 BottomMenuDialog 选择
  /// 「app内置应用图标」→ asset；「非内置应用图标」→ 相册本地路径
  String? _appIconAsset;
  String? _appIconAlbumPath;

  /// 150x150 链接预览图：原 ne2.T 的相册选择 → MSG_CONTENT_3
  String? _linkImagePath;

  /// linkType 1=普通链接(无app名) 2=带app链接 3=小程序(无描述)
  bool get _showAppName => widget.linkType != 1;
  bool get _showDesc => widget.linkType != 3;

  /// 当前生效的 app 图标（内置 asset 或 相册本地路径）
  String? get _effectiveAppIcon => _appIconAsset ?? _appIconAlbumPath;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _appNameCtrl.dispose();
    super.dispose();
  }

  /// 当前 app 图标 widget（45x45，对标 iv_app）
  Widget _appIconChild() {
    final p = _effectiveAppIcon;
    if (p == null) {
      return Image.asset(RImg.icPlus,
          width: 45, height: 45, fit: BoxFit.contain);
    }
    if (p.startsWith('assets/')) {
      return Image.asset(p, width: 45, height: 45, fit: BoxFit.cover);
    }
    return Image.file(File(p), width: 45, height: 45, fit: BoxFit.cover);
  }

  /// 原生 BottomMenuDialog：app内置应用图标 / 非内置应用图标
  void _showAppIconMenu() {
    HapticFeedback.selectionClick();
    showWxBottomMenu(
      context,
      items: const ['app内置应用图标', '非内置应用图标'],
      onSelected: (i) async {
        if (i == 0) {
          // 跳 OfficialIconActivity，返回 (asset, title)
          final r = await Navigator.of(context).push<(String, String)>(
            AppPageRoute(builder: (_) => const WxOfficialIconPage()),
          );
          if (r == null || !mounted) return;
          setState(() {
            _appIconAsset = r.$1;
            _appIconAlbumPath = null;
            // 选中内置图标时同步回填 app名称（原 ne2.N.setText(title)）
            if (_appNameCtrl.text.trim().isEmpty) {
              _appNameCtrl.text = r.$2;
            }
          });
        } else {
          // 非内置：相册选图
          final picker = ImagePicker();
          final xFile = await picker.pickImage(source: ImageSource.gallery);
          if (xFile == null || !mounted) return;
          setState(() {
            _appIconAlbumPath = xFile.path;
            _appIconAsset = null;
          });
        }
      },
    );
  }

  void _create() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('请输入标题', style: TextStyle(fontFamily: 'SourceHanSans')),
        duration: Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    // 对标 d.onClick：linkType!=1 时需 app名称 和 app图标
    String? appName;
    String? appIcon;
    if (_showAppName) {
      final app = _appNameCtrl.text.trim();
      if (app.isEmpty) {
        HapticFeedback.selectionClick();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('请输入app名称',
              style: TextStyle(fontFamily: 'SourceHanSans')),
          duration: Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      if (_effectiveAppIcon == null) {
        HapticFeedback.selectionClick();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('请app图标',
              style: TextStyle(fontFamily: 'SourceHanSans')),
          duration: Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }
      appName = app;
      appIcon = _effectiveAppIcon;
    }
    Navigator.of(context).pop(WxLinkResult(
      widget.linkType,
      title,
      _descCtrl.text.trim(),
      appIcon: appIcon,
      appName: appName,
      linkImage: _linkImagePath,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            // linkType 1（普通链接）隐藏 app名称 行
            if (_showAppName) _appNameRow(),
            _row('请输入标题', controller: _titleCtrl),
            // linkType 3（小程序）隐藏 描述 行
            if (_showDesc) _row('请输入描述内容', controller: _descCtrl),
            // 链接图片选择（150x150 ic_plus）
            _linkImageRow(),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 20),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _create,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 60, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3FB838),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: const Text('创建',
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// app图标 + app名称 EditText 行（对标 cl_app：iv_app 45x45 + et_app 50dp）
  Widget _appNameRow() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showAppIconMenu,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: _appIconChild(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _appNameCtrl,
              style: TextStyle(
                  fontSize: 16,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'app名称',
                hintStyle: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF666666),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
    );
  }

  /// 链接图片选择行（150x150 ic_plus，点击相册选图；对标 iv_image）
  Widget _linkImageRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Center(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () async {
            final picker = ImagePicker();
            final xFile =
                await picker.pickImage(source: ImageSource.gallery);
            if (xFile != null && mounted) {
              setState(() => _linkImagePath = xFile.path);
            }
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: _linkImagePath != null
                ? Image.file(File(_linkImagePath!),
                    width: 150, height: 150, fit: BoxFit.cover)
                : Image.asset(RImg.icPlus,
                    width: 150, height: 150, fit: BoxFit.contain),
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
              child: Container(
                width: 35,
                height: 35,
                margin: const EdgeInsets.only(left: 5),
                padding: const EdgeInsets.all(10),
                child: Image.asset(RImg.iconBackBlack,
                    width: 15, height: 15, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('创建链接',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _row(String hint, {bool withIcon = false, TextEditingController? controller}) {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          if (withIcon)
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Image.asset(RImg.icPlus,
                  width: 45, height: 45, fit: BoxFit.contain),
            )
          else
            const SizedBox(width: 10),
          const SizedBox(width: 10),
          if (controller != null)
            Expanded(
              child: TextField(
                controller: controller,
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans'),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: hint,
                  hintStyle: TextStyle(
                      fontSize: 16,
                      color: dc(0xFF666666),
                      fontFamily: 'SourceHanSans'),
                ),
              ),
            )
          else
            Text(hint,
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF666666),
                    fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }
}

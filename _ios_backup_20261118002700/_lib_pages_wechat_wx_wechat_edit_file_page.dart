import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 文件结果（原 WechatEditFileActivity setResult：name + label + fileType + size + senderInfo）
class WxFileResult {
  final String name;
  final String sizeLabel;
  /// 原 fileType 字段：txt/ppt/pptx/doc/docx/xls/xlsx/zip/rar/pdf
  final String fileType;
  /// true=自己发 false=对方发（原 senderInfo 选择）
  final bool senderIsSelf;
  const WxFileResult(this.name, this.sizeLabel,
      {this.fileType = 'txt', this.senderIsSelf = true});
}

/// 微信「发送文件」页（对应 wei_act_wechat_edit_file.xml + WechatEditFileActivity）
/// 可编辑：文件类型 / 文件名称 / 文件大小（K/M 单位切换）/ 发送人选择
class WxWechatEditFilePage extends StatefulWidget {
  const WxWechatEditFilePage({super.key});

  @override
  State<WxWechatEditFilePage> createState() => _WxWechatEditFilePageState();
}

class _WxWechatEditFilePageState extends State<WxWechatEditFilePage> {
  final _nameCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();

  /// 当前选中的文件类型（原 fileType 字段，默认 txt）
  String _fileType = 'txt';
  /// 大小单位（原页面 M 为选中态深色）
  String _unit = 'K';
  /// 发送人：true=自己发 false=对方发
  bool _senderIsSelf = true;

  /// 对标 hc2.I + hc2.J：图标/类型清单（10 项，5×2 网格）
  /// 顺序与原 APK 完全一致
  static const List<({String ext, String icon, String fileIcon})> _types = [
    (ext: 'txt', icon: RImg.iconFileTypeTxt, fileIcon: RImg.iconWechatFileTxt),
    (ext: 'ppt', icon: RImg.iconFileTypePpt, fileIcon: RImg.iconWechatFilePpt),
    (ext: 'pptx', icon: RImg.iconFileTypePpt, fileIcon: RImg.iconWechatFilePpt),
    (ext: 'doc', icon: RImg.iconFileTypeDoc, fileIcon: RImg.iconWechatFileDoc),
    (ext: 'docx', icon: RImg.iconFileTypeDoc, fileIcon: RImg.iconWechatFileDoc),
    (ext: 'xls', icon: RImg.iconFileTypeXls, fileIcon: RImg.iconWechatFileXls),
    (ext: 'xlsx', icon: RImg.iconFileTypeXls, fileIcon: RImg.iconWechatFileXls),
    (ext: 'zip', icon: RImg.iconFileTypeZip, fileIcon: RImg.iconWechatFileZip),
    (ext: 'rar', icon: RImg.iconFileTypeZip, fileIcon: RImg.iconWechatFileZip),
    (ext: 'pdf', icon: RImg.iconFileTypePdf, fileIcon: RImg.iconWechatFilePdf),
  ];

  String get _previewIcon => _types
      .firstWhere((t) => t.ext == _fileType,
          orElse: () => _types.first)
      .fileIcon;

  String get _sizeLabel {
    final s = _sizeCtrl.text.trim();
    if (s.isEmpty) return '0${_unit}B';
    return '$s${_unit}B';
  }

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() => setState(() {}));
    _sizeCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _sizeCtrl.dispose();
    super.dispose();
  }

  void _finish() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('请输入文件标题',
            style: TextStyle(fontFamily: 'SourceHanSans')),
        duration: Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    if (_sizeCtrl.text.trim().isEmpty) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('请输入文件大小',
            style: TextStyle(fontFamily: 'SourceHanSans')),
        duration: Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    Navigator.of(context).pop(WxFileResult(
      '$name.$_fileType',
      _sizeLabel,
      fileType: _fileType,
      senderIsSelf: _senderIsSelf,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            AppTitleBar(
              title: '发送文件',
              rightText: '完成',
              rightColor: const Color(0xFF3484FF),
              onRight: _finish,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _previewCard(),
                    Padding(
                      padding: EdgeInsets.only(left: 20, top: 15),
                      child: Text('文件类型:',
                          style: TextStyle(
                              fontSize: 12,
                              color: dc(0xFF888888),
                              fontFamily: 'SourceHanSans')),
                    ),
                    _fileTypeGrid(),
                    _labelInput('文件名称:', _nameCtrl),
                    _sizeInput(),
                    _senderBlock(),
                    Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 5, bottom: 20),
                        child: Text('控制文件大小在100M以内',
                            style: TextStyle(
                                fontSize: 12,
                                color: dc(0xFF999999),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070), width: 0.4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('文件预览',
                    style: TextStyle(
                        fontSize: 12,
                        color: dc(0xFF888888),
                        fontFamily: 'SourceHanSans')),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                      _nameCtrl.text.trim().isEmpty
                          ? '.$_fileType'
                          : '${_nameCtrl.text.trim()}.$_fileType',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: dc(0xFF090909),
                          fontFamily: 'SourceHanSans')),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(_sizeLabel,
                      style: TextStyle(
                          fontSize: 12,
                          color: dc(0xFF7F7F7F),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(_previewIcon,
                width: 43, height: 57, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  /// 文件类型 5x2 网格（对标 RecyclerView + GridLayoutManager(this,5) + dialog_wechat_edit_file_item.xml）
  Widget _fileTypeGrid() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: GridView.count(
        crossAxisCount: 5,
        mainAxisSpacing: 4,
        crossAxisSpacing: 0,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 52 / 76,
        children: List.generate(_types.length, (i) {
          final t = _types[i];
          final selected = t.ext == _fileType;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _fileType = t.ext);
            },
            child: SizedBox(
              width: 52,
              child: Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(t.icon,
                          width: 28, height: 36, fit: BoxFit.contain),
                      const SizedBox(height: 2),
                      Text(t.ext,
                          style: TextStyle(
                              fontSize: 10,
                              color: dc(0xFF040404),
                              fontFamily: 'SourceHanSans')),
                    ],
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Image.asset(RImg.iconFileTypeChose,
                          width: 17, height: 17, fit: BoxFit.contain),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _labelInput(String label, TextEditingController ctrl) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      constraints: const BoxConstraints(minHeight: 33),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070), width: 0.4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: ctrl,
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sizeInput() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      constraints: const BoxConstraints(minHeight: 33),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: dc(0xFF707070), width: 0.4),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text('文件大小:',
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: _sizeCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(
                  fontSize: 11,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
                hintText: '请输入文件大小',
                hintStyle: TextStyle(
                    fontSize: 11,
                    color: dc(0xFF999999),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
          ),
          _unitBtn('K', const BorderRadius.only(
              topLeft: Radius.circular(4), bottomLeft: Radius.circular(4))),
          _unitBtn('M', const BorderRadius.only(
              topRight: Radius.circular(4), bottomRight: Radius.circular(4))),
        ],
      ),
    );
  }

  /// 单位按钮（选中态深底白字，未选浅底灰字）
  Widget _unitBtn(String u, BorderRadius radius) {
    final active = _unit == u;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _unit = u),
      child: Container(
        width: 35,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? dc(0xFF283149) : dc(0xFFE2E2E2),
          borderRadius: radius,
        ),
        child: Text(u,
            style: TextStyle(
                fontSize: 11,
                color: active ? Colors.white : dc(0xFFAEADAF),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  Widget _senderBlock() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 9),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      color: dcCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('选择发送人',
              style: TextStyle(
                  fontSize: 16,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 5),
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _senderIsSelf = false),
                child: Column(
                  children: [
                    Container(
                      decoration: _senderIsSelf
                          ? null
                          : BoxDecoration(
                              border: Border.all(
                                  color: const Color(0xFF3484FF), width: 2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                      child: Image.asset(RImg.iconAddImage,
                          width: 50, height: 50, fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 2),
                    Text('对方发',
                        style: TextStyle(
                            fontSize: 12,
                            color: _senderIsSelf
                                ? dc(0xFF000000)
                                : const Color(0xFF3484FF),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _senderIsSelf = true),
                child: Column(
                  children: [
                    Container(
                      decoration: _senderIsSelf
                          ? BoxDecoration(
                              border: Border.all(
                                  color: const Color(0xFF3484FF), width: 2),
                              borderRadius: BorderRadius.circular(4),
                            )
                          : null,
                      child: Image.asset(RImg.iconWechatDefaultHeadImage,
                          width: 50, height: 50, fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 2),
                    Text('自己发',
                        style: TextStyle(
                            fontSize: 12,
                            color: _senderIsSelf
                                ? const Color(0xFF3484FF)
                                : dc(0xFF000000),
                            fontFamily: 'SourceHanSans')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

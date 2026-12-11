import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../res/dark_colors.dart';

/// 视频结果（原 VirtualVideoActivity setResult：videoPic + videoTime）
class WxVideoResult {
  final String cover;
  final int seconds;
  const WxVideoResult(this.cover, this.seconds);
}

/// 微信「添加视频」页（wei_act_virtual_video.xml）
class WxVirtualVideoPage extends StatefulWidget {
  const WxVirtualVideoPage({super.key});

  @override
  State<WxVirtualVideoPage> createState() => _WxVirtualVideoPageState();
}

class _WxVirtualVideoPageState extends State<WxVirtualVideoPage> {
  String _cover = '';
  final _timeCtrl = TextEditingController();

  @override
  void dispose() {
    _timeCtrl.dispose();
    super.dispose();
  }

  void _finish() {
    // 对标原 VirtualVideoActivity.class a：未选图片提示「请选择一张图片」
    if (_cover.isEmpty) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('请选择一张图片',
            style: TextStyle(fontFamily: 'SourceHanSans')),
        duration: Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    final time = int.tryParse(_timeCtrl.text.trim()) ?? 0;
    if (time <= 0) {
      HapticFeedback.selectionClick();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('请输入视频时间',
            style: TextStyle(fontFamily: 'SourceHanSans')),
        duration: Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    Navigator.of(context).pop(WxVideoResult(_cover, time));
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dc(0xFFF8F8F8),
        body: Column(
          children: [
            StatusBarSpacer(color: dcCard),
            _titleBar(context),
            _coverRow(context),
            Container(height: 1, color: dc(0xFFE6E6E6)),
            _timeRow(context),
            _addButton(context),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return Container(
      color: dcCard,
      child: SizedBox(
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
                  child: Image.asset(RImg.iconBackMomentsBlack,
                      width: 20, height: 20, fit: BoxFit.contain),
                ),
              ),
            ),
            Center(
              child: Text('添加视频',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverRow(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        // 对标原 VirtualVideoActivity.class b：fc1.getAlbum() 从相册选图
        final picker = ImagePicker();
        final xFile = await picker.pickImage(source: ImageSource.gallery);
        if (xFile != null) {
          setState(() => _cover = xFile.path);
        }
      },
      child: Container(
        color: dcCard,
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 12),
            Text('视频封面',
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF181818),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.only(right: 12),
              color: dc(0xFFF0F0F0),
              child: _cover.isNotEmpty
                  ? (_cover.startsWith('assets/')
                      ? Image.asset(_cover, fit: BoxFit.cover)
                      : Image.file(File(_cover), fit: BoxFit.cover))
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Image.asset(RImg.iconAlipayMineBackBlack,
                  width: 7.4, height: 12.9, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeRow(BuildContext context) {
    return Container(
      color: dcCard,
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 12),
          Text('视频时间（以秒为单位）',
              style: TextStyle(
                  fontSize: 16,
                  color: dc(0xFF181818),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _timeCtrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: 14,
                  color: dc(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: '未添加',
                hintStyle: TextStyle(
                    fontSize: 14,
                    color: dc(0xFFC1C1C1),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(RImg.iconAlipayMineBackBlack,
                width: 7.4, height: 12.9, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Container(
        height: 42,
        margin: const EdgeInsets.fromLTRB(10, 23, 10, 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF40C9C0),
          borderRadius: BorderRadius.circular(5),
        ),
        child: const Text('添加',
            style: TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontFamily: 'SourceHanSans')),
      ),
    );
  }
}

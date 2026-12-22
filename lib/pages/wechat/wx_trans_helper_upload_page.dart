import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../res/fonts.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 进入转账助手页（对标竞品截图复刻）：
/// 无导航栏；金色「今日收入」卡片（今日收入共0笔 / ¥0.00 / 收入记录>）；
/// 居中「点击上传微信转账助手截图」，点击从相册选图并展示。
class WxTransHelperUploadPage extends StatefulWidget {
  const WxTransHelperUploadPage({super.key});

  @override
  State<WxTransHelperUploadPage> createState() =>
      _WxTransHelperUploadPageState();
}

class _WxTransHelperUploadPageState extends State<WxTransHelperUploadPage> {
  static const Color _gold = Color(0xFFEABB5F); // 截图实测金卡色

  String? _pickedPath;

  Future<void> _pick() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    setState(() => _pickedPath = x.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dc(0xFFF7F7F7), // 截图实测背景
      body: Column(
        children: [
          StatusBarSpacer(color: dc(0xFFF7F7F7)),
          // 金色收入卡片
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _gold,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text('今日收入共0笔',
                    style: _s(14, Colors.white)),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '¥ ', style: _s(20, Colors.white, FontWeight.w500)),
                    TextSpan(
                        text: '0.00',
                        style: _s(30, Colors.white, FontWeight.w700)),
                  ]),
                ),
                const SizedBox(height: 14),
                Container(height: 0.5, color: Colors.white38),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      SecureImage.asset(RImg.thWallet, width: 19, height: 17),
                      const SizedBox(width: 6),
                      Text('收入记录', style: _s(15, Colors.white)),
                      const Spacer(),
                      SecureImage.asset(RImg.thChevronWhite, width: 6, height: 11),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // 居中上传文字 + 选中的截图
          Expanded(
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pick,
                child: Text('点击上传微信转账助手截图', style: _s(16, dc(0xFF000000))),
              ),
            ),
          ),
          if (_pickedPath != null)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(File(_pickedPath!),
                    width: double.infinity, fit: BoxFit.fitWidth),
              ),
            ),
        ],
      ),
    );
  }
}

TextStyle _s(double size, Color color, [FontWeight? w]) => TextStyle(
    fontSize: size, color: color, fontWeight: w, fontFamily: F.wx.first);

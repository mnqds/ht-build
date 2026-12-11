import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/wx_chat_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';

/// 微信「设置全局背景」页（对应 wei_act_set_background.xml + SetBackgroundActivity）
class WxSetBackgroundPage extends StatelessWidget {
  const WxSetBackgroundPage({super.key});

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
            // tv_clear（清除）与 img_bg（预览）顶对齐、横向排列
            ListenableBuilder(
              listenable: WxChatStore.instance,
              builder: (context, _) {
                final path = WxChatStore.instance.globalBackground;
                return Padding(
                  padding: const EdgeInsets.only(left: 10, top: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // tv_clear：100×100 灰底「清除全局背景」
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          WxChatStore.instance.setGlobalBackground('');
                        },
                        child: Container(
                          width: 100,
                          height: 100,
                          alignment: Alignment.center,
                          color: dc(0xFFECEDEE),
                          child: Text('清除全局背景',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 16,
                                  color: dc(0xFF333333),
                                  fontFamily: 'SourceHanSans')),
                        ),
                      ),
                      // img_bg：初始 GONE；选中后 centerCrop 显示
                      if (path.isNotEmpty)
                        Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.only(left: 10),
                          child: Image.file(File(path), fit: BoxFit.cover),
                        ),
                    ],
                  ),
                );
              },
            ),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _pickFromGallery(context),
              child: Container(
                width: 170,
                height: 35,
                margin: const EdgeInsets.only(bottom: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF40C9C0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('从相册中选取',
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 从相册选取真实图片，存 realPath 并预览（centerCrop）
  Future<void> _pickFromGallery(BuildContext context) async {
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1920,
      );
      if (picked == null) return;
      WxChatStore.instance.setGlobalBackground(picked.path);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('无法打开相册',
              style: TextStyle(fontFamily: 'SourceHanSans')),
          duration: Duration(milliseconds: 700),
        ));
      }
    }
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
                width: 40,
                height: 30,
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.all(5),
                child: Image.asset(da(RImg.icBack),
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          Center(
            child: Text('设置全局背景',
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
}

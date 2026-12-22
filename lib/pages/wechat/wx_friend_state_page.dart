import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/wx_chat_store.dart';
import '../../data/wx_state_data.dart';
import '../../models/chat.dart';
import '../../res/colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 好友状态设置页（严格对标 wei_act_add_friend_state.xml + AddFriendStateActivity：
/// 5 列状态网格 28 项 / 说点什么 100dp / 添加位置 / 相册背景图 / 保存校验）
class WxFriendStatePage extends StatefulWidget {
  final Contact contact;
  const WxFriendStatePage({super.key, required this.contact});

  @override
  State<WxFriendStatePage> createState() => _WxFriendStatePageState();
}

class _WxFriendStatePageState extends State<WxFriendStatePage> {
  int _selectPos = -1; // 选中网格下标（原 x1.f2417c，初始 -1）
  final TextEditingController _content = TextEditingController();
  final TextEditingController _location = TextEditingController();
  String _bgPath = ''; // 相册选的状态背景（原 stateBackgroundImage）

  // 保存（对标 class c：先校验内容再校验状态，与原顺序一致）
  void _save() {
    HapticFeedback.selectionClick();
    if (_content.text.isEmpty) {
      showAppToast(context, '至少输入一个字');
      return;
    }
    if (_selectPos < 0) {
      showAppToast(context, '请选择状态');
      return;
    }
    WxChatStore.instance.setFriendState(
      widget.contact.id,
      statePic: kStateGridOrder[_selectPos],
      content: _content.text,
      address: _location.text,
      background: _bgPath,
    );
    Navigator.of(context).pop();
  }

  // 相册选背景图（对标 class b：getAlbum → Glide 加载到 img_state_bg）
  Future<void> _pickPhoto() async {
    HapticFeedback.selectionClick();
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 85,
      );
      if (picked != null) setState(() => _bgPath = picked.path);
    } catch (_) {}
  }

  @override
  void dispose() {
    _content.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            // 原布局无 StatusView，标题栏 marginTop=45dp 固定；
            // iOS 异形屏沿用安全区高度，避免标题压进状态栏
            SizedBox(
                height: MediaQuery.paddingOf(context).top > 45
                    ? MediaQuery.paddingOf(context).top
                    : 45),
            _titleBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 26), // NestedScrollView marginTop26
                    const Padding(
                      padding: EdgeInsets.only(left: 18),
                      child: Text('状态选择',
                          style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF2E2E2E),
                              fontFamily: 'SourceHanSans')),
                    ),
                    _stateGrid(),
                    _contentField(),
                    _locationRow(),
                    _photoRow(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 标题栏 50dp：返回 icon_state_left 36×36 padding5 ml12 + 「好友的状态」16sp 居中
  // + 保存 ll_right 60×30 黄底图 白字 marginRight20
  Widget _titleBar() {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  padding: const EdgeInsets.all(5),
                  child: SecureImage.asset(RImg.iconStateLeft, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const Center(
            child: Text('好友的状态',
                style: TextStyle(
                    fontSize: 17,
                    color: C.wxNavTitle,
                    fontFamily: 'WeChatSans',
                    fontFamilyFallback: ['SourceHanSans'])),
          ),
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _save,
                child: Container(
                  width: 60,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: SecureAssetImage(RImg.iconButtonBgYellow),
                      fit: BoxFit.fill,
                    ),
                  ),
                  child: const Text('保存',
                      style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontFamily: 'SourceHanSans')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 5 列状态网格（对标 GridLayoutManager(this, 5) + item_add_friend_state.xml：
  // item marginH4 marginTop20；底框 50×40 圆角5（选中 #FFD1D1D1/未选中透明）；
  // emoji 39×39 彩色图 hc2.a；文字 13sp #FF191919 marginTop2）
  Widget _stateGrid() {
    return Container(
      margin: const EdgeInsets.only(left: 18, right: 18),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          childAspectRatio: 58 / 79, // 50+8 边距宽 / 40+20+2+文字高
        ),
        itemCount: kStateGridOrder.length,
        itemBuilder: (context, i) {
          final emojiPos = kStateGridOrder[i];
          final selected = i == _selectPos;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectPos = i);
            },
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 40,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFD1D1D1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: SecureImage.asset(kStateEmojiAssets[emojiPos],
                      width: 39, height: 39, fit: BoxFit.contain),
                ),
                const SizedBox(height: 2),
                Text(kStateNames[emojiPos],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF191919),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          );
        },
      ),
    );
  }

  // edt_content：高 100dp，背景 #F7F7F7 圆角6，marginH18 marginTop10，
  // hint「说点什么…」15sp，maxLength 50
  Widget _contentField() {
    return Container(
      height: 100,
      margin: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: TextField(
        controller: _content,
        maxLength: 50,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF333333),
            fontFamily: 'SourceHanSans'),
        decoration: const InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          counterText: '',
          hintText: '说点什么…',
          hintStyle: TextStyle(
              fontSize: 15,
              color: Color(0xFFAAAAAA),
              fontFamily: 'SourceHanSans'),
        ),
      ),
    );
  }

  // 位置行：背景 #F7F7F7 圆角6 padding12 marginH18 marginTop13，
  // icon_location_state 17×21 + edt_location marginLeft18 hint「添加位置」#AAAAAA
  Widget _locationRow() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 13, 18, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          SecureImage.asset(RImg.iconLocationState,
              width: 17, height: 21, fit: BoxFit.contain),
          const SizedBox(width: 18),
          Expanded(
            child: TextField(
              controller: _location,
              maxLines: 1,
              style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF333333),
                  fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: '添加位置',
                hintStyle: TextStyle(
                    fontSize: 15,
                    color: Color(0xFFAAAAAA),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 照片行：padding12 marginH18 marginTop13（无背景）：
  // icon_photograph_state 22×18 + img_state_bg 50×50 marginLeft20
  Widget _photoRow() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 13, 18, 0),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickPhoto,
            child: SecureImage.asset(RImg.iconPhotographState,
                width: 22, height: 18, fit: BoxFit.contain),
          ),
          const SizedBox(width: 20),
          _bgPath.isEmpty
              ? const SizedBox(width: 50, height: 50)
              : ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.file(File(_bgPath),
                      width: 50, height: 50, fit: BoxFit.cover),
                ),
        ],
      ),
    );
  }
}

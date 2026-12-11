import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/wx_moments_store.dart';
import '../../data/wx_profile_store.dart';
import '../../models/chat.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart';
import 'wx_select_address_book_page.dart';

/// 微信「新建朋友圈动态」页（对应 wei_act_moments_edit.xml）
/// type 0=图文（图片宫格）/ 2=链接（标题+链接图），对标 MomentEditActivity.showDataByType
class WxMomentsEditPage extends StatefulWidget {
  /// 编辑已有动态时传入；为空则为新建
  final MomentItem? existing;

  /// 发布类型：0=图文 2=链接（对标 MomentsActivity 启动时 putInt("type", ...)）
  final int type;

  /// 从好友主页「朋友圈」进入时传入该好友：发送人默认锁定为该好友，
  /// 发布后归属该好友（对标原 APK：好友朋友圈可直接发动态并回显到好友主页）
  final Contact? defaultSender;

  const WxMomentsEditPage(
      {super.key, this.existing, this.type = 0, this.defaultSender});

  @override
  State<WxMomentsEditPage> createState() => _WxMomentsEditPageState();
}

class _WxMomentsEditPageState extends State<WxMomentsEditPage> {
  late final TextEditingController _textCtrl;
  late final TextEditingController _linkCtrl;
  final List<String> _images = []; // 图文配图（原 imgList，最多 9 张）
  String? _linkPic; // 链接图（原 linkPic）

  // 所在位置（原 edt_address_before/edt_address_after，hint「未选择」）
  final TextEditingController _locBeforeCtrl = TextEditingController();
  final TextEditingController _locAfterCtrl = TextEditingController();

  /// 发布时间（原 tv_time，点击整行弹 TimeSelectDialog）；空 = 当前时间
  DateTime? _publishTime;

  /// 发送人（原选择发送人 img_0~img_3）；null = 自己发
  Contact? _sender;

  bool get _isLink => widget.type == 2;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController(text: widget.existing?.text ?? '');
    _images.addAll(widget.existing?.images ?? const []);
    _linkCtrl = TextEditingController();
    // 从好友主页进入：发送人默认是该好友
    _sender = widget.defaultSender;
    // 编辑模式回填位置（存储格式 before・after）
    final loc = widget.existing?.location;
    if (loc != null) {
      final idx = loc.indexOf('・');
      if (idx >= 0) {
        _locBeforeCtrl.text = loc.substring(0, idx);
        _locAfterCtrl.text = loc.substring(idx + 1);
      } else {
        _locBeforeCtrl.text = loc;
      }
    }
    _publishTime = widget.existing?.createdAt;
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _linkCtrl.dispose();
    _locBeforeCtrl.dispose();
    _locAfterCtrl.dispose();
    super.dispose();
  }

  static String _p2(int v) => v.toString().padLeft(2, '0');

  /// 行尾已选发布时间展示
  String get _timeText {
    final t = _publishTime;
    if (t == null) return '';
    return '${t.year}-${_p2(t.month)}-${_p2(t.day)} ${_p2(t.hour)}:${_p2(t.minute)}';
  }

  /// 点击「选择通讯录好友」：跳单选好友页，选中后左侧显示好友头像+名、radio 互换
  Future<void> _chooseSender() async {
    final c = await Navigator.of(context).push<Contact>(
        AppPageRoute(builder: (_) => const WxSelectAddressBookPage()));
    if (c != null && mounted) setState(() => _sender = c);
  }

  /// 发表：新建则 insert，编辑则 update（对标 MomentEditActivity：UPDATE_TIME = 当前时间）
  void _publish() {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('请输入内容',
            style: TextStyle(fontFamily: 'SourceHanSans')),
        duration: Duration(milliseconds: 700),
      ));
      return;
    }
    final store = WxMomentsStore.instance;
    if (widget.existing != null) {
      // 编辑模式：原 updateImg 先删后插图片列表
      store.updateMoment(widget.existing!.id,
          text: text, images: List<String>.from(_images));
    } else {
      // 位置组合：两段均空则不携带
      final before = _locBeforeCtrl.text.trim();
      final after = _locAfterCtrl.text.trim();
      final String? loc =
          (before.isEmpty && after.isEmpty) ? null : '$before・$after';
      store.addMoment(MomentItem(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        name: _sender?.name ?? WxProfileStore.instance.name,
        avatar: _sender?.avatar ?? WxProfileStore.instance.avatar,
        text: text,
        images: List<String>.from(_images),
        createdAt: _publishTime ?? DateTime.now(),
        location: loc,
        isMine: _sender == null,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return PageAnnotated(
      darkIcons: true,
      child: Scaffold(
        backgroundColor: dcCard,
        body: Column(
          children: [
            AppTitleBar(
              title: isEdit ? '编辑朋友圈' : '新建朋友圈动态',
              rightText: '发表',
              rightColor: const Color(0xFFFA9D3B),
              onRight: _publish,
            ),
            SizedBox(height: 1, child: ColoredBox(color: dc(0xFFECECEC))),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _contentEdit(),
                    // 原 img_emoji：50×50 padding10 marginRight10（表情入口）
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Image.asset(RImg.iconWechatInputbarFaces,
                              width: 30, height: 30, fit: BoxFit.contain),
                        ),
                      ],
                    ),
                    // 原 recycle_view：type 0/1 显示宫格，type 2 隐藏（showDataByType）
                    if (!_isLink) _imageGrid(),
                    // 原 edt_title/img_link：type 2 显示，其余隐藏
                    if (_isLink) _linkTitle(),
                    SizedBox(height: 10, child: ColoredBox(color: dc(0xFFEEEEED))),
                    _locationRow(),
                    _timeRow(),
                    SizedBox(height: 10, child: ColoredBox(color: dc(0xFFEEEEED))),
                    _senderRow(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contentEdit() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 145),
      padding: const EdgeInsets.all(20),
      child: TextField(
        controller: _textCtrl,
        maxLines: null,
        autofocus: widget.existing == null,
        style: TextStyle(
            fontSize: 15,
            color: dc(0xFF1A1A1A),
            fontFamily: 'SourceHanSans'),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: '输入朋友圈内容，不添加图片即可发送纯文字',
          hintStyle: TextStyle(
              fontSize: 14,
              color: dc(0xFFA7A7A7),
              fontFamily: 'SourceHanSans'),
        ),
      ),
    );
  }

  /// 图片宫格（对标 lz0 + item_wechat_moment_edit_img.xml + GridLayoutManager 3 列）：
  /// tile 100×100 marginVertical5 centerCrop；空位 tile = icon_add_image，
  /// 点空位 → 相册多选追加（≥9 张后无空位）；点已有图 → 相册单选替换该位置；
  /// 右上角 X = icon_vip_tool_close 30×30 padding5
  Widget _imageGrid() {
    final tiles = <Widget>[];
    for (var i = 0; i < _images.length; i++) {
      tiles.add(_gridTile(i));
    }
    // 原 lz0.getItemCount：size>=9 只显示已有，否则追加 1 个加号位
    if (_images.length < 9) {
      tiles.add(_gridTile(-1));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: tiles,
      ),
    );
  }

  Widget _gridTile(int index) {
    final isAdd = index < 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => isAdd ? _addImages() : _replaceImage(index),
      child: Container(
        width: 100,
        height: 100,
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: isAdd
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(RImg.iconAddImage,
                          fit: BoxFit.contain),
                    )
                  : ClipRect(
                      child: Image.file(File(_images[index]),
                          fit: BoxFit.cover),
                    ),
            ),
            if (!isAdd)
              Positioned(
                top: -5,
                left: 75,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _images.removeAt(index)),
                  child: Image.asset(RImg.iconVipToolClose,
                      width: 30, height: 30, fit: BoxFit.contain),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 加号位点击（原 p.onImgAdd(-1) → fc1.getAlbum 多选追加）
  Future<void> _addImages() async {
    try {
      final picked = await ImagePicker().pickMultiImage(maxWidth: 1080, maxHeight: 1080);
      if (picked.isEmpty || !mounted) return;
      setState(() {
        for (final f in picked) {
          if (_images.length >= 9) break;
          _images.add(f.path);
        }
      });
    } catch (_) {
      // 模拟器无相册等异常场景忽略
    }
  }

  /// 已有图点击（原 p.onImgAdd(i) → fc1.getAlbum 单选替换该位置）
  Future<void> _replaceImage(int index) async {
    try {
      final picked = await ImagePicker()
          .pickImage(source: ImageSource.gallery, maxWidth: 1080, maxHeight: 1080);
      if (picked == null || !mounted) return;
      setState(() {
        _images.removeAt(index);
        _images.insert(index, picked.path);
      });
    } catch (_) {
      // 模拟器无相册等异常场景忽略
    }
  }

  Widget _linkTitle() {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            // 原 img_link 60×60 背景D8D8D8 centerCrop，点击（q）→ 相册单选
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                try {
                  final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
                  if (picked == null || !mounted) return;
                  setState(() => _linkPic = picked.path);
                } catch (_) {
                  // 模拟器无相册等异常场景忽略
                }
              },
              child: Container(
                width: 60,
                height: 60,
                color: dc(0xFFD8D8D8),
                child: _linkPic != null
                    ? Image.file(File(_linkPic!), fit: BoxFit.cover)
                    : Image.asset(RImg.iconWechatMomentLinkDefaultImg,
                        width: 60, height: 60, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _linkCtrl,
                maxLines: 2,
                style: TextStyle(
                    fontSize: 14,
                    color: dc(0xFF999999),
                    fontFamily: 'SourceHanSans'),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: '输入链接标题',
                  hintStyle: TextStyle(
                      fontSize: 14,
                      color: dc(0xFF999999),
                      fontFamily: 'SourceHanSans'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 所在位置（对标 edt_address_before/edt_address_after：两个可编辑输入框，
  /// gravity center|right，hint「未选择」，中间 tv_point「・」分隔，右侧箭头 iv_right_1）
  Widget _locationRow() {
    InputDecoration deco(String hint) => InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(
              fontSize: 14,
              color: dc(0xFFA7A7A7),
              fontFamily: 'SourceHanSans'),
        );
    final textStyle = TextStyle(
        fontSize: 14, color: dc(0xFF000000), fontFamily: 'SourceHanSans');
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 15),
          Text('所在位置',
              style: TextStyle(
                  fontSize: 14,
                  color: dc(0xFF000000),
                  fontFamily: 'SourceHanSans')),
          // edt_address_before：marginRight11，右对齐
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 11),
              child: TextField(
                controller: _locBeforeCtrl,
                textAlign: TextAlign.right,
                style: textStyle,
                decoration: deco('未选择'),
              ),
            ),
          ),
          // tv_point 20×20
          SizedBox(
            width: 20,
            child: Center(
              child: Text('・',
                  style: TextStyle(
                      fontSize: 14,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          // edt_address_after：marginHorizontal11，右对齐
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: TextField(
                controller: _locAfterCtrl,
                textAlign: TextAlign.right,
                style: textStyle,
                decoration: deco('未选择'),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: Image.asset(RImg.iconArrawRight,
                width: 6, height: 12, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }

  /// 发布时间（对标 tv_time_text 整行可点：弹 TimeSelectDialog，tv_time 显示
  /// 选中时间 #ffafafaf，marginRight32 → 箭头左侧 11dp 间距）
  Widget _timeRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        showWxTimeSelect(context,
            title: '发布时间',
            mode: 'all',
            initial: _publishTime,
            onSelected: (dt) => setState(() => _publishTime = dt));
      },
      child: SizedBox(
        height: 50,
        child: Padding(
          padding: const EdgeInsets.only(left: 15),
          child: Row(
            children: [
              Text('发布时间',
                  style: TextStyle(
                      fontSize: 14,
                      color: dc(0xFF000000),
                      fontFamily: 'SourceHanSans')),
              const Spacer(),
              Text(_timeText,
                  style: TextStyle(
                      fontSize: 14,
                      color: dc(0xFFAFAFAF),
                      fontFamily: 'SourceHanSans')),
              const SizedBox(width: 11),
              Image.asset(RImg.iconArrawRight,
                  width: 6, height: 12, fit: BoxFit.contain),
              const SizedBox(width: 15),
            ],
          ),
        ),
      ),
    );
  }

  /// 选择发送人（对标 img_0~img_3 + 下方两行文字）：
  /// 左侧「选择通讯录好友」img_0(icon_wechat_select_af，选中后换好友头像)+img_1(radio)；
  /// 右侧「自己发」img_2(radio)+img_3(icon_wechat_default_head_image)
  Widget _senderRow() {
    final hasSender = _sender != null;
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 85),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15, bottom: 15),
            child: Text('选择发送人',
                style: TextStyle(
                    fontSize: 14,
                    color: dc(0xFF000000),
                    fontFamily: 'SourceHanSans')),
          ),
          Row(
            children: [
              // 左侧：选择通讯录好友（img_0 50×50 padding5 + img_1 36×46 padding10/15）
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _chooseSender,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 15),
                      child: SizedBox(
                        width: 50,
                        height: 50,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: hasSender
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: avatarImage(_sender!.avatar,
                                      fit: BoxFit.cover),
                                )
                              : Image.asset(RImg.iconWechatSelectAf,
                                  fit: BoxFit.contain),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 36,
                      height: 46,
                      child: Center(
                        child: Image.asset(
                            hasSender
                                ? RImg.iconWechantSelectFriendSelected
                                : RImg.iconWechantSelectFriendUnselect,
                            width: 16,
                            height: 16,
                            fit: BoxFit.contain),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // 右侧：自己发（img_2 36×46 + img_3 50×50 padding5 marginEnd15）
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _sender = null),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      height: 46,
                      child: Center(
                        child: Image.asset(
                            hasSender
                                ? RImg.iconWechantSelectFriendUnselect
                                : RImg.iconWechantSelectFriendSelected,
                            width: 16,
                            height: 16,
                            fit: BoxFit.contain),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 15),
                      child: SizedBox(
                        width: 50,
                        height: 50,
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Image.asset(RImg.iconWechatDefaultHeadImage,
                              fit: BoxFit.contain),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // 文字行：tv_friend_text start 对齐 img_0(x=15)；「自己发」end 对齐
          // img_3 且 marginRight10 → 距屏右 15+10=25
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Text(hasSender ? _sender!.name : '选择通讯录好友',
                      style: TextStyle(
                          fontSize: 12,
                          color: dc(0xFF000000),
                          fontFamily: 'SourceHanSans')),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 25),
                  child: Text('自己发',
                      style: TextStyle(
                          fontSize: 12,
                          color: dc(0xFF000000),
                          fontFamily: 'SourceHanSans')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 朋友圈配图展示（列表/详情共用，对标 item_wechat_moments.xml cl_pic +
/// MomentsDetailActivity GridLayoutManager 3 列）：
/// 单图 100×100 centerCrop（iv_image minWidth/minHeight 100）；
/// 多图 3 列 79×79（nine_pic 规格）centerCrop，间距 4。
class MomentImagesGrid extends StatelessWidget {
  final List<String> images;
  final EdgeInsetsGeometry margin;
  const MomentImagesGrid({super.key, required this.images, this.margin = const EdgeInsets.only(top: 10)});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();
    final tiles = <Widget>[];
    if (images.length == 1) {
      tiles.add(ClipRect(
          child: SizedBox(
              width: 100,
              height: 100,
              child: momentImage(images.first, fit: BoxFit.cover))));
    } else {
      for (final p in images) {
        tiles.add(ClipRect(
            child: SizedBox(
                width: 79, height: 79, child: momentImage(p, fit: BoxFit.cover))));
      }
    }
    return Padding(
      padding: margin,
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: tiles,
      ),
    );
  }
}

/// 动态配图：asset 或本地文件路径
Widget momentImage(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.startsWith('assets/')) {
    return Image.asset(path, fit: fit);
  }
  return Image.file(File(path), fit: fit);
}

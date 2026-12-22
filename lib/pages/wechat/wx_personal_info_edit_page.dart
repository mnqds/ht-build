import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/wx_profile_store.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 微信「编辑个人信息」页（对应 wei_act_personal_info_edit.xml）
/// 可编辑：头像、昵称、拍一拍、微信号、性别、地址、手机号、签名
class WxPersonalInfoEditPage extends StatefulWidget {
  const WxPersonalInfoEditPage({super.key});

  @override
  State<WxPersonalInfoEditPage> createState() =>
      _WxPersonalInfoEditPageState();
}

class _WxPersonalInfoEditPageState extends State<WxPersonalInfoEditPage> {
  late final TextEditingController _name;
  late final TextEditingController _pat;
  late final TextEditingController _wxId;
  late final TextEditingController _region;
  late final TextEditingController _phone;
  late final TextEditingController _sign;
  String _gender = '男';
  late String _avatar;

  @override
  void initState() {
    super.initState();
    final p = WxProfileStore.instance;
    _name = TextEditingController(text: p.name);
    _pat = TextEditingController(text: p.pat);
    _wxId = TextEditingController(text: p.wxId);
    _region = TextEditingController(text: p.region);
    _phone = TextEditingController(text: p.phone);
    _sign = TextEditingController(text: p.sign);
    _gender = p.gender;
    _avatar = p.avatar;
  }

  @override
  void dispose() {
    _name.dispose();
    _pat.dispose();
    _wxId.dispose();
    _region.dispose();
    _phone.dispose();
    _sign.dispose();
    super.dispose();
  }

  /// 对标 PersonalInfoEditActivity.saveCurrWechat：
  /// 昵称空→「请输入昵称」；头像空→「请选择头像」；微信号空→「请输入微信号」
  void _save() {
    if (_name.text.trim().isEmpty) {
      showAppToast(context, '请输入昵称');
      return;
    }
    if (_avatar.isEmpty) {
      showAppToast(context, '请选择头像');
      return;
    }
    if (_wxId.text.trim().isEmpty) {
      showAppToast(context, '请输入微信号');
      return;
    }
    final p = WxProfileStore.instance;
    p.setName(_name.text.trim());
    p.setPat(_pat.text.trim());
    p.setWxId(_wxId.text.trim());
    p.setRegion(_region.text.trim());
    p.setPhone(_phone.text.trim());
    p.setSign(_sign.text.trim());
    p.setGender(_gender);
    p.setAvatar(_avatar);
    Navigator.of(context).pop();
  }

  /// 对标 r0 点击 → SelectPictureDialog（dialog_select_picture.xml）：
  /// 贴底白色弹窗，相册/拍照/取消 三行 50dp，17sp #333333，1dp #EEEEEE 分隔线
  void _showSelectPictureDialog() {
    showAppSheet(
      context: context,
      backgroundColor: dcCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _picSheetItem('相册', () async {
            Navigator.pop(ctx);
            try {
              final picked = await ImagePicker()
                  .pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
              if (picked != null && mounted) setState(() => _avatar = picked.path);
            } catch (_) {
              // 模拟器无相册等异常场景忽略
            }
          }),
          Container(height: 1, color: dc(0xFFEEEEEE)),
          _picSheetItem('拍照', () async {
            Navigator.pop(ctx);
            try {
              final picked = await ImagePicker()
                  .pickImage(source: ImageSource.camera, maxWidth: 512, maxHeight: 512);
              if (picked != null && mounted) setState(() => _avatar = picked.path);
            } catch (_) {
              // 模拟器无相机等异常场景忽略
            }
          }),
          Container(height: 1, color: dc(0xFFEEEEEE)),
          _picSheetItem('取消', () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  Widget _picSheetItem(String label, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                fontSize: 17,
                color: dc(0xFF333333),
                fontFamily: 'SourceHanSans')),
      ),
    );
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
              title: '编辑个人信息',
              rightText: '保存',
              rightColor: dc(0xFF181818),
              titleColor: dc(0xFF181818),
              bg: const Color(0xFF42CAC1),
              onRight: _save,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _avatarRow(),
                    _editRow('昵称', _name),
                    _editRow('拍一拍', _pat),
                    _editRow('微信号', _wxId),
                    _genderRow(),
                    _editRow('地址', _region),
                    _editRow('手机号', _phone),
                    _editRow('签名', _sign),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 原 wei_act_personal_info_edit.xml：整行可点（r0）→ SelectPictureDialog；
  /// 头像 55×55，Glide 加载 RoundedCorners 6dp
  Widget _avatarRow() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _showSelectPictureDialog,
      child: Container(
        height: 74,
        color: dcCard,
        padding: const EdgeInsets.only(left: 15, right: 18),
        child: Row(
          children: [
            Text('头像',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF222222),
                    fontFamily: 'SourceHanSans')),
            const Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: avatarImage(_avatar, width: 55, height: 55),
            ),
            const SizedBox(width: 8),
            SecureImage.asset(RImg.iconArrawRight,
                width: 6, height: 12, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }

  Widget _editRow(String label, TextEditingController ctrl) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 1),
      color: dcCard,
      padding: const EdgeInsets.only(left: 15, right: 18),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF222222),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: TextField(
              controller: ctrl,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: 17,
                  color: dc(0xFF222222),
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

  Widget _genderRow() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(top: 1),
      color: dcCard,
      padding: const EdgeInsets.only(left: 15, right: 18),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text('性别',
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF222222),
                    fontFamily: 'SourceHanSans')),
          ),
          Expanded(
            child: Text(_gender,
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: 17,
                    color: dc(0xFF222222),
                    fontFamily: 'SourceHanSans')),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final v = await showAppDialog<String>(
                context: context,
                builder: (ctx) => Dialog(
                  backgroundColor: dcCard,
                  surfaceTintColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  insetPadding: const EdgeInsets.symmetric(horizontal: 60),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final g in const ['男', '女'])
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop(g),
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      color: g == '男'
                                          ? dc(0xFFE5E5E5)
                                          : Colors.transparent)),
                            ),
                            child: Text(g,
                                style: TextStyle(
                                    fontSize: 17,
                                    color: dc(0xFF222222),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                    ],
                  ),
                ),
              );
              if (v != null) setState(() => _gender = v);
            },
            child: SecureImage.asset(RImg.iconArrawRight,
                width: 6, height: 12, fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}

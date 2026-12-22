import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_new_edit_dialog.dart';
import '../../res/secure_assets.dart';

/// 身份信息（原版星图 MuMu 实测 2026-12-19）：
/// 导航 #EAEAEA 高 71.7 标题「身份信息」18sp Medium；页面 bg #EDEDED；
/// 白色第一组 3 行（各 55.3dp）：实名认证状态 → 已认证(**思) / 个人信息 → 已完善 + 箭头 /
/// 证件照片 → 已上传（值 17sp #7F7F7F，右 15.3-15.7，分割线左 15）；间隔 9dp；
/// 白色独立行「更新实名」55dp；底部居中「客服中心」15sp Medium #576B95 + 「本服务由财付通提供」12sp #999。
/// 修改数据：点击实名认证状态/更新实名可修改姓名与身份证号（已认证掩码联动）；
/// 点击个人信息可修改姓名/性别/地区/手机号。
class WxIdentityInformationPage extends StatefulWidget {
  const WxIdentityInformationPage({super.key});

  @override
  State<WxIdentityInformationPage> createState() =>
      _WxIdentityInformationPageState();
}

class _WxIdentityInformationPageState extends State<WxIdentityInformationPage> {
  String _realName = '思';
  String _idNo = '';
  String _gender = '男';
  String _region = '广东 深圳';
  String _phone = '';

  String get _masked {
    if (_realName.isEmpty) return '**';
    final last = _realName.substring(_realName.length - 1);
    return '**$last';
  }

  Future<void> _editIdentity({bool update = false}) async {
    HapticFeedback.selectionClick();
    final name = await showWxSimpleEditDialog(
      context,
      title: '姓名',
      initial: _realName,
      hint: '请输入真实姓名',
      maxLength: 20,
      validator: (t) => t.trim().isNotEmpty,
    );
    if (name == null || !mounted) return;
    final id = await showWxSimpleEditDialog(
      context,
      title: '身份证号',
      initial: _idNo,
      hint: '请输入身份证号',
      maxLength: 18,
      validator: (t) => t.trim().length >= 6,
    );
    if (id == null || !mounted) return;
    setState(() {
      _realName = name.trim();
      _idNo = id.trim();
    });
    showAppToast(context, update ? '已更新实名信息' : '实名信息已更新');
  }

  Future<void> _editProfile() async {
    HapticFeedback.selectionClick();
    final name = await showWxSimpleEditDialog(
      context,
      title: '姓名',
      initial: _realName,
      maxLength: 20,
      validator: (t) => t.trim().isNotEmpty,
    );
    if (name == null || !mounted) return;
    final gender = await showWxSimpleEditDialog(
      context,
      title: '性别',
      initial: _gender,
      maxLength: 1,
      validator: (t) => t.trim() == '男' || t.trim() == '女',
    );
    if (gender == null || !mounted) return;
    final region = await showWxSimpleEditDialog(
      context,
      title: '地区',
      initial: _region,
      maxLength: 20,
      validator: (t) => t.trim().isNotEmpty,
    );
    if (region == null || !mounted) return;
    final phone = await showWxSimpleEditDialog(
      context,
      title: '手机号',
      initial: _phone,
      hint: '请输入手机号',
      keyboardType: TextInputType.phone,
      maxLength: 11,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (t) => t.trim().length == 11,
    );
    if (phone == null || !mounted) return;
    setState(() {
      _realName = name.trim();
      _gender = gender.trim();
      _region = region.trim();
      _phone = phone.trim();
    });
    showAppToast(context, '个人信息已更新');
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dc(0xFFEDEDED),
        body: Column(
          children: [
            ColoredBox(
              color: dc(0xFFEAEAEA),
              child: Column(
                children: [
                  StatusBarSpacer(color: dc(0xFFEAEAEA)),
                  SizedBox(
                    height: 47.7,
                    child: Stack(
                      children: [
                        Center(
                          child: Text('身份信息',
                              style: TextStyle(
                                  fontSize: 18,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: dc(0xFF191919),
                                  fontFamily: 'SourceHanSans')),
                        ),
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              Navigator.maybePop(context);
                            },
                            child: Container(
                              width: 52,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 16),
                              child: SecureImage.asset(RImg.wxNavBack,
                                  width: 21, height: 21, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ColoredBox(
              color: dcCard,
              child: Column(
                children: [
                  _row('实名认证状态', '已认证($_masked)',
                      showDivider: true, onTap: _editIdentity),
                  _row('个人信息', '已完善',
                      chevron: true,
                      onTap: _editProfile),
                  _row('证件照片', '已上传',
                      showDivider: false,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        showAppToast(context, '证件照片已上传');
                      }),
                ],
              ),
            ),
            Container(height: 9, color: dc(0xFFEDEDED)),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _editIdentity(update: true),
              child: Container(
                height: 55,
                color: dcCard,
                padding: const EdgeInsets.only(left: 15),
                alignment: Alignment.centerLeft,
                child: Text('更新实名',
                    style: TextStyle(
                        fontSize: 17,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: dc(0xFF191919),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      showAppToast(context, '客服中心（模拟）');
                    },
                    child: Text('客服中心',
                        style: TextStyle(
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                            color: dc(0xFF576B95),
                            fontFamily: 'SourceHanSans')),
                  ),
                  const SizedBox(height: 18.5),
                  Text('本服务由财付通提供',
                      style: TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          color: dc(0xFF999999),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 24.1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value,
      {bool chevron = false,
      bool showDivider = true,
      VoidCallback? onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 55.3,
        color: dcCard,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 15, right: chevron ? 12.3 : 15.3),
              child: Row(
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF191919),
                          fontFamily: 'SourceHanSans')),
                  const Spacer(),
                  Text(value,
                      style: TextStyle(
                          fontSize: 17,
                          height: 1.4,
                          color: dc(0xFF7F7F7F),
                          fontFamily: 'SourceHanSans')),
                  if (chevron) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.chevron_right,
                        size: 17, color: dc(0xFFB2B2B2)),
                  ],
                ],
              ),
            ),
            if (showDivider)
              Positioned(
                left: 15,
                right: 0,
                bottom: 0,
                child: SizedBox(
                    height: 0.5, child: ColoredBox(color: dc(0xFFE5E5E5))),
              ),
          ],
        ),
      ),
    );
  }
}

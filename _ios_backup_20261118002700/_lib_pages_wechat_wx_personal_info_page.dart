import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/wx_profile_store.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_mine_qrcode_page.dart';
import 'wx_personal_info_edit_page.dart';

/// 微信"个人信息"查看页（对应 wei_act_personal_info.xml）
class WxPersonalInfoPage extends StatelessWidget {
  const WxPersonalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      child: Scaffold(
        backgroundColor: dcPageBg,
        body: Column(
          children: [
            StatusBarSpacer(color: dcPageBg),
            _titleBar(context),
            Expanded(
              child: ListenableBuilder(
                listenable: WxProfileStore.instance,
                builder: (context, _) => _body(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 41,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: Text('个人信息',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: dc(0xFF171717),
                    fontFamily: 'SourceHanSans')),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Container(
                width: 50,
                height: 41,
                margin: const EdgeInsets.only(left: 10),
                padding: const EdgeInsets.all(10),
                child: Image.asset(da(RImg.icBack),
                    width: 18, height: 18, fit: BoxFit.contain),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final p = WxProfileStore.instance;
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            color: dcCard,
            child: Column(
              children: [
                _avatarRow(context, p.avatar),
                const _Divider(),
                _infoRow(context, '名字', p.name,
                    onTap: () => _openEdit(context)),
                const _Divider(),
                _infoRow(context, '性别', p.gender, onTap: () => _openEdit(context)),
                const _Divider(),
                _infoRow(context, '地区', p.region,
                    onTap: () => _openEdit(context)),
                const _Divider(),
                _infoRow(context, '手机号', p.phone,
                    onTap: () => _openEdit(context)),
                const _Divider(),
                _infoRow(context, '微信号', p.wxId,
                    onTap: () => _openEdit(context)),
              ],
            ),
          ),
          Container(
            color: dcCard,
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                _infoRow(context, '我的二维码', null, hasQr: true,
                    onTap: () => Navigator.of(context).push(AppPageRoute(
                        builder: (_) => const WxMineQrcodePage()))),
              ],
            ),
          ),
          Container(
            color: dcCard,
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                _infoRow(context, '拍一拍', p.pat,
                    onTap: () => _openEdit(context)),
                const _Divider(),
                _infoRow(context, '签名', p.sign,
                    onTap: () => _openEdit(context)),
              ],
            ),
          ),
          Container(
            color: dcCard,
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                _infoRow(context, '来电铃声', null,
                    onTap: () => _todo(context, '来电铃声')),
              ],
            ),
          ),
          Container(
            color: dcCard,
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                _infoRow(context, '我的地址', null,
                    onTap: () => _todo(context, '我的地址')),
                const _Divider(),
                _infoRow(context, '我的发票抬头', null,
                    onTap: () => _todo(context, '我的发票抬头')),
              ],
            ),
          ),
          Container(
            color: dcCard,
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                _infoRow(context, '微信豆', null,
                    onTap: () => _todo(context, '微信豆')),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _avatarRow(BuildContext context, String avatar) {
    // 原 PersonalInfoActivity：ll_icon 整块（头像/名字/性别/地区/手机号/微信号）点击 → 编辑页
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openEdit(context),
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 15),
            Expanded(
              child: Text('头像',
                  style: TextStyle(
                      fontSize: 16,
                      color: dc(0xFF222222),
                      fontFamily: 'SourceHanSans')),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: avatarImage(avatar, width: 30, height: 30),
            ),
            const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(right: 18),
              child: _Arrow(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String? value,
      {bool hasQr = false, required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 15),
            Text(label,
                style: TextStyle(
                    fontSize: 16,
                    color: dc(0xFF222222),
                    fontFamily: 'SourceHanSans')),
            Expanded(
              child: value != null
                  ? Text(value,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 16,
                          color: dc(0xFF868686),
                          fontFamily: 'SourceHanSans'))
                  : const SizedBox.shrink(),
            ),
            if (hasQr)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Image.asset(RImg.iconWechatQrCode,
                    width: 17, height: 17, fit: BoxFit.contain),
              ),
            if (value != null || hasQr) const SizedBox(width: 8),
            const Padding(
              padding: EdgeInsets.only(right: 18),
              child: _Arrow(),
            ),
          ],
        ),
      ),
    );
  }

  void _openEdit(BuildContext context) {
    HapticFeedback.selectionClick();
    Navigator.of(context)
        .push(AppPageRoute(builder: (_) => const WxPersonalInfoEditPage()));
  }

  void _todo(BuildContext context, String t) {
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$t（模拟页面）',
          style: const TextStyle(fontFamily: 'SourceHanSans')),
      duration: const Duration(milliseconds: 700),
    ));
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow();
  @override
  Widget build(BuildContext context) {
    return Image.asset(RImg.iconArrawRight,
        width: 6, height: 12, fit: BoxFit.contain);
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.only(left: 15),
      color: dc(0xFFD5D5D5),
    );
  }
}

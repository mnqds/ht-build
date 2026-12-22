import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/zfb_xiaohebao_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../../widgets/common/wx_dialogs.dart' show showWxBottomMenu;
import '../../widgets/common/wx_edit_dialog.dart' show showZfbEditDialog;
import 'zfb_pay_widgets.dart';
import 'zfb_scale.dart';
import '../../res/app_transitions.dart';
import '../../res/secure_assets.dart';

/// 根据路径加载图片：assets 路径走 Image.asset，本地文件路径走 Image.file
Widget _hebaoImg(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.isEmpty) return Container(color: const Color(0xFFCCCCCC));
  if (path.startsWith('assets/')) return SecureImage.asset(path, fit: fit);
  return Image.file(File(path), fit: fit);
}

/// 支付宝小荷包页（对标晒一晒 APK 小荷包模块）。
/// 三个 tab：小荷包 / 荷包付 / 荷包圈。
class ZfbXiaoHeBaoPage extends StatefulWidget {
  const ZfbXiaoHeBaoPage({super.key});

  @override
  State<ZfbXiaoHeBaoPage> createState() => _ZfbXiaoHeBaoPageState();
}

class _ZfbXiaoHeBaoPageState extends State<ZfbXiaoHeBaoPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFEDEDF5),
          body: Column(
            children: [
              const StatusBarSpacer(color: Color(0xFFEDEDF5)),
              _titleBar(context),
              Expanded(
                child: Container(
                  color: const Color(0xFFEDEDF5),
                  child: _tabBody(),
                ),
              ),
              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ===== 顶栏：‹ 支付宝小荷包  ⋯ ◎ =====
  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.maybePop(context),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SecureImage.asset(RImg.iconAlipayTitlebarBackBtnWhite,
                        width: 20,
                        height: 20,
                        color: const Color(0xFF333333),
                        fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 2),
                const Text('支付宝小荷包',
                    style: TextStyle(
                        fontSize: 17,
                        color: Color(0xFF333333),
                        fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onMore(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SecureImage.asset(RImg.alipayCommonGengduo,
                        width: 22,
                        height: 12,
                        color: const Color(0xFF333333),
                        fit: BoxFit.contain),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onMore(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SecureImage.asset(RImg.alipayCommonFanhui,
                        width: 20,
                        height: 20,
                        color: const Color(0xFF333333),
                        fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onMore(BuildContext context) {
    showWxBottomMenu(context, items: const [
      '修改小荷包名称',
      '自定义支付宝小荷包金额',
      '自定义到账金额',
      '小荷包收益',
      '清空全部荷包',
    ], onSelected: (i) {
      if (i == 4) {
        _confirmClearAll(context);
      } else {
        showAppToast(context, '功能开发中');
      }
    });
  }

  void _confirmClearAll(BuildContext context) {
    showZfbConfirmDialog(context,
        content: '将会清空你小荷包所有数据生成新的样式？',
        sureText: '清空', onSure: () {
      showZfbConfirmDialog(context,
          content: '您的所有荷包将被清空，所有信息均存在本地无法恢复，请再次确认？',
          sureText: '确认清空', onSure: () {
        ZfbXiaohebaoStore.instance.clearAll();
      });
    });
  }

  // ===== tab 内容 =====
  Widget _tabBody() {
    switch (_tab) {
      case 0:
        return _hebaoList();
      case 1:
        return _hebaoPay();
      case 2:
        return _hebaoQuan();
      default:
        return const SizedBox.shrink();
    }
  }

  // ===== tab1: 小荷包列表 =====
  Widget _hebaoList() {
    return ListenableBuilder(
      listenable: ZfbXiaohebaoStore.instance,
      builder: (_, __) {
        final list = ZfbXiaohebaoStore.instance.list;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 12, bottom: 20),
          child: Column(
            children: [
              ...list.asMap().entries.map((e) => _hebaoCard(e.key, e.value)),
              _newCard(),
              const SizedBox(height: 14),
              const Text('本服务由支付宝（杭州）信息技术有限公司提供',
                  style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFCCCCCC),
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        );
      },
    );
  }

  Widget _hebaoCard(int index, Hebao h) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      height: 146,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 背景照片
          Positioned.fill(child: _hebaoImg(h.bg, fit: BoxFit.cover)),
          // 顶栏：emoji + 标题
          Positioned(
            left: 14,
            top: 14,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(h.emoji, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 6),
                Text(h.name,
                    style: const TextStyle(
                        fontSize: 17,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans',
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          // 右上头像组 + 红心
          Positioned(
            right: 12,
            top: 14,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _avatar(h.avatars.isNotEmpty ? h.avatars[0] : ''),
                Transform.translate(
                  offset: const Offset(-6, 0),
                  child: _heart(),
                ),
                Transform.translate(
                  offset: const Offset(-12, 0),
                  child: _avatar(h.avatars.length > 1 ? h.avatars[1] : ''),
                ),
              ],
            ),
          ),
          // 左下金额
          Positioned(
            left: 14,
            bottom: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 2),
                  child: Text('¥',
                      style: TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                          fontFamily: 'AlipayNumber')),
                ),
                const SizedBox(width: 2),
                Text(ZfbXiaohebaoStore.fmtMoney(h.cents),
                    style: const TextStyle(
                        fontSize: 28,
                        color: Colors.white,
                        fontFamily: 'AlipayNumber',
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          // 右下两个半透明白圆按钮
          Positioned(
            right: 10,
            bottom: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _circleBtn(RImg.xhbSaoyisao, onTap: () => showAppToast(context, '扫一扫')),
                const SizedBox(width: 10),
                _circleBtn(RImg.xhbErweima, onTap: () => showAppToast(context, '收款码')),
              ],
            ),
          ),
          // 点击卡片：长按菜单
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => showAppToast(context, '点击荷包'),
              onLongPress: () => _cardMenu(index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(String path) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: _hebaoImg(path, fit: BoxFit.cover),
    );
  }

  Widget _heart() {
    return SecureImage.asset(RImg.xhbAixin, width: 12, height: 12, fit: BoxFit.contain);
  }

  Widget _circleBtn(String asset, {required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: SecureImage.asset(asset,
            width: 18,
            height: 18,
            color: const Color(0xFF333333),
            fit: BoxFit.contain),
      ),
    );
  }

  void _cardMenu(int index) {
    showWxBottomMenu(context, items: const [
      '修改小荷包名称',
      '自定义支付宝小荷包金额',
      '自定义到账金额',
      '小荷包收益',
      '换卡片背景',
      '换头像1',
      '换头像2',
      '删除头像',
      '删除此荷包',
    ], onSelected: (i) async {
      final store = ZfbXiaohebaoStore.instance;
      switch (i) {
        case 0:
          final r = await showZfbEditDialog(context,
              title: '修改小荷包名称',
              initial: store.list[index].name,
              hint: '请输入名称');
          if (r != null) store.rename(index, r);
          break;
        case 1:
          final r = await showZfbEditDialog(context,
              title: '自定义支付宝小荷包金额',
              hint: '请输入金额',
              appendColon: false,
              keyboardType: const TextInputType.numberWithOptions(decimal: true));
          if (r != null) {
            final ok = store.setMoney(index, r);
            if (!mounted) return;
            if (!ok) showAppToast(context, '输入金额有误');
          }
          break;
        case 2:
          final r = await showZfbEditDialog(context,
              title: '自定义到账金额',
              hint: '请输入到账金额',
              appendColon: false,
              keyboardType: const TextInputType.numberWithOptions(decimal: true));
          if (r != null) {
            final ok = store.addMoney(index, r);
            if (!mounted) return;
            if (!ok) showAppToast(context, '输入金额有误');
          }
          break;
        case 3:
          final r = await showZfbEditDialog(context,
              title: '小荷包收益',
              hint: '请输入收益金额',
              appendColon: false,
              keyboardType: const TextInputType.numberWithOptions(decimal: true));
          if (r != null) {
            final ok = store.setIncome(index, r);
            if (!mounted) return;
            if (!ok) showAppToast(context, '输入金额有误');
          }
          break;
        case 4:
          _pickBg(index);
          break;
        case 5:
          _pickAvatar(index, 0);
          break;
        case 6:
          _pickAvatar(index, 1);
          break;
        case 7:
          store.removeAvatar(index);
          break;
        case 8:
          showZfbConfirmDialog(context,
              content: '确认删除此荷包？', sureText: '删除', onSure: () => store.removeAt(index));
          break;
      }
    });
  }

  void _pickBg(int index) {
    showAppSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _galleryBtn(() async {
            final picked = await ImagePicker()
                .pickImage(source: ImageSource.gallery);
            if (picked != null) {
              ZfbXiaohebaoStore.instance.setBg(index, picked.path);
              if (mounted) Navigator.pop(context);
            }
          }),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Flexible(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: kHebaoBgOptions.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  ZfbXiaohebaoStore.instance.setBg(index, kHebaoBgOptions[i]);
                  Navigator.pop(context);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SecureImage.asset(kHebaoBgOptions[i], fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _pickAvatar(int index, int avatarIndex) {
    showAppSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _galleryBtn(() async {
            final picked = await ImagePicker()
                .pickImage(source: ImageSource.gallery);
            if (picked != null) {
              ZfbXiaohebaoStore.instance
                  .setAvatar(index, avatarIndex, picked.path);
              if (mounted) Navigator.pop(context);
            }
          }),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Flexible(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: kHebaoAvatarOptions.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  ZfbXiaohebaoStore.instance
                      .setAvatar(index, avatarIndex, kHebaoAvatarOptions[i]);
                  Navigator.pop(context);
                },
                child: ClipOval(
                  child: SecureImage.asset(kHebaoAvatarOptions[i], fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 「从相册选择」按钮
  Widget _galleryBtn(VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        alignment: Alignment.center,
        child: const Text('从相册选择',
            style: TextStyle(
                fontSize: 15,
                color: Color(0xFF1678FC),
                fontFamily: 'SourceHanSans')),
      ),
    );
  }

  // ===== 新建小荷包白卡 =====
  Widget _newCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final r = await showZfbEditDialog(context,
            title: '新建荷包',
            hint: '请输入荷包名称',
            appendColon: false);
        if (r != null) {
          ZfbXiaohebaoStore.instance.addHebao(r);
        }
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.add, size: 18, color: Color(0xFF999999)),
            SizedBox(width: 10),
            Text('新建小荷包',
                style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF333333),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }

  // ===== tab2: 荷包付 =====
  Widget _hebaoPay() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SecureImage.asset(RImg.xhbFujinhb, width: 200, fit: BoxFit.contain),
          const SizedBox(height: 16),
          const Text('荷包付',
              style: TextStyle(
                  fontSize: 17,
                  color: Color(0xFF999999),
                  fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  // ===== tab3: 荷包圈 =====
  Widget _hebaoQuan() {
    return const Center(
      child: Text('荷包圈',
          style: TextStyle(
              fontSize: 17,
              color: Color(0xFF999999),
              fontFamily: 'SourceHanSans')),
    );
  }

  // ===== 底部 tab 栏 =====
  Widget _bottomBar() {
    return Container(
      color: Colors.white,
      height: 56,
      child: Row(
        children: [
          _tabItem(0, RImg.xhbTab1, '小荷包'),
          _tabItem(1, RImg.xhbTab2, '荷包付'),
          _tabItem(2, RImg.xhbTab3, '荷包圈'),
        ],
      ),
    );
  }

  Widget _tabItem(int idx, String icon, String label) {
    final sel = _tab == idx;
    final color = sel ? const Color(0xFF333333) : const Color(0xFF999999);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = idx),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SecureImage.asset(icon,
                width: 28,
                height: 28,
                color: sel ? null : color,
                fit: BoxFit.contain),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    fontSize: 10.5,
                    color: color,
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/zfb_theme_store.dart';
import '../../widgets/common/ui.dart';
import '../../res/secure_assets.dart';

/// 理财师名字修改弹窗（原版样式：19/w700 标题 + #F4F4F5 输入框 + 取消/确认#2196F3）
Future<void> showAdvisorNameDialog(BuildContext context) async {
  final store = ZfbThemeStore.instance;
  final ctrl = TextEditingController(text: store.blackAdvisorName);
  final result = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 26),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: SizedBox(
          width: 308,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              const Text('修改理财师名字',
                  style: TextStyle(
                      fontSize: 19,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111111),
                      fontFamily: 'PingFangSC')),
              const SizedBox(height: 20),
              Container(
                height: 40,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.only(left: 10, right: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        autofocus: true,
                        style: const TextStyle(
                            fontSize: 16.5,
                            height: 1.0,
                            color: Color(0xFF111111),
                            fontFamily: 'SourceHanSans'),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (_) => setSt(() {}),
                      ),
                    ),
                    if (ctrl.text.isNotEmpty)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          ctrl.clear();
                          setSt(() {});
                        },
                        child: Container(
                          width: 17,
                          height: 17,
                          decoration: const BoxDecoration(
                            color: Color(0xFFBDBDBD),
                            shape: BoxShape.circle,
                          ),
                          child:
                              const Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(height: 0.6, color: const Color(0xFFE8E8E8)),
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx),
                        child: const Center(
                          child: Text('取消',
                              style: TextStyle(
                                  fontSize: 18,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF111111),
                                  fontFamily: 'PingFangSC')),
                        ),
                      ),
                    ),
                    Container(width: 0.6, height: 52, color: const Color(0xFFE8E8E8)),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.pop(ctx, ctrl.text.trim()),
                        child: const Center(
                          child: Text('确认',
                              style: TextStyle(
                                  fontSize: 18,
                                  height: 1.0,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2196F3),
                                  fontFamily: 'PingFangSC')),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }),
  );
  if (result != null && result.isNotEmpty) {
    store.setAdvisor(name: result);
  }
}

/// 理财师头像修改：可选内置卡通头像或从相册选择
Future<void> showAdvisorAvatarSheet(BuildContext context) async {
  final store = ZfbThemeStore.instance;
  const avatars = [
    'assets/img/xingtu_ali_wealth_advisor-cartoon-1.jpg',
    'assets/img/xingtu_ali_wealth_advisor-cartoon-2.jpg',
    'assets/img/xingtu_ali_wealth_advisor-cartoon-3.jpg',
    'assets/img/xingtu_ali_wealth_advisor-cartoon-4.jpg',
    'assets/img/xingtu_ali_wealth_advisor-cartoon-5.jpg',
    'assets/img/xingtu_ali_wealth_advisor-cartoon-6.jpg',
  ];
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('更换理财师头像',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111111))),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final a in avatars)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      store.setAdvisor(avatar: a);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: store.blackAdvisorAvatar == a
                              ? const Color(0xFFCBA269)
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipOval(
                        child: SecureImage.asset(a, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    final picked = await ImagePicker()
                        .pickImage(source: ImageSource.gallery, maxWidth: 600);
                    if (picked != null) {
                      store.setAdvisor(avatar: picked.path);
                      if (ctx.mounted) Navigator.pop(ctx);
                    }
                  },
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF4F4F5),
                    ),
                    child: const Icon(Icons.add_a_photo_outlined,
                        size: 24, color: Color(0xFF7A7A7E)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(ctx),
                child: const Center(
                  child: Text('取消',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF111111))),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// 统一头像组件（支持 assets 与相册本地文件）
Widget advisorAvatar(String path,
    {double? width, double? height, BoxFit fit = BoxFit.cover}) {
  return avatarImage(path, width: width, height: height, fit: fit);
}

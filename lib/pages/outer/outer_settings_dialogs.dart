import 'package:flutter/material.dart';

/// 外层设置项通用确认弹窗（谨慎操作 / 检查更新等）。
Future<bool?> showOuterConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 102),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 20, 14, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF171717),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 12),
            Text(message,
                style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: Color(0xFF4A4A4A),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 14),
            _primaryButton(confirmText, () => Navigator.of(context).pop(true)),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => Navigator.of(context).pop(false),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('取消',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF171717),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// 设置应用锁密码：4 位或 6 位数字。
Future<String?> showOuterAppLockDialog(BuildContext context) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 102),
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 20, 14, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('设置应用锁密码',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF171717),
                    fontFamily: 'SourceHanSans')),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: const TextStyle(fontSize: 13, fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                hintText: '请输入4/6位数密码',
                counterText: '',
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                border: InputBorder.none,
                filled: true,
                fillColor: Color(0xFFF5F5F5),
              ),
            ),
            const SizedBox(height: 12),
            _primaryButton('确认', () {
              final v = controller.text.trim();
              if (v.length == 4 || v.length == 6) {
                Navigator.of(context).pop(v);
              }
            }),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('取消',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF171717),
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _primaryButton(String text, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF203A44),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFamily: 'SourceHanSans')),
    ),
  );
}

/// 退出登录底部弹窗。
Future<bool?> showOuterLogoutSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 14),
          const Text('确认退出当前手机账号吗？',
              style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF9A9A9A),
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => Navigator.of(context).pop(true),
            child: Container(
              height: 38.3,
              alignment: Alignment.center,
              child: const Text('退出登录',
                  style: TextStyle(
                      fontSize: 15.5,
                      color: Color(0xFFFF3B30),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          Container(height: 8, color: const Color(0xFFF2F2F2)),
          InkWell(
            onTap: () => Navigator.of(context).pop(false),
            child: Container(
              height: 50,
              alignment: Alignment.center,
              child: const Text('取消',
                  style: TextStyle(
                      fontSize: 15.5,
                      color: Color(0xFF171717),
                      fontFamily: 'SourceHanSans')),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    ),
  );
}

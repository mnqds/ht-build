import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/dark_colors.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'wx_add_friend_form_page.dart';
import 'wx_create_dialogs.dart';
import 'wx_pay_qrcode_page.dart';
import 'wx_pay_sub_pages.dart';
import '../../res/secure_assets.dart';

/// 微信右上角 ⊕ 气泡菜单（原版星图实测）：
/// 深灰 #424242 面板 x 右 7.7 / 宽 172 / 顶部 76.3dp（含 5.3dp 小三角指向 ⊕），
/// 4 行各 56.3dp：发起群聊 / 添加朋友 / 扫一扫 / 收付款。
Future<void> showWxPlusMenu(BuildContext context) async {
  HapticFeedback.selectionClick();
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'menu',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 100),
    pageBuilder: (ctx, _, __) {
      Widget row(String icon, String text, VoidCallback onTap) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.of(ctx).pop();
            onTap();
          },
          child: SizedBox(
            height: 56.3,
            child: Stack(
              children: [
                Positioned(
                  left: 13.7,
                  top: 0,
                  bottom: 0,
                  child: Center(
                      child: SecureImage.asset(icon,
                          width: 32, height: 32, fit: BoxFit.contain)),
                ),
                Positioned(
                  left: 54.7,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Text(text,
                        style: const TextStyle(
                            fontSize: 17,
                            height: 1.0,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            fontFamily: 'SourceHanSans')),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned(
              top: 71,
              right: 7.7,
              width: 172,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 5.3,
                    width: 172,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 147.3,
                          child: CustomPaint(
                            size: const Size(16, 5.3),
                            painter: _PlusCaretPainter(dc(0xFF424242)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 225.3,
                    decoration: BoxDecoration(
                      color: dc(0xFF424242),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        row(RImg.wxPlusGroup, '发起群聊', () {
                          showCreateGroupDialog(context);
                        }),
                        row(RImg.wxPlusAddFriend, '添加朋友', () {
                          Navigator.of(context).push(AppPageRoute(
                              builder: (_) => const WxAddFriendFormPage()));
                        }),
                        row(RImg.wxPlusScan, '扫一扫', () {
                          Navigator.of(context).push(AppPageRoute(
                              builder: (_) => const WxScanPage()));
                        }),
                        row(RImg.wxPlusPay, '收付款', () {
                          Navigator.of(context).push(AppPageRoute(
                              builder: (_) => const WxPayQrcodePage()));
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _PlusCaretPainter extends CustomPainter {
  final Color color;
  _PlusCaretPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _PlusCaretPainter oldDelegate) =>
      oldDelegate.color != color;
}

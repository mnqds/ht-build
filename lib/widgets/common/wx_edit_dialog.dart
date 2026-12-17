import 'package:flutter/material.dart';

import '../../res/dark_colors.dart';
import '../../res/app_transitions.dart';
import '../../widgets/common/ui.dart';

/// 微信风格"修改数据"弹窗（对应 dialog_edit_name.xml / dialog_edit_double.xml）。
/// 白底 16dp 圆角，输入框 + 取消/确定按钮。
Future<String?> showWxEditTextDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
  /// 非空时：确定时若输入为空/纯空白，则提示该文案且不关闭弹窗
  /// （对标原 EditNameDialog「姓名不能为空」）。
  String? emptyToast,
  /// 标题后是否自动追加半角冒号（原姓名窗标题自带全角「姓名：」→ false）。
  bool appendColon = true,
  /// 键盘类型（默认文本）。传 [TextInputType.number] 等可限制输入。
  TextInputType? keyboardType,
  /// 确定前校验（对标原弹窗：解析失败时不关闭弹窗、不提示）。
  /// 返回 false 则不关闭弹窗。
  bool Function(String text)? confirmValidator,
}) {
  final controller = TextEditingController(text: initial);
  return showAppDialog<String>(
    context: context,
    // 原版弹层入场更明显：从 0.86 放大到 1.0，约 200ms 缓出
    scaleFrom: 0.86,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOutCubic,
    builder: (ctx) {
      return Dialog(
        backgroundColor: dcCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                height: 35,
                decoration: BoxDecoration(
                  border: Border.all(color: dc(0xFF707070)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    Text(appendColon ? '$title:' : title,
                        style: TextStyle(
                            fontSize: 12,
                            color: dc(0xFF333333),
                            fontFamily: 'SourceHanSans')),
                    const SizedBox(width: 4),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        keyboardType: keyboardType ?? TextInputType.text,
                        style: TextStyle(
                            fontSize: 12,
                            color: dc(0xFF333333),
                            fontFamily: 'SourceHanSans'),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: hint,
                          hintStyle: TextStyle(
                              fontSize: 12,
                              color: dc(0xFFBBBBBB),
                              fontFamily: 'SourceHanSans'),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _WxEditBtn(
                        text: '取消',
                        bg: dc(0xFFF6F6F6),
                        fg: dc(0xFF7B7B7B),
                        onTap: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: _WxEditBtn(
                        text: '确定',
                        bg: const Color(0xFF2DA9E0),
                        fg: Colors.white,
                        onTap: () {
                          // 原 EditNameDialog：空串 toast 提示且不关闭弹窗
                          if (emptyToast != null &&
                              controller.text.trim().isEmpty) {
                            showAppToast(ctx, emptyToast);
                            return;
                          }
                          // 原弹窗：解析失败不关闭、不提示
                          if (confirmValidator != null &&
                              !confirmValidator(controller.text)) {
                            return;
                          }
                          Navigator.of(ctx).pop(controller.text);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _WxEditBtn extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  const _WxEditBtn(
      {required this.text,
      required this.bg,
      required this.fg,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 12, color: fg, fontFamily: 'SourceHanSans')),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../res/app_transitions.dart';
import '../../res/dark_colors.dart';
import 'ui.dart';

/// 原版星图新版「修改数据」单输入框弹窗（MuMu 原版实测 2026-12-19）：
/// 白卡宽 288dp 圆角 12，上距标题 29.7、标题 16sp Medium #111 居中；
/// 浅灰输入框 #F6F6F6 高 32.7 左右 25.3 圆角 2，文字 16sp #111 蓝色光标；
/// 底部按钮行高 50.3：左半「取消」白底黑字，右半「确定」#EAEAEA 底 #576B95 字，均为 17sp Medium。
Future<String?> showWxSimpleEditDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  int? maxLength,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
  bool Function(String text)? validator,
}) {
  final controller = TextEditingController(text: initial);
  controller.selection =
      TextSelection.collapsed(offset: controller.text.length);
  return showAppDialog<String>(
    context: context,
    scaleFrom: 0.86,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOutCubic,
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: dcCard,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 29.7),
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: dc(0xFF111111),
                          fontFamily: 'SourceHanSans')),
                ),
                const SizedBox(height: 18.1),
                Container(
                  height: 32.7,
                  margin: const EdgeInsets.symmetric(horizontal: 25.3),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: dc(0xFFF6F6F6),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: TextField(
                    controller: controller,
                    autofocus: false,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    maxLength: maxLength,
                    cursorColor: const Color(0xFF3B78E7),
                    cursorWidth: 1.6,
                    style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        color: dc(0xFF111111),
                        fontFamily: 'SourceHanSans'),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      counterText: '',
                      hintText: hint,
                      hintStyle: TextStyle(
                          fontSize: 16,
                          height: 1.2,
                          color: dc(0xFFB2B2B2),
                          fontFamily: 'SourceHanSans'),
                    ),
                  ),
                ),
                const SizedBox(height: 17.7),
                SizedBox(
                  height: 50.3,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Container(
                            color: dcCard,
                            alignment: Alignment.center,
                            child: Text('取消',
                                style: TextStyle(
                                    fontSize: 17,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: dc(0xFF000000),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            final text = controller.text;
                            if (validator != null && !validator(text)) return;
                            Navigator.of(ctx).pop(text);
                          },
                          child: Container(
                            color: dc(0xFFEAEAEA),
                            alignment: Alignment.center,
                            child: Text('确定',
                                style: const TextStyle(
                                    fontSize: 17,
                                    height: 1.0,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF576B95),
                                    fontFamily: 'SourceHanSans')),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

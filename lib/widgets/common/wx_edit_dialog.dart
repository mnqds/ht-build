import 'package:flutter/material.dart';

import '../../data/app_settings_store.dart';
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
  if (AppSettingsStore.instance.forbidActive) {
    showAppToast(context, '已开启禁止修改模式，请先到 APP设置 中关闭');
    return Future.value(null);
  }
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

/// 支付宝风格"修改数据"弹窗（对标原版自定义余额/编辑备注/修改12月支出等弹窗）：
/// 白底大圆角居中卡片，粗体居中标题，浅灰输入框，底部「取消 / 确定」文字按钮。
Future<String?> showZfbEditDialog(
  BuildContext context, {
  required String title,
  String initial = '',
  String hint = '',
  String? emptyToast,
  // 保留与微信弹窗一致的入参，支付宝样式标题不追加冒号。
  bool appendColon = false,
  TextInputType? keyboardType,
  bool Function(String text)? confirmValidator,
  String confirmText = '确定',
  // 数值型（金额/积分等）弹窗按钮为亮蓝色，文本型为深蓝灰色。
  bool numeric = false,
  // 多行文本弹窗（如转账校验弹窗内容/失败提示内容），默认单行
  int maxLines = 1,
}) async {
  if (AppSettingsStore.instance.forbidActive) {
    showAppToast(context, '已开启禁止修改模式，请先到 APP设置 中关闭');
    return null;
  }
  final ctrl = TextEditingController(text: initial);
  ctrl.selection = TextSelection.collapsed(offset: initial.length);
  final ink = const Color(0xFF1A1A1A);
  final blue = const Color(0xFF1677FF);
  final confirmColor = numeric ? blue : const Color(0xFF445A80);
  final result = await showDialog<String>(
    context: context,
    useSafeArea: false,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) {
      final u = MediaQuery.sizeOf(ctx).width / 1080.0;
      double d(double v) => v * u;
      Widget btn(String text, Color color, VoidCallback onTap) => Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Center(
                child: Text(text,
                    style: TextStyle(
                        fontSize: d(48),
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: color,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          );
      // 原版弹窗中心比屏幕中心低约 36px（同机 1080px 实测）
      return Transform.translate(
        offset: Offset(0, d(36)),
        child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: d(864),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(d(40)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: d(98)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: d(40)),
                  child: Text(title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: d(46),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          color: ink,
                          fontFamily: 'SourceHanSans')),
                ),
                SizedBox(height: d(60)),
                Container(
                  width: d(712),
                  height: maxLines == 1 ? d(94) : d(94 + (maxLines - 1) * 68),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(d(12)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          cursorColor: blue,
                          cursorWidth: d(4),
                          maxLines: maxLines,
                          keyboardType: keyboardType ?? TextInputType.text,
                          textAlignVertical: maxLines == 1
                              ? TextAlignVertical.center
                              : TextAlignVertical.top,
                          style: TextStyle(
                              fontSize: d(42),
                              height: maxLines == 1 ? 1.0 : 1.25,
                              fontWeight: FontWeight.w500,
                              color: ink,
                              fontFamily: 'SourceHanSans'),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: hint,
                            hintStyle: TextStyle(
                                fontSize: d(40),
                                height: 1.0,
                                color: const Color(0xFF9A9A9A),
                                fontFamily: 'SourceHanSans'),
                            contentPadding: maxLines == 1
                                ? EdgeInsets.symmetric(horizontal: d(28))
                                : EdgeInsets.symmetric(
                                    horizontal: d(28), vertical: d(22)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: d(55)),
                Container(height: d(1.5), color: const Color(0xFFE5E5E5)),
                SizedBox(
                  height: d(152),
                  child: Row(
                    children: [
                      btn('取消', ink, () => Navigator.of(ctx).pop()),
                      Container(width: d(1.5), color: const Color(0xFFE5E5E5)),
                      btn(confirmText, confirmColor, () {
                        if (emptyToast != null &&
                            ctrl.text.trim().isEmpty) {
                          showAppToast(ctx, emptyToast);
                          return;
                        }
                        if (confirmValidator != null &&
                            !confirmValidator(ctrl.text)) {
                          return;
                        }
                        Navigator.of(ctx).pop(ctrl.text);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      );
    },
  );
  Future.delayed(const Duration(milliseconds: 500), ctrl.dispose);
  return result;
}

/// 黑卡/理财「自定义余额 / 自定义昨日收益 / 修改数据」弹窗，
/// 像素对齐原版 1080px 实测：828 宽白卡 r40，标题 54 粗体，可选副标题 38 灰，
/// 654×129 浅灰输入框（含清除按钮），取消/确认亮蓝文字。
Future<String?> showZfbBlackDataDialog(
  BuildContext context, {
  required String title,
  String? subtitle,
  String initial = '',
  bool integer = false,
  bool Function(String text)? confirmValidator,
}) async {
  if (AppSettingsStore.instance.forbidActive) {
    showAppToast(context, '已开启禁止修改模式，请先到 APP设置 中关闭');
    return null;
  }
  final ctrl = TextEditingController(text: initial);
  ctrl.selection = TextSelection.collapsed(offset: initial.length);
  final ink = const Color(0xFF1A1A1A);
  final blue = const Color(0xFF1677FF);
  final result = await showDialog<String>(
    context: context,
    useSafeArea: false,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) {
      final u = MediaQuery.sizeOf(ctx).width / 1080.0;
      double d(double v) => v * u;
      Widget btn(String text, VoidCallback onTap) => Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Center(
                child: Text(text,
                    style: TextStyle(
                        fontSize: d(56),
                        height: 1.0,
                        fontWeight: FontWeight.w600,
                        color: blue,
                        fontFamily: 'SourceHanSans')),
              ),
            ),
          );
      return Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: d(828),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(d(40)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: d(136)),
                Text(title,
                    style: TextStyle(
                        fontSize: d(54),
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: ink,
                        fontFamily: 'SourceHanSans')),
                if (subtitle != null) ...[
                  SizedBox(height: d(35)),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: d(38),
                          height: 1.0,
                          color: const Color(0xFF666666),
                          fontFamily: 'SourceHanSans')),
                ],
                SizedBox(height: d(subtitle != null ? 93 : 96)),
                Container(
                  width: d(654),
                  height: d(129),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(d(16)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: ctrl,
                          autofocus: true,
                          cursorColor: blue,
                          cursorWidth: d(5),
                          cursorHeight: d(84),
                          keyboardType: integer
                              ? TextInputType.number
                              : TextInputType.text,
                          onTapOutside: (_) {},
                          style: TextStyle(
                              fontSize: d(48),
                              height: 1.0,
                              fontWeight: FontWeight.w700,
                              color: ink),
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: d(29)),
                          ),
                        ),
                      ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: ctrl,
                        builder: (_, val, __) => val.text.isEmpty
                            ? SizedBox(width: d(66))
                            : GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  ctrl.clear();
                                  ctrl.selection =
                                      const TextSelection.collapsed(offset: 0);
                                },
                                child: Container(
                                  width: d(38),
                                  height: d(38),
                                  margin: EdgeInsets.only(right: d(34)),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFC8C8C8),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(Icons.close,
                                      size: d(22), color: Colors.white),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: d(93)),
                Container(height: d(1.5), color: const Color(0xFFE5E5E5)),
                SizedBox(
                  height: d(151.5),
                  child: Row(
                    children: [
                      btn('取消', () => Navigator.pop(ctx)),
                      Container(width: d(1.5), color: const Color(0xFFE5E5E5)),
                      btn('确认', () {
                        final t = ctrl.text.trim();
                        if (integer) {
                          final v = int.tryParse(t);
                          if (v == null || v < 0) return;
                        }
                        if (confirmValidator != null && !confirmValidator(t)) {
                          return;
                        }
                        Navigator.pop(ctx, t);
                      }),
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
  Future.delayed(const Duration(milliseconds: 600), ctrl.dispose);
  return result;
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

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../res/colors.dart';
import '../../res/dark_assets.dart';
import '../../res/dark_colors.dart';
import '../../res/fonts.dart';
import '../../res/r_img.dart';
import '../../res/app_transitions.dart';
import '../../res/motion.dart';

/// 头像图片：内置 asset 或相册选择的本地文件路径均支持
Image avatarImage(String path,
    {double? width, double? height, BoxFit fit = BoxFit.cover}) {
  if (path.startsWith('assets/')) {
    return Image.asset(path, width: width, height: height, fit: fit);
  }
  return Image.file(File(path), width: width, height: height, fit: fit);
}

/// 金额格式化：数据库中金额单位为「分」，展示时除以 100 保留 2 位 HALF_UP。
/// 对标 nc2.onBindViewHolder 中的
/// `new BigDecimal(money).divide(new BigDecimal("100"), 2, HALF_UP).toString()`，
/// money 为 null 或解析异常时回退 "0.00"。
String yuanText(String? money) {
  if (money == null || money.isEmpty) return '0.00';
  try {
    final v = (num.parse(money) / 100).toStringAsFixed(2);
    return v;
  } catch (_) {
    return '0.00';
  }
}

String _p2(int v) => v.toString().padLeft(2, '0');

/// 转账金额显示（对标原 APK 金额类 p.toString()：固定两位小数，100 → 「100.00」）
String fmtTransMoney(double v) => v.toStringAsFixed(2);

/// Java Calendar 的 DAY_OF_WEEK：周日=1 …周六=7
int _javaWeekday(DateTime t) => t.weekday % 7 + 1;

/// k12.weChatTimeFormat2：微信支付列表时间条文案。
/// 原方法寄存器被混淆，但语义可完整还原为：
///  - 跨年：`yyyy年M月d日 HH:mm`
///  - 同年同日：`HH:mm`
///  - 同年同月昨天：`昨天 HH:mm`
///  - 同年同月 1~6 天内且周序号更晚：`周X HH:mm`
///  - 其余：`M月d日 HH:mm`
///  原实现区分 12/24 小时制（依赖系统 DateFormat.is24HourFormat），此处按国内默认 24 小时制还原。
String weChatTimeFormat2(DateTime t) {
  final now = DateTime.now();
  final crossYear = t.year != now.year;
  final crossMonth = t.month != now.month;
  final dayDiff = now.day - t.day;
  final weekDiff = (_javaWeekday(now) == 1 ? 8 : _javaWeekday(now)) -
      (_javaWeekday(t) == 1 ? 8 : _javaWeekday(t));
  const weeks = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  final hm = '${_p2(t.hour)}:${_p2(t.minute)}';
  if (crossYear) return '${t.year}年${t.month}月${t.day}日 $hm';
  if (!crossMonth && dayDiff == 0) return hm;
  if (!crossMonth && dayDiff == 1) return '昨天 $hm';
  if (!crossMonth && dayDiff > 0 && dayDiff <= 6 && weekDiff > 0) {
    return '${weeks[_javaWeekday(t) - 1]} $hm';
  }
  return '${t.month}月${t.day}日 $hm';
}

/// k12.wechatListTime：微信会话列表条目时间。
///  - 今天：24小时制 `H:mm`；12小时制按凌晨/上午/下午/晚上前缀
///  - 昨天：`昨天`
///  - 今年：`M月d日`
///  - 跨年：`yyyy年M月d日`
String wxListTime(BuildContext context, DateTime t) {
  final now = DateTime.now();
  bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  if (sameDay(now, t)) {
    if (MediaQuery.of(context).alwaysUse24HourFormat) {
      return '${t.hour}:${_p2(t.minute)}';
    }
    final hm =
        '${t.hour % 12 == 0 ? 12 : t.hour % 12}:${_p2(t.minute)}';
    final h = t.hour;
    if (h >= 0 && h <= 6) return '凌晨 $hm';
    if (h > 6 && h <= 12) return '上午 $hm';
    if (h > 12 && h <= 18) return '下午 $hm';
    return '晚上 $hm';
  }
  final yesterday = now.subtract(const Duration(days: 1));
  if (sameDay(yesterday, t)) return '昨天';
  if (now.year == t.year) return '${t.month}月${_p2(t.day)}日';
  return '${t.year}年${t.month}月${_p2(t.day)}日';
}

/// 原IPA微信系页面导航栏下方的搜索框（仅iOS端显示）：
/// 灰底 #EDEDED，白色圆角7 高29 左右边距7，居中 🔍+「搜索」#B3B3B3
/// （原IPA实测pt ÷1.117 换算回360设计基准：框36→32、边距8→7、上间距3→2.7）
Widget wxIosSearchBar({VoidCallback? onTap}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      color: dc(0xFFEDEDED),
      padding: const EdgeInsets.fromLTRB(7, 3, 7, 7),
      child: Container(
        height: 29,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 16, color: dc(0xFFB3B3B3)),
            const SizedBox(width: 4),
            Text('搜索',
                style: TextStyle(
                    fontSize: 13,
                    color: dc(0xFFB3B3B3),
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    ),
  );
}

/// 全局页面路由：切换动画 200ms（对标原 APK on_activity_open/close）
class AppPageRoute<T> extends MaterialPageRoute<T> {
  AppPageRoute({
    required super.builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
  });

  @override
  Duration get transitionDuration => M.page;

  @override
  Duration get reverseTransitionDuration => M.page;
}

/// Android 原生 Toast 样式：底部居中深色半透明圆角胶囊
void showAppToast(BuildContext context, String text) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 0,
      right: 0,
      bottom: 110,
      child: IgnorePointer(
        child: Align(
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xE6444444),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(text,
                style: const TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontFamily: 'SourceHanSans',
                    decoration: TextDecoration.none,
                    fontWeight: FontWeight.w400)),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 1500), () {
    if (entry.mounted) entry.remove();
  });
}

/// 欺诈风险禁止支付弹窗（对标截图）：
/// 「当前交易存在欺诈风险，为保护你的资金安全，暂时无法支付。
/// 如有疑问，可点击"了解详情"查看说明。」
/// 按钮：关闭 / 了解详情
Future<void> showFraudRiskDialog(BuildContext context) {
  return showAppDialog<void>(
    context: context,
    barrierColor: const Color(0x66000000),
    builder: (ctx) => Center(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
        width: 280,
        decoration: BoxDecoration(
          color: dcCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: Text(
                '当前交易存在欺诈风险，为保护你的资金安全，暂时无法支付。如有疑问，可点击"了解详情"查看说明。',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    color: dc(0xFF333333),
                    fontFamily: 'SourceHanSans'),
              ),
            ),
            Container(height: 0.5, color: dc(0xFFE5E5E5)),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  Expanded(
                    child: PressScale(
                    onTap: () => Navigator.maybePop(ctx),
                      child: Center(
                        child: Text('关闭',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF333333),
                                fontFamily: 'SourceHanSans')),
                      ),
                    ),
                  ),
                  Container(
                      width: 0.5,
                      height: 48,
                      color: dc(0xFFE5E5E5)),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.maybePop(ctx);
                        showAppToast(ctx, '了解详情');
                      },
                      child: Center(
                        child: Text('了解详情',
                            style: TextStyle(
                                fontSize: 17,
                                color: dc(0xFF576B95),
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
    ),
  );
}

/// 顶部状态栏占位（颜色与导航栏一致）
class StatusBarSpacer extends StatelessWidget {
  final Color color;
  const StatusBarSpacer({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).padding.top,
      color: color,
    );
  }
}

/// 顶部安全区相对 Android 24dp 状态栏的额外高度（Android 恒为 0，iOS 异形屏 > 0）。
/// 用于那些按「状态栏 24dp」写死顶栏坐标、未跟随安全区的页面做整体下移。
double iosTopExtra(BuildContext context, {double base = 24.0}) {
  final v = MediaQuery.paddingOf(context).top - base;
  return v > 0 ? v : 0.0;
}

/// 微信风格通用导航栏
/// [height] 标题栏内容高度（不含状态栏）：主页 43/44，聊天页 50
class WxNavBar extends StatelessWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final Color? color;
  final double height;
  final bool showBottomLine;
  final Color? lineColor;
  final double lineHeight;
  final VoidCallback? onBack;
  final bool showBack;
  final double titleSize;
  final FontWeight titleWeight;

  const WxNavBar({
    super.key,
    this.title = '',
    this.leading,
    this.actions,
    this.color,
    this.height = 43,
    this.showBottomLine = false,
    this.lineColor,
    this.lineHeight = 0.5,
    this.onBack,
    this.showBack = false,
    this.titleSize = 15,
    this.titleWeight = FontWeight.w400,
  });

  Color get _color => color ?? dc(0xFFEFEFEF);
  Color get _lineColor => lineColor ?? dc(0xFFE2E2E2);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusBarSpacer(color: _color),
          SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 标题居中
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 70),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: titleWeight,
                        color: dc(0xFF333333),
                        fontFamily: F.wx.first,
                        fontFamilyFallback: F.wx.skip(1).toList(),
                      ),
                    ),
                  ),
                ),
                // 左侧
                if (leading != null)
                  Align(alignment: Alignment.centerLeft, child: leading!),
                if (leading == null && showBack)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onBack ?? () => Navigator.maybePop(context),
                      child: Container(
                        width: 44,
                        height: height,
                        padding: const EdgeInsets.only(left: 6, right: 14),
                        alignment: Alignment.centerLeft,
                        child: Image.asset(
                          da(RImg.icBack),
                          height: 18,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                // 右侧
                if (actions != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: actions!,
                    ),
                  ),
              ],
            ),
          ),
          if (showBottomLine)
            Container(height: lineHeight, color: _lineColor),
        ],
      ),
    );
  }
}

/// 未读角标
/// - count<=0 且 showDot：小圆点
/// - 1~99：数字红点；>=100：99+
class UnreadBadge extends StatelessWidget {
  final int count;
  final bool showDot;
  final double dotSize;

  const UnreadBadge({
    super.key,
    this.count = 0,
    this.showDot = false,
    this.dotSize = 8,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0 && !showDot) return const SizedBox.shrink();
    if (count <= 0) {
      return Container(
        width: dotSize,
        height: dotSize,
        decoration: const BoxDecoration(color: C.wxRed, shape: BoxShape.circle),
      );
    }
    final over = count > 99;
    final text = over ? '99+' : '$count';
    return Container(
      constraints: BoxConstraints(minWidth: over ? 36 : 16, minHeight: 16),
      padding: over
          ? const EdgeInsets.symmetric(horizontal: 5)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: C.wxRed,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 0.8),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          height: 1.1,
          fontWeight: FontWeight.w500,
          fontFamily: 'WeChatSans',
          fontFamilyFallback: ['SourceHanSans'],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// 微信设置项行（图标 18/36 + 标题 + 右箭头 + 可选右侧内容）
class CellRow extends StatelessWidget {
  final String? icon;
  final double iconSize;
  final double iconLeft;
  final String title;
  final double titleSize;
  final Color? titleColor;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showArrow;
  final double arrowRight;
  final bool showDivider;
  final double dividerIndent;
  final Color? bg;
  final double height;

  const CellRow({
    super.key,
    this.icon,
    this.iconSize = 18,
    this.iconLeft = 15,
    required this.title,
    this.titleSize = 15,
    this.titleColor,
    this.onTap,
    this.trailing,
    this.showArrow = true,
    this.arrowRight = 15,
    this.showDivider = false,
    this.dividerIndent = 50,
    this.bg,
    this.height = 50,
  });

  Color get _titleColor => titleColor ?? dc(0xFF222222);
  Color get _bg => bg ?? dcCard;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      scale: 1.0, // 整行不做缩放，只给轻震动
      child: Container(
        height: height,
        color: _bg,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                SizedBox(width: iconLeft),
                if (icon != null)
                  Image.asset(icon!,
                      width: iconSize, height: iconSize, fit: BoxFit.contain),
                SizedBox(width: iconSize == 18 ? 15 : 16),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: titleSize,
                      color: _titleColor,
                      fontFamily: F.wx.first,
                      fontFamilyFallback: F.wx.skip(1).toList(),
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
                if (showArrow)
                  Padding(
                    padding: EdgeInsets.only(right: arrowRight),
                    child: Image.asset(RImg.iconArrawRight,
                        width: 6, height: 12, fit: BoxFit.contain),
                  )
                else
                  SizedBox(width: arrowRight),
              ],
            ),
            if (showDivider)
              Positioned(
                left: dividerIndent,
                right: 0,
                bottom: 0,
                child: Container(
                    height: 0.5, color: dc(0xFFD5D5D5)),
              ),
          ],
        ),
      ),
    );
  }
}

/// “我的/发现/支付”页白色分组容器，组间 8dp 灰缝
class CellGroup extends StatelessWidget {
  final List<Widget> children;
  final double topGap;
  const CellGroup({
    super.key,
    required this.children,
    this.topGap = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

/// 聊天页居中灰色时间/提示条
class ChatTimeTip extends StatelessWidget {
  final String text;
  const ChatTimeTip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 12.3, horizontal: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: Text(
          text,
          style: TextStyle(
            color: dc(0xFF999999),
            fontSize: 12.5,
            fontFamily: 'WeChatSans',
            fontFamilyFallback: ['SourceHanSans'],
          ),
        ),
      ),
    );
  }
}

/// 对标原APK系统提示：纯文字居中，无背景框
/// 特殊：「XX领取了你的红包」行左侧带红包图标，「红包」二字为橙色。
class ChatSystemTip extends StatelessWidget {
  final String text;
  const ChatSystemTip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    // 红包领取提示行：左侧红包图标 + 文字，整体居中
    final isRedPacketClaim = text.contains('领取了你的红包');
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.only(top: 26, bottom: 8, left: 20, right: 20),
      child: isRedPacketClaim
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(RImg.iconWechatCommonsRedPackage,
                    width: 16, height: 16, fit: BoxFit.contain),
                const SizedBox(width: 6),
                Flexible(child: _tipText()),
              ],
            )
          : _tipText(),
    );
  }

  /// 对标原 sendSystemMessage HTML：`<font color=...>` 标签。
  /// 按标签内真实色值渲染（如撤回提示 #566B95、过期通知 #576B95）。
  /// 「红包」二字在未显式指定颜色时，统一渲染为橙色（#F5A623）。
  Widget _tipText() {
    final baseStyle = TextStyle(
      color: dc(0xFF999999),
      fontSize: 12,
      fontFamily: 'SourceHanSans',
    );
    final pattern = RegExp(r"<font color='(#[0-9A-Fa-f]{6})'>(.*?)</font>");
    final matches = pattern.allMatches(text);
    if (matches.isEmpty) {
      // 无 HTML 标签：把「红包」二字染橙
      if (text.contains('红包')) {
        final spans = <TextSpan>[];
        int idx = 0;
        while (idx < text.length) {
          final pos = text.indexOf('红包', idx);
          if (pos == -1) {
            spans.add(TextSpan(text: text.substring(idx)));
            break;
          }
          if (pos > idx) {
            spans.add(TextSpan(text: text.substring(idx, pos)));
          }
          spans.add(const TextSpan(
              text: '红包', style: TextStyle(color: Color(0xFFF5A623))));
          idx = pos + 2;
        }
        return Text.rich(TextSpan(children: spans, style: baseStyle),
            textAlign: TextAlign.center);
      }
      return Text(text, textAlign: TextAlign.center, style: baseStyle);
    }
    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final m in matches) {
      if (m.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, m.start)));
      }
      spans.add(TextSpan(
          text: m.group(2),
          style: TextStyle(color: Color(int.parse('FF${m.group(1)!.substring(1)}',
              radix: 16)))));
      lastEnd = m.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }
    return Text.rich(
      TextSpan(children: spans, style: baseStyle),
      textAlign: TextAlign.center,
    );
  }
}

/// 页面根包装：统一状态栏图标样式
class PageAnnotated extends StatelessWidget {
  final Widget child;
  final bool darkIcons;
  final Color? navBarColor;
  const PageAnnotated({
    super.key,
    required this.child,
    this.darkIcons = true,
    this.navBarColor,
  });

  Color get _navBarColor => navBarColor ?? dcCard;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            darkIcons ? Brightness.dark : Brightness.light,
        statusBarBrightness: darkIcons ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: _navBarColor,
        systemNavigationBarIconBrightness:
            _navBarColor == Colors.white ? Brightness.dark : Brightness.light,
      ),
      child: child,
    );
  }
}

/// 长按弹出的黑色微信菜单
class WxPopupMenu {
  static Future<void> show(
    BuildContext context,
    Offset globalPos,
    List<String> items, {
    ValueChanged<int>? onSelected,
  }) async {
    await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(globalPos.dx, globalPos.dy,
          globalPos.dx + 1, globalPos.dy + 1),
      color: dc(0xFF4C4C4C),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      items: [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 42,
            child: Text(
              items[i],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontFamily: 'SourceHanSans',
              ),
            ),
          ),
      ],
    ).then((v) {
      if (v != null) onSelected?.call(v);
    });
  }
}

/// 原 App「作图」通用标题栏（对应布局 XML 中的 TitleView：状态栏 + 返回 + 居中标题 + 可选右侧）。
class AppTitleBar extends StatelessWidget {
  final String title;
  final Color? bg;
  final Color? titleColor;
  final bool backWhite;
  final String? backIcon;
  final String? rightText;
  final Color? rightColor;
  final String? rightIcon;
  final VoidCallback? onBack;
  final VoidCallback? onRight;

  const AppTitleBar({
    super.key,
    required this.title,
    this.bg,
    this.titleColor,
    this.backWhite = false,
    this.backIcon,
    this.rightText,
    this.rightColor,
    this.rightIcon,
    this.onBack,
    this.onRight,
  });

  Color get _bg => bg ?? dcCard;
  Color get _titleColor => titleColor ?? dc(0xFF000000);
  Color get _rightColor => rightColor ?? dc(0xFF000000);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusBarSpacer(color: _bg),
          SizedBox(
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 60),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _titleColor,
                      fontFamily: 'SourceHanSans',
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onBack ?? () => Navigator.maybePop(context),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: Image.asset(
                          backIcon ??
                              (backWhite
                                  ? RImg.iconBackWhite
                                  : RImg.iconBackMomentsBlack),
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
                if (rightText != null || rightIcon != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onRight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 8),
                        child: rightIcon != null
                            ? Image.asset(rightIcon!,
                                width: 22, height: 22, fit: BoxFit.contain)
                            : Text(
                                rightText!,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: _rightColor,
                                  fontFamily: 'SourceHanSans',
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

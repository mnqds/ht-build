import 'package:flutter/material.dart';

import '../../../res/r_img.dart';
import '../../../widgets/common/ui.dart';
import '../../../res/secure_assets.dart';

/// 「我的」页新版各区块（我的民生保障 / 企业服务 / 我的订单 / 更多服务），
/// 黑卡版与普通版共用。

Widget zfbMineGridItem(
  BuildContext context,
  String icon,
  String name, {
  String? sub,
  Color? subColor,
  VoidCallback? onTap,
}) {
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap ?? () => showAppToast(context, '$name 暂未开放'),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SecureImage.asset(icon, width: 27, height: 27, fit: BoxFit.contain),
        const SizedBox(height: 6),
        Text(name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF3E3E3E),
                fontFamily: 'SourceHanSans')),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 9.5,
                  color: subColor ?? const Color(0xFF4C8DFF),
                  fontFamily: 'SourceHanSans')),
        ],
      ],
    ),
  );
}

Widget zfbMineIconGrid(List<Widget> items) {
  final rows = (items.length + 3) ~/ 4;
  return Column(
    children: [
      for (var r = 0; r < rows; r++)
        Padding(
          padding: EdgeInsets.only(bottom: r == rows - 1 ? 6 : 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < 4; c++)
                Expanded(
                  child: r * 4 + c < items.length
                      ? items[r * 4 + c]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

Widget _card(String title, List<Widget> items) {
  return Container(
    margin: const EdgeInsets.fromLTRB(7, 7, 7, 0),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
    ),
    clipBehavior: Clip.hardEdge,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3E3E3E),
                  fontFamily: 'SourceHanSans')),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(7, 0, 7, 8),
          child: zfbMineIconGrid(items),
        ),
      ],
    ),
  );
}

Widget zfbMineSectionCard(String title, List<Widget> items) =>
    _card(title, items);

Widget _moreBox(Widget child) {
  return Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
    ),
    child: child,
  );
}

Widget _moreTitle(String t) => Text(t,
    style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF3E3E3E),
        fontFamily: 'SourceHanSans'));

Widget _arrowText(String t) => Row(
      children: [
        Text(t,
            style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF9A9A9A),
                fontFamily: 'SourceHanSans')),
        const SizedBox(width: 2),
        const Icon(Icons.chevron_right, size: 13, color: Color(0xFF9A9A9A)),
      ],
    );

/// 更多服务：长辈守护中心 / 我的公益 / 我的皮肤
Widget zfbMineMoreServices() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(14, 14, 14, 8),
        child: Text('更多服务',
            style: TextStyle(
                fontSize: 13,
                color: Color(0xFF9A9A9A),
                fontFamily: 'SourceHanSans')),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 7),
              child: _moreBox(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _moreTitle('长辈守护中心'),
                  const SizedBox(height: 16),
                  const Text('—',
                      style: TextStyle(
                          fontSize: 20,
                          color: Color(0xFF3E3E3E),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 4),
                  const Text('已守护天数',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9A9A9A),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 12),
                  SecureImage.asset(RImg.meGuardPlus,
                      width: 26, height: 26, fit: BoxFit.contain),
                  const SizedBox(height: 8),
                  _arrowText('开启防诈骗功能'),
                ],
              )),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: _moreBox(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _moreTitle('我的公益'),
                  const SizedBox(height: 16),
                  const Text('3',
                      style: TextStyle(
                          fontSize: 20,
                          color: Color(0xFF3E3E3E),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 4),
                  const Text('爱心行为（次）',
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF9A9A9A),
                          fontFamily: 'SourceHanSans')),
                  const SizedBox(height: 10),
                  SecureImage.asset(RImg.meCharityDemo,
                      height: 44,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft),
                  const SizedBox(height: 8),
                  _arrowText('查看最新公益项目'),
                ],
              )),
            ),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(7, 7, 7, 0),
        child: _moreBox(Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _moreTitle('我的皮肤'),
            const SizedBox(height: 12),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SecureImage.asset(RImg.meSkinPreview,
                      width: 62, height: 62, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child:
                      const Icon(Icons.add, size: 20, color: Color(0xFFBFBFBF)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('你共有1套主题皮肤',
                style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9A9A9A),
                    fontFamily: 'SourceHanSans')),
          ],
        )),
      ),
    ],
  );
}

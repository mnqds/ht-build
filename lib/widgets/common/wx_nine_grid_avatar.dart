import 'package:flutter/material.dart';

import '../../res/dark_colors.dart';
import 'ui.dart';

/// 微信群聊九宫格头像。
///
/// 对标原 APK `com.yige.module_comm.weight.groupimageview.NineGridImageView`：
/// - 间距 `app:imgGap="@dimen/dp_1_5"` → 1.5dp，四周各留一个 gap（即 gap 同时是外边距）
/// - 单格宽度 `(parentWidth - (colCount + 1) * gap) / colCount`
/// - 行列数由 `NineGridImageView.calculateGridParam(count)` 决定：
///   count < 3        → 1 行，count 列（1 人 1 格、2 人横排）
///   3 <= count <= 4  → 2 行 2 列
///   count >= 5       → 每行 3 列，行数 = count ~/ 3 + (count % 3 == 0 ? 0 : 1)
/// - 外层背景 `@drawable/radius_dbdfe0_4`（4dp 圆角）
class WxNineGridAvatar extends StatelessWidget {
  /// 成员头像资源（最多取 9 个）
  final List<String> avatars;

  /// 头像容器边长
  final double size;

  /// 格间距，原 dp_1_5
  static const double _gap = 1.5;

  const WxNineGridAvatar({
    super.key,
    required this.avatars,
    this.size = 43,
  });

  /// 复刻 `calculateGridParam`：返回 [行数, 列数]
  static List<int> _gridParam(int count) {
    if (count < 3) return [1, count];
    if (count <= 4) return [2, 2];
    final rows = count ~/ 3 + (count % 3 == 0 ? 0 : 1);
    return [rows, 3];
  }

  @override
  Widget build(BuildContext context) {
    final list = avatars.take(9).toList();
    if (list.isEmpty) return const SizedBox.shrink();

    // 单人（或未成群）时退化为单图，原库此时只布局 1 格
    if (list.length == 1) {
      return avatarImage(list.first, fit: BoxFit.cover);
    }

    final grid = _gridParam(list.length);
    final rows = grid[0];
    final cols = grid[1];

    // 与原布局公式一致：两侧各留一个 gap
    final cell = (size - (cols + 1) * _gap) / cols;

    return Container(
      width: size,
      height: size,
      color: dc(0xFFDBDFE0), // radius_dbdfe0_4 的底色
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var r = 0; r < rows; r++)
            Padding(
              // 行间距：原布局按 (row + 1) * gap 起算，首行上方留 gap
              padding: EdgeInsets.only(bottom: r == rows - 1 ? _gap : _gap),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var cIdx = 0; cIdx < cols; cIdx++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _gap),
                      child: _cell(list, r * cols + cIdx, cell),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// 取对应下标的头像；原库对超出数量的下标会复用最后一个 ImageView
  Widget _cell(List<String> list, int index, double cell) {
    final src = index < list.length ? list[index] : list.last;
    return SizedBox(
      width: cell,
      height: cell,
      child: avatarImage(src, fit: BoxFit.cover),
    );
  }
}

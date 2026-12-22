import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../res/secure_assets.dart';

/// 星图外层底部导航：首页 / 工具 / 我的
/// 选中项图标为黑色、文字 #1677FF；未选中为灰色。
class OuterBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const OuterBottomNav({
    super.key,
    required this.index,
    required this.onChanged,
  });

  static const _active = Color(0xFF1677FF);
  static const _inactive = Color(0xFF9A9A9A);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: SizedBox(
        height: 39.7,
        child: Row(
          children: [
            _tab(0, '首页', RImg.saiTabHome, RImg.saiTabHomeActive),
            _tab(1, '工具', RImg.saiTabTools, RImg.saiTabToolsActive),
            _tab(2, '我的', RImg.saiTabProfile, RImg.saiTabProfileActive),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i, String label, String icon, String activeIcon) {
    final active = index == i;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 3.5),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                  active ? const Color(0xFF171717) : _inactive,
                  BlendMode.srcIn),
              child: SecureImage.asset(active ? activeIcon : icon,
                  width: 20, height: 20, fit: BoxFit.contain),
            ),
            const SizedBox(height: 1.5),
            Text(label,
                style: TextStyle(
                    fontSize: 10.5,
                    height: 1.1,
                    color: active ? _active : _inactive,
                    fontFamily: 'SourceHanSans')),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/zfb_theme_store.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import 'zfb_scale.dart';
import '../../res/secure_assets.dart';

/// 会员等级（zfb_act_vip_grade.xml + VipGradeActivity）
/// 点击档位：保存 no1.d.j 后 finish；积分输入实时保存 no1.d.k
class ZfbVipGradePage extends StatelessWidget {
  const ZfbVipGradePage({super.key});

  // saveVipLevel：put j → finish
  void _saveLevel(BuildContext context, int level) {
    ZfbThemeStore.instance.setBlackMine(grade: level);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PageAnnotated(
      darkIcons: true,
      child: ZfbScale(
        child: Scaffold(
          backgroundColor: const Color(0xFFF5F5F8),
          body: Column(
            children: [
              const StatusBarSpacer(color: Colors.white),
              _titleBar(context),
              Container(
                height: 255,
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _gradeRow(context, 1, '大众会员', RImg.iconAlipayGrade1),
                    _line(),
                    _gradeRow(context, 2, '黄金会员', RImg.iconAlipayGrade2),
                    _line(),
                    _gradeRow(context, 3, '铂金会员', RImg.iconAlipayGrade3),
                    _line(),
                    _gradeRow(context, 4, '钻石会员', RImg.iconAlipayGrade4),
                    _pointsRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titleBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: SecureImage.asset(RImg.iconBackMomentsBlack,
                    width: 20, height: 20, fit: BoxFit.contain),
              ),
            ),
          ),
          const Center(
            child: Text('会员等级',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    fontFamily: 'SourceHanSans')),
          ),
        ],
      ),
    );
  }

  Widget _gradeRow(BuildContext context, int level, String title, String gradeIcon) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _saveLevel(context, level),
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 30),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 17, color: Color(0xFF181818), fontFamily: 'SourceHanSans')),
            ),
            SecureImage.asset(gradeIcon, width: 48, height: 12, fit: BoxFit.contain),
            const SizedBox(width: 10),
            SecureImage.asset(RImg.iconAlipayMineBackBlack,
                width: 7.38, height: 12.89, fit: BoxFit.contain),
            const SizedBox(width: 30),
          ],
        ),
      ),
    );
  }

  Widget _line() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 30),
      color: const Color(0xFFF5F5FE),
    );
  }

  // 积分行：edt_content 右对齐数字输入，空显示 hint「未添加」，输入实时保存
  Widget _pointsRow() {
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 30),
          const Text('积分',
              style: TextStyle(
                  fontSize: 17, color: Color(0xFF181818), fontFamily: 'SourceHanSans')),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans'),
              decoration: const InputDecoration(
                hintText: '未添加',
                hintStyle: TextStyle(
                    fontSize: 15, color: Colors.black, fontFamily: 'SourceHanSans'),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) {
                final n = int.tryParse(v);
                if (v.isEmpty || n == null) return;
                ZfbThemeStore.instance.setBlackMine(jifen: n);
              },
            ),
          ),
          const SizedBox(width: 12),
          SecureImage.asset(RImg.iconAlipayMineBackBlack,
              width: 7.38, height: 12.89, fit: BoxFit.contain),
          const SizedBox(width: 30),
        ],
      ),
    );
  }
}

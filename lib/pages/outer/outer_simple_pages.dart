import 'package:flutter/material.dart';
import '../../res/r_img.dart';
import '../../widgets/common/ui.dart';
import '../alipay/zfb_scale.dart';
import '../../res/secure_assets.dart';

const _pageBg = Color(0xFFF5F6F8);
const _ink = Color(0xFF171717);
const _sub = Color(0xFF9A9A9A);

/// 关于我们（602_about）
class OuterAboutPage extends StatelessWidget {
  const OuterAboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _page(
      context,
      title: '关于我们',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 7.3),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Column(
              children: [
                _aboutRow('用户协议'),
                _aboutRow('隐私政策'),
                _aboutRow('免责声明'),
              ],
            ),
          ),
          const SizedBox(height: 34),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SecureImage.asset('assets/img/huantu_logo.png',
                  width: 44, height: 44),
            ),
          ),
          const SizedBox(height: 8),
          const Text('幻图 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                  fontFamily: 'SourceHanSans')),
          const SizedBox(height: 3),
          const Text('All Rights Reserved By Shenqi',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 10.5, color: _sub, fontFamily: 'SourceHanSans')),
          const SizedBox(height: 14),
          const Text('内部测试版本',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 9, color: _sub, fontFamily: 'SourceHanSans')),
        ],
      ),
    );
  }

  Widget _aboutRow(String label) {
    return Builder(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showAppToast(context, '$label（待补充正文）'),
        child: SizedBox(
          height: 37,
          child: Row(
            children: [
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 14.5,
                        color: _ink,
                        fontFamily: 'SourceHanSans')),
              ),
              SecureImage.asset(RImg.saiSetChevron, width: 6, height: 11),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// 备份恢复（612_backup）：当前先还原本地备份空状态。
class OuterBackupPage extends StatefulWidget {
  const OuterBackupPage({super.key});

  @override
  State<OuterBackupPage> createState() => _OuterBackupPageState();
}

class _OuterBackupPageState extends State<OuterBackupPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return _page(
      context,
      title: '备份恢复',
      trailing: Icon(Icons.info_outline, size: 15, color: _sub),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Container(
            height: 31,
            margin: const EdgeInsets.symmetric(horizontal: 7.3),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
                color: const Color(0xFFF0F1F3),
                borderRadius: BorderRadius.circular(9)),
            child: Row(
              children: [
                _segment(0, Icons.phone_iphone, '本地备份'),
                _segment(1, Icons.cloud_outlined, '云端备份'),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 89,
            margin: const EdgeInsets.symmetric(horizontal: 7.3),
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
            decoration: BoxDecoration(
                color: const Color(0xFF0B1B33),
                borderRadius: BorderRadius.circular(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('本机存储',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: 'SourceHanSans')),
                const SizedBox(height: 2),
                const Text('备份保存在此设备，卸载前请先导出。',
                    style: TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFFB9C4D8),
                        fontFamily: 'SourceHanSans')),
                const Spacer(),
                GestureDetector(
                  onTap: () => showAppToast(context, '创建本地备份（待实现）'),
                  child: Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 13, color: _ink),
                        SizedBox(width: 3),
                        Text('创建本地备份',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: _ink,
                                fontFamily: 'SourceHanSans')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => showAppToast(context, '从文件导入备份（待实现）'),
            child: Container(
              height: 42,
              margin: const EdgeInsets.symmetric(horizontal: 7.3),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Icon(Icons.folder_open, size: 18, color: Colors.blue),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('从文件导入备份',
                        style: TextStyle(
                            fontSize: 14,
                            color: _ink,
                            fontFamily: 'SourceHanSans')),
                  ),
                  SecureImage.asset(RImg.saiSetChevron, width: 6, height: 11),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(left: 9.3),
            child: Row(
              children: [
                Text('本地记录',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                        fontFamily: 'SourceHanSans')),
                SizedBox(width: 6),
                Text('0',
                    style: TextStyle(
                        fontSize: 10, color: _sub, fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 7.3),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.archive_outlined, size: 18, color: _sub),
                SizedBox(height: 3),
                Text('还没有本地备份',
                    style: TextStyle(
                        fontSize: 11, color: _sub, fontFamily: 'SourceHanSans')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _segment(int index, IconData icon, String label) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(7)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: selected ? Colors.blue : _sub),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.blue : _sub,
                      fontFamily: 'SourceHanSans')),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _page(BuildContext context,
    {required String title, required Widget child, Widget? trailing}) {
  return PageAnnotated(
    darkIcons: true,
    child: Scaffold(
      backgroundColor: _pageBg,
      body: ZfbScale(
        designWidth: 402,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StatusBarSpacer(color: _pageBg),
            SizedBox(
              height: 31,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _ink,
                          fontFamily: 'SourceHanSans')),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: SizedBox(
                        width: 44,
                        height: 31,
                        child: Center(
                          child: Transform.rotate(
                            angle: 3.141592653589793,
                            child: SecureImage.asset(RImg.saiSetChevron,
                                width: 9, height: 15, color: _ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (trailing != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: trailing),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(), child: child),
            ),
          ],
        ),
      ),
    ),
  );
}

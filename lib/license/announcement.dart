// ============================================================
// 公告弹窗：仅当服务器返回 enabled=1 且在生效时段内才弹出
// 关闭按钮后不再自动弹出（除非版本号变了）
// ============================================================
import 'package:flutter/material.dart';

import 'license_repository.dart';
import '../res/app_transitions.dart';

/// 在首页自动弹出公告（仅首次 / 版本号变更时）
void maybeShowAnnouncement(BuildContext context) {
  final r = licenseRepo;
  final a = r.announcement;
  if (a == null) return;
  final ver = a['version'] as int? ?? 0;
  if (ver <= r.lastAnnouncementVersion) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    showAppDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => _Dialog(title: a['title'] as String? ?? '公告', content: a['content'] as String? ?? ''),
    ).then((_) => r.markAnnouncementSeen());
  });
}

class _Dialog extends StatelessWidget {
  final String title;
  final String content;
  const _Dialog({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black, fontFamily: 'SourceHanSans')),
            const SizedBox(height: 14),
            Container(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: Text(content,
                    style: const TextStyle(fontSize: 15, color: Color(0xFF333333), height: 1.6, fontFamily: 'SourceHanSans')),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1678FC),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  elevation: 0,
                ),
                child: const Text('我知道了', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

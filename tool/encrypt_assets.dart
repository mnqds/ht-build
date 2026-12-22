// ============================================================
// 图片/文本资源加密工具（ChaCha20，原地加密 assets/ 下图片）
// 用法（在项目根目录执行）：
//   dart tool/encrypt_assets.dart encrypt   加密所有未加密图片（默认）
//   dart tool/encrypt_assets.dart decrypt   解密还原明文（开发调试/替换素材用）
//   dart tool/encrypt_assets.dart check     仅检查是否有未加密图片（CI/发布门禁）
// 注意：加密后 assets/img 与 assets/images 下图片为密文，App 内必须通过
//       SecureImage.asset / SecureAssetImage / SecureAssets 加载。
// ============================================================
import 'dart:io';

import '../lib/res/asset_cipher.dart';

const _rootDirs = ['assets/img', 'assets/images'];
const _exts = {'.png', '.jpg', '.jpeg', '.webp', '.gif', '.svg', '.bmp'};

void main(List<String> args) {
  final mode = (args.isNotEmpty ? args[0] : 'encrypt').toLowerCase();
  if (!const {'encrypt', 'decrypt', 'check'}.contains(mode)) {
    stdout.writeln('usage: dart tool/encrypt_assets.dart [encrypt|decrypt|check]');
    exitCode = 2;
    return;
  }
  final cwd = Directory.current;
  if (!Directory('${cwd.path}/assets/img').existsSync()) {
    stderr.writeln('[ERROR] 请在项目根目录执行（找不到 assets/img）');
    exitCode = 2;
    return;
  }

  int total = 0, changed = 0, skipped = 0, plainLeft = 0, encCount = 0;
  int plainBytes = 0, encBytes = 0;

  for (final root in _rootDirs) {
    final dir = Directory('${cwd.path}/$root');
    if (!dir.existsSync()) continue;
    final files = dir
        .listSync(recursive: true, followLinks: false)
        .whereType<File>()
        .where((f) => _exts.contains(_ext(f.path)))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      total++;
      final data = f.readAsBytesSync();
      final encrypted = AssetCipher.isEncrypted(data);
      if (encrypted) encCount++;
      if (mode == 'check') {
        if (!encrypted) {
          plainLeft++;
        }
        continue;
      }
      if (mode == 'encrypt') {
        if (encrypted) {
          encBytes += data.length;
          skipped++;
          continue;
        }
        final blob = AssetCipher.encrypt(data);
        f.writeAsBytesSync(blob, flush: true);
        plainBytes += data.length;
        encBytes += blob.length;
        changed++;
      } else if (mode == 'decrypt') {
        if (!encrypted) {
          skipped++;
          continue;
        }
        final plain = AssetCipher.decrypt(data);
        f.writeAsBytesSync(plain, flush: true);
        changed++;
      }
    }
  }

  if (mode == 'check') {
    stdout.writeln('[check] total=$total encrypted=$encCount plaintext=$plainLeft');
    if (plainLeft > 0) {
      stderr.writeln('[FAIL] 存在未加密图片，请执行 dart tool/encrypt_assets.dart encrypt');
      exitCode = 1;
    } else {
      stdout.writeln('[OK] 所有图片资源均已加密');
    }
    return;
  }
  stdout.writeln('[${mode}] total=$total changed=$changed skipped=$skipped '
      'plainMB=${(plainBytes / 1048576).toStringAsFixed(2)} '
      'encMB=${(encBytes / 1048576).toStringAsFixed(2)}');
}

String _ext(String path) {
  final name = path.replaceAll('\\', '/').split('/').last;
  final i = name.lastIndexOf('.');
  return i < 0 ? '' : name.substring(i).toLowerCase();
}

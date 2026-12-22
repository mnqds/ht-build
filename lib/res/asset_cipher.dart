// ============================================================
// 图片资源加密（ChaCha20 流加密，零三方依赖）
// 文件格式：[4B magic "HTA1"][12B 随机 nonce][密文...]
// 密钥分段掩码存储在运行时组装；本文件不依赖 Flutter，
// 可同时被 App 运行时（SecureAssets）和打包工具（tool/encrypt_assets.dart）使用。
// ============================================================
import 'dart:math';
import 'dart:typed_data';

class AssetCipher {
  AssetCipher._();

  static const int magicLen = 4;
  static const int nonceLen = 12;
  static const int headerLen = magicLen + nonceLen;

  static const List<int> _magic = [0x48, 0x54, 0x41, 0x31]; // "HTA1"

  // 32 字节密钥分段异或掩码（二进制中无明文密钥）
  static const List<int> _masks = [0x5A, 0x3C, 0x91, 0x27];
  static const List<List<int>> _segs = [
    [249, 40, 108, 22, 39, 27, 95, 244],
    [195, 151, 64, 181, 192, 28, 214, 216],
    [52, 20, 93, 130, 115, 87, 228, 32],
    [107, 165, 181, 215, 211, 36, 89, 53],
  ];

  static Uint8List? _cachedKey;

  static Uint8List _key() {
    final cached = _cachedKey;
    if (cached != null) return cached;
    final out = Uint8List(32);
    for (int s = 0; s < 4; s++) {
      for (int i = 0; i < 8; i++) {
        out[s * 8 + i] = _segs[s][i] ^ _masks[s];
      }
    }
    _cachedKey = out;
    return out;
  }

  /// 是否已加密（文件头 magic 判断）
  static bool isEncrypted(Uint8List data) {
    if (data.length < headerLen) return false;
    for (int i = 0; i < magicLen; i++) {
      if (data[i] != _magic[i]) return false;
    }
    return true;
  }

  /// 加密明文 → [magic][nonce][ciphertext]
  static Uint8List encrypt(Uint8List plain) {
    final rnd = Random.secure();
    final nonce = Uint8List(nonceLen);
    for (int i = 0; i < nonceLen; i++) {
      nonce[i] = rnd.nextInt(256);
    }
    return encryptWithNonce(plain, nonce);
  }

  /// 指定 nonce 加密（自测用）
  static Uint8List encryptWithNonce(Uint8List plain, Uint8List nonce) {
    if (nonce.length != nonceLen) {
      throw ArgumentError('nonce must be $nonceLen bytes');
    }
    final out = Uint8List(headerLen + plain.length);
    out.setRange(0, magicLen, _magic);
    out.setRange(magicLen, headerLen, nonce);
    final cipher = _chacha20Xor(_key(), nonce, 1, plain);
    out.setRange(headerLen, out.length, cipher);
    return out;
  }

  /// 解密 [magic][nonce][ciphertext] → 明文
  static Uint8List decrypt(Uint8List blob) {
    if (!isEncrypted(blob)) {
      throw const FormatException('not an encrypted asset');
    }
    final nonce = Uint8List.sublistView(blob, magicLen, headerLen);
    final cipher = Uint8List.sublistView(blob, headerLen);
    return _chacha20Xor(_key(), nonce, 1, cipher);
  }

  /// 非加密数据原样返回（兼容尚未加密的旧资源/开发期临时文件）
  static Uint8List decryptOrPassthrough(Uint8List blob) {
    if (!isEncrypted(blob)) return blob;
    return decrypt(blob);
  }

  // ---------------- ChaCha20 (RFC 8439) ----------------

  static Uint8List _chacha20Xor(
    Uint8List key,
    Uint8List nonce,
    int initialCounter,
    Uint8List input,
  ) {
    final state = Uint32List(16);
    state[0] = 0x61707865;
    state[1] = 0x3320646e;
    state[2] = 0x79622d32;
    state[3] = 0x6b206574;
    for (int i = 0; i < 8; i++) {
      state[4 + i] = key[i * 4] |
          (key[i * 4 + 1] << 8) |
          (key[i * 4 + 2] << 16) |
          (key[i * 4 + 3] << 24);
    }
    state[12] = initialCounter;
    for (int i = 0; i < 3; i++) {
      state[13 + i] = nonce[i * 4] |
          (nonce[i * 4 + 1] << 8) |
          (nonce[i * 4 + 2] << 16) |
          (nonce[i * 4 + 3] << 24);
    }

    final out = Uint8List(input.length);
    final working = Uint32List(16);
    final keystream = Uint8List(64);
    int pos = 0;
    while (pos < input.length) {
      working.setAll(0, state);
      for (int r = 0; r < 10; r++) {
        _quarter(working, 0, 4, 8, 12);
        _quarter(working, 1, 5, 9, 13);
        _quarter(working, 2, 6, 10, 14);
        _quarter(working, 3, 7, 11, 15);
        _quarter(working, 0, 5, 10, 15);
        _quarter(working, 1, 6, 11, 12);
        _quarter(working, 2, 7, 8, 13);
        _quarter(working, 3, 4, 9, 14);
      }
      for (int i = 0; i < 16; i++) {
        final v = (working[i] + state[i]) & 0xffffffff;
        keystream[i * 4] = v & 0xff;
        keystream[i * 4 + 1] = (v >> 8) & 0xff;
        keystream[i * 4 + 2] = (v >> 16) & 0xff;
        keystream[i * 4 + 3] = (v >> 24) & 0xff;
      }
      final n = (input.length - pos < 64) ? input.length - pos : 64;
      for (int i = 0; i < n; i++) {
        out[pos + i] = input[pos + i] ^ keystream[i];
      }
      pos += n;
      state[12] = (state[12] + 1) & 0xffffffff;
    }
    return out;
  }

  static void _quarter(Uint32List x, int a, int b, int c, int d) {
    x[a] = (x[a] + x[b]) & 0xffffffff;
    x[d] = _rotl(x[d] ^ x[a], 16);
    x[c] = (x[c] + x[d]) & 0xffffffff;
    x[b] = _rotl(x[b] ^ x[c], 12);
    x[a] = (x[a] + x[b]) & 0xffffffff;
    x[d] = _rotl(x[d] ^ x[a], 8);
    x[c] = (x[c] + x[d]) & 0xffffffff;
    x[b] = _rotl(x[b] ^ x[c], 7);
  }

  static int _rotl(int v, int n) =>
      ((v << n) | (v >>> (32 - n))) & 0xffffffff;

  /// 暴露底层 ChaCha20 供自测（RFC 8439 向量校验）
  static Uint8List chacha20XorForTest(
          List<int> key, List<int> nonce, int counter, List<int> input) =>
      _chacha20Xor(
        Uint8List.fromList(key),
        Uint8List.fromList(nonce),
        counter,
        Uint8List.fromList(input),
      );
}

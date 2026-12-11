// ============================================================
// 自实现加密原语（零三方依赖）：SHA-256 / HMAC-SHA256 / AES-128-CTR
// 用途：请求签名、响应校验、本地缓存加密、设备指纹
// 纯算术实现，无平台通道，AOT 混淆后无明文密钥残留
// ============================================================
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

// ------------------------------------------------------------
// SHA-256（FIPS 180-4）
// ------------------------------------------------------------
const List<int> _shaK = [
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

int _rotr(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

Uint8List sha256Bytes(List<int> data) {
  final bitLen = data.length * 8;
  final msg = <int>[...data, 0x80];
  while (msg.length % 64 != 56) {
    msg.add(0);
  }
  for (int i = 7; i >= 0; i--) {
    msg.add((bitLen >> (i * 8)) & 0xff);
  }
  var h = [
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
    0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
  ];
  final w = List<int>.filled(64, 0);
  for (int off = 0; off < msg.length; off += 64) {
    for (int t = 0; t < 16; t++) {
      final j = off + t * 4;
      w[t] = (msg[j] << 24) | (msg[j + 1] << 16) | (msg[j + 2] << 8) | msg[j + 3];
    }
    for (int t = 16; t < 64; t++) {
      final a15 = w[t - 15], a2 = w[t - 2];
      final s0 = _rotr(a15, 7) ^ _rotr(a15, 18) ^ ((a15 >>> 3) & 0xffffffff);
      final s1 = _rotr(a2, 17) ^ _rotr(a2, 19) ^ ((a2 >>> 10) & 0xffffffff);
      w[t] = (w[t - 16] + s0 + w[t - 7] + s1) & 0xffffffff;
    }
    var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
    for (int t = 0; t < 64; t++) {
      final bigS1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
      final ch = ((e & f) ^ ((~e & 0xffffffff) & g));
      final t1 = (hh + bigS1 + ch + _shaK[t] + w[t]) & 0xffffffff;
      final bigS0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final t2 = (bigS0 + maj) & 0xffffffff;
      hh = g; g = f; f = e;
      e = (d + t1) & 0xffffffff;
      d = c; c = b; b = a;
      a = (t1 + t2) & 0xffffffff;
    }
    h = [
      (h[0] + a) & 0xffffffff, (h[1] + b) & 0xffffffff, (h[2] + c) & 0xffffffff,
      (h[3] + d) & 0xffffffff, (h[4] + e) & 0xffffffff, (h[5] + f) & 0xffffffff,
      (h[6] + g) & 0xffffffff, (h[7] + hh) & 0xffffffff,
    ];
  }
  final out = Uint8List(32);
  for (int i = 0; i < 8; i++) {
    out[i * 4] = (h[i] >>> 24) & 0xff;
    out[i * 4 + 1] = (h[i] >>> 16) & 0xff;
    out[i * 4 + 2] = (h[i] >>> 8) & 0xff;
    out[i * 4 + 3] = h[i] & 0xff;
  }
  return out;
}

String sha256Hex(List<int> data) =>
    sha256Bytes(data).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

// ------------------------------------------------------------
// HMAC-SHA256
// ------------------------------------------------------------
Uint8List hmacSha256(List<int> key, List<int> msg) {
  var k = key.length > 64 ? sha256Bytes(key) : Uint8List.fromList(key);
  if (k.length < 64) {
    final padded = Uint8List(64)..setAll(0, k);
    k = padded;
  }
  final oKey = Uint8List(64), iKey = Uint8List(64);
  for (int i = 0; i < 64; i++) {
    oKey[i] = k[i] ^ 0x5c;
    iKey[i] = k[i] ^ 0x36;
  }
  final inner = sha256Bytes([...iKey, ...msg]);
  return sha256Bytes([...oKey, ...inner]);
}

String hmacSha256Hex(List<int> key, List<int> msg) =>
    hmacSha256(key, msg).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

bool hmacVerify(List<int> key, List<int> msg, String expectHex) {
  final calc = hmacSha256Hex(key, msg);
  if (calc.length != expectHex.length) return false;
  var diff = 0;
  for (int i = 0; i < calc.length; i++) {
    diff |= calc.codeUnitAt(i) ^ expectHex.codeUnitAt(i);
  }
  return diff == 0;
}

// ------------------------------------------------------------
// AES-128（仅正向分组加密，供 CTR 模式使用）
// ------------------------------------------------------------
const List<int> _sbox = [
  0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,
  0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,
  0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
  0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,
  0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,
  0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
  0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,
  0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,
  0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
  0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,
  0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,
  0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
  0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,
  0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,
  0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
  0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16,
];

const List<int> _rcon = [0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36];

class _Aes128 {
  final List<int> _rk; // 44 个 32bit 轮密钥字

  _Aes128(Uint8List key) : _rk = _expand(key);

  static List<int> _expand(Uint8List key) {
    final w = List<int>.filled(44, 0);
    for (int i = 0; i < 4; i++) {
      w[i] = (key[4 * i] << 24) | (key[4 * i + 1] << 16) | (key[4 * i + 2] << 8) | key[4 * i + 3];
    }
    for (int i = 4; i < 44; i++) {
      var t = w[i - 1];
      if (i % 4 == 0) {
        t = ((t << 8) | (t >>> 24)) & 0xffffffff; // RotWord
        t = (_sbox[(t >>> 24) & 0xff] << 24) |
            (_sbox[(t >>> 16) & 0xff] << 16) |
            (_sbox[(t >>> 8) & 0xff] << 8) |
            _sbox[t & 0xff];
        t ^= _rcon[i ~/ 4 - 1] << 24;
      }
      w[i] = w[i - 4] ^ t;
    }
    return w;
  }

  void _addRoundKey(Uint8List s, int round) {
    for (int c = 0; c < 4; c++) {
      final w = _rk[round * 4 + c];
      s[4 * c] ^= (w >>> 24) & 0xff;
      s[4 * c + 1] ^= (w >>> 16) & 0xff;
      s[4 * c + 2] ^= (w >>> 8) & 0xff;
      s[4 * c + 3] ^= w & 0xff;
    }
  }

  Uint8List encryptBlock(Uint8List inp) {
    final s = Uint8List.fromList(inp);
    _addRoundKey(s, 0);
    for (int round = 1; round < 10; round++) {
      // SubBytes
      for (int i = 0; i < 16; i++) {
        s[i] = _sbox[s[i]];
      }
      // ShiftRows
      var t = s[1]; s[1] = s[5]; s[5] = s[9]; s[9] = s[13]; s[13] = t;
      t = s[2]; s[2] = s[10]; s[10] = t;
      t = s[6]; s[6] = s[14]; s[14] = t;
      t = s[15]; s[15] = s[11]; s[11] = s[7]; s[7] = s[3]; s[3] = t;
      // MixColumns
      for (int c = 0; c < 4; c++) {
        final i = c * 4;
        final a0 = s[i], a1 = s[i + 1], a2 = s[i + 2], a3 = s[i + 3];
        final x0 = _xtime(a0), x1 = _xtime(a1), x2 = _xtime(a2), x3 = _xtime(a3);
        s[i] = x0 ^ a1 ^ x1 ^ a2 ^ a3;
        s[i + 1] = a0 ^ x1 ^ a2 ^ x2 ^ a3;
        s[i + 2] = a0 ^ a1 ^ x2 ^ a3 ^ x3;
        s[i + 3] = a0 ^ x0 ^ a1 ^ a2 ^ x3;
      }
      _addRoundKey(s, round);
    }
    for (int i = 0; i < 16; i++) {
      s[i] = _sbox[s[i]];
    }
    var t = s[1]; s[1] = s[5]; s[5] = s[9]; s[9] = s[13]; s[13] = t;
    t = s[2]; s[2] = s[10]; s[10] = t;
    t = s[6]; s[6] = s[14]; s[14] = t;
    t = s[15]; s[15] = s[11]; s[11] = s[7]; s[7] = s[3]; s[3] = t;
    _addRoundKey(s, 10);
    return s;
  }

  static int _xtime(int x) => ((x << 1) ^ ((x & 0x80) != 0 ? 0x1b : 0)) & 0xff;
}

/// AES-128 单块加密（公开供自测使用；CTR 内部走 _Aes128）
Uint8List aesEncryptBlock(Uint8List key16, Uint8List block16) =>
    _Aes128(key16).encryptBlock(block16);

/// AES-128-CTR：加解密同一函数（XOR 流密码）
/// [key16] 16 字节密钥，[nonce8] 8 字节随机数（明文随密文存储），返回转换后的数据
Uint8List aesCtrCrypt(Uint8List key16, Uint8List nonce8, Uint8List data) {
  final aes = _Aes128(key16);
  final out = Uint8List(data.length);
  final counter = Uint8List(16);
  counter.setRange(0, 8, nonce8);
  var ctrHi = 0, ctrLo = 0;
  for (int off = 0; off < data.length; off += 16) {
    counter[8] = (ctrHi >>> 24) & 0xff;
    counter[9] = (ctrHi >>> 16) & 0xff;
    counter[10] = (ctrHi >>> 8) & 0xff;
    counter[11] = ctrHi & 0xff;
    counter[12] = (ctrLo >>> 24) & 0xff;
    counter[13] = (ctrLo >>> 16) & 0xff;
    counter[14] = (ctrLo >>> 8) & 0xff;
    counter[15] = ctrLo & 0xff;
    final ks = aes.encryptBlock(counter);
    final n = min(16, data.length - off);
    for (int i = 0; i < n; i++) {
      out[off + i] = data[off + i] ^ ks[i];
    }
    ctrLo++;
    if (ctrLo > 0xffffffff) ctrHi++;
  }
  return out;
}

/// 安全随机字节
Uint8List randomBytes(int n, [Random? rnd]) {
  final r = rnd ?? Random.secure();
  return Uint8List.fromList(List<int>.generate(n, (_) => r.nextInt(256)));
}

String bytesToHex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

// ------------------------------------------------------------
// 请求签名（与服务端 api_sign 完全一致；密钥分段混淆存储）
// 签名串："{ts}\n{nonce}\n{k1=v1&k2=v2...}"，body 按 key ASCII 升序
// ------------------------------------------------------------
List<int> _kseg0() => const [26, 29, 29, 31, 26, 79, 27, 26, 19, 19, 28, 26, 28, 28, 78, 31];
List<int> _kseg1() => const [117, 122, 125, 116, 47, 43, 123, 40, 120, 40, 47, 126, 121, 126, 126, 120];
List<int> _kseg2() => const [47, 40, 42, 43, 123, 41, 43, 122, 42, 43, 44, 122, 127, 42, 43, 47];
List<int> _kseg3() => const [88, 12, 93, 93, 88, 86, 12, 12, 92, 87, 10, 89, 95, 90, 86, 10];

/// 运行时组装共享密钥（二进制中无明文）
String assembleApiSecret() {
  const masks = [0x2b, 0x4d, 0x19, 0x6e];
  final segs = [_kseg0(), _kseg1(), _kseg2(), _kseg3()];
  final out = StringBuffer();
  for (int i = 0; i < segs.length; i++) {
    for (final c in segs[i]) {
      out.writeCharCode(c ^ masks[i]);
    }
  }
  return out.toString();
}

/// 请求签名：HMAC-SHA256，输出 64 位 hex（全部按 UTF-8 字节，与 PHP 一致）
String signRequest(int ts, String nonce, Map body) {
  final keys = body.keys.toList()..sort();
  final parts = keys.map((k) => '$k=${body[k]}').join('&');
  final canonical = '$ts\n$nonce\n$parts';
  return hmacSha256Hex(utf8.encode(assembleApiSecret()), utf8.encode(canonical));
}

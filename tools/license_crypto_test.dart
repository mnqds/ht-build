// 纯 Dart 自测：加密原语标准向量 + 输出样例签名供 PHP 端比对
// 运行：dart run tools/license_crypto_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:social_simulator/license/sec_crypto.dart';

int _fail = 0;

void _check(String name, String expect, String actual) {
  final ok = expect == actual;
  if (!ok) _fail++;
  print('${ok ? "PASS" : "FAIL"}  $name');
  if (!ok) {
    print('      expect: $expect');
    print('      actual: $actual');
  }
}

void main() {
  // SHA-256 标准向量（NIST）
  _check('sha256("")',
      'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      sha256Hex(''.codeUnits));
  _check('sha256("abc")',
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      sha256Hex('abc'.codeUnits));
  // 中文 UTF-8：与 PHP hash('sha256','中文测试') 跨端比对
  print('dart_sha256_cn=' + sha256Hex(utf8.encode('中文测试')));

  // HMAC-SHA256（RFC 4231 Test Case 1/2）
  _check('hmac rfc4231-1',
      'b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7',
      hmacSha256Hex(List<int>.filled(20, 0x0b), 'Hi There'.codeUnits));
  _check('hmac rfc4231-2',
      '5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843',
      hmacSha256Hex('Jefe'.codeUnits, 'what do ya want for nothing?'.codeUnits));

  // AES-128（FIPS-197 附录C.1）
  final aesKey = Uint8List.fromList(List<int>.generate(16, (i) => i));
  final aesPlain = Uint8List.fromList([
    0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
    0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff,
  ]);
  final aesOut = aesEncryptBlock(aesKey, aesPlain);
  _check('aes-128 fips197',
      '69c4e0d86a7b0430d8cdb78070b4c55a', bytesToHex(aesOut));

  // AES-CTR 往返
  final ctrKey = Uint8List.fromList(List<int>.generate(16, (i) => i * 3 % 256));
  final nonce = randomBytes(8);
  final msg = utf8.encode('授权系统加密缓存往返测试 secret-1234567890');
  final enc = aesCtrCrypt(ctrKey, nonce, Uint8List.fromList(msg));
  final dec = aesCtrCrypt(ctrKey, nonce, enc);
  _check('aes-ctr roundtrip', bytesToHex(msg), bytesToHex(dec));

  // 密钥组装校验：应为 64 位 hex + 指纹（跨端用哈希比对，避免控制台编码失真）
  final secret = assembleApiSecret();
  _check('secret len=64 hex', 'true',
      (secret.length == 64 && RegExp(r'^[0-9a-f]{64}$').hasMatch(secret)).toString());
  print('dart_secret_sha=' + sha256Hex(utf8.encode(secret)));

  // 输出样例签名（供 php -r 对比）
  const ts = 1760000000;
  const sampleNonce = 'a1b2c3d4e5f60718293a4b5c6d7e8f90';
  final body = {
    'device_id': 'deviceTEST123',
    'device_fp': 'fpTESTfpTESTfpTESTfpTESTfpTESTfp12',
    'card_key': 'ABCD23456789EFGH',
    'platform': 'android',
    'app_version': '1.0.0',
  };
  final reqKeys = body.keys.toList()..sort();
  final reqCanon = '$ts\n$sampleNonce\n' + reqKeys.map((k) => '$k=${body[k]}').join('&');
  print('dart_canon_sha=' + sha256Hex(utf8.encode(reqCanon)));
  print('---- CROSS-CHECK ----');
  print('dart_sign=' + signRequest(ts, sampleNonce, body));

  // 输出样例响应签名（供 php 对比 verifyResponseSign）
  final resp = <String, dynamic>{
    'ok': true,
    'code': 0,
    'msg': 'ok',
    'watermark': false,
    'server_time': '2026-10-15 12:00:00',
    'announcement': {'title': '公告标题', 'content': '中文内容', 'version': 3},
  };
  final clone = Map<String, dynamic>.from(resp);
  final keys = clone.keys.toList()..sort();
  final ordered = <String, dynamic>{};
  for (final k in keys) {
    ordered[k] = clone[k];
  }
  final canonical = jsonEncode(ordered);
  final respSign = hmacSha256Hex(utf8.encode(assembleApiSecret()), utf8.encode(canonical));
  print('dart_resp_canonical=$canonical');
  print('dart_resp_sign=$respSign');
  // 自验签往返
  _check('verifyResponseSign roundtrip', 'true',
      hmacVerify(utf8.encode(assembleApiSecret()), utf8.encode(canonical), respSign).toString());

  print(_fail == 0 ? 'ALL PASS' : 'FAILED: $_fail');
}

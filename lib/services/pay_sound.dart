import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;

/// 支付到账语音播报
///
/// 素材来自星图原包（`assets/audio/payment_sound/rate-*/tts_*.wav`），
/// 5 种语速 × 19 段，播放时按金额拼接。
///
/// 用法：
///   await PaySound.play('340.18', speed: '1.0');              // 支付宝到账语音
///   await PaySound.play('340.18', speed: '1.0', wechat: true); // 微信到账语音
class PaySound {
  PaySound._();

  static const Map<String, String> speeds = {
    '0.5': 'rate-0.5',
    '0.75': 'rate-0.75',
    '1.0': 'rate-1.0',
    '1.25': 'rate-1.25',
    '1.5': 'rate-1.5',
  };

  static final AudioPlayer _player = AudioPlayer();
  static bool _playing = false;
  static int _gen = 0;
  static final Map<String, int> _durCache = {};

  /// 读取 wav 素材时长（毫秒）：解析 RIFF 头字节率与 data 长度，
  /// 不依赖 onPlayerComplete 事件（iOS 上短音频偶发不回调，会只播第一段）
  static Future<int> _wavDurationMs(String asset) async {
    final cached = _durCache[asset];
    if (cached != null) return cached;
    try {
      final data = await rootBundle.load(asset);
      final b = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      int pos = 12;
      int byteRate = 0;
      int dataSize = 0;
      while (pos + 8 <= b.length) {
        final id = String.fromCharCodes(b.sublist(pos, pos + 4));
        final size = b[pos + 4] | (b[pos + 5] << 8) | (b[pos + 6] << 16) | (b[pos + 7] << 24);
        if (id == 'fmt ' && pos + 20 <= b.length) {
          byteRate = b[pos + 16] | (b[pos + 17] << 8) | (b[pos + 18] << 16) | (b[pos + 19] << 24);
        } else if (id == 'data') {
          dataSize = size;
          break;
        }
        pos += 8 + size + (size.isOdd ? 1 : 0);
      }
      final ms = (byteRate > 0 && dataSize > 0)
          ? (dataSize * 1000 / byteRate).round()
          : 900;
      _durCache[asset] = ms;
      return ms;
    } catch (_) {
      return 900;
    }
  }

  /// 把金额文本拆成素材文件名序列（不含 .wav）
  ///
  /// '340.18' -> [tts_3, tts_hundred, tts_4, tts_ten, tts_0, tts_yuan, tts_dot, tts_1, tts_8]
  static List<String> amountSegments(String amountText, {bool withYuan = true}) {
    final digits = amountText.replaceAll(RegExp(r'[^0-9.]'), '');
    final parts = digits.split('.');
    final intText = parts[0].isEmpty ? '0' : parts[0];
    final decText = parts.length > 1 ? parts[1] : '';

    final out = <String>[];
    out.addAll(_readInteger(intText));
    if (withYuan) out.add('tts_yuan');
    if (decText.isNotEmpty) {
      out.add('tts_dot');
      for (final c in decText.split('')) {
        out.add('tts_$c');
      }
    }
    return out;
  }

  /// 中文整数读法（万位以内展开，十万/百万用单位近似）
  static List<String> _readInteger(String s) {
    final n = int.tryParse(s) ?? 0;
    if (n == 0) return ['tts_0'];
    if (n >= 1000000) {
      // 超百万：按「几百万」近似，避免素材缺失
      final m = (n / 1000000).floor();
      return ['tts_$m'.replaceAll('tts_10', 'tts_1'), 'tts_ten_million', 'tts_ten_million'];
    }
    if (n >= 100000) {
      final head = (n / 100000).floor();
      final rest = n % 100000;
      return ['tts_$head', 'tts_ten_million', ..._under10k(rest)];
    }
    if (n >= 10000) {
      final head = (n / 10000).floor();
      final rest = n % 10000;
      return ['tts_$head', 'tts_ten_thousand', ..._under10k(rest)];
    }
    return _under10k(n);
  }

  /// 0..9999
  static List<String> _under10k(int n) {
    if (n == 0) return const [];
    final out = <String>[];
    final thousands = n ~/ 1000;
    final hundreds = (n % 1000) ~/ 100;
    final tens = (n % 100) ~/ 10;
    final ones = n % 10;
    if (thousands > 0) {
      out.add('tts_$thousands');
      out.add('tts_thousand');
    }
    if (hundreds > 0) {
      out.add('tts_$hundreds');
      out.add('tts_hundred');
    }
    if (tens > 0) {
      if (tens == 1 && thousands == 0 && hundreds == 0) {
        out.add('tts_ten'); // 十几：不说「一十」
      } else {
        out.add('tts_$tens');
        out.add('tts_ten');
      }
    }
    if (ones > 0) out.add('tts_$ones');
    return out;
  }

  /// 播放一次完整播报
  static Future<void> play(
    String amountText, {
    String speed = '1.0',
    bool wechat = false,
  }) async {
    if (_playing) return;
    _playing = true;
    final myGen = ++_gen;
    final dir = speeds[speed] ?? 'rate-1.0';
    final segs = <String>[
      if (wechat) 'tts_wxsuccess' else 'tts_success',
      ...amountSegments(amountText),
    ];
    try {
      for (final seg in segs) {
        // 被 stop()/新播报打断后立即结束，避免停止后仍继续播报
        if (myGen != _gen) return;
        final asset = 'audio/payment_sound/$dir/$seg.wav';
        final ms = await _wavDurationMs(asset);
        if (myGen != _gen) return;
        await _player.play(AssetSource(asset));
        if (myGen != _gen) return;
        // 按素材真实时长等待播完再播下一段，保证整串金额完整播报
        await Future.delayed(Duration(milliseconds: ms + 70));
      }
    } catch (_) {
      // 单次播放失败不抛给调用方，避免循环播报中断
    } finally {
      if (myGen == _gen) _playing = false;
    }
  }

  /// 停止（立即中断尚未播完的语音序列）
  static Future<void> stop() async {
    _gen++;
    _playing = false;
    try {
      await _player.stop();
    } catch (_) {}
  }
}

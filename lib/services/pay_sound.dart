import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

/// 支付到账语音播报
///
/// 素材来自星图原包（`assets/audio/payment_sound/rate-*/tts_*.wav`），
/// 5 种语速 × 19 段，播放时按金额拼接。
///
/// 性能优化：提前把片段读入内存，播放时按 PCM 直接拼接成单个 WAV 一次播放，
/// 不再逐段启动播放器，也不在段间额外等待 70ms（原版连续播报无段间停顿）。
class PaySound {
  PaySound._();

  static const Map<String, String> speeds = {
    '0.5': 'rate-0.5',
    '0.75': 'rate-0.75',
    '1.0': 'rate-1.0',
    '1.25': 'rate-1.25',
    '1.5': 'rate-1.5',
  };

  static const List<String> _allSegments = [
    'tts_0', 'tts_1', 'tts_2', 'tts_3', 'tts_4',
    'tts_5', 'tts_6', 'tts_7', 'tts_8', 'tts_9',
    'tts_dot', 'tts_hundred', 'tts_success', 'tts_ten',
    'tts_ten_million', 'tts_ten_thousand', 'tts_thousand',
    'tts_wxsuccess', 'tts_yuan',
  ];

  static final AudioPlayer _player = AudioPlayer();
  static bool _playing = false;
  static int _gen = 0;

  static final Map<String, Uint8List> _bytesCache = {};
  static final Map<String, Future<Uint8List>> _loading = {};
  static final Map<String, Uint8List> _mergedCache = {};
  static final Map<String, String> _wavFileCache = {};

  static Future<void>? _warmFuture;
  static bool _warmed = false;

  /// 预加载默认语速全部 19 段语音（约 0.6MB，并行读取），消除首次播放读盘延迟
  static Future<void> warmUp() {
    if (_warmed) return Future.value();
    return _warmFuture ??= _doWarmUp();
  }

  static Future<void> _doWarmUp() async {
    try {
      final dir = speeds['1.0']!;
      await Future.wait(
        _allSegments.map((s) => _loadWav('assets/audio/payment_sound/$dir/$s.wav')),
      );
      _warmed = true;
    } catch (_) {
      _warmFuture = null;
    }
  }

  static Future<Uint8List> _loadWav(String asset) async {
    final cached = _bytesCache[asset];
    if (cached != null) return cached;
    final pending = _loading[asset];
    if (pending != null) return pending;
    final fut = () async {
      final data = await rootBundle.load(asset);
      final view =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      _bytesCache[asset] = view;
      return view;
    }();
    _loading[asset] = fut;
    try {
      return await fut;
    } finally {
      _loading.remove(asset);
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

  /// 解析第一段 WAV 的 fmt 参数与 data 区间
  static _WavChunkInfo? _parseWav(Uint8List b) {
    if (b.length < 44) return null;
    int pos = 12;
    int audioFormat = 1, channels = 1, sampleRate = 22050;
    int byteRate = 44100, blockAlign = 2, bits = 16;
    bool hasFmt = false;
    while (pos + 8 <= b.length) {
      final id = String.fromCharCodes(b.sublist(pos, pos + 4));
      final size =
          b[pos + 4] | (b[pos + 5] << 8) | (b[pos + 6] << 16) | (b[pos + 7] << 24);
      final start = pos + 8;
      if (id == 'fmt ' && start + 16 <= b.length) {
        final bd = ByteData.sublistView(b);
        audioFormat = bd.getUint16(start, Endian.little);
        channels = bd.getUint16(start + 2, Endian.little);
        sampleRate = bd.getUint32(start + 4, Endian.little);
        byteRate = bd.getUint32(start + 8, Endian.little);
        blockAlign = bd.getUint16(start + 12, Endian.little);
        bits = bd.getUint16(start + 14, Endian.little);
        hasFmt = true;
      } else if (id == 'data') {
        if (!hasFmt) return null;
        final end = (start + size).clamp(0, b.length);
        if (end <= start) return null;
        return _WavChunkInfo(
          audioFormat: audioFormat,
          channels: channels,
          sampleRate: sampleRate,
          byteRate: byteRate,
          blockAlign: blockAlign,
          bits: bits,
          dataStart: start,
          dataLength: end - start,
        );
      }
      pos = start + size + (size.isOdd ? 1 : 0);
    }
    return null;
  }

  /// 将多段同格式 PCM 数据拼成一个标准 44 字节头的 WAV
  static Uint8List _mergeWavs(List<Uint8List> parts) {
    final first = _parseWav(parts.first);
    if (first == null) throw StateError('invalid wav');
    final pcmParts = <Uint8List>[];
    int totalData = 0;
    for (final b in parts) {
      final info = identical(b, parts.first) ? first : _parseWav(b);
      if (info == null) throw StateError('invalid wav');
      final pcm = Uint8List.sublistView(b, info.dataStart, info.dataStart + info.dataLength);
      pcmParts.add(pcm);
      totalData += pcm.length;
    }
    final out = Uint8List(44 + totalData);
    out.setRange(0, 4, 'RIFF'.codeUnits);
    out.setRange(8, 12, 'WAVE'.codeUnits);
    out.setRange(12, 16, 'fmt '.codeUnits);
    out.setRange(36, 40, 'data'.codeUnits);
    final bd = ByteData.sublistView(out);
    bd.setUint32(4, 36 + totalData, Endian.little);
    bd.setUint32(16, 16, Endian.little);
    bd.setUint16(20, first.audioFormat, Endian.little);
    bd.setUint16(22, first.channels, Endian.little);
    bd.setUint32(24, first.sampleRate, Endian.little);
    bd.setUint32(28, first.byteRate, Endian.little);
    bd.setUint16(32, first.blockAlign, Endian.little);
    bd.setUint16(34, first.bits, Endian.little);
    bd.setUint32(40, totalData, Endian.little);
    int off = 44;
    for (final pcm in pcmParts) {
      out.setRange(off, off + pcm.length, pcm);
      off += pcm.length;
    }
    return out;
  }

  /// 将合并后的 WAV 落到缓存文件，MediaPlayer 走本地文件源启动最稳定（软解/硬解兼容）
  static Future<String> _ensureWavFile(String key, Uint8List wav) async {
    final cached = _wavFileCache[key];
    if (cached != null) return cached;
    final dir = await getTemporaryDirectory();
    final safe = key.replaceAll(RegExp(r'[^0-9A-Za-z_.-]'), '_');
    final f = File('${dir.path}/pay_sound_$safe.wav');
    try {
      if (!await f.exists() || await f.length() != wav.length) {
        await f.writeAsBytes(wav, flush: true);
      }
    } catch (_) {}
    _wavFileCache[key] = f.path;
    return f.path;
  }

  /// 从合并后的标准 WAV 读取时长（毫秒）
  static int _wavDurationMs(Uint8List b) {
    if (b.length < 44) return 900;
    final bd = ByteData.sublistView(b);
    final byteRate = bd.getUint32(28, Endian.little);
    final dataSize = bd.getUint32(40, Endian.little);
    if (byteRate <= 0 || dataSize <= 0) return 900;
    return (dataSize * 1000 / byteRate).round();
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
      final parts = await Future.wait(
        segs.map((s) => _loadWav('assets/audio/payment_sound/$dir/$s.wav')),
      );
      if (myGen != _gen) return;
      final key = '$dir|${wechat ? 1 : 0}|$amountText';
      var wav = _mergedCache[key];
      if (wav == null) {
        wav = _mergeWavs(parts);
        if (_mergedCache.length >= 16) {
          _mergedCache.remove(_mergedCache.keys.first);
        }
        _mergedCache[key] = wav;
      }
      final ms = _wavDurationMs(wav);
      if (myGen != _gen) return;
      // 合并整包落缓存文件后单次播放：一次启动播放器，段间零停顿，贴近原版连续 TTS
      final path = await _ensureWavFile(key, wav);
      if (myGen != _gen) return;
      await _player.play(DeviceFileSource(path));
      if (myGen != _gen) return;
      await Future.delayed(Duration(milliseconds: ms + 20));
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

class _WavChunkInfo {
  final int audioFormat;
  final int channels;
  final int sampleRate;
  final int byteRate;
  final int blockAlign;
  final int bits;
  final int dataStart;
  final int dataLength;

  const _WavChunkInfo({
    required this.audioFormat,
    required this.channels,
    required this.sampleRate,
    required this.byteRate,
    required this.blockAlign,
    required this.bits,
    required this.dataStart,
    required this.dataLength,
  });
}

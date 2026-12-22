// ============================================================
// 加密资源的运行时解密加载
// 图片（assets/img、assets/images）已用 ChaCha20 加密入包，
// 通过 SecureAssetBundle 读取并在内存中解密后再交给 Flutter 解码；
// 未加密资源（文本等）原样返回，兼容过渡期。
//
// 用法（已在全项目替换）：
//   SecureImage.asset('assets/img/xxx.png', ...)
//   DecorationImage(image: SecureAssetImage('assets/img/xxx.png'))
//   SvgPicture.asset('assets/img/xxx.svg', bundle: SecureAssets.bundle)
// ============================================================
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'asset_cipher.dart';

class SecureAssets {
  SecureAssets._();

  /// 解密资源包：Image.asset / AssetImage / SvgPicture 传入此 bundle
  static final AssetBundle bundle = _SecureAssetBundle();

  /// 直接按密钥取解密后的字节（供 ui.instantiateImageCodec 等场景）
  static Future<Uint8List> loadBytes(String key) async {
    final data = await bundle.load(key);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  /// 读取文本资源（如需要可加密 assets/text）
  static Future<String> loadString(String key) async {
    final bytes = await loadBytes(key);
    return utf8.decode(bytes);
  }
}

class _SecureAssetBundle extends CachingAssetBundle {
  static const int _maxCacheBytes = 24 * 1024 * 1024; // 解密明文缓存上限
  static const int _singleCacheLimit = 2 * 1024 * 1024; // 超过 2MB 的大图不缓存

  final LinkedHashMap<String, ByteData> _cache = LinkedHashMap<String, ByteData>();
  int _cachedBytes = 0;

  @override
  Future<ByteData> load(String key) async {
    final hit = _cache.remove(key);
    if (hit != null) {
      _cache[key] = hit; // 最近使用移到末尾（LRU）
      return hit;
    }
    final raw = await rootBundle.load(key);
    final bytes = Uint8List.sublistView(raw);
    if (!AssetCipher.isEncrypted(bytes)) return raw;
    final plain = AssetCipher.decrypt(bytes);
    final data = ByteData.sublistView(plain);
    if (plain.length <= _singleCacheLimit) {
      _cache[key] = data;
      _cachedBytes += plain.length;
      while (_cachedBytes > _maxCacheBytes && _cache.isNotEmpty) {
        final oldestKey = _cache.keys.first;
        final removed = _cache.remove(oldestKey)!;
        _cachedBytes -= removed.lengthInBytes;
      }
    }
    return data;
  }
}

/// 与 AssetImage 等价（支持 const），但固定通过 SecureAssets.bundle 解密加载。
/// 项目内资源均为平铺文件（无 @2x/@3x 变体），obtainKey 直接返回 1.0 倍率。
class SecureAssetImage extends AssetBundleImageProvider {
  final String assetName;
  final String? package;
  const SecureAssetImage(this.assetName, {this.package});

  String get keyName =>
      package == null ? assetName : 'packages/$package/$assetName';

  @override
  Future<AssetBundleImageKey> obtainKey(ImageConfiguration configuration) {
    return SynchronousFuture<AssetBundleImageKey>(
      AssetBundleImageKey(
        bundle: SecureAssets.bundle,
        name: keyName,
        scale: 1.0,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other.runtimeType == runtimeType &&
        other is SecureAssetImage &&
        other.assetName == assetName &&
        other.package == package;
  }

  @override
  int get hashCode => Object.hash(assetName, package, SecureAssets.bundle);
}

/// 与 Image.asset 构造参数完全兼容的加密图片组件（支持 const 构造）
class SecureImage extends StatelessWidget {
  final String name;
  final AssetBundle? bundle;
  final ImageFrameBuilder? frameBuilder;
  final ImageErrorWidgetBuilder? errorBuilder;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final double? scale;
  final double? width;
  final double? height;
  final Color? color;
  final Animation<double>? opacity;
  final BlendMode? colorBlendMode;
  final BoxFit? fit;
  final AlignmentGeometry alignment;
  final ImageRepeat repeat;
  final Rect? centerSlice;
  final bool matchTextDirection;
  final bool gaplessPlayback;
  final bool isAntiAlias;
  final String? package;
  final FilterQuality filterQuality;
  final int? cacheWidth;
  final int? cacheHeight;

  const SecureImage.asset(
    this.name, {
    super.key,
    this.bundle,
    this.frameBuilder,
    this.errorBuilder,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.scale,
    this.width,
    this.height,
    this.color,
    this.opacity,
    this.colorBlendMode,
    this.fit,
    this.alignment = Alignment.center,
    this.repeat = ImageRepeat.noRepeat,
    this.centerSlice,
    this.matchTextDirection = false,
    this.gaplessPlayback = false,
    this.isAntiAlias = false,
    this.package,
    this.filterQuality = FilterQuality.medium,
    this.cacheWidth,
    this.cacheHeight,
  })  : assert(cacheWidth == null || cacheWidth > 0),
        assert(cacheHeight == null || cacheHeight > 0);

  @override
  Widget build(BuildContext context) {
    return Image(
      image: ResizeImage.resizeIfNeeded(
        cacheWidth,
        cacheHeight,
        scale != null
            ? ExactAssetImage(
                name,
                bundle: SecureAssets.bundle,
                scale: scale!,
                package: package,
              )
            : AssetImage(
                name,
                bundle: SecureAssets.bundle,
                package: package,
              ),
      ),
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      filterQuality: filterQuality,
    );
  }
}

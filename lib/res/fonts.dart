/// 字体族回退表
///
/// 原版星图 APK 的 FontManifest 仅注册 MaterialIcons / CupertinoIcons，
/// 没有任何中文字体：中文在 iOS 使用系统 PingFang SC，在 Android 使用系统字体。
/// 因此这里的微信/中文族不再强制指定字体，交由系统默认字体渲染。
class F {
  F._();

  /// 微信：系统默认字体（与原版一致）
  static const List<String> wx = [];

  /// 微信强提示数字（仅保留数字字形，中文走系统回退）
  static const List<String> wxSup = ['WeChatSansSup'];

  /// 支付宝：数字优先 AlipayNumber
  static const List<String> zfb = ['AlipayNumber', 'SFProDisplay'];

  /// 支付宝金额 DIN
  static const List<String> zfbNum = ['DINPro', 'AlipayNumber', 'SFProDisplay'];

  /// 纯中文：系统默认字体
  static const List<String> han = [];
}

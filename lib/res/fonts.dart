/// 字体族（均来自参考 APK assets/fonts）
class F {
  F._();

  /// 微信：英文/数字字形，中文自动回退思源黑体
  static const List<String> wx = ['WeChatSans', 'SourceHanSans'];

  /// 微信强提示数字
  static const List<String> wxSup = ['WeChatSansSup', 'WeChatSans', 'SourceHanSans'];

  /// 支付宝：数字优先 AlipayNumber
  static const List<String> zfb = ['AlipayNumber', 'SFProDisplay', 'SourceHanSans'];

  /// 支付宝金额 DIN
  static const List<String> zfbNum = ['DINPro', 'AlipayNumber', 'SFProDisplay', 'SourceHanSans'];

  /// 纯中文
  static const List<String> han = ['SourceHanSans'];
}

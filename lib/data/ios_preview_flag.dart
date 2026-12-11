/// iOS 预览开关：仅本地 Windows 预览时通过 --dart-define=IOS_PREVIEW=true 打开。
/// Android / iOS 正式打包不传该参数，恒为 false，不影响任何端的行为。
const bool kIosPreview = bool.fromEnvironment('IOS_PREVIEW');

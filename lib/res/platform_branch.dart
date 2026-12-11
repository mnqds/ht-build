/// platform_branch.dart — 统一的平台判定（iOS 副本专用）
///
/// 背景：工程里原先有 33 处 `Platform.isIOS`，其中 6 处没兼顾 `kIosPreview`，
/// 导致 `--dart-define=IOS_PREVIEW=true` 预览时仍走安卓分支。
///
/// 用法：把 `Platform.isIOS` 换成 `isIOS`（需 import 本文件）。
/// 真机上结果与原先完全一致；预览时才真正生效。
library;

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

import '../data/ios_preview_flag.dart';

/// 统一 iOS 判定：编译期预览开关 或 运行平台
bool get isIOS => kIosPreview || (!kIsWeb && Platform.isIOS);

/// 与 isIOS 互斥，避免两端都 false 的空洞
bool get isAndroid => !isIOS;

# ============================================================
# R8 混淆规则（release）
# Flutter 引擎与插件注册走默认 keep 规则；此处只保留必要项
# ============================================================

# Flutter 引擎核心（Native 回调）
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.common.** { *; }

# 插件注册表（反射生成，不可混淆）
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# MainActivity 的 MethodChannel 由名字字符串匹配，类本身保留
-keep class com.simulator.social_simulator.MainActivity { *; }

# kotlin.Metadata / 注解（R8 需要）
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn kotlin.**
-dontwarn org.jetbrains.annotations.**

# Play Store 动态分包（本项目未使用 deferred components，仅引擎引用，直接忽略）
-dontwarn com.google.android.play.core.**

# 调试栈剥离由 AOT --obfuscate + 360 加固完成，R8 产出混淆栈映射留档
-printusage build/outputs/mapping/usage.txt
-printmapping build/outputs/mapping/mapping.txt

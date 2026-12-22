import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.simulator.social_simulator"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // 目标 ABI：debug 默认 x86_64（MuMu），release 默认 arm64-v8a（真机）
    val isReleaseBuild = gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }
    val targetAbi = System.getenv("TARGET_ABI")?.trim()?.takeIf { it.isNotEmpty() }
        ?: if (isReleaseBuild) "arm64-v8a" else "x86_64"

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.simulator.social_simulator"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // 单 ABI 构建：debug 默认 x86_64（MuMu 模拟器），release 默认 arm64-v8a（真机）。
        // 可用环境变量 TARGET_ABI 覆盖（如 release 测试包需要 x86_64）。
        // 单 ABI 可避免 jni 插件多 ABI 并发配置 CMake 的竞态并大幅减小体积。
        ndk {
            abiFilters += listOf(targetAbi)
        }
    }

    packaging {
        // AGP 8.11 起 abiFilters 不再过滤 AAR 依赖（腾讯地图等）自带的
        // 多 ABI jniLibs，这里在打包阶段按 targetAbi 剔除其余架构
        jniLibs {
            excludes += setOf("lib/x86/**", "lib/armeabi/**")
            excludes += listOf("arm64-v8a", "armeabi-v7a", "x86", "x86_64")
                .filter { it != targetAbi }
                .map { "lib/$it/**" }
        }
    }

    signingConfigs {
        // 口令不入库：优先环境变量（KEYSTORE_PASS / KEYSTORE_ALIAS / KEYSTORE_KEY_PASS），
        // 其次本地 android/key.properties（已 gitignore）
        val kp = Properties()
        val kpFile = rootProject.file("key.properties")
        if (kpFile.exists()) kpFile.inputStream().use { kp.load(it) }
        fun secret(key: String, env: String): String {
            val v = System.getenv(env)
            if (!v.isNullOrEmpty()) return v
            return kp.getProperty(key) ?: ""
        }
        // keystore 放在项目内，避免写入 Android SDK 目录被拒绝
        create("local") {
            storeFile = file("../keystore/local.jks")
            storePassword = secret("storePassword", "KEYSTORE_PASS")
            keyAlias = secret("keyAlias", "KEYSTORE_ALIAS")
            keyPassword = secret("keyPassword", "KEYSTORE_KEY_PASS")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("local")
            // R8 代码混淆 + 资源收缩
            // （字符串加密与控制流虚拟化由 360 加固 VMP 层承担，见 scripts/jiagu_360.sh）
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    // Kotlin 2.0.0 兼容写法（top-level compilerOptions DSL 需 KGP 2.1+ / AGP 9）
    kotlinOptions {
        jvmTarget = "17"
    }
}

flutter {
    source = "../.."
}

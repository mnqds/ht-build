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

        // 调试/模拟器阶段只构建 x86_64（MuMu 模拟器主 ABI）：
        // 单 ABI 可避免 jni 插件为多 ABI 并发配置 CMake 时，共享目录里 hash_key.txt
        // 被并发读写导致的“拒绝访问”竞态，同时大幅缩短构建时间。
        // 发布前恢复为 listOf("arm64-v8a", "armeabi-v7a", "x86_64")。
        ndk {
            abiFilters += listOf("x86_64")
        }
    }

    packaging {
        // AGP 8.11 起 abiFilters 不再过滤 AAR 依赖（腾讯地图等）自带的
        // x86/x86_64 jniLibs，这里在打包阶段直接剔除
        jniLibs.excludes += setOf("lib/x86/**", "lib/armeabi/**")
    }

    signingConfigs {
        // 口令不入库：优先环境变量（KEYSTORE_PASS / KEYSTORE_ALIAS / KEYSTORE_KEY_PASS），
        // 其次本地 android/key.properties（已 gitignore）
        val kp = java.util.Properties()
        val kpFile = rootProject.file("key.properties")
        if (kpFile.exists()) kpFile.inputStream().use { kp.load(it) }
        fun secret(key: String, env: String): String =
            System.getenv(env) ?: kp.getProperty(key) ?: ""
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

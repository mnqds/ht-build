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

        // 只打包真机使用的架构（对标原版 22.apk：仅 arm64-v8a + armeabi-v7a）。
        // 默认会额外打入 x86/x86_64/armeabi 三套模拟器/旧架构，每套都要完整复制
        // libflutter.so / libapp.so / libtxmapengine.so 等，白占约 55MB。
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a", "x86_64")
        }
    }

    packaging {
        // AGP 8.11 起 abiFilters 不再过滤 AAR 依赖（腾讯地图等）自带的
        // x86/x86_64 jniLibs，这里在打包阶段直接剔除
        jniLibs.excludes += setOf("lib/x86/**", "lib/armeabi/**")
    }

    signingConfigs {
        // keystore 放在项目内，避免写入 Android SDK 目录被拒绝
        create("local") {
            storeFile = file("../keystore/local.jks")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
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

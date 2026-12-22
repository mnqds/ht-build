@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================================
REM 一键发布流水线
REM   用法:  scripts\build_release.bat fast     只混淆打包，不加固
REM          scripts\build_release.bat jiagu    打包 + 360加固 + 重签名
REM
REM 安卓产物链: 资源加密检查/加密
REM           -> flutter build apk(--obfuscate 混淆)
REM           -> 360加固保(jiagu.jar, VMP/字符串加密/防二次打包)
REM           -> apksigner 重签名(v1+v2)
REM
REM 敏感信息不要写进仓库，统一用环境变量注入：
REM   KEYSTORE_PASS / KEYSTORE_ALIAS / KEYSTORE_KEY_PASS   签名证书口令（必填）
REM   JIAGU_USER / JIAGU_PASS                             360加固保账号（jiagu 模式必填）
REM 可选环境变量：
REM   FLUTTER             flutter.bat 路径（默认 D:\project\flutter\bin\flutter.bat）
REM   ANDROID_HOME        Android SDK 路径（默认 D:\AndroidHome\sdk）
REM   SSL_PINS            证书指纹（逗号分隔），注入 --dart-define=SSL_PINS
REM   EXPECT_ANDROID_SIG  期望签名证书 SHA256，注入 --dart-define
REM   JIAGU_JAR           jiagu.jar 路径（默认 C:\jiagu\app\jiagu.jar）
REM
REM iOS 符号剥离(手动执行, 需 macOS):
REM   flutter build ipa --release --no-codesign --obfuscate ^
REM     --split-debug-info=build\ios-symbols ^
REM     --dart-define=EXPECT_IOS_SIG=<bundleId的SHA256>
REM ============================================================

REM ---------- 路径（默认值按本机环境，可用环境变量覆盖） ----------
for %%I in ("%~dp0..") do set "PROJ=%%~fI"
if "%FLUTTER%"=="" set "FLUTTER=D:\project\flutter\bin\flutter.bat"
if "%ANDROID_HOME%"=="" set "ANDROID_HOME=D:\AndroidHome\sdk"
set "BUILD_TOOLS=%ANDROID_HOME%\build-tools\36.0.0"
if not exist "%BUILD_TOOLS%\apksigner.bat" (
  for /d %%d in ("%ANDROID_HOME%\build-tools\*") do set "BUILD_TOOLS=%%d"
)
set "APKSIGNER=%BUILD_TOOLS%\apksigner.bat"
for %%F in ("%FLUTTER%") do set "FLUTTER_DIR=%%~dpF"
set "DART=%FLUTTER_DIR%cache\dart-sdk\bin\dart.exe"
set "KEYSTORE=%PROJ%\android\keystore\local.jks"
if "%JIAGU_JAR%"=="" set "JIAGU_JAR=C:\jiagu\app\jiagu.jar"
set "JIAGU_OUT=%PROJ%\build\jiagu_out"

set "MODE=%~1"
if "%MODE%"=="" set "MODE=fast"

REM ---------- 敏感信息校验（禁止硬编码在仓库） ----------
if "%KEYSTORE_PASS%"=="" (
  echo [ERROR] 未设置 KEYSTORE_PASS，请先通过环境变量提供签名证书口令
  exit /b 1
)
if "%KEYSTORE_ALIAS%"=="" (
  echo [ERROR] 未设置 KEYSTORE_ALIAS
  exit /b 1
)
if "%KEYSTORE_KEY_PASS%"=="" (
  echo [ERROR] 未设置 KEYSTORE_KEY_PASS
  exit /b 1
)
if not exist "%KEYSTORE%" (
  echo [ERROR] keystore not found: %KEYSTORE%
  exit /b 1
)
if not exist "%FLUTTER%" (
  echo [ERROR] flutter not found: %FLUTTER%
  exit /b 1
)

REM ---------- [0/4] 随机构建盐 + 资源加密 ----------
REM BUILD_SALT：每包随机 → 授权缓存密钥随包变化
for /f %%i in ('powershell -NoProfile -Command "[guid]::NewGuid().ToString('N')"') do set "BUILD_SALT=%%i"
echo [0/4] BUILD_SALT=%BUILD_SALT%

pushd "%PROJ%"
echo       check/encrypt image assets...
"%DART%" "%PROJ%\tool\encrypt_assets.dart" encrypt
if errorlevel 1 (
  echo [ERROR] asset encrypt failed
  popd & exit /b 1
)

REM ---------- 可选注入（SSL Pinning / 期望签名证书） ----------
set "EXTRA_DEFS="
if not "%SSL_PINS%"=="" set "EXTRA_DEFS=!EXTRA_DEFS! --dart-define=SSL_PINS=%SSL_PINS%"
if not "%EXPECT_ANDROID_SIG%"=="" set "EXTRA_DEFS=!EXTRA_DEFS! --dart-define=EXPECT_ANDROID_SIG=%EXPECT_ANDROID_SIG%"

REM ---------- [1/4] Flutter 混淆打包 ----------
echo [1/4] Flutter release build (obfuscate)...
if not exist build\symbols mkdir build\symbols
call "%FLUTTER%" build apk --release --no-tree-shake-icons ^
  --obfuscate --split-debug-info=build\symbols ^
  --dart-define=BUILD_SALT=%BUILD_SALT% !EXTRA_DEFS!
if errorlevel 1 (
  echo [ERROR] flutter build failed
  popd & exit /b 1
)

set "APK_IN=%PROJ%\build\app\outputs\flutter-apk\app-release.apk"
if not exist "%APK_IN%" (
  echo [ERROR] apk not found: %APK_IN%
  popd & exit /b 1
)
echo       OK: %APK_IN%

REM ---------- fast 模式: 直接签名后结束 ----------
if /i "%MODE%"=="fast" (
  echo [2/3] skip jiagu (fast mode)
  echo [3/3] apksigner sign...
  call "%APKSIGNER%" sign --ks "%KEYSTORE%" --ks-pass env:KEYSTORE_PASS ^
    --ks-key-alias %KEYSTORE_ALIAS% --key-pass env:KEYSTORE_KEY_PASS ^
    --out "%PROJ%\build\app\outputs\flutter-apk\app-release-signed.apk" "%APK_IN%"
  if errorlevel 1 ( echo [ERROR] apksigner failed & popd & exit /b 1 )
  call "%APKSIGNER%" verify --print-certs "%PROJ%\build\app\outputs\flutter-apk\app-release-signed.apk"
  echo.
  echo DONE: %PROJ%\build\app\outputs\flutter-apk\app-release-signed.apk
  popd & exit /b 0
)

REM ---------- jiagu 模式 ----------
if "%JIAGU_USER%"=="" (
  echo [ERROR] 未设置 JIAGU_USER / JIAGU_PASS 环境变量
  popd & exit /b 1
)
if "%JIAGU_PASS%"=="" (
  echo [ERROR] 未设置 JIAGU_PASS 环境变量
  popd & exit /b 1
)
if not exist "%JIAGU_JAR%" (
  echo [ERROR] jiagu.jar not found: %JIAGU_JAR%
  echo         从 jiagu.360.cn 下载加固保客户端, 或用 JIAGU_JAR 指定路径
  popd & exit /b 1
)

REM ---------- [2/4] 导入签名到加固保(首次一次性) ----------
echo [2/4] jiagu importsign...
java -jar "%JIAGU_JAR%" -importsign "%KEYSTORE%" %KEYSTORE_PASS% %KEYSTORE_ALIAS% %KEYSTORE_KEY_PASS%
if errorlevel 1 (
  echo [WARN] importsign failed, 加固后需手动 apksigner 签名(脚本已兜底)
)

REM ---------- [3/4] 登录 + 加固 ----------
echo [3/4] jiagu login + jiagu...
if not exist "%JIAGU_OUT%" mkdir "%JIAGU_OUT%"
java -jar "%JIAGU_JAR%" -login %JIAGU_USER% %JIAGU_PASS%
if errorlevel 1 ( echo [ERROR] jiagu login failed & popd & exit /b 1 )
java -jar "%JIAGU_JAR%" -jiagu "%APK_IN%" "%JIAGU_OUT%"
if errorlevel 1 ( echo [ERROR] jiagu failed & popd & exit /b 1 )

REM 加固产物固定命名 xxx_jiagu.apk
set "APK_JIAGU=%JIAGU_OUT%\app-release_jiagu.apk"
if not exist "%APK_JIAGU%" (
  for %%f in ("%JIAGU_OUT%\*_jiagu.apk") do set "APK_JIAGU=%%f"
)
if not exist "%APK_JIAGU%" (
  echo [ERROR] jiagu output not found in %JIAGU_OUT%
  popd & exit /b 1
)
echo       OK: %APK_JIAGU%

REM ---------- [4/4] 重签名 ----------
echo [4/4] apksigner re-sign...
call "%APKSIGNER%" sign --ks "%KEYSTORE%" --ks-pass env:KEYSTORE_PASS ^
  --ks-key-alias %KEYSTORE_ALIAS% --key-pass env:KEYSTORE_KEY_PASS ^
  --out "%JIAGU_OUT%\app-release-final.apk" "%APK_JIAGU%"
if errorlevel 1 ( echo [ERROR] apksigner failed & popd & exit /b 1 )
call "%APKSIGNER%" verify --print-certs "%JIAGU_OUT%\app-release-final.apk"
popd

echo.
echo ============================================================
echo DONE: %JIAGU_OUT%\app-release-final.apk
echo 注意: 安装前先卸载旧包(签名冲突会导致静默安装失败)
echo ============================================================
endlocal

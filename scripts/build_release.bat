@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM ============================================================
REM 一键发布流水线
REM   用法:  scripts\build_release.bat fast     只混淆打包，不加固
REM          scripts\build_release.bat jiagu    打包 + 360加固 + 重签名
REM
REM 安卓产物链: flutter build apk(--obfuscate 混淆)
REM           -> 360加固保(jiagu.jar, VMP/字符串加密/防二次打包)
REM           -> apksigner 重签名(v1+v2)
REM
REM iOS 符号剥离(手动执行, 需 macOS):
REM   flutter build ipa --release --no-codesign --obfuscate ^
REM     --split-debug-info=build\ios-symbols ^
REM     --dart-define=EXPECT_IOS_SIG=<bundleId的SHA256>
REM   --obfuscate 自动剥离 Dart 符号; Xcode Release 默认
REM   Strip Linked Product=YES 已剥离本地符号; dSYM 只留在
REM   --split-debug-info 目录(本地保存, 勿随包分发), IPA 内不含符号表
REM
REM SSL_PINS: 服务器证书部署后采集并注入:
REM   openssl s_client -connect 域名:443 -servername 域名 </dev/null 2>/dev/null ^
REM     | openssl x509 -outform der | openssl dgst -sha256
REM   --dart-define=SSL_PINS=主证书fp,备用证书fp
REM ============================================================

REM ---------- 配置区(按实际环境核对) ----------
set "FLUTTER=C:\src\flutter\bin\flutter.bat"
set "PROJ=D:\project\ssbuild"
set "BUILD_TOOLS=D:\AndroidHome\Sdk\build-tools\36.0.0"
set "APKSIGNER=%BUILD_TOOLS%\apksigner.bat"
set "DART=C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe"

REM 签名(与 android/app/build.gradle.kts signingConfigs.local 一致)
set "KEYSTORE=%PROJ%\android\keystore\local.jks"
set "KS_PASS=android"
set "KS_ALIAS=androiddebugkey"
set "KEY_PASS=android"

REM 360加固保(jiagu.360.cn 下载客户端, 目录内 jiagu.jar)
set "JIAGU_JAR=C:\jiagu\app\jiagu.jar"
set "JIAGU_USER=13170846673"
set "JIAGU_PASS=cks811204"
set "JIAGU_OUT=%PROJ%\build\jiagu_out"

set "MODE=%~1"
if "%MODE%"=="" set "MODE=fast"

REM ---------- [0/4] 随机构建盐 ----------
REM BUILD_SALT：每包随机 → 授权缓存密钥随包变化
for /f %%i in ('powershell -NoProfile -Command "[guid]::NewGuid().ToString('N')"') do set "BUILD_SALT=%%i"
echo [0/4] BUILD_SALT=%BUILD_SALT%

REM ---------- [1/4] Flutter 混淆打包 ----------
echo [1/4] Flutter release build (obfuscate)...
pushd "%PROJ%"
if not exist build\symbols mkdir build\symbols
call "%FLUTTER%" build apk --release --no-tree-shake-icons ^
  --obfuscate --split-debug-info=build\symbols ^
  --dart-define=BUILD_SALT=%BUILD_SALT%
if errorlevel 1 (
  echo [ERROR] flutter build failed
  popd & exit /b 1
)
popd
set "APK_IN=%PROJ%\build\app\outputs\flutter-apk\app-release.apk"
if not exist "%APK_IN%" (
  echo [ERROR] apk not found: %APK_IN%
  exit /b 1
)
echo       OK: %APK_IN%

REM ---------- fast 模式: 直接签名后结束 ----------
if /i "%MODE%"=="fast" (
  echo [2/3] skip jiagu (fast mode)
  echo [3/3] apksigner sign...
  call "%APKSIGNER%" sign --ks "%KEYSTORE%" --ks-pass pass:%KS_PASS% ^
    --ks-key-alias %KS_ALIAS% --key-pass pass:%KEY_PASS% ^
    --out "%PROJ%\build\app\outputs\flutter-apk\app-release-signed.apk" "%APK_IN%"
  if errorlevel 1 ( echo [ERROR] apksigner failed & exit /b 1 )
  call "%APKSIGNER%" verify --print-certs "%PROJ%\build\app\outputs\flutter-apk\app-release-signed.apk"
  echo.
  echo DONE: %PROJ%\build\app\outputs\flutter-apk\app-release-signed.apk
  exit /b 0
)

REM ---------- jiagu 模式 ----------
if not exist "%JIAGU_JAR%" (
  echo [ERROR] jiagu.jar not found: %JIAGU_JAR%
  echo         从 jiagu.360.cn 下载加固保客户端, 修改脚本配置区 JIAGU_JAR 路径
  exit /b 1
)

REM ---------- [2/4] 导入签名到加固保(首次一次性) ----------
echo [2/4] jiagu importsign...
java -jar "%JIAGU_JAR%" -importsign "%KEYSTORE%" %KS_PASS% %KS_ALIAS% %KEY_PASS%
if errorlevel 1 (
  echo [WARN] importsign failed, 加固后需手动 apksigner 签名(脚本已兜底)
)

REM ---------- [3/4] 登录 + 加固 ----------
echo [3/4] jiagu login + jiagu...
if not exist "%JIAGU_OUT%" mkdir "%JIAGU_OUT%"
java -jar "%JIAGU_JAR%" -login %JIAGU_USER% %JIAGU_PASS%
if errorlevel 1 ( echo [ERROR] jiagu login failed & exit /b 1 )
java -jar "%JIAGU_JAR%" -jiagu "%APK_IN%" "%JIAGU_OUT%"
if errorlevel 1 ( echo [ERROR] jiagu failed & exit /b 1 )

REM 加固产物固定命名 xxx_jiagu.apk
set "APK_JIAGU=%JIAGU_OUT%\app-release_jiagu.apk"
if not exist "%APK_JIAGU%" (
  for %%f in ("%JIAGU_OUT%\*_jiagu.apk") do set "APK_JIAGU=%%f"
)
if not exist "%APK_JIAGU%" (
  echo [ERROR] jiagu output not found in %JIAGU_OUT%
  exit /b 1
)
echo       OK: %APK_JIAGU%

REM ---------- [4/4] 重签名 ----------
echo [4/4] apksigner re-sign...
call "%APKSIGNER%" sign --ks "%KEYSTORE%" --ks-pass pass:%KS_PASS% ^
  --ks-key-alias %KS_ALIAS% --key-pass pass:%KEY_PASS% ^
  --out "%JIAGU_OUT%\app-release-final.apk" "%APK_JIAGU%"
if errorlevel 1 ( echo [ERROR] apksigner failed & exit /b 1 )
call "%APKSIGNER%" verify --print-certs "%JIAGU_OUT%\app-release-final.apk"

echo.
echo ============================================================
echo DONE: %JIAGU_OUT%\app-release-final.apk
echo 注意: 安装前先卸载旧包(签名冲突会导致静默安装失败)
echo ============================================================
endlocal

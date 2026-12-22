import Flutter
import UIKit
import CommonCrypto
import Darwin
import AVFoundation
import QMapKit
import UserNotifications

// 主动反调试：进程被调试器附着即被内核暂停（防 lldb 动态分析）
// 仅 release 生效（#if DEBUG 下跳过，不影响开发调试）
// 注：ptrace 未映射进 Swift，经 dlsym(RTLD_SELF) 取符号调用
#if !DEBUG
let PT_DENY_ATTACH: Int32 = 31
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    #if !DEBUG
    if let sym = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "ptrace") {
      typealias PtraceFn = @convention(c) (Int32, Int32, UnsafeMutableRawPointer?, Int32) -> Void
      unsafeBitCast(sym, to: PtraceFn.self)(PT_DENY_ATTACH, 0, nil, 0)
    }
    #endif
    // 腾讯地图 SDK Key（去 https://lbs.qq.com/ 申请，绑定 Bundle ID）
    QMapServices.shared().apiKey = "3FRBZ-IIVOZ-H3HXC-75VR7-XOXRO-WTBPG"
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    AppIconPlugin.register(with: engineBridge.pluginRegistry.registrar(forPlugin: "AppIconPlugin")!)
    LicensePlugin.register(with: engineBridge.pluginRegistry.registrar(forPlugin: "LicensePlugin")!)
    PayNotifyPlugin.register(with: engineBridge.pluginRegistry.registrar(forPlugin: "PayNotifyPlugin")!)
  }
}

// ============================================================
// 到账通知（模拟收款声音）：iOS 本地通知
// ============================================================
class PayNotifyPlugin: NSObject, FlutterPlugin, UNUserNotificationCenterDelegate {
  static let shared = PayNotifyPlugin()
  private var keepAlivePlayer: AVAudioPlayer?
  private var payNotifyPrepared = false
  private var payNotifyGranted = false

  /// 预请求通知授权并缓存结果，播报时直接下发本地通知，避免每次都等系统授权回调
  private func preparePayNotify(_ completion: @escaping (Bool) -> Void) {
    let center = UNUserNotificationCenter.current()
    center.getNotificationSettings { settings in
      let status = settings.authorizationStatus
      if status == .notDetermined {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
          DispatchQueue.main.async {
            self.payNotifyPrepared = true
            self.payNotifyGranted = granted
            completion(granted)
          }
        }
      } else {
        let ok = status == .authorized || status == .provisional || status == .ephemeral
        DispatchQueue.main.async {
          self.payNotifyPrepared = true
          self.payNotifyGranted = ok
          completion(ok)
        }
      }
    }
  }

  private func schedulePayNotify(title: String, text: String, result: @escaping FlutterResult) {
    let content = UNMutableNotificationContent()
    content.title = title
    content.body = text
    content.sound = .default
    let req = UNNotificationRequest(identifier: "sai-payment-sound", content: content, trigger: nil)
    UNUserNotificationCenter.current().add(req) { error in
      DispatchQueue.main.async { result(error == nil) }
    }
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    UNUserNotificationCenter.current().delegate = shared
    let channel = FlutterMethodChannel(name: "pay_notify", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(shared, channel: channel)
  }
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let center = UNUserNotificationCenter.current()
    if call.method == "cancel" {
      center.removePendingNotificationRequests(withIdentifiers: ["sai-payment-sound"])
      center.removeDeliveredNotifications(withIdentifiers: ["sai-payment-sound"])
      result(nil)
      return
    }
    if call.method == "keepAwake" {
      DispatchQueue.main.async { self.startKeepAlive() }
      result(true)
      return
    }
    if call.method == "releaseAwake" {
      DispatchQueue.main.async { self.stopKeepAlive() }
      result(true)
      return
    }
    if call.method == "prepare" {
      preparePayNotify { ok in result(ok) }
      return
    }
    guard call.method == "notify" else { result(FlutterMethodNotImplemented); return }
    let args = call.arguments as? [String: Any] ?? [:]
    let title = args["title"] as? String ?? ""
    let text = args["text"] as? String ?? ""
    if payNotifyPrepared && payNotifyGranted {
      schedulePayNotify(title: title, text: text, result: result)
    } else {
      preparePayNotify { granted in
        if granted {
          self.schedulePayNotify(title: title, text: text, result: result)
        } else {
          result(false)
        }
      }
    }
  }
  func userNotificationCenter(_ center: UNUserNotificationCenter,
                              willPresent notification: UNNotification,
                              withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .list, .sound, .badge])
    } else {
      completionHandler([.alert, .sound, .badge])
    }
  }

  // ---------- 循环播报息屏保活：audio 后台模式 + 静音音频循环 ----------
  private func startKeepAlive() {
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
      try session.setActive(true)
      if keepAlivePlayer == nil {
        let data = PayNotifyPlugin.makeSilentWav(seconds: 1)
        let player = try AVAudioPlayer(data: data)
        player.numberOfLoops = -1
        player.volume = 0.0
        player.prepareToPlay()
        player.play()
        keepAlivePlayer = player
      } else if keepAlivePlayer?.isPlaying == false {
        keepAlivePlayer?.play()
      }
    } catch {
      NSLog("PayNotify keepAlive error: \(error)")
    }
  }

  private func stopKeepAlive() {
    keepAlivePlayer?.stop()
    keepAlivePlayer = nil
  }

  /// 生成 8kHz 单声道 8bit 静音 WAV，用于后台循环保活
  private static func makeSilentWav(seconds: Int) -> Data {
    let sampleRate = 8000
    let dataSize = sampleRate * seconds
    var data = Data()
    func appendLE32(_ v: UInt32) {
      var x = v.littleEndian
      withUnsafeBytes(of: &x) { data.append(contentsOf: $0) }
    }
    func appendLE16(_ v: UInt16) {
      var x = v.littleEndian
      withUnsafeBytes(of: &x) { data.append(contentsOf: $0) }
    }
    data.append("RIFF".data(using: .ascii)!)
    appendLE32(UInt32(36 + dataSize))
    data.append("WAVE".data(using: .ascii)!)
    data.append("fmt ".data(using: .ascii)!)
    appendLE32(16)
    appendLE16(1)
    appendLE16(1)
    appendLE32(UInt32(sampleRate))
    appendLE32(UInt32(sampleRate))
    appendLE16(1)
    appendLE16(8)
    data.append("data".data(using: .ascii)!)
    appendLE32(UInt32(dataSize))
    data.append(Data(repeating: 0x80, count: dataSize))
    return data
  }
}

// ============================================================
// 换桌面图标
// ============================================================
class AppIconPlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "app_icon", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(AppIconPlugin(), channel: channel)
  }
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "set" else { result(FlutterMethodNotImplemented); return }
    guard UIApplication.shared.supportsAlternateIcons else { result(false); return }
    let args = call.arguments as? [String: Any]
    let raw = args?["name"] as? String
    let name: String? = (raw == nil || raw!.isEmpty) ? nil : raw
    if UIApplication.shared.alternateIconName == name { result(true); return }
    DispatchQueue.main.async {
      UIApplication.shared.setAlternateIconName(name) { error in
        if let error = error {
          result(FlutterError(code: "icon_switch_failed", message: error.localizedDescription, details: nil))
        } else { result(true) }
      }
    }
  }
}

// ============================================================
// 授权通道：设备 ID / 指纹原料 / 包身份哈希 / 环境风险
// ============================================================
class LicensePlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "license", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(LicensePlugin(), channel: channel)
  }
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getDeviceId":
      // iOS 无权限限制；同 App 同厂商同 Bundle 一致；重装同应用保持不变
      result(UIDevice.current.identifierForVendor?.uuidString ?? "")
    case "getFingerprintParts":
      result(fingerprintParts())
    case "getSignatureHash":
      result(signatureHash())
    case "getEnvRisks":
      result(detectEnvRisks())
    case "preventScreenCapture":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // ---------- 复合指纹原料（哈希在 Dart 端完成） ----------
  private func fingerprintParts() -> [String: String] {
    let device = UIDevice.current
    let scale = UIScreen.main.nativeScale
    let bounds = UIScreen.main.bounds
    return [
      "model": device.model,
      "system": device.systemName,
      "release": device.systemVersion,
      "idfv": device.identifierForVendor?.uuidString ?? "",
      "locale": Locale.current.identifier,
      "timezone": TimeZone.current.identifier,
      "screen": String(format: "%.0fx%.0f@%.0f", bounds.width, bounds.height, scale),
    ]
  }

  // ---------- 包身份 SHA256（完整性校验） ----------
  private func signatureHash() -> String? {
    guard let bid = Bundle.main.bundleIdentifier else { return nil }
    guard let data = bid.data(using: .utf8) else { return nil }
    var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
    _ = data.withUnsafeBytes { buf in
      CC_SHA256(buf.baseAddress, CC_LONG(data.count), &digest)
    }
    return digest.map { String(format: "%02x", $0) }.joined()
  }

  // ---------- 运行时环境风险检测 ----------
  private func detectEnvRisks() -> [String] {
    var risks: [String] = []

    // 越狱特征文件
    let jbPaths = [
      "/Applications/Cydia.app": "root",
      "/Applications/Sileo.app": "root",
      "/Applications/Zebra.app": "root",
      "/Applications/Filza.app": "root",
      "/bin/bash": "root",
      "/usr/sbin/sshd": "root",
      "/etc/apt": "root",
      "/private/var/lib/apt": "root",
      "/usr/lib/libcycript.dylib": "cycript",
      "/usr/lib/libfrida-gadget.dylib": "frida",
      "/usr/lib/frida": "frida",
    ]
    for (p, kind) in jbPaths where FileManager.default.fileExists(atPath: p) {
      risks.append(kind)
    }

    // 根目录可写 = 已越狱
    let probe = "/private/wxprobe_\(UUID().uuidString)"
    if FileManager.default.createFile(atPath: probe, contents: nil) {
      try? FileManager.default.removeItem(atPath: probe)
      risks.append("root")
    }

    // 动态库注入环境变量
    if let dyld = getenv("DYLD_INSERT_LIBRARIES"), let s = String(validatingUTF8: dyld) {
      let l = s.lowercased()
      if l.contains("frida") { risks.append("frida") }
      if l.contains("cycript") { risks.append("cycript") }
      if l.contains("substrate") || l.contains("xcon") || l.contains("tweak") { risks.append("root") }
    }

    // 调试器 attach（sysctl 检查 P_TRACED）
    var kinfo = kinfo_proc()
    var size = MemoryLayout<kinfo_proc>.stride
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
    if sysctl(&mib, 4, &kinfo, &size, nil, 0) == 0,
       (kinfo.kp_proc.p_flag & P_TRACED) != 0 {
      risks.append("debugger")
    }

    // 系统代理（抓包环境）
    if let proxies = CFNetworkCopySystemProxySettings()?.takeRetainedValue()
        as? [String: Any] {
      let httpOn = (proxies["HTTPEnable"] as? Int) ?? 0
      let socksOn = (proxies["SOCKSEnable"] as? Int) ?? 0
      let httpProxy = (proxies["HTTPProxy"] as? String) ?? ""
      if httpOn == 1 && !httpProxy.isEmpty { risks.append("proxy") }
      if socksOn == 1 { risks.append("proxy") }
    }

    return Array(Set(risks)).sorted()
  }
}

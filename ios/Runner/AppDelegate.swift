import Flutter
import UIKit
import CommonCrypto
import MachO

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

  private let channelName = "com.boilerplate.security/channel"

  private var challengeSecret: String {
    let obfBytes: [UInt8] = [
      62, 108, 53, 48, 111, 46, 44, 48, 104, 40, 111, 3, 47, 111, 63, 41, 46, 109, 40, 37, 3, 55, 111, 37, 3, 110, 108, 110, 106
    ]
    let mask: UInt8 = 0x5C
    return String(bytes: obfBytes.map { $0 ^ mask }, encoding: .utf8) ?? ""
  }

  private var securityWatchdogTimer: DispatchSourceTimer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    NativeIOSSecurity.enableAntiDebugging()
    startSecurityWatchdog()

    if let controller = window?.rootViewController as? FlutterViewController {
      let securityChannel = FlutterMethodChannel(name: channelName, binaryMessenger: controller.binaryMessenger)
      securityChannel.setMethodCallHandler { [weak self] (call, result) in
        guard let self = self else { return }
        switch call.method {
        case "checkNativeSecurity":
          let isCompromised = NativeIOSSecurity.performSecurityChecks()
          result(isCompromised)

        case "securityChallenge":
          guard let args = call.arguments as? [String: Any],
                let nonce = args["nonce"] as? String,
                let timestamp = args["timestamp"] as? Int else {
            result(FlutterError(code: "INVALID_ARGS", message: "Argumen tidak valid", details: nil))
            return
          }
          let response = self.computeChallengeResponse(nonce: nonce, timestamp: timestamp)
          result(response)

        case "setSecureMode":
          let enabled = (call.arguments as? [String: Any])?["enabled"] as? Bool
            ?? (call.arguments as? [String: Any])?["enable"] as? Bool
            ?? false
          self.setSecureWindow(enabled: enabled)
          result(nil)

        case "killProcess":
          exit(1)

        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  private func startSecurityWatchdog() {
    #if !DEBUG
    let queue = DispatchQueue(label: "com.boilerplate.security.watchdog", qos: .background)
    let timer = DispatchSource.makeTimerSource(queue: queue)
    timer.schedule(deadline: .now() + 3.0, repeating: .seconds(7), leeway: .seconds(2))
    timer.setEventHandler {
      if NativeIOSSecurity.performSecurityChecks() {
        exit(1)
      }
    }
    timer.resume()
    self.securityWatchdogTimer = timer
    #endif
  }

  private func computeChallengeResponse(nonce: String, timestamp: Int) -> String {
    let secretKey = challengeSecret
    let nonceBytes = Array(nonce.utf8)
    let secretBytes = Array(secretKey.utf8)
    guard !nonceBytes.isEmpty, !secretBytes.isEmpty else { return "" }

    let ts = UInt64(timestamp)
    var hexResponse = ""
    hexResponse.reserveCapacity(nonceBytes.count * 2)

    for (i, byte) in nonceBytes.enumerated() {
      let k = secretBytes[i % secretBytes.count]
      let tsByte = UInt8((ts >> ((UInt64(i) % 8) * 8)) & 0xFF)
      var b = byte ^ k ^ tsByte

      // Rotasi bit ke kiri 3 posisi
      b = ((b << 3) | (b >> 5))
      hexResponse += String(format: "%02x", b)
    }

    return hexResponse
  }

  private func setSecureWindow(enabled: Bool) {
    #if !DEBUG
    DispatchQueue.main.async { [weak self] in
      guard let window = self?.window else { return }
      if enabled {
        if window.viewWithTag(999888) == nil {
          let secureField = UITextField()
          secureField.isSecureTextEntry = true
          secureField.tag = 999888
          window.addSubview(secureField)
          secureField.centerYAnchor.constraint(equalTo: window.centerYAnchor).isActive = true
          secureField.centerXAnchor.constraint(equalTo: window.centerXAnchor).isActive = true
          window.layer.superlayer?.addSublayer(secureField.layer)
          secureField.layer.sublayers?.first?.addSublayer(window.layer)
        }
      } else {
        if let secureField = window.viewWithTag(999888) {
          secureField.removeFromSuperview()
        }
      }
    }
    #endif
  }
}

fileprivate struct NativeIOSSecurity {

  static func enableAntiDebugging() {
    #if !DEBUG
    typealias PtraceType = @convention(c) (Int32, pid_t, UnsafeMutableRawPointer?, Int32) -> Int32
    if let handle = dlopen(nil, RTLD_GLOBAL | RTLD_NOW) {
      defer { dlclose(handle) }
      if let ptracePtr = dlsym(handle, "ptrace") {
        let ptrace = unsafeBitCast(ptracePtr, to: PtraceType.self)
        _ = ptrace(31, 0, nil, 0) // PT_DENY_ATTACH (31)
      }
    }
    #endif
  }

  static func performSecurityChecks() -> Bool {
    #if DEBUG
    return false
    #else
    return isJailbroken() || isDebuggerAttached() || isFridaRunning() || isDylibInjected() || hasDyldInsertLibraries() || isCriticalSyscallHooked()
    #endif
  }

  private static func isCriticalSyscallHooked() -> Bool {
    if let handle = dlopen(nil, RTLD_GLOBAL | RTLD_NOW) {
      defer { dlclose(handle) }
      let symbols = ["exit", "abort", "sysctl", "connect"]
      for sym in symbols {
        if let ptr = dlsym(handle, sym) {
          if isFunctionInlineHooked(ptr) {
            return true
          }
        }
      }
    }
    return false
  }

  private static func isFunctionInlineHooked(_ functionAddress: UnsafeRawPointer?) -> Bool {
    guard let functionAddress = functionAddress else { return false }
    let pointer = functionAddress.assumingMemoryBound(to: UInt32.self)
    let insn0 = pointer.pointee
    let insn1 = pointer.advanced(by: 1).pointee

    // ARM64 unconditional branch B: (insn & 0xFC000000) == 0x14000000
    if (insn0 & 0xFC000000) == 0x14000000 {
      return true
    }
    // LDR X16, #8; BR X16 (0x58000050, 0xd61f0200) - Pola trampoline 64-bit umum Frida/Dobby
    if insn0 == 0x58000050 && insn1 == 0xd61f0200 {
      return true
    }
    // LDR X17, #8; BR X17 (0x58000051, 0xd61f0220)
    if insn0 == 0x58000051 && insn1 == 0xd61f0220 {
      return true
    }
    // BR X16 atau BR X17 langsung
    if insn0 == 0xd61f0200 || insn0 == 0xd61f0220 {
      return true
    }
    return false
  }

  private static func hasDyldInsertLibraries() -> Bool {
    return ProcessInfo.processInfo.environment["DYLD_INSERT_LIBRARIES"] != nil
  }

  private static func isJailbroken() -> Bool {
    let jailbreakPaths = [
      "/Applications/Cydia.app",
      "/Library/MobileSubstrate/MobileSubstrate.dylib",
      "/bin/bash",
      "/usr/sbin/sshd",
      "/etc/apt",
      "/usr/bin/ssh",
      "/private/var/lib/apt/",
      "/private/var/lib/cydia",
      "/private/var/stash",
      "/private/var/tmp/cydia.log",
      "/usr/libexec/cydia",
      "/var/cache/apt",
      "/var/lib/cydia",
      "/var/log/syslog",
      "/bin/sh",
      "/usr/libexec/sftp-server",
      "/Applications/Sileo.app",
      "/var/jb",
      "/var/binpack",
    ]

    for path in jailbreakPaths {
      if FileManager.default.fileExists(atPath: path) {
        return true
      }
    }

    let testPath = "/private/jailbreak_test_\(arc4random())"
    do {
      try "test".write(toFile: testPath, atomically: true, encoding: .utf8)
      try FileManager.default.removeItem(atPath: testPath)
      return true
    } catch {
      // Tidak bisa menulis = aman
    }

    if let url = URL(string: "cydia://package/com.example.test") {
      if UIApplication.shared.canOpenURL(url) {
        return true
      }
    }

    let forkResult = fork()
    if forkResult >= 0 {
      if forkResult > 0 {
        kill(forkResult, SIGTERM)
      }
      return true
    }

    return false
  }

  private static func isDebuggerAttached() -> Bool {
    var info = kinfo_proc()
    var size = MemoryLayout<kinfo_proc>.stride
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
    let result = sysctl(&mib, UInt32(mib.count), &info, &size, nil, 0)
    if result == 0 {
      return (info.kp_proc.p_flag & P_TRACED) != 0
    }
    return false
  }

  private static func isFridaRunning() -> Bool {
    let fridaPorts: [UInt16] = [27042, 27043, 27044, 27045]
    for port in fridaPorts {
      var addr = sockaddr_in()
      addr.sin_family = sa_family_t(AF_INET)
      addr.sin_port = port.bigEndian
      addr.sin_addr.s_addr = inet_addr("127.0.0.1")

      let sock = socket(AF_INET, SOCK_STREAM, 0)
      if sock >= 0 {
        let connectResult = withUnsafePointer(to: &addr) {
          $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPtr in
            connect(sock, sockaddrPtr, socklen_t(MemoryLayout<sockaddr_in>.size))
          }
        }
        close(sock)
        if connectResult == 0 {
          return true
        }
      }
    }

    return false
  }

  private static func isDylibInjected() -> Bool {
    let suspiciousLibs = [
      "FridaGadget",
      "frida-agent",
      "libcycript",
      "cynject",
      "MobileSubstrate",
      "SubstrateInserter",
      "SubstrateBootstrap",
      "SubstrateLoader",
      "TweakInject",
      "libReveal",
      "RevealServer",
      "SSLKillSwitch",
      "FLEX",
      "Shadow",
      "Choicy",
      "FlyJB",
      "LibertyLite",
      "ABypass",
      "xcon",
    ]

    let count = _dyld_image_count()
    for i in 0..<count {
      if let imageName = _dyld_get_image_name(i) {
        let name = String(cString: imageName)
        for suspicious in suspiciousLibs {
          if name.lowercased().contains(suspicious.lowercased()) {
            return true
          }
        }
      }
    }

    return false
  }
}

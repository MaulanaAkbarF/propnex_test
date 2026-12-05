import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:ffi/ffi.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';
import '../../utilities/functions/system_func.dart';

/// Layanan keamanan native yang berkomunikasi langsung dengan C++ (Android) dan Swift (iOS) via Direct Dart FFI & MethodChannel
class NativeSecurityService {
  NativeSecurityService._();
  static final NativeSecurityService instance = NativeSecurityService._();

  static const _channel = MethodChannel('com.gercepin.security/channel');
  static const int _obfMask = 0x5C;
  static String get _challengeSecret => String.fromCharCodes(_obfSecretBytes.map((b) => b ^ _obfMask));
  static const List<int> _obfSecretBytes = [
    59, 111, 46, 63, 111, 44, 109, 50, 3, 49, 108, 62, 109, 48, 111, 3, 47, 111, 63, 41, 46, 109, 40, 37, 3, 55, 111, 37, 3, 110, 108, 110, 106,
  ];

  bool _isSecureModeActive = false;
  bool get isSecureModeActive => _isSecureModeActive;

  Timer? _periodicIntegrityTimer;
  bool get isPeriodicMonitoringRunning => _periodicIntegrityTimer != null;

  /// Memulai pemantauan integritas berkala di background melalui Direct Dart FFI
  void startPeriodicIntegrityCheck({Duration interval = const Duration(seconds: 300)}) {
    if (_periodicIntegrityTimer != null) return;
    clog('🛡️ [NativeSecurity] Memulai pemantauan integritas native berkala (${interval.inSeconds} detik)');

    _periodicIntegrityTimer = Timer.periodic(interval, (_) async {
      try {
        final bool compromised = await isDeviceCompromised();
        final bool integrityValid = await verifyNativeIntegrity();

        if ((compromised || !integrityValid) && kReleaseMode) {
          clog('🔴 [NativeSecurity] Ancaman atau hook terdeteksi oleh background watchdog! (Compromised: $compromised, IntegrityValid: $integrityValid)');
          addLogApp(level: ListLogAppLevel.critical.level, title: 'Runtime Hooking Detected', logs: 'Kompromi runtime terdeteksi saat pemantauan berkala via FFI. Mematikan aplikasi.');
          if (!kDebugMode) {
            FirebaseCrashlytics.instance.recordError(Exception('Runtime security integrity breach via FFI: compromised=$compromised, integrityValid=$integrityValid'), StackTrace.current, fatal: true);
          }
          await forceKillApp();
        } else {
          clog('🛡️ [NativeSecurity] Integritas native FFI aman');
        }
      } catch (e, s) {
        clog('Error saat menjalankan pemantauan integritas berkala: $e\n$s');
      }
    });
  }

  void stopPeriodicIntegrityCheck() {
    _periodicIntegrityTimer?.cancel();
    _periodicIntegrityTimer = null;
    clog('🛡️ [NativeSecurity] Pemantauan integritas native berkala dihentikan');
  }

  /// Verifikasi integritas native layer via Direct Dart FFI tanpa perantara MethodChannel/Java
  Future<bool> verifyNativeIntegrity() async {
    if (kDebugMode) return true;
    try {
      final int timestamp = DateTime.now().millisecondsSinceEpoch;
      final String nonce = _generateNonce(timestamp);
      final String? response = _NativeSecurityFFIBindings.securityChallenge(nonce, timestamp);

      if (response == null || response.isEmpty) {
        clog('⚠️ [NativeSecurity] Response FFI kosong dari native layer');
        return false;
      }

      final bool isValid = _validateChallengeResponse(nonce, timestamp, response);
      if (!isValid) {
        clog('🔴 [NativeSecurity] Challenge-response FFI TIDAK VALID - kemungkinan binary native di-hook!');
        addLogApp(level: ListLogAppLevel.critical.level, title: 'FFI Integrity Failure', logs: 'Challenge-response FFI tidak cocok. Kemungkinan telah dimanipulasi.');
        if (!kDebugMode) FirebaseCrashlytics.instance.recordError(Exception('Native FFI hook detected'), StackTrace.current, fatal: true);
      }
      return isValid;
    } catch (e, s) {
      clog('Gagal verifikasi integritas native via FFI: $e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: 'Native Integrity FFI Check Error', logs: '$e\n$s');
      return !Platform.isAndroid;
    }
  }

  /// Mengecek apakah perangkat terkompromitasi langsung via Direct Dart FFI (melewati lapisan Java/Kotlin)
  Future<bool> isDeviceCompromised() async {
    if (kDebugMode) return false;
    try {
      final bool result = _NativeSecurityFFIBindings.checkSecurityStatus();
      return result;
    } catch (e, s) {
      clog('Gagal cek keamanan native via FFI: $e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: 'Native Security FFI Error', logs: '$e\n$s');
      return false;
    }
  }

  /// Mengaktifkan / menonaktifkan mode aman (FLAG_SECURE) via MethodChannel
  /// Tetap menggunakan MethodChannel karena memerlukan akses ke Android Window/Activity dan iOS UIWindow
  Future<void> setSecureMode(bool enabled) async {
    try {
      await _channel.invokeMethod('setSecureMode', {'enabled': enabled});
      _isSecureModeActive = enabled;
      clog('🔒 [NativeSecurity] Mode aman ${enabled ? "diaktifkan" : "dinonaktifkan"}');
    } catch (e, s) {
      clog('Gagal mengatur mode aman: $e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: 'Secure Mode Error', logs: '$e\n$s');
    }
  }

  void killProcessNative() {
    _NativeSecurityFFIBindings.killProcess();
  }

  String _generateNonce(int timestamp) {
    final bytes = utf8.encode('$timestamp:${timestamp ~/ 1000}:$_challengeSecret');
    return sha256.convert(bytes).toString().substring(0, 16);
  }

  bool _validateChallengeResponse(String nonce, int timestamp, String response) {
    if (kDebugMode && response == "debug_challenge_response") return true;
    try {
      final String expected = computeExpectedResponse(nonce, timestamp, _challengeSecret);
      return response.toLowerCase() == expected.toLowerCase();
    } catch (e) {
      clog('Gagal validasi challenge-response FFI: $e');
      return false;
    }
  }

  static String computeExpectedResponse(String nonce, int timestamp, String secret) {
    final buffer = StringBuffer();
    for (int i = 0; i < nonce.length; i++) {
      final int charCode = nonce.codeUnitAt(i);
      final int k = secret.codeUnitAt(i % secret.length);
      final int tsByte = (timestamp >> ((i % 8) * 8)) & 0xFF;
      int b = (charCode ^ k ^ tsByte) & 0xFF;

      b = ((b << 3) | (b >> 5)) & 0xFF;
      buffer.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}

typedef _CheckSecurityNative = Bool Function();
typedef _CheckSecurityDart = bool Function();

typedef _SecurityChallengeNative = Int32 Function(Pointer<Utf8>, Int64, Pointer<Utf8>, Int32);
typedef _SecurityChallengeDart = int Function(Pointer<Utf8>, int, Pointer<Utf8>, int);

typedef _KillProcessNative = Void Function();
typedef _KillProcessDart = void Function();

class _NativeSecurityFFIBindings {
  static DynamicLibrary? _dylib;
  static bool _initAttempted = false;

  static DynamicLibrary? get dylib {
    if (_initAttempted) return _dylib;
    _initAttempted = true;
    try {
      if (Platform.isAndroid) {
        _dylib = DynamicLibrary.open('libsecurity_check.so');
      } else if (Platform.isIOS || Platform.isMacOS) {
        _dylib = DynamicLibrary.process();
      }
    } catch (e, s) {
      clog('⚠️ Gagal memuat dynamic library untuk FFI: $e\n$s');
      addLogApp(level: ListLogAppLevel.moderate.level, title: 'FFI Dylib Load Warning', logs: '$e\n$s');
    }
    return _dylib;
  }

  static bool checkSecurityStatus() {
    final DynamicLibrary? lib = dylib;
    if (lib == null) return false;
    try {
      final fn = lib.lookupFunction<_CheckSecurityNative, _CheckSecurityDart>('checkNativeSecurityFFI');
      return fn();
    } catch (e, s) {
      clog('Gagal mengeksekusi checkNativeSecurityFFI: $e\n$s');
      return false;
    }
  }

  static String? securityChallenge(String nonce, int timestamp) {
    final DynamicLibrary? lib = dylib;
    if (lib == null) return null;
    Pointer<Utf8>? noncePtr;
    Pointer<Utf8>? outBuffer;
    try {
      final fn = lib.lookupFunction<_SecurityChallengeNative, _SecurityChallengeDart>('securityChallengeFFI');
      noncePtr = nonce.toNativeUtf8();
      outBuffer = calloc<Uint8>(128).cast<Utf8>();
      final int success = fn(noncePtr, timestamp, outBuffer, 128);
      if (success == 1) {
        return outBuffer.toDartString();
      }
      return null;
    } catch (e, s) {
      clog('Gagal mengeksekusi securityChallengeFFI: $e\n$s');
      return null;
    } finally {
      if (noncePtr != null) calloc.free(noncePtr);
      if (outBuffer != null) calloc.free(outBuffer);
    }
  }

  static void killProcess() {
    final DynamicLibrary? lib = dylib;
    if (lib == null) return;
    try {
      final fn = lib.lookupFunction<_KillProcessNative, _KillProcessDart>('killProcessNativeFFI');
      fn();
    } catch (e, s) {
      clog('Gagal mengeksekusi killProcessNativeFFI: $e\n$s');
    }
  }
}

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../global_values/global_data.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';

class FirebaseAppChecks {
  static Future<void> initialize() async {
    final bool isProductionRelease = kReleaseMode && GlobalData.initFromProduction;
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: isProductionRelease ? const AndroidPlayIntegrityProvider() : AndroidDebugProvider(),
        providerApple: isProductionRelease ? const AppleAppAttestWithDeviceCheckFallbackProvider() : AppleDebugProvider(),
        providerWeb: ReCaptchaV3Provider('recaptcha-v3-site-key'),
      );
      clog('🛡️ Firebase App Check diaktifkan!\nAndroid: ${isProductionRelease ? "PlayIntegrity" : "Debug"}\nApple: ${isProductionRelease ? "AppAttest" : "Debug"}');
    } catch (e, s) {
      clog('Terjadi masalah saat inisiasi Firebase App Check: $e\n$s');
      if (!kDebugMode) FirebaseCrashlytics.instance.recordFlutterError(FlutterErrorDetails(exception: e, stack: s), fatal: true);
      addLogApp(level: ListLogAppLevel.severe.level, title: 'Firebase App Check Error', logs: '$e\n$s');
    }
  }

  static Future<String?> getToken() async {
    try {
      String? token = await FirebaseAppCheck.instance.getToken().timeout(const Duration(seconds: 5), onTimeout: () => null);
      if (token != null) {
        GlobalData.appCheckToken = token;
        clog('🟢 Token Firebase App Check berhasil didapatkan: $token');
        return token;
      }
      clog('🔴 Token Firebase App Check gagal didapatkan');
      return null;
    } catch (e, s) {
      clog('Terjadi masalah saat mendapatkan token Firebase App Check: $e\n$s');
      if (!kDebugMode) FirebaseCrashlytics.instance.recordFlutterError(FlutterErrorDetails(exception: e, stack: s), fatal: true);
      addLogApp(level: ListLogAppLevel.severe.level, title: 'Firebase App Check Token Error', logs: '$e\n$s');
      return null;
    }
  }

  static Future<void> streamToken() async {
    try {
      FirebaseAppCheck.instance.onTokenChange.listen((token) {
        if (token != null) {
          GlobalData.appCheckToken = token;
          clog('🟢 Token Firebase App Check berhasil didapatkan dan diperbarui: $token');
        } else {
          clog('🔴 Token Firebase App Check gagal didapatkan dan diperbarui');
        }
      });
    } catch (e, s) {
      clog('Terjadi masalah saat stream token Firebase App Check: $e\n$s');
      if (!kDebugMode) FirebaseCrashlytics.instance.recordFlutterError(FlutterErrorDetails(exception: e, stack: s), fatal: true);
      addLogApp(level: ListLogAppLevel.severe.level, title: 'Firebase App Check Stream Token Error', logs: '$e\n$s');
    }
  }
}
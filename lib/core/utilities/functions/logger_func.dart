import 'dart:convert';
import 'dart:developer';

import 'package:boilerplate_2026/core/services/firebase/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../../global_values/global_data.dart';

/// Fungsi untuk mencetak log ke console hanya pada saat debug
/// Bisa juga untuk mencetak log pada mode release saat dev mode diaktifkan
void clog(dynamic object) {
  if (!GlobalDeviceInfo.isDeviceHasJailbreaked){
    if (kDebugMode || GlobalData.isDevModeActive == true) {
      if (object is Map || object is List) {
        try {
          log(const JsonEncoder.withIndent("   ").convert(object));
          return;
        } catch (_) {}
      }
      log(object.toString());
    } else {
      // FirebaseCrashlytics.instance.log(object.toString());
      // FirebaseAnalytics.instance.logEvent(name: "console", parameters: {"value": object.toString()});
    }
  }
}

/// Fungsi untuk mencetak log ke console, namun dengan format yang lebih sederhana dan ringan (print)
void cprint(dynamic object) => kDebugMode ? debugPrint(object.toString()) : null;

/// Fungsi untuk mengecek apakah dio exception harus dikirim ke crashlytics atau tidak
/// Filter berdasarkan [statusCode], [Exception],  [url] atau [message], contohnya: [404], [BadRequestException], ["auth/logout"], atau ["profile_incomplete"]
bool shouldSendDioExceptionToCrashlyticsLog(dynamic exception, [int? statusCode, String? url, dynamic message]) {
  if (FirebaseRemoteConfigs.crashlyticsDioExcluded.isEmpty) {
    return false;
  }

  final String exceptionStr = exception.toString();
  final String statusCodeStr = statusCode != null ? statusCode.toString() : "";
  final String runtimeTypeName = exception.runtimeType.toString();
  final String messageStr = message != null ? message.toString() : "";

  for (final excluded in FirebaseRemoteConfigs.crashlyticsDioExcluded) {
    final String trimmed = excluded.trim();
    if (trimmed.isEmpty) continue;
    if (exceptionStr.contains(trimmed)) return false;
    if (statusCodeStr.isNotEmpty && statusCodeStr == trimmed) return false;
    if (runtimeTypeName == trimmed) return false;
    if (url != null && url.contains(trimmed)) return false;
    if (messageStr.isNotEmpty && messageStr.contains(trimmed)) return false;
  }

  return true;
}
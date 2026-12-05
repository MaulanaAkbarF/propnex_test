import 'dart:convert';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';
import '../../utilities/functions/system_func.dart';

class FirebaseRemoteConfigs {
  final remoteConfig = FirebaseRemoteConfig.instance;

  static int latestBuildNumberOnStaging = 0;
  static int minimumBuildNumberOnProduction = 0;
  static bool isDevModeCanActivatedOnProduction = false;
  static bool isDisableGoogleMapsApis = false;
  static bool sendLogToFirebaseStorage = true;
  static int logAppUploadAndRemoveDaysRemaining = 30;
  static List<String> sllPinningKeys = [];
  static List<String> crashlyticsDioExcluded = [];
  static VoidCallback? onSslPinningKeysUpdated;

  Future<void> initialize() async {
    try {
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        /// Selama pengembangan, set ke 0 agar perubahan langsung terlihat
        /// Di produksi, biarkan default (12 jam) untuk hemat kuota/baterai
        minimumFetchInterval: const Duration(hours: 1),
      ));

      /// Atur default value ke local agar aplikasi ngga error pas offline
      await remoteConfig.setDefaults(const {
        "latest_build_number_on_staging_boilerplates": 0,
        "minimum_build_number_on_production_boilerplates": 0,
        "dev_mode_can_activated": false,
        "disable_google_maps_apis": false,
        "send_log_to_firebase_storage": true,
        "log_app_upload_and_remove_days_remaining": 60,
        "ssl_pinning": '{"keys": []}',
        "crashlytics_dio_excluded": '{"keys": []}',
      });

      await _fetchAndActivate();
      _updateVariables();
      _streamFirebaseRemoteConfig();
    } catch (e, s) {
      clog("Terjadi masalah saat FirebaseRemoteConfigs initialize: $e\n$s");
    }
  }

  Future<void> _fetchAndActivate() async {
    try {
      bool updated = await remoteConfig.fetchAndActivate();
      clog("Remote Config diupdate: $updated");
    } catch (e, s) {
      clog("Terjadi masalah saat _fetchAndActivate: $e\n$s");
    }
  }

  void _streamFirebaseRemoteConfig(){
    clog("FIREBASE REMOTE CONFIG STREAM STARTED!");
    remoteConfig.onConfigUpdated.listen((event) async {
      clog("Parameter yang berubah: ${event.updatedKeys}");
      await remoteConfig.activate();
      _updateVariables();
      if (event.updatedKeys.contains('ssl_pinning')) {
        onSslPinningKeysUpdated?.call();
      }
      checkUpdatesCondition();
    });
  }

  void checkUpdatesCondition(){
    checkLatestVersionOnStaging();
  }

  void _updateVariables() {
    latestBuildNumberOnStaging = remoteConfig.getInt('latest_build_number_on_staging_boilerplates');
    minimumBuildNumberOnProduction = remoteConfig.getInt('minimum_build_number_on_production_boilerplates');
    isDevModeCanActivatedOnProduction = remoteConfig.getBool('dev_mode_can_activated');
    isDisableGoogleMapsApis = remoteConfig.getBool('disable_google_maps_apis');
    sendLogToFirebaseStorage = remoteConfig.getBool('send_log_to_firebase_storage');
    logAppUploadAndRemoveDaysRemaining = remoteConfig.getInt('log_app_upload_and_remove_days_remaining');
    try {
      Map<String, dynamic> mapData = jsonDecode(FirebaseRemoteConfig.instance.getString('ssl_pinning'));
      sllPinningKeys = List<String>.from(mapData['keys']);
    } catch (e, s) {
      String error = "Gagal decode map data sllPinningKeys: $e";
      clog('$error\n$s');
      addLogApp(level: ListLogAppLevel.critical.level, title: error, logs: s.toString());
      if (!kDebugMode) FirebaseCrashlytics.instance.recordError(error, s, fatal: true);
    }
    try {
      Map<String, dynamic> mapData = jsonDecode(FirebaseRemoteConfig.instance.getString('crashlytics_dio_excluded'));
      crashlyticsDioExcluded = List<String>.from(mapData['keys']);
    } catch (e, s) {
      String error = "Gagal decode map data crashlyticsDioExcluded: $e";
      clog('$error\n$s');
      addLogApp(level: ListLogAppLevel.critical.level, title: error, logs: s.toString());
      if (!kDebugMode) FirebaseCrashlytics.instance.recordError(error, s, fatal: true);
    }
    clog("DATA TERBARU DARI FIREBASE REMOTE CONFIG:");
    clog(toJson());
  }

  static Map<String, dynamic> toJson() {
    return {
      'latestBuildNumberOnStaging': latestBuildNumberOnStaging,
      'minimumBuildNumberOnProduction': minimumBuildNumberOnProduction,
      'isDevModeCanActivatedOnProduction': isDevModeCanActivatedOnProduction,
      'isDisableGoogleMapsApis': isDisableGoogleMapsApis,
      'sendLogToFirebaseStorage': sendLogToFirebaseStorage,
      'logAppUploadAndRemoveDaysRemaining': logAppUploadAndRemoveDaysRemaining,
      'sllPinningKeys': sllPinningKeys,
      'crashlyticsDioExcluded': crashlyticsDioExcluded,
    };
  }
}

/*
Struktur JSON di Remote Config:
SSL Pinning:
{
  "keys": [
    "7F:56:16:7D:00:B2:9B:54:41:9B:D5:85:77:C4:8B:3A:0B:F2:D4:05:56:CD:6F:BF:1E:5B:37:60:E6:6F:A3:AB",
    "55:B7:34:A9:1D:99:DA:65:27:70:40:01:D4:84:43:D0:59:66:A9:8F:77:05:5F:DF:6D:10:AA:CA:5C:DE:D8:3D"
  ]
}
Jika tidak ingin menggunakan SSL Pinning:
{
  "keys": []
}

NOTE:
Jalankan perintah berikut di terminal untuk mencetak SHA-256 di server:
-- STAGING: openssl s_client -connect staging-partner.gercepin.app:443 < /dev/null 2>/dev/null | openssl x509 -fingerprint -sha256 -noout
-- PRODUCTION: openssl s_client -connect apipartner.gercepin.app:443 < /dev/null 2>/dev/null | openssl x509 -fingerprint -sha256 -noout



Crashlytics Excluded:
{
  "keys": [
    "UnauthorizedException",
    "200",
    "201"
  ]
}
Jika tidak ingin mengirimkan laporan DioException ke Crashlytics:
{
  "keys": []
}
 */
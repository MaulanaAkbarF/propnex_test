import 'package:boilerplate_2026/core/services/firebase/firebase_remote_config.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http_certificate_pinning/http_certificate_pinning.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../constant_values/constant_enum.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';
import 'global_url.dart';
import 'http_connection.dart';

Dio globalDioPublic = Dio(
  BaseOptions(
    baseUrl: ApiService.getEndpoint(),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    validateStatus: (status) => true,
    connectTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 60),
    sendTimeout: Duration(seconds: 60),
  ),
);

Dio globalDioPublicLongRequest = Dio(
  BaseOptions(
    baseUrl: ApiService.getEndpoint(),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    validateStatus: (status) => true,
    connectTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 900),
    sendTimeout: Duration(seconds: 900),
  ),
);

Dio globalDioSSL = Dio(
  BaseOptions(
    baseUrl: ApiService.getEndpoint(),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    validateStatus: (status) => true,
    connectTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 60),
    sendTimeout: Duration(seconds: 60),
  ),
);

Dio globalDioSSLLongRequest = Dio(
  BaseOptions(
    baseUrl: ApiService.getEndpoint(),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    validateStatus: (status) => true,
    connectTimeout: Duration(seconds: 15),
    receiveTimeout: Duration(seconds: 900),
    sendTimeout: Duration(seconds: 900),
  ),
);

Dio getGlobalDioType(GlobalDioType? type){
  switch (type){
    case GlobalDioType.public: return globalDioPublic;
    case GlobalDioType.public_longrequest: return globalDioPublicLongRequest;
    case GlobalDioType.ssl: return globalDioSSL;
    case GlobalDioType.ssl_longrequest: return globalDioSSLLongRequest;
    default: return globalDioSSL;
  }
}

void setupSSLPinning() {
  FirebaseRemoteConfigs.onSslPinningKeysUpdated ??= () => setupSSLPinning();

  try {
    globalDioSSL.interceptors.removeWhere((element) => element is CertificatePinningInterceptor);
    globalDioSSLLongRequest.interceptors.removeWhere((element) => element is CertificatePinningInterceptor);
  } catch (e, s) {
    clog('Terjadi kesalahan saat membersihkan interceptor lama SSLPinning: $e\n$s');
    addLogApp(level: ListLogAppLevel.critical.level, statusCode: 999, title: e.toString(), logs: s.toString());
    if (!kDebugMode) FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
  }

  if (FirebaseRemoteConfigs.sllPinningKeys.isNotEmpty){
    globalDioSSL.interceptors.add(CertificatePinningInterceptor(allowedSHAFingerprints: FirebaseRemoteConfigs.sllPinningKeys));
    globalDioSSLLongRequest.interceptors.add(CertificatePinningInterceptor(allowedSHAFingerprints: FirebaseRemoteConfigs.sllPinningKeys));
    clog('SSL PINNING ADDED!');
  } else {
    clog('SSL PINNING NOT ADDED!');
  }
}

StackTrace? cleanDioStackTrace(StackTrace? stackTrace) {
  try {
    if (stackTrace == null) return StackTrace.current;
    final filteredLines = stackTrace.toString().split('\n').where((line) => !line.contains('dio_mixin.dart') && !line.contains('http_connection.dart')).join('\n');
    return StackTrace.fromString(filteredLines.isNotEmpty ? filteredLines : stackTrace.toString());
  } catch (e, s) {
    clog('Terjadi crash saat cleanStackTrace: $e\n$s');
    addLogApp(level: ListLogAppLevel.critical.level, statusCode: 999, title: e.toString(), logs: s.toString());
    return stackTrace ?? StackTrace.current;
  }
}

ApiResponse getApiResponse(BuildContext context, Response<dynamic>? response, int statusCode){
  try {
    return ApiResponse.fromJson(response?.data, statusCode);
  } catch (e, s){
    clog('Terjadi kesalahan saat getApiResponse: $e\n$s');
    return ApiResponse(statusCode: statusCode, status: context.tr('bottomsheet_servererrorexception.title'), message: "Terjadi masalah dengan API Server. Silahkan coba lagi nanti");
  }
}

(String, String) getLogAppLevelFromStatusCode(int statusCode){
  switch (statusCode){
    case >= 200 && < 300: return (ListLogAppLevel.negligible.level, "🟢");
    case >= 300 && < 500: return (ListLogAppLevel.severe.level, "🟡");
    case >= 500: return (ListLogAppLevel.critical.level, "🔴");
    default: return (ListLogAppLevel.critical.level, "🔴");
  }
}

class DioLoadingProvider extends ChangeNotifier {
  bool _isLoading = false;
  double _progress = 0.0;
  String _progressType = '';

  bool get isLoading => _isLoading;
  double get progress => _progress;
  String get progressType => _progressType;
  int get progressPercentage => (_progress * 100).round();

  void setLoading(bool loading) {
    _isLoading = loading;
    if (!loading) {
      _progress = 0.0;
      _progressType = '';
    }
    notifyListeners();
  }

  void setProgress(double progress, {String type = ''}) {
    _progress = progress;
    _progressType = type;
    notifyListeners();
  }
}
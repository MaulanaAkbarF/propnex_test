import 'dart:async';

import 'package:boilerplate_2026/core/utilities/functions/convert_response_func.dart';
import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../ui/_components/dialog/dialog_loading/custom_loading_dialog.dart';
import '../../../ui/_components/modal_bottom_sheet/exception_bottom_sheet.dart';
import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../constant_values/constant_enum.dart';
import '../../constant_values/constant_string_plain.dart';
import '../../global_values/global_app_info.dart';
import '../../global_values/global_data.dart';
import '../../state_management/providers/_settings/dev_mode_provider.dart';
import '../../state_management/providers/_settings/preference_provider.dart';
import '../../state_management/providers/_utilities/ntp_provider.dart';
import '../../state_management/providers/auth/user_provider.dart';
import '../../utilities/extensions/primitive_data/int_ext.dart';
import '../../utilities/extensions/reference_data/date_time_ext.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/input_func.dart';
import '../../utilities/functions/logger_func.dart';
import '../../utilities/functions/system_func.dart';
import 'exceptions.dart';
import 'http_config.dart';

abstract class HttpConnection {
  final BuildContext? context;
  final GlobalDioType? globalDioType;

  HttpConnection([this.context, this.globalDioType]);

  Dio get _dio => getGlobalDioType(globalDioType);
  DioLoadingProvider? get _loadingProvider => (context != null && context!.mounted) ? Provider.of<DioLoadingProvider>(context!, listen: false) : null;

  /// Fungsi yang dijalankan sebelum melakukan request ke API
  Future<Map<String, String>?> _preRequestHeaders(Map<String, String>? headers, Map<String, String>? pureHeaders) async {
    if (pureHeaders != null) return pureHeaders;
    final userProvider = (context != null && context!.mounted) ? UserProvider.read(context!) : null;
    final ntpTime = (context != null && context!.mounted) ? await NtpProvider.read(context!).getNtpTime() : DateTime.now();
    final auth = userProvider?.auth;
    final defaultHeaders = {
      // "Accept-Language": (context != null && context!.mounted) ? PreferenceSettingProvider.read(context!).language.countryId : "id",
      // "X-Timezone": (context != null && context!.mounted) ? NtpProvider.read(context!).getLocalTimezone() : "Asia/Jakarta",
      // "X-Device-Id": GlobalDeviceInfo.id,
      // "X-Timestamp": ntpTime.toUnixString,
      // "X-Nonce" : generateRandomString(30),
      // "X-Firebase-AppCheck": GlobalData.appCheckToken ?? "",
    };

    return {
      ...?headers,
      ...defaultHeaders,
      if (auth?.token != null) "Authorization": "Bearer ${auth!.token}",
    };
  }

  Future dioRequest(
    DioMethod method,
    String url,
    {
      Map<String, String>? params,
      dynamic body,
      dynamic headers,
      dynamic pureHeaders,
      bool pure = false,
      bool? useProgress,
      bool? showErrorBottomSheet,
      bool? showLog = true,
      bool? keepLoading = false,
      ResponseType? responseType,
    }
  ) async {
    try {
      await checkInternetConnectivity(context: context, url: url, showErrorBottomSheet: showErrorBottomSheet);
      headers = await _preRequestHeaders(headers, pureHeaders);
      if (showLog == true) {
        clog('🟠 REQUEST KE URL: $url${_paramsToString(params)}');
        // clog("🔴 SSL: ");
        // clog(sllPinningKeys.toList());
        // clog("🔴 Headers: ");
        // clog(headers);
        // clog("🔵 Body: ");
        // clog(_formatBodyLog(body));
      }
      Response resp;
      if ((useProgress != null) && useProgress){
        switch (method){
          case DioMethod.get:
            _loadingProvider?.setLoading(true);
            try {
              resp = await _dio.get(url + _paramsToString(params), options: Options(headers: headers, responseType: responseType), onReceiveProgress: (receive, total) {
                if (total > 0) {
                  double progress = receive / total;
                  _loadingProvider?.setProgress(progress, type: 'Mengunduh');
                }
              });
            } finally {
              _loadingProvider?.setLoading(false);
            }
          case DioMethod.post:
            _loadingProvider?.setLoading(true);
            try {
              resp = await _dio.post(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType), onSendProgress: (send, total) {
                if (total > 0) {
                  double progress = send / total;
                  _loadingProvider?.setProgress(progress, type: 'Mengunggah');
                }
              });
            } finally {
              _loadingProvider?.setLoading(false);
            }
          case DioMethod.put: resp = await _dio.put(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
          case DioMethod.patch: resp = await _dio.patch(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
          case DioMethod.delete: resp = await _dio.delete(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
        }
      } else {
        switch (method){
          case DioMethod.get: resp = await _dio.get(url + _paramsToString(params), options: Options(headers: headers, responseType: responseType));
          case DioMethod.post: resp = await _dio.post(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
          case DioMethod.put: resp = await _dio.put(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
          case DioMethod.patch: resp = await _dio.patch(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
          case DioMethod.delete: resp = await _dio.delete(url + _paramsToString(params), data: body, options: Options(headers: headers, responseType: responseType));
        }
      }

      checkKeepLoading(keepLoading, url);
      if (showLog == true){
        clog(shortSeparatorLine);
        clog('⚪ Status Code: ${resp.statusCode}${getLogAppLevelFromStatusCode(resp.statusCode ?? 999).$2} (${HttpErrorConnection.classNameFromStatusCode(resp.statusCode ?? 999)})');
        clog('🟡 Method: ${method.name}');
        clog('🟠 URL: $url${_paramsToString(params)}');
        clog("🔴 Headers: ");
        clog(headers);
        clog("🔵 Body: ");
        clog(_formatBodyLog(body));
        clog("🟣 Response Data: ");
        clog(resp.data);
        clog(shortSeparatorLine);
      }
      if ((resp.statusCode != null) && resp.statusCode! >= 300) return await _handleExceptions(DioException(response: resp, requestOptions: resp.requestOptions), url, params, body, headers, showErrorBottomSheet, pure: pure);
      if (((context != null && context!.mounted) && resp.statusCode != null && resp.statusCode! >= 300) || ((context != null && context!.mounted) && DevModeProvider.read(context!).isActive)) _addResponseToLog(DioException(response: resp, requestOptions: resp.requestOptions), url, params, body, headers);
      if (pure) return resp;
      if (resp.data != null) return ApiResponse.fromJson(resp.data, resp.statusCode ?? 999);
      // return ApiResponse(statusCode: resp.statusCode ?? 999, status: 'Message: ${DioException(response: resp, requestOptions: resp.requestOptions).message}', data: null);
    } on DioException catch (e) {
      return await _handleExceptions(e,  url, params, body, headers, showErrorBottomSheet, pure: pure);
    } on Exception catch (e, s) {
      clog('Terjadi kesalahan saat mengakses Endpoint: $url.\n$e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, statusCode: 404, title: "On Exception: ${e.toString()}", logs: s.toString());
      if (!kDebugMode) FirebaseCrashlytics.instance.recordError("Terjadi kesalahan saat mengakses Endpoint: $url.\n$e", s, fatal: false);
      if (context != null && context!.mounted && GlobalData.onShowLoadingDialog) hideCustomLoadingDialog(context!);
      return ApiResponse(statusCode: 404, status: e.toString(), data: e);
    } catch (e, s) {
      clog('Terjadi crash saat mengakses Endpoint: $url.\n$e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, statusCode: 999, title: "On Catch: ${e.toString()}", logs: s.toString());
      if (!kDebugMode) FirebaseCrashlytics.instance.recordError("Terjadi crash saat mengakses Endpoint: $url.\n$e", s, fatal: false);
      if (context != null && context!.mounted && GlobalData.onShowLoadingDialog) hideCustomLoadingDialog(context!);
      return;
    }
  }

  /// Fungsi untuk menangani response dan DioException
  Future<dynamic> _handleExceptions(DioException e, String url, Map<String, String>? params, dynamic body, dynamic headers, bool? showErrorBottomSheet, {bool pure = false}) async {
    final userProvider = (context != null && context!.mounted) ? UserProvider.read(context!) : null;
    Map<String, dynamic> message = {
      "\n⚪Status Code": e.response?.statusCode ?? 999,
      "\n🟠URL": url,
      "\n🟡Method": e.requestOptions.method,
      "\n🔴Header": headers.toString(),
      "\n🟡Params": params.toString(),
      "\n🔵Body": _formatBodyLog(body).toString(),
      "\n🟣Response": "${e.response?.toString() ?? 'Terjadi masalah'}\n"
    };
    Map<String, dynamic> description = {
      "\n⚠️ID": userProvider?.user?.id,
      "\n⚠️UUID": "${userProvider?.user?.uuid}",
      "\n⚠️️️️️Fatal": "${e.response?.statusCode == 500 ? true : false}",
      "\n⚠️️️️️Exception Name": "${HttpErrorConnection.classNameFromStatusCode(e.response?.statusCode ?? 999)}\n",
      "\n⚠️️️️️Exception Type": "${e.type.toString()}\n",
      "\n⚠️️️️️Exception Message": "${e.message.toString()}\n",
      "\n⚠️️️️️Exception Error": "${e.error.toString()}\n",
      // "Name": userProvider?.user?.name,
      // "Phone Number": userProvider?.user?.phoneNumber,
      // "Email": userProvider?.user?.email,
    };
    addLogApp(
      level: ListLogAppLevel.critical.level,
      statusCode: e.response?.statusCode ?? 999,
      title: "Terjadi masalah API",
      subtitle: "Exception: ${HttpErrorConnection.classNameFromStatusCode(e.response?.statusCode ?? 999)}, URL: $url, Connection Type: ${e.type.toString()}, Version: $localAppBuildName",
      description: '{HEADERS}\n${headers.toString()}\n\n{PARAMS}\n$params\n\n{BODY}\n${_formatBodyLog(body)}',
      logs: e.response.toString()
    );
    if (!kDebugMode && shouldSendDioExceptionToCrashlyticsLog(e, e.response?.statusCode ?? 999, url, message)) {
      Future.delayed(Duration(milliseconds: 100)).then((_) {
        FirebaseCrashlytics.instance.recordError(
          "API Error ${e.response?.statusCode ?? 999} ${HttpErrorConnection.classNameFromStatusCode(e.response?.statusCode ?? 999)}. Ditangkap oleh _handleExceptions",
          cleanDioStackTrace(e.stackTrace),
          reason: "${message.toString()} ${description.toString()}",
          fatal: e.response?.statusCode == 500 ? true : false,
        );
      });
    }
    if (context != null && context!.mounted && GlobalData.onShowLoadingDialog) hideCustomLoadingDialog(context!);
    if (context != null && context!.mounted) {
      switch (e.response?.statusCode){
        case 304 : showExceptionModalBottomSheet(context!, IdempotencyException(status: 304, message: message.toString(), description: description.toString()), e, url, showErrorBottomSheet);
        case 400 : showExceptionModalBottomSheet(context!, BadRequestException(status: 400, message: message.toString(), description: description.toString()), e, url, showErrorBottomSheet);
        case 401 :
          if (!GlobalData.isUnautheticated && showErrorBottomSheet != false){
            GlobalData.isUnautheticated = !GlobalData.isUnautheticated;
            Timer(Duration(seconds: 3), () => GlobalData.isUnautheticated = false);
            showExceptionModalBottomSheet(context!, UnauthorizedException(status: 401, message: message.toString(), description: description.toString()), e, url, showErrorBottomSheet);
          }
        case 404 : showExceptionModalBottomSheet(context!, NotFoundException(status: 404, message: message.toString(), description: description.toString()),  e, url, showErrorBottomSheet);
        case 429 : showExceptionModalBottomSheet(context!, TooManyRequestException(status: 429, message: message.toString(), description: description.toString()), e, url, showErrorBottomSheet);
        case 500 : showExceptionModalBottomSheet(context!, ServerErrorException(status: 500, message: message.toString(), description: description.toString()), e, url, showErrorBottomSheet);
        default :
          int defaultStatus = 999;
          if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.sendTimeout){
            if (!GlobalData.isNotConnected){
              defaultStatus = 408;
              showExceptionModalBottomSheet(context!, TimeoutException(status: 408, message: ""
                "Response: ${e.response?.toString()}, "
                "Type: ${e.type.toString()}, "
                "Message: ${e.message.toString()}, "
                "Error: ${e.error.toString()}"),
                e,
                url,
                showErrorBottomSheet
              );
            }
          } else {
            if (!GlobalData.isNotConnected){
              showExceptionModalBottomSheet(context!, UnknownException(status: 999, message: ""
                "Response: ${e.response?.toString()}, "
                "Type: ${e.type.toString()}, "
                "Message: ${e.message.toString()}, "
                "Error: ${e.error.toString()}"),
                e,
                url,
                showErrorBottomSheet
              );
            }
          }
          Map<String, dynamic> defaultDescription = {
            "⚪ Status Code": "$defaultStatus${getLogAppLevelFromStatusCode(defaultStatus).$2} (${HttpErrorConnection.classNameFromStatusCode(defaultStatus)})",
            "🟠 URL": url,
            "🟡 Method": e.requestOptions.method,
            "🔴 Header": headers.toString(),
            "🟡 Params": params.toString(),
            "🔵 Body": _formatBodyLog(body).toString(),
            "⚠️️️️️ Exception Name": HttpErrorConnection.classNameFromStatusCode(defaultStatus),
            "⚠️ Exception Type": e.type.toString(),
            "⚠️️️️️ Exception Message": e.message.toString(),
            "⚠️️️️️ Exception Error": e.error.toString(),
            "⚠️️️️️ Not Connected?": GlobalData.isNotConnected ? "Yes" : "No",
          };
          clog(defaultDescription);
      }
    }

    if (pure) return e.response;

    final int statusCode = e.response?.statusCode ?? 999;
    final dynamic responseData = e.response?.data;
    final String statusMsg = (responseData is Map && responseData.containsKey('message'))
        ? responseData['message'].toString()
        : (e.message ?? 'Terjadi masalah');

    return ApiResponse(
      statusCode: statusCode,
      status: (responseData is Map && responseData.containsKey('status')) ? responseData['status'].toString() : 'error',
      message: statusMsg,
      data: responseData,
    );
  }

  void checkKeepLoading(bool? keepLoading, String url){
    if (context != null && context!.mounted) {
      if (url.contains("/auth/update-email") || url.contains("/auth/update-apple-account")){
         hideCustomLoadingDialog(context!);
      } else {
        if (keepLoading == false) hideCustomLoadingDialog(context!);
      }
    }
  }

  static String _paramsToString(Map<String, String>? params) {
    if (params == null) return "";
    String output = "?";
    params.forEach((key, value) => output += "$key=$value&");
    return output.substring(0, output.length - 1);
  }

  dynamic _formatBodyLog(dynamic body) {
    if (body is FormData) {
      final fields = Map.fromEntries(body.fields);
      final files = body.files.map((e) => '${e.key}: ${e.value.filename ?? "file"} (${e.value.length.readAsByte})').toList();
      return {
        if (fields.isNotEmpty) 'fields': fields,
        if (files.isNotEmpty) 'files': files,
      };
    }
    return body;
  }

  void _addResponseToLog(DioException e, String url, Map<String, String>? params, dynamic body, dynamic headers){
    int statusCode = e.response?.statusCode ?? 999;
    addLogApp(
      level: getLogAppLevelFromStatusCode(statusCode).$1,
      statusCode: statusCode,
      title: "Respon Log API",
      subtitle: "URL: $url",
      description: '{HEADERS}\n${headers.toString()}\n\n{PARAMS}\n$params\n\n{BODY}\n${_formatBodyLog(body)}',
      logs: e.response?.toString() ?? 'Terjadi masalah'
    );
  }
}

class ApiResponse<T>{
  ApiResponse({
    required this.statusCode,
    required this.status,
    this.message,
    this.errors,
    this.data,
  });

  final int statusCode;
  bool get success => statusCode >= 200 && statusCode < 300;
  final String status;
  String? message;
  T? errors;
  T? data;

  factory ApiResponse.fromJson(Map<String, dynamic> json, int code) => ApiResponse(
    statusCode: code,
    status: funcResponseToString(json["status"]),
    message: funcResponseToString(json["message"]),
    errors: json["errors"] as T?,
    data: json["data"] as T?,
  );

  Map<String, dynamic> toJson() => {
    "status_code": statusCode,
    "status": status,
    "success": success,
    "message": message,
    "errors": errors,
    "result": data,
  };
}
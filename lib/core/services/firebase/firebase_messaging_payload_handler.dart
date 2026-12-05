import 'package:flutter/material.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../state_management/providers/_utilities/navigator_provider.dart';
import '../../utilities/extensions/primitive_data/string_ext.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/convert_response_func.dart';
import '../../utilities/functions/logger_func.dart';

/// ------------------------------------------------------- ON RECEIVE MESSAGING FUNCTION -------------------------------------------------------

/// Handler untuk notifikasi FCM yang diterima saat aplikasi di latar depan [onForeground].
/// PENTING: Fungsi ini tidak menerima parameter [BuildContext] dari luar.
/// Context selalu diambil fresh dari [NavigatorProvider.context] setiap kali dipanggil,
/// karena listener FCM adalah long-lived dan context yang di-capture bisa menjadi stale/unmounted.
Future<void> onForegroundMessagePayloadHandler(Map<String, dynamic> data) async {
  try {
    BuildContext? context = NavigatorProvider.context;
    clog("FCM Foreground Data: $data");
    String dataType = funcResponseToString(data["type"]).trim().toLowerCase().replaceAll(" ", "_");
    switch(dataType){
      case "active_account":
        if (context != null && context.mounted) {

        }
        break;
      default :
        if (context != null && context.mounted){

        } else {
          clog("Context tidak mounted atau tidak ada!");
        }
        clog("PAYLOAD HANDLER SERVICE ID TIDAK DIKENALI!");
    }
    addPayloadLogWhenDevMode(context, data, "FCM Foreground Data");
  } catch (e, s) {
    clog('Terjadi kesalahan saat memparsing data Notifikasi FCM: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
  }
}

Future<void> onBackgroundMessagePayloadHandler(Map<String, dynamic> data) async {
  try {
    clog("FCM Background Data: $data");
    BuildContext? context = NavigatorProvider.context;
    String dataType = funcResponseToString(data["type"]).trim().toLowerCase().replaceAll(" ", "_");
    switch(dataType){
      case "active_account":
        break;
      default :
        clog("PAYLOAD HANDLER TYPE TIDAK DIKENALI!");
    }
    addPayloadLogWhenDevMode(context, data, "FCM Background Data");
  } catch (e, s) {
    clog('Terjadi kesalahan saat memparsing data Notifikasi FCM: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
  }
}

/// ------------------------------------------------------- ON MESSAGE CLICKED FUNCTION -------------------------------------------------------

Future<void> onPayloadMessageClickedHandler(Map<String, dynamic> data) async {
  try {
    clog("Payload Notifikasi Mentah: $data");
    BuildContext? context = NavigatorProvider.context;
    String dataType = funcResponseToString(data["type"]).trim().toLowerCase().replaceAll(" ", "_");
    switch(dataType){
      case "active_account":
      // Nggak perlu aksi apapun, karena data otomatis diperbarui saat masuk ke dashboard
        break;
      default :
        clog("PAYLOAD CLICKED TYPE TIDAK DIKENALI!");
    }
    addPayloadLogWhenDevMode(context, data, "Payload Notifikasi Mentah");
  } catch (e, s) {
    clog('Terjadi kesalahan saat memparsing data Notifikasi FCM: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
  }
}

void addPayloadLogWhenDevMode(BuildContext? context, Map<String, dynamic> data, String label){
  try {
    if (context != null && context.mounted) {
      // if (DevModeProvider.read(context).isActive) addLogApp(level: ListLogAppLevel.negligible.level, title: label, logs: data.toString().convertPayloadToJsonStyle);
      addLogApp(level: ListLogAppLevel.negligible.level, title: label, logs: data.toString().convertPayloadToJsonStyle);
    }
  } catch (e, s) {
    clog('Terjadi kesalahan saat memparsing data Notifikasi FCM: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
  }
}
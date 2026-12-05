import 'dart:convert';
import 'dart:io';

import 'package:boilerplate_2026/core/utilities/functions/permission_func/storage_permission.dart';
import 'package:boilerplate_2026/core/utilities/functions/system_func.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../global_values/global_app_info.dart';
import '../../global_values/global_data.dart';
import '../../models/_settings_models/model_log_app.dart';
import '../../state_management/providers/_settings/dev_mode_provider.dart';
import '../../state_management/providers/auth/user_provider.dart';
import 'add_logs_func.dart';
import 'logger_func.dart';

/// Fungsi untuk mencetak log aplikasi dalam bentuk format JSON
Future<File?> createLogAppJson(BuildContext context, List<LogAppModel> data, [bool getPermission = true]) async {
  if (data.isNotEmpty) {
    Directory? mainDirectory;
    String filePath;

    if (getPermission){
      bool hasPermission = await getExternalStoragePermission();
      if (hasPermission) {
        mainDirectory = await getExternalStorageDirectory();
        if (mainDirectory != null) {
          if (!context.mounted) return null;
          String jsonString = await generateLogAppJsonString(context, data);
          filePath = '${mainDirectory.path}/log_app_${appNameText.toLowerCase().replaceAll(" ", "_")}_${getPlatformName()}_${DateTime.now().toString()}.json';
          return await File(filePath).writeAsString(jsonString);
        } else {
          clog('Tidak mendapatkan External Direktori');
          return null;
        }
      } else {
        clog('Tidak mendapatkan Izin untuk External Direktori');
        return null;
      }
    } else {
      final mainDirectory = await getTemporaryDirectory();
      if (!context.mounted) return null;
      String jsonString = await generateLogAppJsonString(context, data);
      filePath = '${mainDirectory.path}/log_app_${appNameText.toLowerCase().replaceAll(" ", "_")}_${getPlatformName()}_${DateTime.now().toString()}.json';
      return await File(filePath).writeAsString(jsonString);
    }
  } else {
    clog('Data Log Kosong');
    return null;
  }
}

Future<String> generateLogAppJsonString(BuildContext context, List<LogAppModel> data) async {
  if (context.mounted) await DevModeProvider.read(context).initData(false);
  await fetchHardwareResourcesAvailables();
  try {
    List<LogAppModel> limitedData = limitedLogAppData(data, 1000);
    Map<String, dynamic> jsonData = {
      'metadata': {
        'app_name': appNameText,
        'app_version': localAppVersionText,
        'export_date': DateTime.now().toIso8601String(),
        'total_logs': limitedData.length,
        'user_info': (context.mounted ? UserProvider.read(context)?.user?.toJson() : null) ?? "Tidak ada data",
        'debug_mode': kDebugMode ? "true" : "false",
        'device_info': GlobalDeviceInfo.toJson(),
      },
      'logs': limitedData.map((log) => {
        'id': log.id.toString(),
        'level': log.level.toString(),
        'log_date': log.logDate.toString(),
        'status_code': log.statusCode?.toString(),
        'title': log.title.toString(),
        'subtitle': log.subtitle?.toString(),
        'description': log.description?.toString(),
        'logs': processLogString(log.logs),
      }).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(jsonData);
  } catch (e, s) {
    clog('Terjadi masalah saat createLogAppJson: $e\n$s');
    await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    return "";
  }
}

List<LogAppModel> limitedLogAppData(List<LogAppModel> data, int limit) {
  if (data.length > limit){
    data.sort((a, b) => b.logDate.compareTo(a.logDate));
    return data.take(limit).toList();
  } else {
    return data;
  }
}

dynamic processLogString(String? logString) {
  if (logString == null || logString.isEmpty || logString == "N/A") return "N/A";

  RegExp regExp = RegExp(r'#\d+');
  if (regExp.hasMatch(logString)) {
    Map<String, String> logMap = {};
    for (String part in logString.split(RegExp(r'(?=#\d+)'))) {
      if (part.trim().isEmpty) continue;
      Match? match = RegExp(r'^#(\d+)').firstMatch(part.trim());
      if (match != null) {
        String value = part.trim().substring(match.end).trim();
        if (value.startsWith(':') || value.startsWith('-')) value = value.substring(1).trim();
        logMap["#${match.group(1)}"] = value.isNotEmpty ? value : "N/A";
      }
    }

    return logMap.isNotEmpty ? logMap : logString;
  }

  return logString;
}

Future<bool> deleteTemporaryLogAppFile(File file) async {
  try {
    await file.delete();
    clog("File temporary berhasil dihapus dari perangkat.");
    return true;
  } catch (e, s){
    clog('Terjadi masalah saat deleteTemporaryLogAppFile: $e\n$s');
    await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    return false;
  }
}
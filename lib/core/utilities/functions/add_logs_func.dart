import 'dart:io';

import 'package:boilerplate_2026/core/utilities/functions/system_func.dart';
import 'package:flutter/material.dart';

import '../../local_storages/sqflite/services/_setting_services/sqflite_log_app_services.dart';
import '../../models/_settings_models/model_log_app.dart';
import 'document_func.dart';
import 'logger_func.dart';

Future<void> addLogApp({required String level, int? statusCode, required String title, String? subtitle, String? description, required String logs, bool? printLog}) async {
  try {
    await SqfliteLogAppServices.insertLogApp(level: level, statusCode: statusCode, title: title, subtitle: subtitle, description: description, logs: logs);
    if (printLog != null && printLog) {
      clog("🔴 Title. $title");
      clog("🔵 Log:");
      clog(logs);
    }
  } catch (e, s) {
    clog('Terjadi masalah saat add Database Local LogApp: $e\n$s');
  }
}

Future<void> createLogAppJsonAndSaveToLocalStorage(BuildContext context, List<LogAppModel> data) async {
  File? file = await createLogAppJson(context, data);
  if (!context.mounted) return;
  if (file != null){
    showSnackBar(context, 'Dokumen Log Aplikasi JSON berhasil dibuat!\nJalur Penyimpanan: ${file.path}');
  } else {
    showSnackBar(context, 'Dokumen Log Aplikasi JSON gagal dibuat');
  }
}

Future<void> createLogAppJsonAndSaveToFirebaseStorage(BuildContext context, List<LogAppModel> data, [bool showSnackBarInfo = false]) async {
  File? file = await createLogAppJson(context, data, false);
  if (file != null){
    // String fileUrl = await FirebaseStorageDatabase.uploadFile(context, file);
    String fileUrl = "Firebase belum di setup";
    await deleteTemporaryLogAppFile(file);
    if (!context.mounted) return;
    if (showSnackBarInfo) showSnackBar(context, 'Dokumen Log Aplikasi JSON berhasil diunggah ke Firebase Storage. URL: $fileUrl');
  } else {
    if (!context.mounted) return;
    showSnackBar(context, 'Gagal melaporkan laporan aplikasi!');
  }
}
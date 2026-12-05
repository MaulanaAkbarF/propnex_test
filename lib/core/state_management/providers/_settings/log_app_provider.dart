import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../local_storages/shared_preferences/_settings/shared_log_app.dart';
import '../../../local_storages/sqflite/services/_setting_services/sqflite_log_app_services.dart';
import '../../../models/_settings_models/model_log_app.dart';
import '../../../services/firebase/firebase_remote_config.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

class LogAppSettingProvider extends ChangeNotifier{
  int maxLogShowing = 300;
  List<LogAppModel> _listLogApp = [];
  List<LogAppModel> _listLogAppError = [];
  List<LogAppModel> _listLogResponseError = [];

  List<LogAppModel> get listLogApp => _listLogApp;
  List<LogAppModel> get listLogAppError => _listLogAppError;
  List<LogAppModel> get listLogResponseError => _listLogResponseError;

  /// Mengisiasi semua log aplikasi
  Future<void> initialize() async {
    try{
      notifyListeners();
      _listLogApp = await SqfliteLogAppServices.getLogApp();
      _listLogAppError = await SqfliteLogAppServices.getLogApp(filterByAppLog: true);
      _listLogResponseError = await SqfliteLogAppServices.getLogApp(filterByApiLog: true);

      if (_listLogApp.isNotEmpty) {
        _listLogApp.sort((a, b) => b.id!.compareTo(a.id!));
        if (_listLogApp.length > maxLogShowing) _listLogApp = _listLogApp.take(maxLogShowing).toList();
      }
      if (_listLogAppError.isNotEmpty) {
        _listLogAppError.sort((a, b) => b.id!.compareTo(a.id!));
        if (_listLogAppError.length > maxLogShowing) _listLogAppError = _listLogAppError.take(maxLogShowing).toList();
      }
      if (_listLogResponseError.isNotEmpty) {
        _listLogResponseError.sort((a, b) => b.id!.compareTo(a.id!));
        if (_listLogResponseError.length > maxLogShowing) _listLogResponseError = _listLogResponseError.take(maxLogShowing).toList();
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getInitLogApp: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
    notifyListeners();
  }

  /// Menghapus semua log aplikasi
  Future<void> deleteAllLog() async {
    try{
      bool resp = await SqfliteLogAppServices.deleteAllLogApp();
      if (resp) {
        _listLogApp = [];
        _listLogAppError = [];
        _listLogResponseError = [];
      } else {
        clog('Gagal menghapus semua data log aplikasi!');
      }
    } catch (e, s) {
      clog('Terjadi masalah saat deleteAllLog: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    notifyListeners();
  }

  /// Menghapus log aplikasi terpilih
  Future<void> deleteSelectedLog(int id) async {
    try{
      bool resp = await SqfliteLogAppServices.deleteSelectedLogApp(id);
      if (resp){
        _listLogApp.removeWhere((log) => log.id == id);
        _listLogAppError.removeWhere((log) => log.id == id);
        _listLogResponseError.removeWhere((log) => log.id == id);
      } else {
        clog('Gagal menghapus semua data log aplikasi!');
      }
    } catch (e, s) {
      clog('Terjadi masalah saat deleteAllLog: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    notifyListeners();
  }

  Future<void> automaticallyDeleteLogAppWhenDateReached(BuildContext context) async {
    try {
      if (FirebaseRemoteConfigs.sendLogToFirebaseStorage == true){
        DateTime? dateStamp = await SharedPrefLogApp.getLastDate();
        if (dateStamp != null) {
          DateTime expiryDate = dateStamp.add(Duration(days: FirebaseRemoteConfigs.logAppUploadAndRemoveDaysRemaining));

          clog('Tanggal terakhir disimpan: $dateStamp');
          clog('Tanggal kadaluarsa: $expiryDate');

          /// Jika tanggal sekarang >= tanggal expire, hapus log
          if (DateTime.now().isAtSameMomentAs(expiryDate) || DateTime.now().isAfter(expiryDate)) {
            clog('LOG KADALUARSA! MEMULAI MENGIRIM DAN PEMBERSIHAN LOG LAMA');
            _listLogApp = await SqfliteLogAppServices.getLogApp();
            if (!context.mounted) return;
            await createLogAppJsonAndSaveToFirebaseStorage(context, _listLogApp);
            await SqfliteLogAppServices.trimLogAppWhenLimitReached(threshold: 1000);
            await SharedPrefLogApp.saveLastDate(DateTime.now());
          } else {
            await SqfliteLogAppServices.trimLogAppWhenLimitReached(threshold: 5000);
          }
          /// Jika data tersimpan kosong, atur tanggalnya mulai hari ini
        } else {
          await SharedPrefLogApp.saveLastDate(DateTime.now());
        }
      } else {
        clog("⚠️ Tidak mengirim data log ke Firebase Storage! Status kondisi: ${FirebaseRemoteConfigs.sendLogToFirebaseStorage}");
        await SqfliteLogAppServices.trimLogAppWhenLimitReached();
      }
    } catch (e, s) {
      clog('Terjadi masalah saat automaticallyDeleteLogAppWhenDateReached: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }

  static LogAppSettingProvider read(BuildContext context) => context.read();
  static LogAppSettingProvider watch(BuildContext context) => context.watch();
}
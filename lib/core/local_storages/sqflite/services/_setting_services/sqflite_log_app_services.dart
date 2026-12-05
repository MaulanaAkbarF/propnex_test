import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../../models/_settings_models/model_log_app.dart';
import '../../../../utilities/extensions/primitive_data/int_ext.dart';
import '../../../../utilities/functions/add_logs_func.dart';
import '../../../../utilities/functions/logger_func.dart';
import '../../_initialize/sqflite_init.dart';

class SqfliteLogAppServices {
  /// Fungsi untuk menyimpan log ke dalam database
  static Future<void> insertLogApp({required String level, int? statusCode, required String title, String? subtitle, String? description, required String logs}) async {
    try {
      if (!kIsWeb) {
        Database? db = SqfliteDatabaseHelper.database;
        if (db != null){
          final Map<String, dynamic> logData = {
            'level': level,
            'logDate': DateTime.now().toIso8601String(),
            'statusCode': statusCode,
            'title': title,
            'subtitle': subtitle,
            'description': description,
            'logs': logs,
          };

          await db.insert(
            SqfliteDatabaseHelper.logTableName,
            logData,
          );
        }
      } else {
        clog('Aplikasi dijalankan pada Web. Tidak dapat menyimpan log aplikasi ke dalam local storage.\n$title\n$logs');
      }
    } catch (e, s) {
      clog('Terjadi masalah saat insert Database Local LogApp: $e\n$s');
    }
  }

  /// Fungsi untuk mengambil semua log dari database
  static Future<List<LogAppModel>> getLogApp({bool? filterByAppLog, bool? filterByApiLog}) async {
    try {
      if (!kIsWeb) {
        Database? db = SqfliteDatabaseHelper.database;
        if (db != null){
          String? whereClause;
          List<Object?>? whereArgs;

          if (filterByAppLog != null && filterByAppLog) {
            whereClause = 'statusCode IS NULL';
          } else if (filterByApiLog != null && filterByApiLog) {
            whereClause = 'statusCode IS NOT NULL';
          }

          final List<Map<String, dynamic>> maps = await db.query(SqfliteDatabaseHelper.logTableName, where: whereClause, whereArgs: whereArgs, orderBy: 'id DESC', limit: 300);
          if (maps.isEmpty) return [];
          return maps.map((map) => LogAppModel.fromMap(map)).toList();
        }
        return [];
      } else {
        clog('Aplikasi dijalankan pada Web. Tidak dapat mengambil log aplikasi dari local storage');
        return [];
      }
    } catch (e, s) {
      clog('Terjadi masalah saat mengambil semua data pada Database Local LogApp: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return [];
    }
  }

  static Future<bool> updateLogApp({
    required int id,
    String? level,
    int? statusCode,
    String? title,
    String? subtitle,
    String? description,
    String? logs,
  }) async {
    try {
      if (kIsWeb) {
        clog('Aplikasi dijalankan pada Web. Tidak dapat memperbarui log aplikasi di local storage.');
        return false;
      }

      Database? db = SqfliteDatabaseHelper.database;
      if (db == null) return false;

      final Map<String, dynamic> logData = {};
      if (level != null) logData['level'] = level;
      if (statusCode != null) logData['statusCode'] = statusCode;
      if (title != null) logData['title'] = title;
      if (subtitle != null) logData['subtitle'] = subtitle;
      if (description != null) logData['description'] = description;
      if (logs != null) logData['logs'] = logs;
      if (logData.isEmpty) return false;

      int rowsAffected = await db.update(SqfliteDatabaseHelper.logTableName, logData, where: 'id = ?', whereArgs: [id]);

      clog('Berhasil memperbarui data Log App dengan id: $id, dengan log baru: $logData');
      return rowsAffected > 0;
    } catch (e, s) {
      clog('Terjadi masalah saat update Database Local LogApp (id: $id): $e\n$s');
      await insertLogApp(level: ListLogAppLevel.severe.level, title: 'Gagal update log id $id', logs: '$e\n$s');
      return false;
    }
  }

  /// Fungsi untuk menghapus semua log dari database
  static Future<bool> deleteAllLogApp() async {
    try {
      if (!kIsWeb) {
        Database? db = SqfliteDatabaseHelper.database;
        if (db != null){
          await db.delete(SqfliteDatabaseHelper.logTableName);
          return true;
        }
        return false;
      } else {
        clog('Aplikasi dijalankan pada Web. Tidak dapat menghapus log aplikasi dari local storage');
        return false;
      }
    } catch (e, s) {
      clog('Terjadi masalah saat menghapus Database Local LogApp: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk menghapus log spesifik berdasarkan [id] dari database
  static Future<bool> deleteSelectedLogApp(int id) async {
    try {
      if (!kIsWeb) {
        Database? db = SqfliteDatabaseHelper.database;
        if (db != null){
          final List<Map<String, dynamic>> result = await db.query(SqfliteDatabaseHelper.logTableName, where: 'id = ?', whereArgs: [id]);

          if (result.isEmpty) return false;
          final deletedRows = await db.delete(SqfliteDatabaseHelper.logTableName, where: 'id = ?', whereArgs: [id]);

          if (deletedRows > 0) {
            clog('Delete Selected Log App Success!');
            return true;
          }
        }
        return false;
      } else {
        clog('Aplikasi dijalankan pada Web. Tidak dapat menghapus log aplikasi dari local storage');
        return false;
      }
    } catch (e, s) {
      clog('Terjadi masalah saat menghapus Database Local LogApp: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk menghapus log aplikasi terlama (FIFO) jika jumlah baris log mencapai [threshold] (default 3000),
  /// dengan mempertahankan [retainCount] baris data log terbaru (default 1000).
  static Future<bool> trimLogAppWhenLimitReached({int threshold = 3000, int retainCount = 1000}) async {
    try {
      if (!kIsWeb) {
        Database? db = SqfliteDatabaseHelper.database;
        if (db != null) {
          final countResult = await db.rawQuery('SELECT COUNT(*) as count FROM ${SqfliteDatabaseHelper.logTableName}');
          int totalRows = Sqflite.firstIntValue(countResult) ?? 0;
          clog('Total Baris Log Sekarang: $totalRows (Batas: $threshold, Pertahankan: $retainCount)');

          if (totalRows >= threshold) {
            int deletedRows = await db.rawDelete('''
              DELETE FROM ${SqfliteDatabaseHelper.logTableName}
              WHERE id NOT IN (
                SELECT id FROM ${SqfliteDatabaseHelper.logTableName}
                ORDER BY id DESC
                LIMIT ?
              )
            ''', [retainCount]);
            clog('🟢 Berhasil memangkas log aplikasi (FIFO) menjadi $retainCount baris teratas. Jumlah baris terhapus: $deletedRows');
            return true;
          }
        }
        return false;
      } else {
        clog('Aplikasi dijalankan pada Web. Tidak dapat memangkas log aplikasi dari local storage');
        return false;
      }
    } catch (e, s) {
      clog('Terjadi masalah saat trimLogAppWhenLimitReached: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk mendapatkan ukuran seluruh data di database
  /// Nilai integer dari "size" mengembalikan nilai dalam bentuk Bytes (B)
  static Future<(String, int)> getDatabaseSize() async {
    try {
      String path = join(await getDatabasesPath(), SqfliteDatabaseHelper.databaseName);
      final file = File(path);
      if (await file.exists()) {
        int size = await file.length();
        if (size != 0) {
          clog('DB Size: ${size.readAsByte}');
          return (size.readAsByte, size);
        } else {
          return ('0 B', 0);
        }
      } else {
        return ('0 B', 0);
      }
    } catch (e, s) {
      clog('Terjadi masalah saat menghitung ukuran Database: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return ('0 B', 0);
    }
  }

  static Future<(String, int)> getLogTableSize() async {
    try {
      final db = SqfliteDatabaseHelper.database;
      if (db == null || !db.isOpen) return ('0 B', 0);
      File dbFile = File(join(await getDatabasesPath(), SqfliteDatabaseHelper.databaseName));
      if (!await dbFile.exists()) return ('0 B', 0);
      int dbSize = await dbFile.length();

      final logRowCount = await db.rawQuery('SELECT COUNT(*) as count FROM ${SqfliteDatabaseHelper.logTableName}');
      final totalTables = await db.rawQuery("SELECT COUNT(*) as count FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'");

      int logRows = logRowCount.first['count'] as int? ?? 0;
      int tableCount = totalTables.first['count'] as int? ?? 1;

      int estimatedTableSize = tableCount > 0 ? dbSize ~/ tableCount : 0;
      clog('Ukuran database total: ${dbSize.readAsByte}');
      clog('Ukuran estimasi tabel ${SqfliteDatabaseHelper.logTableName}: ${estimatedTableSize.readAsByte} ($logRows rows)');

      return (estimatedTableSize.readAsByte, estimatedTableSize);
    } catch (e, s) {
      clog('Terjadi masalah saat menghitung ukuran tabel ${SqfliteDatabaseHelper.logTableName}: $e\n$s');
      await addLogApp(
        level: ListLogAppLevel.severe.level,
        title: 'Error getLogTableSize: $e',
        logs: s.toString(),
      );
      return ('0 B', 0);
    }
  }

  /// Fungsi untuk menghapus log app otomatis saat batas ukuran maksimal tercapai (default dapat menampung sebesar 16MB)
  static Future<bool?> automaticallyDeleteLogAppWhenSizeReached(int maxLogAppSize) async {
    try {
      final sizeInfo = await getLogTableSize();
      clog('Total Size Now: ${sizeInfo.$2.readAsByte}, Max Log App: ${maxLogAppSize.readAsByte}');
      if (sizeInfo.$2 > maxLogAppSize) {
        await deleteAllLogApp();
        return true;
      }
      return false;
    } catch (e, s) {
      clog('Terjadi masalah saat automaticallyDeleteLogAppWhenSizeReached: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }
}
import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../../utilities/functions/logger_func.dart';
import '../../flutter_secure_storage/fss_sqflite.dart';

class SqfliteDatabaseHelper {
  static Database? database;
  static const String databaseName = 'boilerplates.db';
  static const int databaseVersion = 1;
  static const String logTableName = 'log_apps';
  static const String polygonTableName = 'polygons';
  static const String polylineTableName = 'polylines';

  static Future<Database> initializeSqflite() async {
    int retryCount = 0;
    while (retryCount < 3) {
      try {
        String path = join(await getDatabasesPath(), databaseName);
        String password = await FssSqflite.getEncryptionKey();
        if (password.isEmpty) throw Exception("Kunci enkripsi tidak ditemukan");
        database = await openDatabase(
          path,
          version: databaseVersion,
          password: password,
          onCreate: onCreate,
        );
        if (database != null) return database!;
        throw Exception("DATABASE SQFLITE GAGAL DIMUAT");
      } catch (e, s) {
        clog('Terjadi masalah saat menginisiasi SQFLite DB: $e\n$s');
        retryCount++;
        if (retryCount >= 3) {
          await resetDatabase();
          rethrow;
        }
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
    throw Exception("Gagal saat menginisiasi SQFLite DB");
  }

  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $logTableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        logDate TEXT,
        level TEXT,
        statusCode INTEGER,
        title TEXT,
        subtitle TEXT,
        description TEXT,
        logs TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $polygonTableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cityName TEXT UNIQUE,
        points TEXT,
        isCity INTEGER,
        isProvince INTEGER,
        isCounty INTEGER,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $polylineTableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uuid TEXT,
        startLat REAL,
        startLng REAL,
        endLat REAL,
        endLng REAL,
        geometry TEXT,
        distance REAL,
        duration INTEGER,
        createdAt TEXT
      )
    ''');
  }

  static Future<void> closeDatabase() async {
    if (database != null) {
      await database!.close();
      database = null;
    }
  }

  static Future<void> resetDatabase() async {
    try {
      String path = join(await getDatabasesPath(), databaseName);
      File file = File(path);

      if (await file.exists()) {
        if (database != null && database!.isOpen) {
          await database!.close();
          database = null;
        }

        await file.delete();
        clog('Database lama berhasil dihapus.');
      }
    } catch (e, s) {
      clog('Terjadi masalah saat menghapus database SQFLite DB: $e\n$s');
    }
  }
}
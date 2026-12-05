import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../models/auth_model/model_data_user.dart';
import '../../utilities/extensions/primitive_data/string_ext.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/logger_func.dart';

class FssAuth {
  static const _storage = FlutterSecureStorage();
  static const String keyStaging = 'secure_auth_staging';
  static const String keyProd = 'secure_auth_prod';
  static const String _legacyKey = 'auth';
  static const String _legacyProdKey = 'auth_prod';

  /// Menyimpan data auth user ke FlutterSecureStorage terenkripsi
  static Future<bool> setAuth(UserAuth data, bool isProd) async {
    try {
      final key = isProd ? keyProd : keyStaging;
      final jsonStr = jsonEncode(data.toJson());
      clog('Menetapkan UserAuth aman ${isProd ? "Production" : "Staging"} ke FlutterSecureStorage!\n${jsonStr.convertToJsonStyle}');
      await _storage.write(key: key, value: jsonStr);
      return true;
    } catch (e, s) {
      clog('Terjadi masalah saat setAuth di FssAuth: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Mengambil data auth user dari FlutterSecureStorage, dengan fallback migrasi dari SharedPreferences lama
  static Future<UserAuth?> getAuth(bool isProd) async {
    try {
      final key = isProd ? keyProd : keyStaging;
      String? jsonString = await _storage.read(key: key);
      if (jsonString == null) {
        final prefs = await SharedPreferences.getInstance();
        final legacyKey = isProd ? _legacyProdKey : _legacyKey;
        final legacyJson = prefs.getString(legacyKey);
        if (legacyJson != null) {
          jsonString = legacyJson;
          await _storage.write(key: key, value: legacyJson);
          await prefs.remove(legacyKey);
          clog('Berhasil memigrasikan data auth dari SharedPreferences ke FlutterSecureStorage');
        }
      }

      if (jsonString == null) return null;
      return UserAuth.fromJson(jsonDecode(jsonString));
    } catch (e, s) {
      clog('Terjadi masalah saat decoding getAuth di FssAuth: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  /// Menghapus data auth user dari FlutterSecureStorage dan SharedPreferences
  static Future<bool> removeAuth(bool isProd) async {
    try {
      final key = isProd ? keyProd : keyStaging;
      await _storage.delete(key: key);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(isProd ? _legacyProdKey : _legacyKey);
      return true;
    } catch (e, s) {
      clog('Terjadi masalah saat removeAuth di FssAuth: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }
}

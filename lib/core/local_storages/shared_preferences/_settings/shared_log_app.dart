import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

/// Class untuk menyimpan data LogApp Setting ke dalam Shared Preferences
class SharedPrefLogApp {
  static const String prefKey = 'log_app_setting';
  static const String maxLogAppSizeKey = 'max_log_app_setting';

  static Future<bool> saveLastDate(DateTime date) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setString(prefKey, date.toString()));
  }

  static Future<bool> setMaxLogAppSize(int data) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setInt(maxLogAppSizeKey, data));
  }

  static Future<DateTime?> getLastDate() async {
    try {
      final String? dateString = await SharedPreferences.getInstance().then((prefs) => prefs.getString(prefKey));
      if (dateString == null) return null;
      return DateTime.parse(dateString);
    } catch (e, s) {
      clog('Terjadi masalah pada getLastDate: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  static Future<int> getMaxLogAppSize() async {
    // Default Log App menampung sebesar 16MB (bisa disesuaikan)
    return await SharedPreferences.getInstance().then((prefs) => prefs.getInt(maxLogAppSizeKey) ?? 16777216);
  }
}
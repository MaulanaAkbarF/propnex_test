import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../models/_settings_models/model_preferences.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

/// Class untuk menyimpan data Preference Setting ke dalam Shared Preferences
class SharedPrefPreference {
  static const String prefKey = 'preference_setting';

  static Future<bool> savePreferences(PreferencesSettingModel prefsSetting) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setString(prefKey, jsonEncode(prefsSetting.toJson())));
  }

  static Future<bool> clearPreferences() async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.remove(prefKey));
  }

  static Future<PreferencesSettingModel?> getPreferences() async {
    final String? jsonString = await SharedPreferences.getInstance().then((prefs) => prefs.getString(prefKey));
    if (jsonString == null) return null;

    try {
      return PreferencesSettingModel.fromJson(jsonDecode(jsonString));
    } catch (e, s) {
      clog('Terjadi masalah saat decoding getPreferences: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }
}
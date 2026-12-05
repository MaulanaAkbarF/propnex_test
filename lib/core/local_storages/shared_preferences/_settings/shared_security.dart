import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../models/_settings_models/model_security.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

class SharedPrefSecurity {
  static const String prefKey = 'security_setting';

  static Future<bool> saveSecurity(SecuritySettingModel prefsSetting) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setString(prefKey, jsonEncode(prefsSetting.toJson())));
  }

  static Future<bool> clearSecurity() async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.remove(prefKey));
  }

  static Future<SecuritySettingModel?> getSecurity() async {
    final String? jsonString = await SharedPreferences.getInstance().then((prefs) => prefs.getString(prefKey));
    if (jsonString == null) return null;

    try {
      return SecuritySettingModel.fromJson(jsonDecode(jsonString));
    } catch (e, s) {
      clog('Terjadi masalah saat decoding getSecurity: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }
}
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/constant_enum.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

class SharedPrefAppLifecycle {
  static const String prefKeyDashboard = 'lifecycle_dashboard';
  static const String prefKeyAllServices = 'lifecycle_all_services';
  static const String prefKeyAllServicesJsonData = 'lifecycle_all_services_json_data';

  static Future<void> setBackgroundChangeAtDashboard(NotificationCases data) async {
    await SharedPreferences.getInstance().then((prefs) async => await prefs.setString(prefKeyDashboard, data.text));
    clog("✅ setBackgroundChangeAtDashboard. Data: ${data.text}. ${data.text == NotificationCases.CASE9999.text ? "" : "Akan memicu perubahan saat onForeground"}");
  }

  static Future<void> setBackgroundChangeAtAllServices(NotificationCases data, {Map<String, dynamic>? jsonData}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefKeyAllServices, data.text);
    if (jsonData != null) await prefs.setString(prefKeyAllServicesJsonData, jsonEncode(jsonData));
    clog("✅ setBackgroundChangeAtAllServices. Data: ${data.text}, JSON Data: $jsonData. ${data.text == NotificationCases.CASE9999.text ? "" : "Akan memicu perubahan saat onForeground"}");
  }

  static Future<NotificationCases> getBackgroundChangeAtDashboard() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final data = prefs.getString(prefKeyDashboard);
      final resp = NotificationCases.values.firstWhere((e) => e.text == data, orElse: () => NotificationCases.CASE9999);
      clog("🔵 getBackgroundChangeAtDashboard status: ${resp.text}");
      return resp;
    } catch (e, s) {
      clog('Terjadi masalah saat getBackgroundChangeAtDashboard: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return NotificationCases.CASE9999;
    }
  }

  static Future<(NotificationCases, String?)> getBackgroundChangeAtAllServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final data = prefs.getString(prefKeyAllServices);
      final data2 = prefs.getString(prefKeyAllServicesJsonData);
      final resp = NotificationCases.values.firstWhere((e) => e.text == data, orElse: () => NotificationCases.CASE9999);
      clog("🔵 getBackgroundChangeAtAllServices status: ${resp.text}, $data2");
      return (resp, data2);
    } catch (e, s) {
      clog('Terjadi masalah saat getBackgroundChangeAtAllServices: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return (NotificationCases.CASE9999, null);
    }
  }
}
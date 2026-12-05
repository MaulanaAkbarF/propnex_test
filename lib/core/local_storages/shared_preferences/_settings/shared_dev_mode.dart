import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

/// Class untuk menyimpan data DevMode Setting ke dalam Shared Preferences
class SharedPrefDevMode {
  static const String toggleKey = 'toggle_key';
  static const String staticEndpointKey = 'static_endpoint_key';
  static const String activeEndpointKey = 'google_maps_implementation_key';
  static const String googleMapsImplementationKey = 'google_maps_implementation_key';
  static const String hybridWebviewKey = 'hybrid_webview_key';

  static Future<bool> setStaticEndpoint(bool data) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setBool(staticEndpointKey, data));
  }

  static Future<bool> setDevModeActivation(bool data) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setBool(toggleKey, data));
  }

  static Future<bool> setGoogleMapsImplementation(bool data) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setBool(googleMapsImplementationKey, data));
  }

  static Future<bool> setHybridWebview(bool data) async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.setBool(hybridWebviewKey, data));
  }

  static Future<bool> getStaticEndpoint() async {
    try {
      return await SharedPreferences.getInstance().then((prefs) => prefs.getBool(staticEndpointKey) ?? false);
    } catch (e, s) {
      clog('Terjadi masalah pada getStaticEndpoint: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  static Future<bool> getDevModeActivation() async {
    try {
      return await SharedPreferences.getInstance().then((prefs) => prefs.getBool(toggleKey) ?? false);
    } catch (e, s) {
      clog('Terjadi masalah pada getDevModeActivation: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  static Future<bool> getGoogleMapsImplementation() async {
    try {
      return await SharedPreferences.getInstance().then((prefs) => prefs.getBool(googleMapsImplementationKey) ?? false);
    } catch (e, s) {
      clog('Terjadi masalah pada getGoogleMapsImplementation: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  static Future<bool> getHybridWebview() async {
    try {
      return await SharedPreferences.getInstance().then((prefs) => prefs.getBool(hybridWebviewKey) ?? false);
    } catch (e, s) {
      clog('Terjadi masalah pada getHybridWebview: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }
}
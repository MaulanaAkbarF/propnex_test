import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/_setting_value/constant_setting.dart';
import '../../../local_storages/shared_preferences/_settings/shared_security.dart';
import '../../../models/_settings_models/model_security.dart';
import '../../../services/security_services/native_security_service.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

/// Class untuk menyimpan data Security Setting ke dalam Shared Preferences
class SecuritySettingProvider extends ChangeNotifier {
  ListLoginSecurity _loginSecurity = ListLoginSecurity.nothing;

  ListLoginSecurity get loginSecurity => _loginSecurity;

  /// Mengatur penggunaan keamanan saat masuk ke aplikasi
  Future<void> changeLoginSecurity(int data) async {
    if (data == ListLoginSecurity.biometric.condition) {
      _loginSecurity = ListLoginSecurity.biometric;
    } else {
      _loginSecurity = ListLoginSecurity.nothing;
    }

    await updateModel();
    notifyListeners();
  }

  Future<void> updateModel() async {
    SecuritySettingModel pref = SecuritySettingModel(
      loginSecurity: _loginSecurity,
    );

    await SharedPrefSecurity.saveSecurity(pref);
  }

  Future<void> getData() async {
    try{
      SecuritySettingModel? pref = await SharedPrefSecurity.getSecurity();
      if (pref != null){
        await changeLoginSecurity(pref.loginSecurity.condition);
      } else {
        await changeLoginSecurity(ListLoginSecurity.nothing.condition);
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getData: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }

  /// Status mode aman (anti-screenshot / screen recording)
  bool get isSecureModeActive => NativeSecurityService.instance.isSecureModeActive;
  bool get isPeriodicMonitoringRunning => NativeSecurityService.instance.isPeriodicMonitoringRunning;

  /// Mengaktifkan / menonaktifkan mode aman (FLAG_SECURE pada Android / Secure Textfield pada iOS)
  /// Panggil fungsi ini (misal true saat masuk halaman sensitif seperti PIN/OTP/Payment, dan false saat keluar)
  Future<void> setSecureMode(bool enabled) async {
    await NativeSecurityService.instance.setSecureMode(enabled);
    notifyListeners();
  }

  Future<bool> verifyNativeIntegrity() async {
    return await NativeSecurityService.instance.verifyNativeIntegrity();
  }

  static SecuritySettingProvider read(BuildContext context) => context.read();
  static SecuritySettingProvider watch(BuildContext context) => context.watch();
}
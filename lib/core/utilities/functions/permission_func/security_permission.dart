import 'package:flutter/cupertino.dart';
import 'package:local_auth/local_auth.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../add_logs_func.dart';
import '../logger_func.dart';

/*
 Sebelum menggunakan fitur Local Auth, jangan lupa menambahkan permission_func di AndroidManifest:

 - uses-permission_func android:name="android.permission_func.USE_BIOMETRIC"

 dan ubah kode mada MainActivity seperti contoh berikut:

 import io.flutter.embedding.android.FlutterFragmentActivity
 import io.flutter.embedding.engine.FlutterEngine
 import io.flutter.plugins.GeneratedPluginRegistrant

 class MainActivity: FlutterFragmentActivity() {
     override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
         super.configureFlutterEngine(flutterEngine)
         GeneratedPluginRegistrant.registerWith(flutterEngine)
     }
 }
 */

/// Fungsi untuk cek dan request permintaan autentikasi
Future<bool> checkBiometrics([BuildContext? context, bool? useOnlyBiometricAuth]) async {
  List<BiometricType> availableBiometrics = await LocalAuthentication().getAvailableBiometrics();
  if (availableBiometrics.contains(BiometricType.weak)) clog('Face Auth tersedia!');
  if (availableBiometrics.contains(BiometricType.strong)) clog('Fingerprint Auth tersedia!');
  return await authenticateBegin(useOnlyBiometricAuth: useOnlyBiometricAuth ?? true);
}

/// Request permintaan autentikasi wajah
Future<bool> authenticateBegin({BuildContext? context, required bool useOnlyBiometricAuth, String? descriptionInfo}) async {
  try {
    bool didAuthenticate = await LocalAuthentication().authenticate(
      localizedReason: descriptionInfo ?? 'Posisikan wajah Anda tepat di depan kamera/layar ponsel',
      biometricOnly: useOnlyBiometricAuth,
      persistAcrossBackgrounding: true,
      sensitiveTransaction: true,
    );
    return didAuthenticate;
  } catch (e, s) {
    clog('Terjadi kesalahan saat request Autentikasi Wajah : $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}
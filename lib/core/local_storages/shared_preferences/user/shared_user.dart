import 'package:shared_preferences/shared_preferences.dart';

import '../../../global_values/global_data.dart';
import '../../../models/auth_model/model_data_user.dart';
import '../../../utilities/functions/input_func.dart';
import '../../../utilities/functions/logger_func.dart';
import '../../flutter_secure_storage/fss_auth.dart';

class SharedPrefUsers {
  static const String initialUser = 'initial';
  static const String randomDeviceIdentifier = 'random_device_identifier';

  static Future<void> saveInitialUser() async {
    clog('SET USER HAS BEEN OPENED THE APP. SKIPPED ONBOARDING');
    await SharedPreferences.getInstance().then((prefs) => prefs.setBool(initialUser, true));
  }
  static Future<String> saveRandomDeviceIdentifier() async {
    String generatedIdentifier = generateRandomString(50);
    await SharedPreferences.getInstance().then((prefs) => prefs.setString(randomDeviceIdentifier, generatedIdentifier));
    clog('GENERATING RANDOM STRING: $generatedIdentifier');
    return generatedIdentifier;
  }

  static Future<bool?> getInitialUser() async {
    return await SharedPreferences.getInstance().then((prefs) => prefs.getBool(initialUser));
  }

  static Future<String> getRandomDeviceIdentifier() async {
    String generatedIdentifier = await SharedPreferences.getInstance().then((prefs) async => prefs.getString(randomDeviceIdentifier) ?? await saveRandomDeviceIdentifier());
    GlobalData.randomDeviceIdentifier = generatedIdentifier;
    return generatedIdentifier;
  }
}

/// Class untuk menyimpan dan membaca data Auth secara aman melalui FssAuth
/// Mempertahankan backward compatibility pemanggilan SharedPrefAuth di seluruh aplikasi
class SharedPrefAuth {
  static Future<bool> setAuth(UserAuth data, bool isProd) => FssAuth.setAuth(data, isProd);
  static Future<UserAuth?> getAuth(bool isProd) => FssAuth.getAuth(isProd);
  static Future<bool> removeAuth(bool isProd) => FssAuth.removeAuth(isProd);
}
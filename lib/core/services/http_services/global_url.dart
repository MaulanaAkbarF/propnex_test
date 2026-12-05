import 'package:shared_preferences/shared_preferences.dart';

import '../../global_values/global_data.dart';

class ApiService{
  static int activeEndpoint = 0;
  static String mainEndpoint = 'https://jsonplaceholder.typicode.com';
  static String devEndpoint = 'https://jsonplaceholder.typicode.com';
  static String customEndpoint = 'http://10.0.2.2:8000/api';
  static String get getMainStorageUrl => GlobalData.initFromProduction ? "https://storage.example.com/storage" : "https://staging-storage.example.com/storage";

  static String getEndpoint(){
    switch (activeEndpoint){
      case 0 : return mainEndpoint;
      case 1 : return devEndpoint;
      case 2 : return customEndpoint;
      default : return mainEndpoint;
    }
  }
}

class GolangApiService{
  static int activeEndpoint = 0;
  static String mainEndpoint = 'https://api-media.example.com/api/v1';

  /// Ganti dengan IP lokal PC/server Anda, contoh: http://192.168.1.x:8080/api/v1 atau 10.0.2.2 untuk emulator
  static String devEndpoint = 'http://10.0.2.2:8080/api/v1';
  static String customEndpoint = 'http://10.0.2.2:8080/api/v1';

  static String getEndpoint(){
    switch (activeEndpoint){
      case 0 : return mainEndpoint;
      case 1 : return devEndpoint;
      case 2 : return customEndpoint;
      default : return mainEndpoint;
    }
  }
}

class ApiSharedPreferences {
  static const String keyActiveEndpoint = 'keyActiveEndpoint';
  static const String keyCustomEndpoint = 'keyCustomEndpoint';

  static Future<void> setApiCondition(int data, {String? customEndpoint}) async {
    if (customEndpoint != null){
      ApiService.activeEndpoint = 2;
      ApiService.customEndpoint = customEndpoint;
      GolangApiService.activeEndpoint = 2;
      GolangApiService.customEndpoint = customEndpoint;
      await SharedPreferences.getInstance().then((prefs) async => await prefs.setInt(keyActiveEndpoint, data));
      await SharedPreferences.getInstance().then((prefs) async => await prefs.setString(keyCustomEndpoint, customEndpoint));
    } else {
      await SharedPreferences.getInstance().then((prefs) async => await prefs.setInt(keyActiveEndpoint, data));
    }
  }

  static Future<void> getApiCondition(bool setIsActiveFromInit, bool staticEndpoint) async {
    int selectedActiveEndpoint = 0;
    final prefs = await SharedPreferences.getInstance();

    /// Jika aplikasi di bangun menggunakan Flavor Production, maka otomatis menggunakan env Production
    /// Clear data di level app_info untuk mereset shared preferences
    if (setIsActiveFromInit){
      if (staticEndpoint) {
        selectedActiveEndpoint = prefs.getInt(keyActiveEndpoint) ?? (GlobalData.initFromProduction == true ? 0 : 1);
      } else {
        selectedActiveEndpoint = GlobalData.initFromProduction == true ? 0 : 1;
      }
    } else {
      selectedActiveEndpoint = prefs.getInt(keyActiveEndpoint) ?? (GlobalData.initFromProduction == true ? 0 : 1);
    }
    ApiService.activeEndpoint = selectedActiveEndpoint;
    GolangApiService.activeEndpoint = selectedActiveEndpoint;
    if (selectedActiveEndpoint == 2){
      ApiService.customEndpoint = prefs.getString(keyCustomEndpoint) ?? '';
      GolangApiService.customEndpoint = prefs.getString(keyCustomEndpoint) ?? '';
    }
  }
}
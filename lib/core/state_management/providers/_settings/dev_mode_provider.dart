import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../global_values/global_data.dart';
import '../../../local_storages/shared_preferences/_settings/shared_dev_mode.dart';
import '../../../services/firebase/firebase_remote_config.dart';
import '../../../services/http_services/global_url.dart';
import '../../../utilities/functions/logger_func.dart';
import '../auth/user_provider.dart';

class DevModeProvider extends ChangeNotifier{
  final TextEditingController _tecActiveEndpoint = TextEditingController();
  bool _isActive = false;
  bool _isDemoMode = false;
  bool _staticEndpoint = false;
  bool _initDevModeValue = false;
  bool _googleMapsImplementation = false;
  bool _hybridWebview = false;
  String _activeEndpoint = '';
  bool _enableButton = false;
  bool _isConfig = false;

  TextEditingController get tecActiveEndpoint => _tecActiveEndpoint;
  bool get isActive => _isActive;
  bool get isDemoMode => _isDemoMode;
  bool get staticEndpoint => _staticEndpoint;
  bool get initDevModeValue => _initDevModeValue;
  bool get googleMapsImplementation => _googleMapsImplementation;
  bool get hybridWebview => _hybridWebview;
  String get activeEndpoint => _activeEndpoint;
  bool get enableButton => _enableButton;
  bool get isConfig => _isConfig;

  Future<void> initData(bool setIsActiveFromInit) async {
    if (setIsActiveFromInit) {
      bool initDevMode = await SharedPrefDevMode.getDevModeActivation();
      bool staticEndpoint = await SharedPrefDevMode.getStaticEndpoint();
      _isActive = initDevMode;
      _staticEndpoint = staticEndpoint;
      _initDevModeValue = initDevMode;
      _tecActiveEndpoint.addListener(_validateInput);
    }
    await ApiSharedPreferences.getApiCondition(setIsActiveFromInit, _staticEndpoint).then((_){
      _activeEndpoint = ApiService.getEndpoint();
      _tecActiveEndpoint.text = _activeEndpoint;
      if (ApiService.activeEndpoint == 2){
        _enableButton = true;
      } else {
        _enableButton = false;
      }
      clog("ENDPOINT AKTIF SAAT INI: $_activeEndpoint");
    });
    _googleMapsImplementation = await SharedPrefDevMode.getGoogleMapsImplementation();
    _hybridWebview = await SharedPrefDevMode.getHybridWebview();
    GlobalData.onGoogleMapsImplementationPlatformView = _googleMapsImplementation;
    GlobalData.onHybridWebview = _hybridWebview;
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan dan menonaktifkan developer mode
  void toggle(){
    if (GlobalData.initFromProduction == false || FirebaseRemoteConfigs.isDevModeCanActivatedOnProduction == true){
      _isActive = !_isActive;
      GlobalData.isDevModeActive = _isActive;
      clog("⚠️⚠️⚠️ Status Developer: $_isActive");
      notifyListeners();
    }
  }

  void toggleDemoMode() {
    _isDemoMode = !_isDemoMode;
    notifyListeners();
  }

  void _validateInput() {
    _enableButton = _tecActiveEndpoint.text != ApiService.mainEndpoint && _tecActiveEndpoint.text != ApiService.devEndpoint;
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan dan menonaktifkan inisiasi mode developer
  void setDevModeActivation(bool data){
    _initDevModeValue = !_initDevModeValue;
    SharedPrefDevMode.setDevModeActivation(data);
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan dan menonaktifkan penggunaan endpoint statis
  void setStaticEndpoint(bool data) {
    _staticEndpoint = !_staticEndpoint;
    SharedPrefDevMode.setStaticEndpoint(data);
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan dan menonaktifkan penggunaan native google maps
  void setGoogleMapsImplementation(bool data){
    _googleMapsImplementation = !_googleMapsImplementation;
    GlobalData.onGoogleMapsImplementationPlatformView = _googleMapsImplementation;
    SharedPrefDevMode.setGoogleMapsImplementation(data);
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan dan menonaktifkan penggunaan hybrid webview
  void setHybridWebview(bool data) {
    _hybridWebview = !_hybridWebview;
    GlobalData.onHybridWebview = _hybridWebview;
    SharedPrefDevMode.setHybridWebview(data);
    notifyListeners();
  }


  void setDevModeProductionRemoteConfigToFalse(){
    _isActive = false;
    GlobalData.isDevModeActive = false;
    setDevModeActivation(false);
    clog("⚠️⚠️⚠️ Status Developer: $_isActive");
    notifyListeners();
  }

  Future<void> setNewEndpoint() async {
    if (_tecActiveEndpoint.text == ApiService.mainEndpoint || _tecActiveEndpoint.text == ApiService.devEndpoint) return;
    ApiService.activeEndpoint = 2;
    await ApiSharedPreferences.setApiCondition(2, customEndpoint: _tecActiveEndpoint.text);
    await initData(false);
  }

  Future<void> restoreMainEndpoint(BuildContext context) async {
    await ApiSharedPreferences.setApiCondition(0);
    await initData(false);
    if (context.mounted) await UserProvider.read(context)?.initialize(contexts: context, true);
  }

  Future<void> restoreDevEndpoint(BuildContext context) async {
    await ApiSharedPreferences.setApiCondition(1);
    await initData(false);
    if (context.mounted) await UserProvider.read(context)?.initialize(contexts: context, false);
  }

  Future<void> restoreCustomEndpoint(BuildContext context) async {
    await ApiSharedPreferences.setApiCondition(2);
    await initData(false);
    if (context.mounted) await UserProvider.read(context)?.initialize(contexts: context, false);
  }

  /// Fungsi untuk menampilkan pengaturan lainnya pada Main Endpoint
  void toggleConfig(){
    _isConfig = !_isConfig;
    notifyListeners();
  }

  static DevModeProvider read(BuildContext context) => context.read();
  static DevModeProvider watch(BuildContext context) => context.watch();
}
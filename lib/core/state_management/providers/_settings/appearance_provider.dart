import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/_setting_value/constant_appearance.dart';
import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/constant_enum.dart';
import '../../../global_values/_global_setting.dart';
import '../../../local_storages/shared_preferences/_settings/shared_appearance.dart';
import '../../../models/_settings_models/model_appearances.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/convert_func/convert_system_value_func.dart';
import '../../../utilities/functions/logger_func.dart';

class AppearanceSettingProvider extends ChangeNotifier{
  String _fontType = '';
  ListFontSize _fontSize = ListFontSize.medium;
  ListPreferredUseMaterial3 _preferredUseMaterial3 = ListPreferredUseMaterial3.active;
  ListPreferredOrientation _preferredOrientation = ListPreferredOrientation.active;
  ListSafeAreaMode _isSafeArea = ListSafeAreaMode.active;
  ListTabletMode _isTabletMode = ListTabletMode.deactive;
  ListChangeToTabletMode _tabletModePixel = ListChangeToTabletMode.normal;
  ListThemeApp _themeType = ListThemeApp.light;
  Brightness _brightnessTheme = Brightness.light;
  Brightness _brightnessDarkTheme = Brightness.dark;
  bool _isInitialized = false;
  bool _trueBlack = false;
  bool _isChanged = false;

  String get fontType => _fontType;
  ListFontSize get fontSizeString => _fontSize;
  ListPreferredUseMaterial3 get preferredUseMaterial3 => _preferredUseMaterial3;
  ListPreferredOrientation get preferredOrientation => _preferredOrientation;
  ListSafeAreaMode get isSafeArea => _isSafeArea;
  ListTabletMode get isTabletMode => _isTabletMode;
  ListChangeToTabletMode get tabletModePixel => _tabletModePixel;
  ListThemeApp get themeType => _themeType;
  Brightness get brightnessTheme => _brightnessTheme;
  Brightness get brightnessDarkTheme => _brightnessDarkTheme;
  bool get isInitialized => _isInitialized;
  bool get trueBlack => _trueBlack;
  bool get isChanged => _isChanged;

  /// Menandai bahwa data inisialisasi sudah mulai dijalankan
  void markAsInitialized() {
    _isInitialized = true;
  }

  /// Memicu notifikasi ke semua listener
  void notifyAll() {
    notifyListeners();
  }

  /// Mengatur jenis font aplikasi
  Future<void> setFontType(String data, {bool? notify}) async {
    _fontType = data;
    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Mengatur ukuran font aplikasi
  Future<void> setFontSize(String data, {bool? notify}) async {
    try {
      _fontSize = ListFontSize.values.firstWhere((item) => data.contains(item.label), orElse: () => ListFontSize.medium);
      await updateModel();
      if (notify != null && notify) notifyListeners();
    } catch (e, s) {
      clog('Terjadi masalah saat setFontSize: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }

  /// Mengatur penggunaan Material3 pada aplikasi.
  /// Material3 menawarkan UI yang lebih modern
  Future<void> setPreferredUseMaterial3(bool data, {bool? notify}) async {
    if (data == ListPreferredUseMaterial3.active.condition) {
      _preferredUseMaterial3 = ListPreferredUseMaterial3.active;
    } else {
      _preferredUseMaterial3 = ListPreferredUseMaterial3.deactive;
    }

    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Mengatur perizinan orientasi pada aplikasi.
  Future<void> setPreferredOrientation(bool data, {bool? notify}) async {
    if (data == ListPreferredOrientation.active.condition) {
      _preferredOrientation = ListPreferredOrientation.active;
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    } else {
      _preferredOrientation = ListPreferredOrientation.deactive;
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp, DeviceOrientation.portraitDown, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight
      ]);
    }

    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Mengatur penggunaan Safe Area (Notch) pada aplikasi.
  /// Jika Safe Area false, maka akan memperluas tampilan aplikasi sampai ke status bar
  Future<void> setIsSafeArea(bool data, {bool? notify}) async {
    if (data == ListSafeAreaMode.active.condition) {
      _isSafeArea = ListSafeAreaMode.active;
    } else {
      _isSafeArea = ListSafeAreaMode.deactive;
    }

    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Mengatur mode tablet diaktifkan atau tidak pada aplikasi
  /// Mode Tablet berfungsi jika pengguna menggunakan tablet, maka UI akan berubah dan menyesuaikan lebar layar tablet
  /// Tampilan tablet didefinisikan secara manual melalui penggunakan setWideLayout() pada setiap halaman
  Future<void> setIsTabletMode(bool data, {bool? notify}) async {
    if (data == ListTabletMode.active.condition) {
      _isTabletMode = ListTabletMode.active;
    } else {
      _isTabletMode = ListTabletMode.deactive;
    }

    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Mengatur lebar layar (dalam pixel) ketika berubah menjadi mode tablet (WideLayout)
  /// Semakin kecil, maka tampikan akan lebih mudah berubah menjadi mode tablet
  Future<void> setTabletModePixel(String data, {bool? notify}) async {
    try {
      _tabletModePixel = ListChangeToTabletMode.values.firstWhere((item) => data.contains(item.label), orElse: () => ListChangeToTabletMode.normal);
    } catch (e, s) {
      clog('Terjadi masalah saat setTabletModePixel: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Mengatur tema aplikasi
  Future<void> setThemeType(BuildContext? context, String data, {bool? notify}) async {
    try {
      if (data.contains(ListThemeApp.light.label)){
        _themeType = ListThemeApp.light;
        _brightnessTheme = Brightness.light;
        _brightnessDarkTheme = Brightness.light;
        _trueBlack = false;
        if (context != null) setSystemUIOverlayStyle(context, SystemUIOverlayStyle.LIGHT, type: SystemUIOverlayType.SHOWALL, setToGlobalSystemOverlay: true);
      } else if (data.contains(ListThemeApp.dark.label)){
        _themeType = ListThemeApp.dark;
        _brightnessTheme = Brightness.dark;
        _brightnessDarkTheme = Brightness.dark;
        _trueBlack = false;
        if (context != null) setSystemUIOverlayStyle(context, SystemUIOverlayStyle.DARK, type: SystemUIOverlayType.SHOWALL, setToGlobalSystemOverlay: true);
      } else if (data.contains(ListThemeApp.system.label)){
        _themeType = ListThemeApp.system;
        _brightnessTheme = Brightness.light;
        _brightnessDarkTheme = Brightness.dark;
        _trueBlack = false;
        if (context != null) setSystemUIOverlayStyle(context, SystemUIOverlayStyle.SURFACE, type: SystemUIOverlayType.SHOWALL, setToGlobalSystemOverlay: true);
      } else if (data.contains(ListThemeApp.black.label)){
        _themeType = ListThemeApp.black;
        _brightnessTheme = Brightness.light;
        _brightnessDarkTheme = Brightness.dark;
        _trueBlack = true;
        if (context != null) setSystemUIOverlayStyle(context, SystemUIOverlayStyle.SURFACE, type: SystemUIOverlayType.SHOWALL, setToGlobalSystemOverlay: true);
      } else{
        _themeType = ListThemeApp.system;
        _brightnessTheme = Brightness.light;
        _brightnessDarkTheme = Brightness.dark;
        _trueBlack = false;
        if (context != null) setSystemUIOverlayStyle(context, SystemUIOverlayStyle.SURFACE, type: SystemUIOverlayType.SHOWALL, setToGlobalSystemOverlay: true);
      }
    } catch (e, s) {
      clog('Terjadi masalah saat setThemeType: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    await updateModel();
    if (notify != null && notify) notifyListeners();
  }

  /// Memperbarui data pada Shared Preferences
  Future<void> updateModel() async {
    AppearancesSettingModel pref = AppearancesSettingModel(
      fontType: _fontType,
      fontSize: _fontSize,
      preferredUseMaterial3: _preferredUseMaterial3,
      preferredOrientation: _preferredOrientation,
      isSafeArea: _isSafeArea,
      isTabletMode: _isTabletMode,
      tabletModePixel: _tabletModePixel,
      themeType: _themeType
    );

    await SharedPrefAppearance.saveAppearances(pref);
  }

  /// Mengambil data pada Shared Preferences
  Future<void> getData() async {
    try{
      AppearancesSettingModel? pref = await SharedPrefAppearance.getAppearances();
      if (pref != null){
        await setFontType(pref.fontType);
        await setFontSize(pref.fontSize.label);
        await setPreferredUseMaterial3(pref.preferredUseMaterial3.condition);
        await setPreferredOrientation(pref.preferredOrientation.condition);
        await setIsSafeArea(pref.isSafeArea.condition);
        await setIsTabletMode(pref.isTabletMode.condition);
        await setTabletModePixel(pref.tabletModePixel.label);
        await setThemeType(null, pref.themeType.label);
      } else {
        await setFontType(Platform.isAndroid ? ListFontType.apple.label : Platform.isIOS ? ListFontType.apple.label : ListFontType.segoe.label);
        await setFontSize(ListFontSize.medium.label);
        await setPreferredUseMaterial3(ListPreferredUseMaterial3.active.condition);
        await setPreferredOrientation(ListPreferredOrientation.active.condition);
        await setIsSafeArea(ListSafeAreaMode.active.condition);
        await setIsTabletMode(ListTabletMode.deactive.condition);
        await setTabletModePixel(ListChangeToTabletMode.normal.label);
        await setThemeType(null, ListThemeApp.light.label); // Default: Tema Terang
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getData: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }

  /// Menunjukkan perubahan pada user ketika aplikasi user masih aktif dan belum di restart
  void setChanged({bool? notify}){
    _isChanged = true;
    if (notify != null && notify) notifyListeners();
  }

  static AppearanceSettingProvider read(BuildContext context) => context.read();
  static AppearanceSettingProvider watch(BuildContext context) => context.watch();
}

/// Fungsi untuk mengatur konfigurasi Appearance awal saat aplikasi dijalankan/direstart
Future<void> getInitialAppearancesData() async {
  AppearancesSettingModel? pref = await SharedPrefAppearance.getAppearances();
  if (pref != null){
    GlobalSettingAppearances.preferredOrientation = pref.preferredOrientation.condition;
  } else {
    GlobalSettingAppearances.preferredOrientation = false;
  }
}
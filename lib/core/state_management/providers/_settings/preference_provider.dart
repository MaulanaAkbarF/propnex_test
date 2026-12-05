import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/_setting_value/constant_preferences.dart';
import '../../../local_storages/shared_preferences/_settings/shared_preference.dart';
import '../../../models/_settings_models/model_preferences.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

class PreferenceSettingProvider extends ChangeNotifier{
  ListLanguage _language = ListLanguage.indonesia;
  ListTimeZone _timeZone = ListTimeZone.jakartaWib;
  ListDateFormat _dateFormat = ListDateFormat.dayMonthYear;
  ListTimeFormat _timeFormat = ListTimeFormat.hourMinute;
  ListUseAnimation _useAnimation = ListUseAnimation.active;
  ListUsePageTransition _pageTransition = ListUsePageTransition.active;
  ListUsePageAnimation _pageAnimation = ListUsePageAnimation.active;
  bool _isChanged = false;

  ListLanguage get language => _language;
  ListTimeZone get timeZone => _timeZone;
  ListDateFormat get dateFormat => _dateFormat;
  ListTimeFormat get timeFormat => _timeFormat;
  ListUseAnimation get useAnimation => _useAnimation;
  ListUsePageTransition get pageTransition => _pageTransition;
  ListUsePageAnimation get pageAnimation => _pageAnimation;
  bool get isChanged => _isChanged;

  /// Mengatur bahasa aplikasi
  Future<void> setLanguage(BuildContext? context, String data) async {
    try{
      _language = ListLanguage.values.firstWhere((lang) => data.contains(lang.label), orElse: () => ListLanguage.indonesia);
      if (context != null) context.setLocale(Locale(_language.countryId));
      clog('Bahasa dipilih: ${_language.label}');
    } catch (e, s) {
      clog('Terjadi masalah saat setLanguage: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    await updateModel();
    notifyListeners();
  }

  /// Mengatur zona waktu aplikasi
  Future<void> setTimeZone(String data, bool updateTimeZone) async {
    try{
      _timeZone = ListTimeZone.values.firstWhere((zone) => data.contains(zone.label), orElse: () => ListTimeZone.jakartaWib);
    } catch (e, s) {
      clog('Terjadi masalah saat setTimeZone: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    await updateModel();
    if (updateTimeZone) tz.setLocalLocation(tz.getLocation(_timeZone.label));
    notifyListeners();
  }

  /// Mengatur format tanggal aplikasi
  Future<void> setDateFormat(String data) async {
    try{
      _dateFormat = ListDateFormat.values.firstWhere((zone) => data.contains(zone.label), orElse: () => ListDateFormat.dayMonthYear);
    } catch (e, s) {
      clog('Terjadi masalah saat setDateFormat: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    await updateModel();
    notifyListeners();
  }

  /// Mengatur format waktu aplikasi
  Future<void> setTimeFormat(String data) async {
    try{
      _timeFormat = ListTimeFormat.values.firstWhere((zone) => data.contains(zone.label), orElse: () => ListTimeFormat.hourMinute);
    } catch (e, s) {
      clog('Terjadi masalah saat setTimeFormat: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }

    await updateModel();
    notifyListeners();
  }

  /// Mengatur penggunaan animasi pada aplikasi.
  /// Jika Use Animation false, maka semua animasi di aplikasi akan dinonaktifkan
  Future<void> setUseAnimation(bool data) async {
    if (data == ListUseAnimation.active.condition) {
      _useAnimation = ListUseAnimation.active;
    } else {
      _useAnimation = ListUseAnimation.deactive;
    }

    await updateModel();
    notifyListeners();
  }

  /// Mengatur penggunaan animasi transisi halaman.
  /// Jika Use Animation false, maka semua animasi di aplikasi akan dinonaktifkan
  Future<void> setPageTransition(bool data) async {
    if (data == ListUsePageTransition.active.condition) {
      _pageTransition = ListUsePageTransition.active;
    } else {
      _pageTransition = ListUsePageTransition.deactive;
    }

    await updateModel();
    notifyListeners();
  }

  /// Mengatur penggunaan animasi halaman.
  /// Jika Use Animation false, maka semua animasi di aplikasi akan dinonaktifkan
  Future<void> setPageAnimation(bool data) async {
    if (data == ListUsePageAnimation.active.condition) {
      _pageAnimation = ListUsePageAnimation.active;
    } else {
      _pageAnimation = ListUsePageAnimation.deactive;
    }

    await updateModel();
    notifyListeners();
  }

  /// Memperbarui data pada Shared Preferences
  Future<void> updateModel() async {
    PreferencesSettingModel pref = PreferencesSettingModel(
      language: _language,
      timeZone: _timeZone,
      dateFormat: _dateFormat,
      timeFormat: _timeFormat,
      useAnimation: _useAnimation,
      pageTransition: _pageTransition,
      pageAnimation: _pageAnimation,
    );

    await SharedPrefPreference.savePreferences(pref);
  }

  /// Mengambil data pada Shared Preferences
  Future<void> getData() async {
    try{
      PreferencesSettingModel? pref = await SharedPrefPreference.getPreferences();
      if (pref != null){
        await setLanguage(null, pref.language.label);
        await setTimeZone(pref.timeZone.label, false);
        await setDateFormat(pref.dateFormat.label);
        await setTimeFormat(pref.timeFormat.label);
        await setUseAnimation(pref.useAnimation.condition);
        await setPageTransition(pref.pageTransition.condition);
        await setPageAnimation(pref.pageAnimation.condition);
      } else {
        await setLanguage(null, ListLanguage.indonesia.label);
        await setTimeZone(ListTimeZone.jakartaWib.label, false);
        await setDateFormat(ListDateFormat.dayMonthYear.label);
        await setTimeFormat(ListTimeFormat.hourMinute.label);
        await setUseAnimation(ListUseAnimation.active.condition);
        await setPageTransition(ListUsePageTransition.active.condition);
        await setPageAnimation(ListUsePageAnimation.active.condition);
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getData: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }

  /// Menunjukkan perubahan pada user ketika aplikasi user masih aktif dan belum di restart
  void setChanged(){
    _isChanged = true;
    notifyListeners();
  }

  static PreferenceSettingProvider read(BuildContext context) => context.read();
  static PreferenceSettingProvider watch(BuildContext context) => context.watch();
}
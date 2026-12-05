import 'dart:convert';
import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constant_values/_setting_value/constant_preferences.dart';
import '../../constant_values/constant_string_map.dart';
import '../../state_management/providers/_settings/preference_provider.dart';
import 'logger_func.dart';

/// Fungsi untuk mengambil dan memuat seluruh aset translation dan menggabungkan potongan-potongan aset menjadi satu file JSON
/// Meskipun file aset dipisah, jangan gunakan penamaan id translation yang sama meskipun pada file translation yang berbeda!!!
/// Dikarenakan konsepnya menggabungkan semua file menjadi satu file JSON, penamaan id aset yang sama akan menyebabkan error
class MultiJsonAssetLoader extends AssetLoader {
  String getLocalePath(String basePath, String locale, String fileName) => '$basePath/$locale/$fileName';

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final localeName = locale.toStringWithSeparator(separator: '-');
    final mergedData = <String, dynamic>{};

    for (final fileName in filesPerLocale[localeName] ?? []) {
      final filePath = getLocalePath(path, localeName, fileName);
      clog('Loading JSON file: $filePath');
      try {
        final jsonString = await rootBundle.loadString(filePath);
        final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
        mergedData.addAll(jsonData);
      } catch (e) {
        log('Error loading $filePath: $e');
      }
    }

    return mergedData;
  }
}

/// Fungsi untuk mengambil bahasa yang dipilih/aktif saat ini
int getLanguageIndex(String value, {BuildContext? context}) {
  if (context != null) PreferenceSettingProvider.read(context).setLanguage(context, value);
  return ListLanguage.values.indexWhere((lang) => lang.label == value || lang.countryId == value || lang.countryFormat == value || lang.currency == value);
}
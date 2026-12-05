import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../state_management/providers/_settings/preference_provider.dart';
import '../../functions/add_logs_func.dart';
import '../../functions/date_and_time_func.dart';
import '../../functions/logger_func.dart';

extension StringManipulator on String {
  /// Mengembalikan angka integer pertama yang ditemukan di dalam string.
  /// Contoh:
  /// "Jumlah adalah 3" -> 3
  /// "Harga: Rp 1.500.000" -> 1500000 (jika ingin ambil semua digit)
  int? get firstInt {
    final match = RegExp(r'\d+').firstMatch(this);
    return match != null ? int.tryParse(match.group(0)!) : null;
  }

  /// Mengambil angka dengan tanda minus di depan (negatif)
  /// Contoh: "Suhu -5 derajat" -> -5
  int? get firstSignedInt {
    final match = RegExp(r'-?\d+').firstMatch(this);
    return match != null ? int.tryParse(match.group(0)!) : null;
  }

  /// Mengambil semua digit yang berurutan (berguna untuk angka ribuan tanpa pemisah)
  /// Contoh: "Harga Rp1.500.000" -> 1500000
  int? get allDigitsInt {
    final digitsOnly = replaceAll(RegExp(r'[^\d]'), '');
    return digitsOnly.isNotEmpty ? int.tryParse(digitsOnly) : null;
  }

  /// Mengembalikan `List<int>` berisi semua angka yang ditemukan
  List<int> get allInts {
    return RegExp(r'-?\d+')
        .allMatches(this)
        .map((m) => int.tryParse(m.group(0)!)!)
        .whereType<int>()
        .toList();
  }

  /// Menyamarkan data penting dengan mengubah 5 karakter setelahnya menjadi bintang
  String get obfuscatedData {
    return replaceRange(5, length, "****");
  }

  /// Mengubah huruf pertama menjadi kapital
  String get capitalizeFirstWord {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }

  /// Mengubah format ke Snake Case
  String get toSnakeCase {
    return replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (Match m) => '${m[1]}_${m[2]}').replaceAll(' ', '_').toLowerCase();
  }

  /// Mengubah format ke Upper Snake Case
  String get toUpperSnakeCase {
    return toSnakeCase.toUpperCase();
  }

  /// Mengubah format ke Kebab Case
  String get toKebabCase {
    return replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (Match m) => '${m[1]}-${m[2]}').replaceAll(' ', '-').toLowerCase();
  }

  /// Mengubah format ke Camel Case
  String get toCamelCase {
    List<String> words = split(RegExp(r'[^a-zA-Z0-9]'));
    if (words.isEmpty) return this;
    String camelCase = words.first.toLowerCase();
    for (int i = 1; i < words.length; i++) {
      camelCase += words[i][0].toUpperCase() + words[i].substring(1).toLowerCase();
    }
    return camelCase;
  }

  /// Mengubah format ke Pascal Case
  String get toPascalCase {
    List<String> words = split(RegExp(r'[^a-zA-Z0-9]'));
    if (words.isEmpty) return this;
    return words.map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase()).join('');
  }

  /// Mengubah string menjadi url gambar yang dapat di download dari API
  // String get withStorageEndpointAsPrefix {
  //   if(startsWith("http")) return this;
  //   return "${ApiService.getEndpoint()}/storage/$this";
  // }

  String get onlyNumbers => replaceAll(RegExp(r'[^0-9]'), '');

  /// Mengubah String json satu baris menjadi sebuah String dengan tampilan format JSON
  String get toJsonStyle {
    try {
      return JsonEncoder.withIndent("   ").convert(this);
    } catch (e, s) {
      clog('Gagal memparse ke format JSON!. \n$e\n$s');
      return this;
    }
  }

  /// Mengubah String json satu baris menjadi sebuah String dengan tampilan format JSON
  String get convertToJsonStyle {
    try {
      if (!startsWith("{")) return this;
      return JsonEncoder.withIndent("   ").convert(jsonDecode(this));
    } catch (e, s) {
      clog('Gagal memparse ke format JSON!. \n$e\n$s');
      return this;
    }
  }

  /// Mengubah payload String satu baris menjadi sebuah String dengan tampilan format JSON
  String get convertPayloadToJsonStyle {
    try {
      return JsonEncoder.withIndent("   ").convert(jsonDecode(fixJson(this)));
    } catch (e, s) {
      clog('Gagal memparse ke format JSON!. \n$e\n$s');
      return "INVALID_JSON. $this";
    }
  }

  /// Memperbaiki format String satu baris yang tidak sesuai bentuk JSON
  String fixJson(String input) {
    String formattedInput = input;
    formattedInput = formattedInput.replaceAllMapped(RegExp(r'([a-zA-Z_]\w*):'), (m) => '"${m[1]}":');
    formattedInput = formattedInput.replaceAllMapped(RegExp(r':\s*([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})(?=\s*[,}])'), (m) => ': "${m[1]}"');
    formattedInput = formattedInput.replaceAllMapped(RegExp(r':\s*([\d]{4}-[\d]{2}-[\d]{2}\s[\d]{2}:[\d]{2}:[\d]{2}[+\-][\d]{2}:[\d]{2})(?=\s*[,}])'), (m) => ': "${m[1]}"');
    formattedInput = formattedInput.replaceAllMapped(RegExp(r':\s*([\d]{4}-[\d]{2}-[\d]{2}\s[\d]{2}:[\d]{2}:[\d]{2})(?=\s*[,}])'), (m) => ': "${m[1]}"');
    formattedInput = formattedInput.replaceAllMapped(RegExp(r':\s*([a-zA-Z_][\w-]*)(?=\s*[,}])'), (m) => ': "${m[1]}"',);
    formattedInput = formattedInput.replaceAll(': }', ': null }');
    return formattedInput;
  }

  DateTime get formattedDateTime {
    final trimmed = trim();

    try {
      return DateTime.parse(trimmed);
    } catch (e, s) {
      clog('Gagal memparse ke format ISO 8601 standar! Mencoba parse ke format lain.\n$e\n$s');
    }

    final formats = [
      'yyyy-MM-dd HH:mm:ss.SSS',
      'yyyy-MM-dd HH:mm:ss',
      'yyyy-MM-dd HH:mm',
      'yyyy-MM-dd',
    ];

    for (final format in formats) {
      try {
        return DateFormat(format).parseStrict(trimmed);
      } catch (e, s) {
        clog('Gagal memparse ke format lain! Mencoba perse lebih lanjut.\n$e\n$s');
      }
    }

    final isoRegex = RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}');
    if (isoRegex.hasMatch(trimmed)) {
      try {
        final cleaned = trimmed.replaceFirst(RegExp(r'(\.\d{3})\d*'), r'$1');
        return DateTime.parse(cleaned);
      } catch (e, s) {
        clog('Gagal memparse ke semua format!.\n$e\n$s');
      }
    }

    return DateTime.now();
  }

  String get parseIso8601 => DateTime.parse(replaceAll(' ', 'T')).toString();
  String get parseIso8601Z => DateTime.parse(replaceAll('Z', '')).toString();

  String get parseToIso8601Z {
    try {
      final isoString = formattedDateTime.toUtc().toIso8601String();
      return isoString.endsWith('Z') ? isoString : '${isoString}Z';
    } catch (e, s) {
      clog('Tidak dapat memparse tanggal ke format ISO 8601! Tanggal: $this.\n$e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return this;
    }
  }

  String get removesAllQuotes {
    return replaceAll('"', '');
  }

  String get removeDotsPrice {
    return trim().replaceAll('.', '');
  }

  String get removeBoldTagHtml {
    return trim().replaceAll("<b>", "").replaceAll("</b>", "");
  }

  String get removeAllHtmlElement {
    return replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
  }

  String? get genderFormatted {
    clog('Gender Extension Selected: $this');
    if (this == 'Laki-laki') return 'Male';
    if (this == 'Perempuan') return 'Female';
    return null;
  }

  String limitToComma(int commaCount) {
    if (commaCount <= 0 || isEmpty) return this;

    int count = 0;
    int position = 0;
    for (int i = 0; i < length; i++) {
      if (this[i] == ',') {
        count++;
        if (count == commaCount) {
          position = i;
          break;
        }
      }
    }

    if (count < commaCount) return this;
    return substring(0, position);
  }

  String get limitToFirstComma => limitToComma(1);
  String get limitToSecondComma => limitToComma(2);
  String get limitToThirdComma => limitToComma(3);
  String get limitToFourthComma => limitToComma(4);
  String get limitToFifthComma => limitToComma(5);

  /// Mengubah string ke format tanggal yang enak dibaca
  String formattedDate({BuildContext? context, bool? shortDate, String? priorityFormat, String? returnFormat}) {
    if (trim() == '' || trim() == 'null') return DateTime.now().toString();
    DateTime? dateTime;
    final List<DateFormat> inputFormats = [];
    if (priorityFormat != null) inputFormats.add(DateFormat(priorityFormat));
    inputFormats.addAll([
      DateFormat('yyyy-MM-dd HH:mm:ss.SSSSSS', 'id_ID'),
      DateFormat('yyyy-MM-dd HH:mm:ss.SSSSSS', 'en_US'),
      DateFormat('yyyy-MM-dd HH:mm:ss.SSS', 'id_ID'),
      DateFormat('yyyy-MM-dd HH:mm:ss.SSS', 'en_US'),
      DateFormat('d MMMM y HH:mm:ss', 'id_ID'),
      DateFormat('d MMMM y HH:mm:ss', 'en_US'),
      DateFormat('d MMMM y', 'id_ID'),
      DateFormat('d MMMM y', 'en_US'),
      DateFormat('yyyy-MM-dd HH:mm:ss.SSSSSS'),
      DateFormat('yyyy-MM-dd HH:mm:ss'),
      DateFormat('yyyy-MM-dd'),
      DateFormat('dd/MM/yy HH:mm:ss'),
      DateFormat('dd/MM/yy')
    ]);

    for (DateFormat format in inputFormats) {
      try {
        dateTime = format.parse(normalizeDate(this));
        clog('EXT. Berhasil memparse dengan format "${format.pattern}"');
        break;
      } catch (e, s) {
        clog('EXT. Tidak dapat memparse dengan format "${format.pattern}" pada tanggal: $this.\n$e\n$s');
        // addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
        continue;
      }
    }

    if (dateTime == null) return this;
    if (shortDate != null && shortDate) {
      return DateFormat(returnFormat ?? 'dd/MM/yyyy').format(dateTime);
    } else {
      if (context != null){
        return DateFormat(returnFormat ?? PreferenceSettingProvider.read(context).dateFormat.pattern, PreferenceSettingProvider.read(context).language.countryFormat).format(dateTime);
      } else {
        return DateFormat(returnFormat ?? "d MMMM yyyy", "id_ID").format(dateTime);
      }
    }
  }

  /// Mengubah string ke format waktu yang enak dibaca
  String get formattedTime {
    try{
      if (trim() == '' || trim() == 'null') return DateTime.now().toString();
      DateTime dateTime = DateTime.parse(this);
      final DateFormat formatter = DateFormat('HH:mm');
      return formatter.format(dateTime);
    } catch (e, s){
      clog('Tidak dapat memparse format waktu: $this.\n$e\n$s');
      addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
      return this;
    }
  }

  int get responsesToInt{
    try {
      if (toLowerCase() == 'true') return 0;
      if (toLowerCase() == 'false') return -1;
      return int.tryParse(this) ?? 0;
    } catch (e, s) {
      clog('Terjadi masalah saat responseToInt: $e\n$s');
      return 0;
    }
  }

  String get toMainAddress {
    try {
      final plusCodeWithSuffixRegex = RegExp(r'[A-Z0-9]{4,8}\+[A-Z0-9]{2,3}[^,]*');
      String clean = replaceAll(plusCodeWithSuffixRegex, '').trim();
      if (clean.startsWith(',')) {
        clean = clean.replaceFirst(',', '').trim();
      }
      List<String> parts = clean.split(',').map((e) => e.trim()).toList();
      if (parts.length > 2) {
        return parts.sublist(0, parts.length - 2).join(', ');
      } else if (parts.length > 1) {
        return parts.sublist(0, parts.length - 1).join(', ');
      } else {
        return parts.join(', ');
      }
    } catch (e, s){
      clog("Terjadi masalah saat toMainAddress: $e\n$s");
      addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
      return this;
    }
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../state_management/providers/_settings/preference_provider.dart';
import '../../state_management/providers/_utilities/ntp_provider.dart';
import '../extensions/primitive_data/string_ext.dart';
import 'add_logs_func.dart';
import 'logger_func.dart';

/// Mengubah string ke format tanggal yang enak dibaca
String formattedDate(BuildContext? context, String data, {bool? shortDate, bool? getDuration, String? priorityFormat, String? returnFormat}) {
  if (data.trim() == '' || data.trim() == 'null') return DateTime.now().toString();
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
    DateFormat('yyyy-MM-dd HH:mm:ss.SSS'),
    DateFormat('yyyy-MM-dd HH:mm:ss'),
    DateFormat('yyyy-MM-dd'),
    DateFormat('dd/MM/yy HH:mm:ss'),
    DateFormat('dd/MM/yy')
  ]);

  for (DateFormat format in inputFormats) {
    try {
      dateTime = format.parse(normalizeDate(data));
      clog('Berhasil memparse dengan format "${format.pattern}"');
      break;
    } catch (e, s){
      clog('Tidak dapat memparse dengan format "${format.pattern}" pada tanggal: $data.\n$e\n$s');
      // addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
      continue;
    }
  }

  if (dateTime == null) return data;
  if (shortDate != null && shortDate) {
    return DateFormat(returnFormat ?? 'dd/MM').format(dateTime);
  } else {
    if (context != null && context.mounted){
      return DateFormat(returnFormat ?? 'd MMMM y', PreferenceSettingProvider.read(context).language.countryFormat).format(dateTime);
    } else {
      return DateFormat(returnFormat ?? 'd MMMM y').format(dateTime);
    }
  }
}

/// Mengubah string ke format waktu yang enak dibaca
String formattedTime(String data, {BuildContext? context, bool useAmPm = false}) {
  try {
    if (data.trim() == '' || data.trim() == 'null') return DateTime.now().toString();
    if (context != null) NtpProvider.read(context).getIndonesiaTime(context, data, returnFormat: useAmPm ? 'hh:mm a' : 'HH:mm');
    return DateFormat(useAmPm ? 'hh:mm a' : 'HH:mm').format(DateTime.parse(data));
  } catch (e, s) {
    clog('Tidak dapat memparse format waktu: $data.\n$e\n$s');
    addLogApp(level: ListLogAppLevel.moderate.level, title: e.toString(), logs: s.toString());
    return data;
  }
}

String formatWithOffset(DateTime dt) {
  final local = dt.toLocal();
  final offset = local.timeZoneOffset;
  return "${local.toString()}${offset.isNegative ? '-' : '+'}${offset.inHours.abs().toString().padLeft(2, '0')}:${(offset.inMinutes.abs() % 60).toString().padLeft(2, '0')}";
}

/// Menghitung perbedaan hari atau jam dari tanggal sekarang
(int, int) countDateOrHoursFromNow(String data, {DateTime? date, bool? inHours}) {
  try {
    DateTime now = DateTime.now();
    DateTime dateTime = now;

    if (date != null) {
      dateTime = date;
    } else if (data.isNotEmpty) {
      dateTime = DateTime.parse(data);
    } else {
      return (0, 0);
    }

    Duration difference = dateTime.difference(now);

    int mainResult = (inHours == true) ? difference.inHours : difference.inDays;
    int totalRemainingSeconds = difference.inSeconds;

    clog("Selisih: $mainResult ${(inHours == true) ? "jam" : "hari"}, $totalRemainingSeconds detik");
    return (mainResult, totalRemainingSeconds);
  } catch (e, s) {
    clog('Tidak dapat menghitung counter tanggal: $data.\n$e\n$s');
    addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return (0, 0);
  }
}

(String, String) formattedToCountdownTime(int seconds, {BuildContext? context}) {
  final positiveSeconds = seconds.abs();

  final days = positiveSeconds ~/ 86400;
  final hours = (positiveSeconds % 86400) ~/ 3600;
  final minutes = (positiveSeconds % 3600) ~/ 60;
  final remainingSeconds = positiveSeconds % 60;

  String readableText = '';
  if (context != null) {
    List<String> parts = [];
    if (days > 0) parts.add('$days hari');
    if (hours > 0) parts.add('$hours jam');
    if (minutes > 0) parts.add('$minutes menit');
    if (remainingSeconds > 0 || parts.isEmpty) parts.add('$remainingSeconds detik');

    readableText = parts.join(', ');
  }

  String digitalClock;
  if (days > 0) {
    /// Format: hari:jam:menit:detik
    digitalClock = '$days:${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  } else if (hours > 0) {
    /// Format: jam:menit:detik
    digitalClock = '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  } else {
    /// Format: menit:detik
    digitalClock = '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  return (digitalClock, readableText);
}

/// Menghitung perbedaan hari dari tanggal sekarang
bool isDateStillValid(String data, {DateTime? date}) {
  try{
    if (date != null) return date.isAfter(DateTime.now());
    final result = DateTime.parse(data).isAfter(DateTime.now());
    clog("isDateStillValid. Tanggal: $data, Waktu saat ini: ${DateTime.now().toString()} Hasil: ${result ? "valid" : "tidak valid"}");
    return result;
  } catch (e, s){
    clog('Tidak dapat memastikan tanggal $data valid: .\n$e\n$s');
    addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}

Future<bool> compareDateTimeNtp(BuildContext context, String? responseTimeString) async {
  try{
    if (responseTimeString != null){
      final DateTime now = await NtpProvider.read(context).getNtpTime();
      final resp = now.isAfter(responseTimeString.parseToIso8601Z.formattedDateTime);
      clog("responseTimeString: $responseTimeString, now: $now, result: $resp");
      return resp;
    }
    return false;
  } catch (e, s){
    clog('Terjadi kesalahan saat compareDateTimeNtp! .\n$e\n$s');
    addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}

String normalizeDate(String data) => data.replaceAllMapped(RegExp(r'(\d{2}:\d{2}:\d{2})\.(\d+)'), (m) => '${m[1]}.${m[2]!.substring(0, m[2]!.length.clamp(0, 3))}');

bool addSeparatorDate(DateTime? previousMessageDate, DateTime currentMessageDate) {
  if (previousMessageDate == null) return true;
  final prev = DateTime(previousMessageDate.year, previousMessageDate.month, previousMessageDate.day);
  final curr = DateTime(currentMessageDate.year, currentMessageDate.month, currentMessageDate.day);
  return prev != curr;
}

bool addChatSeparatorDate({DateTime? lastMessageTime, int? differenceInMinutes, bool? firstChat, bool? isNotMe}) {
  if (firstChat == true) return true;
  if (lastMessageTime == null) return true;
  if (isNotMe != null && isNotMe && DateTime.now().difference(lastMessageTime).inMinutes >= 1) return true;
  return DateTime.now().difference(lastMessageTime).inMinutes >= 1;
}

String getFutureDateFormatted([int daysToAdd = 14]) => DateFormat('d MMMM y', 'id').format(DateTime.now().add(Duration(days: daysToAdd)));
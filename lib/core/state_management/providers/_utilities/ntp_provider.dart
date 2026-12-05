import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ntp/ntp.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../../ui/_components/custom_text/custom_text.dart';
import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/_setting_value/constant_preferences.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/date_and_time_func.dart';
import '../../../utilities/functions/logger_func.dart';
import '../_settings/preference_provider.dart';

class NtpProvider extends ChangeNotifier {
  String _timeFormat = '';
  String _timeZone = '';
  String _time = '';
  Timer? _timer;
  int _offset = 0;
  Timer? _syncTimer;

  String get time => _time;
  int get offset => _offset;

  /// Inisiasi waktu untuk sementara
  NtpProvider(BuildContext context) {
    _time = DateFormat('HH:mm').format(DateTime.now());
  }

  /// Mengisiasi context dan timezone
  Future<void> initialize(BuildContext? context) async {
    try {
      tz.initializeTimeZones();
      if (context != null){
        tz.setLocalLocation(tz.getLocation(PreferenceSettingProvider.read(context).timeZone.text(context)));
      } else {
        tz.setLocalLocation(tz.getLocation(_getTimeZoneName(context)));
      }
      clog("MENGGUNAKAN TIMEZONE: ${getLocalTimezone()}");
      if (context != null) setTimePattern(context);
      await _syncTime().timeout(Duration(seconds: 7));
    } catch (e, s){
      clog('Terjadi masalah saat NtpProvider initialize.\n$e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    }
  }

  String _getTimeZoneName(BuildContext? context) {
    if (context != null && context.mounted){
      final offset = DateTime.now().timeZoneOffset.inHours;
      final matchingZone = ListTimeZone.values.firstWhere((zone) => zone.offset == offset, orElse: () => ListTimeZone.londonGmt);
      return matchingZone.text(context);
    }
    return ListTimeZone.jakartaWib.label;
  }

  void setTimePattern(BuildContext context){
    _timeFormat = PreferenceSettingProvider.read(context).timeFormat.pattern;
    _timeZone = PreferenceSettingProvider.read(context).timeZone.text(context);
  }

  Future<DateTime> getNtpTime() async {
    try {
      return await NTP.now();
    } catch (e, s){
      clog('Terjadi masalah saat NtpProvider getNtpTime.\n$e\n$s');
      return DateTime.now();
    }
  }

  String getLocalTimezone() => tz.local.name;

  String getIndonesiaTimeZoneName({String? date}) {
    try {
      final offsetHours = tz.TZDateTime.from(DateTime.now(), tz.getLocation(_timeZone)).timeZoneOffset.inHours;
      switch (offsetHours) {
        case 7:
          return date != null && date != '' ? '${formattedDate(null, date, returnFormat: "HH:mm")} WIB' : 'WIB';
        case 8:
          return date != null && date != '' ? '${formattedDate(null, date, returnFormat: "HH:mm")} WITA' : 'WITA';
        case 9:
          return date != null && date != '' ? '${formattedDate(null, date, returnFormat: "HH:mm")} WIT' : 'WIT';
        default:
          final sign = offsetHours >= 0 ? '+' : '-';
          final absoluteHours = offsetHours.abs().toString().padLeft(2, '0');
          return 'GMT$sign$absoluteHours:00';
      }
    } catch (e, s) {
      clog('Terjadi masalah saat NtpProvider getIndonesiaTimeZoneName.\n$e\n$s');
      addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return date ?? DateTime.now().toString();
    }
  }

  String getIndonesiaTime(BuildContext context, String date, {String? returnFormat}) {
    try {
      DateTime dateTime;
      try {
        dateTime = DateTime.parse(date);
      } catch (e) {
        clog('Gagal parse dateTimeString: $date, menggunakan DateTime.now()');
        dateTime = DateTime.now();
      }

      setTimePattern(context);
      return DateFormat(returnFormat ?? 'HH:mm').format(tz.TZDateTime.from(dateTime.toUtc(), tz.getLocation(_timeZone)));
    } catch (e, s) {
      clog('Terjadi masalah saat formatIndonesiaTime.\n$e\n$s');
      addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return date;
    }
  }

  Future<void> _syncTime() async {
    try {
      clog("Sync NTP Time");
      final ntpTime = await NTP.now();
      final localTime = DateTime.now();
      _offset = ntpTime.millisecondsSinceEpoch - localTime.millisecondsSinceEpoch;
      _updateTime();
    } catch (e, s) {
      clog('Terjadi masalah saat NtpProvider _syncTime.\n$e\n$s');
      _offset = 0;
      _updateTime();
    }
  }

  /// Inisiasi timer untuk mmperbarui waktu dengan menjalankan fungsi _updateTime tiap 1  detik
  /// Panggil fungsi ini untuk mengaktifkan waktu realtime
  Future<void> startTimer() async {
    stopTimer();
    await _syncTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    _syncTimer = Timer.periodic(const Duration(seconds: 6), (_) => _syncTime());
  }

  /// Fungsi _updateTime untuk memperbarui objek _time dengan waktu terbaru
  Future<void> _updateTime() async {
    final adjustedTime = DateTime.now().add(Duration(milliseconds: _offset));
    _time = DateFormat(_timeFormat).format(tz.TZDateTime.from(adjustedTime, tz.getLocation(_timeZone)));
    notifyListeners();
  }

  /// Fungsi untuk memulai timer
  void stopTimer(){
    _timer?.cancel();
    _syncTimer?.cancel();
    clog("NTP timer stopped!");
  }

  /// Fungsi untuk berhentikan timer
  @override
  void dispose() {
    stopTimer();
    super.dispose();
  }

  /// Fungsi untuk menambahkan realtime waktu pada Widget Tree
  /// Contoh implementasi kode pada Widget Tree: NtpProvider.realtimeWidget(context)
  /// Contoh singkat:
  /// Column(
  ///   children: [
  ///     NtpProvider.realtimeWidget(context)
  ///   ]
  /// )
  static Widget realtimeWidget(BuildContext context, {NtpProvider? providers, String? text, TextAlign? align, TextStyle? style}) {
    return Consumer<NtpProvider>(
      builder: (context, provider, child) {
        if (providers != null && text != null) return CText(text: text, align: align, style: style);
        return CText(text: provider._time, maxLines: 2, align: align, style: style);
      },
    );
  }

  /// Fungsi untuk menambahkan realtime waktu pada sebuah String
  /// Contoh implementasi kode: NtpProvider.realtimeString(context)
  /// Contoh singkat: Text("Waktu Saat Ini: ${NtpProvider.realtimeString(context)}")
  static Future<String> realtimeString(BuildContext context) async {
    return DateFormat(PreferenceSettingProvider.read(context).timeFormat.pattern).format(
      DateTime.now().add(Duration(milliseconds: NtpProvider.read(context).offset)));
  }

  /// Fungsi untuk menambahkan realtime waktu pada sebuah Datetime
  /// Contoh implementasi kode: NtpProvider.realtimeDatetime(context)
  /// Contoh singkat: Text("Waktu Saat Ini: ${NtpProvider.realtimeDatetime(context).toString()}")
  static Future<DateTime> realtimeDatetime(BuildContext context) async {
    return DateTime.now().add(Duration(milliseconds: NtpProvider.read(context).offset));
  }

  static NtpProvider read(BuildContext context) => context.read();
  static NtpProvider watch(BuildContext context) => context.watch();
}
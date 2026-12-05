import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum ListLanguage {
  indonesia("Indonesia", "id", "id_ID", "Rp", "🇮🇩"),
  englishUS("English (US)", "en", "en_US", "USD", "🇺🇸");
  // japan("Japan", "ja", "jp_JP", "¥", "🇯🇵");

  final String label;
  final String countryId;
  final String countryFormat;
  final String currency;
  final String flagEmoji;
  const ListLanguage(this.label, this.countryId, this.countryFormat, this.currency, this.flagEmoji);

  String text(BuildContext context) => context.tr('setting_pages.language_$name');
}

enum ListTimeZone {
  // Indonesia & Asia Tenggara
  jakartaWib(7, "Asia/Jakarta"),
  makassarWita(8, "Asia/Makassar"),
  jayapuraWit(9, "Asia/Jayapura"),

  // Asia / Timur Tengah
  riyadh(3, "Asia/Riyadh"),
  moscow(3, "Europe/Moscow"),
  karachi(5, "Asia/Karachi"),
  dubai(4, "Asia/Dubai"),
  dhaka(6, "Asia/Dhaka"),


  // Australia / Pasifik
  sydney(10, "Australia/Sydney"), // Perhatikan: DST akan membuatnya +11
  auckland(12, "Pacific/Auckland"), // Perhatikan: DST akan membuatnya +13
  guadalcanal(11, "Pacific/Guadalcanal"),
  tarawa(-12, "Pacific/Tarawa"),

  // Eropa & Afrika
  londonGmt(0, "Europe/London"), // UTC/GMT
  parisCet(1, "Europe/Paris"), // CET
  athensEet(2, "Europe/Athens"), // EET
  azores(-1, "Atlantic/Azores"),
  southGeorgia(-2, "Atlantic/South_Georgia"),

  // Amerika Utara & Selatan
  saoPaulo(-3, "America/Sao_Paulo"),
  caracas(-4, "America/Caracas"),
  newYorkEst(-5, "America/New_York"),
  chicagoCst(-6, "America/Chicago"),
  denverMst(-7, "America/Denver"),
  losAngelesPst(-8, "America/Los_Angeles"),
  anchorage(-9, "America/Anchorage"),
  honolulu(-10, "Pacific/Honolulu"),
  midway(-11, "Pacific/Midway");

  final int offset;
  final String label;

  const ListTimeZone(this.offset, this.label);

  /// Mengembalikan label zona waktu sebagai identifier teknis (nama timezone tidak diterjemahkan)
  String text(BuildContext context) => label;
}

enum ListDateFormat {
  dayMonthYear("31 Desember 2000", "d MMMM yyyy"),
  monthDayYear("Desember 31, 2000", "MMMM d, yyyy"),
  dayMonthYearHyphen("31-12-2000", "dd-MM-yyyy"),
  dayMonthYearSlash("31/12/2000", "dd/MM/yyyy"),
  monthDayYearHyphen("12-31-2000", "MM-dd-yyyy"),
  monthDayYearSlash("12/31/2000", "MM/dd/yyyy"),
  yearDayMonthHyphen("2000-31-12", "yyyy-dd-MM"),
  yearDayMonthSlash("2000/31/12", "yyyy/dd/MM"),
  yearMonthDayHyphen("2000-12-31", "yyyy-MM-dd"),
  yearMonthDaySlash("2000/12/31", "yyyy/MM/dd");

  final String label;
  final String pattern;
  const ListDateFormat(this.label, this.pattern);

  /// Mengembalikan label contoh format tanggal (nilai teknis, tidak diterjemahkan)
  String text(BuildContext context) => label;
}

enum ListTimeFormat {
  hourMinute("23:59", "HH:mm"),
  hourMinuteSecond("23:59:59", "HH:mm:ss"),
  hourMinuteMeridiem("11:59 PM", "hh:mm a"),
  hourMinuteSecondMeridiem("11:59:59 PM", "hh:mm:ss a");

  final String label;
  final String pattern;
  const ListTimeFormat(this.label, this.pattern);

  /// Mengembalikan label contoh format waktu (nilai teknis, tidak diterjemahkan)
  String text(BuildContext context) => label;
}

enum ListUseAnimation {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListUseAnimation(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListUsePageTransition {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListUsePageTransition(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListUsePageAnimation {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListUsePageAnimation(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}
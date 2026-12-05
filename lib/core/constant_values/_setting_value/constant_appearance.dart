import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum ListFontType {
  segoe("Segoe UI"),
  apple("AppleSans"),
  google("GoogleSans"),
  arial("Arial Narrow"),
  urbanist("Urbanist"),
  nunito("Nunito");

  final String label;
  const ListFontType(this.label);

  /// Mengembalikan nama font sebagai label UI (nama font tidak perlu diterjemahkan)
  String text(BuildContext context) => label;
}

enum ListFontSize {
  verySmall("Sangat Kecil", 10.0),
  small("Kecil", 11.5),
  medium("Sedang", 13.0),
  large("Besar", 15.0),
  veryLarge("Raksasa", 18.0);

  final String label;
  final double value;
  const ListFontSize(this.label, this.value);

  String text(BuildContext context) => context.tr('setting_pages.font_size_$name');
}

enum ListPreferredUseMaterial3 {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListPreferredUseMaterial3(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListPreferredOrientation {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListPreferredOrientation(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListSafeAreaMode {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListSafeAreaMode(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListTabletMode {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListTabletMode(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListChangeToTabletMode {
  narrow("500 Pixel", 500),
  normal("600 Pixel", 600),
  wide("800 Pixel", 800),
  veryWide("1000 Pixel", 1000);

  final String label;
  final int value;
  const ListChangeToTabletMode(this.label, this.value);

  String text(BuildContext context) => context.tr('setting_pages.tablet_pixel_$name');
}

enum ListThemeApp {
  light("Tema Terang", "Perpaduan Putih dan Purple Door memberikan kesan vibrant dan modern.", Brightness.light, 0),
  dark("Tema Gelap", "Kalem dan elegan untuk kamu yang suka ketenangan namun tetap premium.", Brightness.dark, 1),
  system("Tema Sistem", "Berganti terang dan gelap secara dinamis yang menakjubkan!", Brightness.light, 2),
  black("Tema Hitam", "Hitam pekat super elegan untuk super app.", Brightness.light, 3);

  final String label;
  final String descLabel;
  final Brightness brightness;
  final int value;
  const ListThemeApp(this.label, this.descLabel, this.brightness, this.value);

  String text(BuildContext context) => context.tr('setting_pages.theme_$name');
  String desc(BuildContext context) => context.tr('setting_pages.theme_desc_$name');
}
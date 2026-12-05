import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum ListToggleNotification {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListToggleNotification(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListToggleNotificationSound {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListToggleNotificationSound(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListToggleNotificationVibration {
  active("Aktif", true),
  deactive("Non-Aktif", false);

  final String label;
  final bool condition;
  const ListToggleNotificationVibration(this.label, this.condition);

  String text(BuildContext context) => condition ? context.tr('setting_pages.toggle_active') : context.tr('setting_pages.toggle_deactive');
}

enum ListNotificationSoundType {
  system("Default"),
  custom("Suara Aplikasi");

  final String label;
  const ListNotificationSoundType(this.label);

  String text(BuildContext context) => context.tr('setting_pages.notification_sound_type_$name');
}
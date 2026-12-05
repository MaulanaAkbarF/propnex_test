import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum ListLoginSecurity {
  nothing("Tanpa lapisan keamanan", 0),
  biometric("Dengan lapisan keamanan", 1);

  final String label;
  final int condition;
  const ListLoginSecurity(this.label, this.condition);

  String text(BuildContext context) => name == 'nothing' ? context.tr('setting_pages.security_no_layer') : context.tr('setting_pages.security_with_layer');
}
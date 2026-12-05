import 'package:boilerplate_2026/core/utilities/theme_configs/themecolors.dart';
import 'package:flutter/material.dart';

import '../../../core/constant_values/_setting_value/constant_appearance.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';

class TextStyles {
  static TextStyle getStyle(BuildContext context, double multiplier, {ListFontType? fontType}) {
    return TextStyle(
      color: ThemeColors.surface(context),
      fontFamily: fontType?.text(context) ?? AppearanceSettingProvider.read(context).fontType,
      fontSize: AppearanceSettingProvider.read(context).fontSizeString.value * multiplier,
      fontWeight: FontWeight.normal,
      overflow: TextOverflow.ellipsis,
    );
  }

  static TextStyle nano(BuildContext context) => getStyle(context, 0.3);
  static TextStyle micro(BuildContext context) => getStyle(context, 0.45);
  static TextStyle verySmall(BuildContext context) => getStyle(context, 0.6);
  static TextStyle small(BuildContext context) => getStyle(context, 0.75);
  static TextStyle semiMedium(BuildContext context) => getStyle(context, 0.9);
  static TextStyle medium(BuildContext context) => getStyle(context, 1);
  static TextStyle semiLarge(BuildContext context) => getStyle(context, 1.1);
  static TextStyle large(BuildContext context) => getStyle(context, 1.2);
  static TextStyle semiGiant(BuildContext context) => getStyle(context, 1.4);
  static TextStyle giant(BuildContext context) => getStyle(context, 1.6);
  static TextStyle semiMega(BuildContext context) => getStyle(context, 1.8);
  static TextStyle mega(BuildContext context) => getStyle(context, 2.2);
  static TextStyle semiGiga(BuildContext context) => getStyle(context, 2.4);
  static TextStyle giga(BuildContext context) => getStyle(context, 3);
  static TextStyle colossal(BuildContext context) => getStyle(context, 4);
}
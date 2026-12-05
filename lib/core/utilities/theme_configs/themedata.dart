import 'package:boilerplate_2026/core/utilities/theme_configs/textstyles.dart';
import 'package:boilerplate_2026/core/utilities/theme_configs/themecolors.dart';
import 'package:flutter/material.dart';

import '../../../core/constant_values/constant_int_and_double.dart';
import '../../../core/state_management/providers/_settings/appearance_provider.dart';

ThemeData theme(BuildContext context) => Theme.of(context);
TextTheme textTheme(BuildContext context) => Theme.of(context).textTheme;
ColorScheme colorScheme(BuildContext context) => Theme.of(context).colorScheme;

ThemeData globalThemeData(BuildContext context, AppearanceSettingProvider provider, {bool isDark = false}){
  final brightness = isDark ? Brightness.dark : Brightness.light;
  Color divideColor = brightness == Brightness.light ? ThemeColors.greyHighContrast(context) : ThemeColors.greyLowContrast(context);
  final baseTextTheme = isDark ? Typography.material2021().white : Typography.material2021().black;

  return ThemeData(
    useMaterial3: provider.preferredUseMaterial3.condition,
    brightness: brightness,
    colorScheme: isDark && provider.trueBlack
        ? const ColorScheme.dark().copyWith(surface: Colors.black)
        : ColorScheme.fromSeed(seedColor: ThemeColors.primary(context), brightness: brightness),
    scaffoldBackgroundColor: isDark && provider.trueBlack ? Colors.black : null,
    dividerColor: divideColor,
    textTheme: baseTextTheme,
    appBarTheme: AppBarTheme(
      foregroundColor: ThemeColors.surface(context),
      centerTitle: true,
      titleTextStyle: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold),
      elevation: 0,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.transparent,
      selectedItemColor: ThemeColors.onSurface(context),
      unselectedItemColor: ThemeColors.greyLowContrast(context),
      selectedLabelStyle: TextStyles.medium(context),
      elevation: 5,
    ),
    tabBarTheme: TabBarThemeData(
      labelPadding: EdgeInsets.symmetric(horizontal: paddingMid),
      labelColor: ThemeColors.surface(context),
      labelStyle: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold),
      unselectedLabelColor: ThemeColors.secondary(context).withValues(alpha: .5),
      unselectedLabelStyle: TextStyles.medium(context).copyWith(fontWeight: FontWeight.bold),
      indicatorColor: ThemeColors.green(context),
      indicator: UnderlineTabIndicator(borderSide: BorderSide(width: 2.0, color: ThemeColors.primary(context)),
        insets: EdgeInsets.only(bottom: paddingNear * 1.5)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: paddingFar),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusSquare), borderSide: BorderSide(color: divideColor)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusSquare), borderSide: BorderSide(color:divideColor)),
      suffixIconColor: divideColor,
      filled: true,
      fillColor: ThemeColors.surface(context),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, heightTall),
        backgroundColor: ThemeColors.cyan(context),
        foregroundColor: ThemeColors.blue(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSquare)),
      ),
    ),
    buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSquare)), 
        buttonColor: ThemeColors.blue(context),
    ),
    // switchTheme: SwitchThemeData(
    //   trackColor: WidgetStateProperty.all(Color(0xFFAF69EE)),
    //   thumbColor: WidgetStateProperty.all(Colors.white)
    // ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ThemeColors.blueHighContrast(context),
        side: BorderSide(color: ThemeColors.blueHighContrast(context)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusSquare)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const RoundedRectangleBorder(),
        foregroundColor: ThemeColors.surface(context),
      ),
    ),
    timePickerTheme: TimePickerThemeData(
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: ThemeColors.blue(context)),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: ThemeColors.red(context)),
    ),
    datePickerTheme: DatePickerThemeData(
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: ThemeColors.blue(context)),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: ThemeColors.red(context)),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(vertical: paddingNear * 0.8, horizontal: paddingMid),
      minVerticalPadding: paddingNear,
      minTileHeight: heightMid,
      horizontalTitleGap: paddingNear,
      titleTextStyle: TextStyles.medium(context).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      subtitleTextStyle: TextStyles.semiMedium(context).copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusSquare * 1.1)
      )
    )
  );
}
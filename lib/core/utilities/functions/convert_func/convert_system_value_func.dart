import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../constant_values/_setting_value/constant_appearance.dart';
import '../../../constant_values/constant_enum.dart';
import '../../theme_configs/themecolors.dart';
import '../logger_func.dart';

ThemeMode getThemeModeApp(ListThemeApp data){
  switch (data){
    case ListThemeApp.light: return ThemeMode.light;
    case ListThemeApp.dark: return ThemeMode.dark;
    case ListThemeApp.system: return ThemeMode.system;
    case ListThemeApp.black: return ThemeMode.system;
  }
}

SystemUiOverlayStyle setSystemUIOverlayStyle(
  BuildContext context,
  SystemUIOverlayStyle style,
  {
    SystemUIOverlayType? type,
    bool? setToGlobalSystemOverlay,
    bool? showNavigation,
    Brightness? iconBrightness
  }
) {
  if (type != null){
    if (type == SystemUIOverlayType.HIDE) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    } else if (type == SystemUIOverlayType.TOP) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [
        SystemUiOverlay.top
      ]);
    } else if (type == SystemUIOverlayType.BOTTOM) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [
        SystemUiOverlay.bottom
      ]);
    } else if (type == SystemUIOverlayType.SHOWALL) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [
        SystemUiOverlay.top,
        SystemUiOverlay.bottom,
      ]);
    }
  }

  clog("Set System UI Overlay to: ${style.name}${iconBrightness != null ? ", Warna ikon: ${iconBrightness.name}" : ""}");
  switch (style) {
    case SystemUIOverlayStyle.TRANSPARENT:
      final systemUiOverlayStyle = SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: iconBrightness ?? Brightness.dark,
        systemNavigationBarColor: showNavigation != null && showNavigation ? ThemeColors.surface(context) : Colors.transparent,
      );
      if (setToGlobalSystemOverlay != null && setToGlobalSystemOverlay) SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
      return systemUiOverlayStyle;
    case SystemUIOverlayStyle.SURFACE:
      final systemUiOverlayStyle = SystemUiOverlayStyle(
        statusBarColor: Theme.of(context).brightness == Brightness.light ? Colors.black : Colors.white,
        statusBarBrightness: Theme.of(context).brightness == Brightness.light ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: iconBrightness ?? (Theme.of(context).brightness == Brightness.light ? Brightness.light : Brightness.dark),
      );
      if (setToGlobalSystemOverlay != null && setToGlobalSystemOverlay) SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
      return systemUiOverlayStyle;
    case SystemUIOverlayStyle.ON_SURFACE:
      final systemUiOverlayStyle = SystemUiOverlayStyle(
        statusBarColor: Theme.of(context).brightness == Brightness.light ? Colors.white : Colors.black,
        statusBarBrightness: Theme.of(context).brightness == Brightness.light ? Brightness.light : Brightness.dark,
        statusBarIconBrightness: iconBrightness ?? (Theme.of(context).brightness == Brightness.light ? Brightness.dark : Brightness.light),
      );
      if (setToGlobalSystemOverlay != null && setToGlobalSystemOverlay) SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
      return systemUiOverlayStyle;
    case SystemUIOverlayStyle.LIGHT:
      final systemUiOverlayStyle = const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      );
      if (setToGlobalSystemOverlay != null && setToGlobalSystemOverlay) SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
      return systemUiOverlayStyle;
    case SystemUIOverlayStyle.DARK:
      final systemUiOverlayStyle = const SystemUiOverlayStyle(
        statusBarColor: Colors.black,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      );
      if (setToGlobalSystemOverlay != null && setToGlobalSystemOverlay) SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
      return systemUiOverlayStyle;
  }
}

// SystemUIOverlayStyle getOverlayUiColorFromTheme(ListThemeApp type){
//   switch (type){
//     case ListThemeApp.light: return SystemUIOverlayStyle.LIGHT;
//     case ListThemeApp.dark: return SystemUIOverlayStyle.DARK;
//     case ListThemeApp.system: return SystemUIOverlayStyle.SURFACE;
//     case ListThemeApp.black: return SystemUIOverlayStyle.SURFACE;
//   }
// }
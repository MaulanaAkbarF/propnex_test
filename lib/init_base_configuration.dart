import 'dart:async';
import 'dart:io';

import 'package:boilerplate_2026/ui/_components/_other_custom_components/custom_error_page/error_page.dart';
import 'package:boilerplate_2026/ui/page_auth/splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constant_values/_setting_value/constant_log_app.dart';
import 'core/global_values/global_app_info.dart';
import 'core/global_values/global_data.dart';
import 'core/local_storages/shared_preferences/user/shared_user.dart';
import 'core/local_storages/sqflite/_initialize/sqflite_init.dart';
import 'core/services/firebase/firebase_appcheck.dart';
import 'core/services/firebase/firebase_remote_config.dart';
import 'core/services/http_services/http_config.dart';
import 'core/services/realtime_connectivity/realtime_internet_connectivity_observer.dart';
import 'core/services/security_services/freerasp_service.dart';
import 'core/services/security_services/native_security_service.dart';
import 'core/state_management/providers/_settings/appearance_provider.dart';
import 'core/state_management/providers/_settings/dev_mode_provider.dart';
import 'core/state_management/providers/_settings/log_app_provider.dart';
import 'core/state_management/providers/_settings/notification_provider.dart';
import 'core/state_management/providers/_settings/permission_provider.dart';
import 'core/state_management/providers/_settings/preference_provider.dart';
import 'core/state_management/providers/_settings/security_provider.dart';
import 'core/state_management/providers/_utilities/location_provider.dart';
import 'core/state_management/providers/_utilities/main_navbar_provider.dart';
import 'core/state_management/providers/_utilities/navigator_provider.dart';
import 'core/state_management/providers/_utilities/ntp_provider.dart';
import 'core/state_management/providers/auth/user_provider.dart';
import 'core/state_management/providers/post/post_provider.dart';
import 'core/utilities/functions/add_logs_func.dart';
import 'core/utilities/functions/convert_func/convert_system_value_func.dart';
import 'core/utilities/functions/localization_func.dart';
import 'core/utilities/functions/logger_func.dart';
import 'core/utilities/functions/system_func.dart';
import 'core/utilities/theme_configs/themedata.dart';

void initPlatformDispatcher(){
  PlatformDispatcher.instance.onError = (e, s) {
    String error = "$localAppVersionText\nTerjadi masalah di logika aplikasi. Ditangkap oleh PlatformDispatcher: $e";
    clog('🔴🔴🔴 $error\n$s');
    addLogApp(level: ListLogAppLevel.critical.level, title: 'Error logika [Akar]', description: e.toString(), logs: s.toString().length > 3000 ? s.toString().substring(0, 3000) : s.toString());
    if (!kDebugMode) FirebaseCrashlytics.instance.recordFlutterError(FlutterErrorDetails(exception: error, stack: s), fatal: true);
    return true;
  };
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};
}

Future<void> initSqflite() async {
  try {
    await SqfliteDatabaseHelper.initializeSqflite();
  } catch (e, s){
    clog('Terjadi masalah saat inisiasi SQLite: $e\n$s');
  }
}

Future<void> initFirebaseConfiguration() async {
  FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);
  FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(!kDebugMode);
  await FirebaseAppChecks.initialize();
  await FirebaseAppChecks.getToken();
  await FirebaseAppChecks.streamToken();
  await FirebaseRemoteConfigs().initialize();

  ErrorWidget.builder = (details) => ErrorPage(details: details);
  FlutterError.onError = (details) {
    String error = "Terjadi masalah di UI aplikasi. Ditangkap oleh FlutterError: ${details.exception}";
    clog('🔵🔵 $error\n${details.stack}');
    addLogApp(level: ListLogAppLevel.critical.level, title: 'Error UI/UX', description: details.exception.toString(),
        logs: details.stack.toString().length > 3000 ? details.stack.toString().substring(0, 3000) : details.stack.toString());
    if (!kDebugMode) FirebaseCrashlytics.instance.recordFlutterError(FlutterErrorDetails(exception: error, stack: details.stack), fatal: false);
  };
}

Future<void> initBaseConfiguration() async {
  try {
    if (Platform.isAndroid || Platform.isIOS){
      try {
        await FreeRaspService.instance.init();
        final bool isNativeCompromised = await NativeSecurityService.instance.isDeviceCompromised();
        final bool isIntegrityValid = await NativeSecurityService.instance.verifyNativeIntegrity();
        if ((isNativeCompromised || !isIntegrityValid) && kReleaseMode) {
          clog('🔴 [Security] Ancaman terdeteksi oleh Native Security Check saat startup!');
          await forceKillApp();
        }
        // Dinonaktifkan karena sudah di-cover oleh freeRASP. Mengaktifkan ini bisa jadi redundan dan tumpang tindih. Aktifkan saat memang diperlukan
        // NativeSecurityService.instance.startPeriodicIntegrityCheck();
      } catch (e, s){
        clog('Terjadi masalah saat inisiasi keamanan aplikasi: $e\n$s');
        if (!kDebugMode) FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
      }
    }
    await SharedPreferences.getInstance().then((prefs) => prefs.reload());
    await getInitialAppearancesData();
    await getPlatformOrientation();
    await getPlatformOrientation();
    await SharedPrefUsers.getRandomDeviceIdentifier();
    await getGlobalDeviceInfo();
    await RealtimeInternetConnectivityObserver.instance.initialize(enableGlobalToast: true);
    setupSSLPinning();
  } catch (e, s){
    clog('Terjadi masalah saat initBaseConfiguration: $e\n$s');
    if (!kDebugMode) FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
  } finally {
    String isOnProduction = "APLIKASI BERJALAN DI PRODUCTION: ${GlobalData.initFromProduction}";
    String firebaseUsed = "MENGGUNAKAN FIREBASE: ${Firebase.apps.first.options.projectId}";
    clog("🟣🟣🟣 $isOnProduction");
    clog("🟣🟣🟣 $firebaseUsed");
    addLogApp(level: ListLogAppLevel.negligible.level, title: "Firebase Configuration", logs: "$isOnProduction\n$firebaseUsed");
  }
}

Future<void> startRunApp() async {
  await initializeDateFormatting().then((_) async {
    await getPackageInfo();
    /// Jangan lupa untuk menambahkan ke list aset jika menambahkan file aset baru. Path: lib > core > constant_values > constant_string_map.dart, dan di pubspec.yaml
    runApp(EasyLocalization(
      path: 'assets/translations',
      startLocale: const Locale('id'),
      assetLoader: MultiJsonAssetLoader(),
      supportedLocales: const [
        Locale('id'),
        Locale('en'),
        Locale('ja'),
      ],
      child: const MyApp(),
    ));
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        /// Provider default. Jangan dihapus atau dipindah!
        ChangeNotifierProvider(create: (_) => AppearanceSettingProvider()),
        ChangeNotifierProvider(create: (_) => PreferenceSettingProvider()),
        ChangeNotifierProvider(create: (_) => PermissionSettingProvider()),
        ChangeNotifierProvider(create: (_) => NotificationSettingProvider()),
        ChangeNotifierProvider(create: (_) => SecuritySettingProvider()),
        ChangeNotifierProvider(create: (_) => LogAppSettingProvider()),
        ChangeNotifierProvider(create: (_) => DevModeProvider()),
        ChangeNotifierProvider(create: (_) => DioLoadingProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => NtpProvider(context), lazy: false),
        /// Tambahin provider Anda dibawah ini
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => MainNavbarProvider()),
      ],
      /// Jika ingin menambahkan MultiBlocProvider atau ScreenUtil, tambahkan diatas Builder
      child: Builder(
        builder: (context) {
          return Consumer<AppearanceSettingProvider>(
            builder: (context, provider, child) {
              return MaterialApp(
                navigatorKey: NavigatorProvider.navigatorKey,
                title: appNameText,
                debugShowCheckedModeBanner: kDebugMode ? true : false,
                // showPerformanceOverlay: true,
                theme: globalThemeData(context, provider, isDark: false),
                darkTheme: globalThemeData(context, provider, isDark: true),
                themeMode: getThemeModeApp(provider.themeType),
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: SplashScreen(),
              );
            }
          );
        }
      ),
    );
  }
}

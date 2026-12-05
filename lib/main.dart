import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/constant_values/_setting_value/constant_log_app.dart';
import 'core/global_values/global_app_info.dart';
import 'core/utilities/functions/add_logs_func.dart';
import 'core/utilities/functions/logger_func.dart';
import 'firebase_options.dart';
import 'init_base_configuration.dart';

Future<void> main() async {
  initPlatformDispatcher();

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await EasyLocalization.ensureInitialized();
      try {
        // GlobalData.initFromProduction = true;
        try {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        } catch (e, s) {
          clog('Terjadi masalah saat inisiasi Firebase Option: $e\n$s');
        } finally {
          await initSqflite();
          await initFirebaseConfiguration();
        }
      } catch (e, s) {
        clog('Terjadi masalah ketika initMain: $e\n$s');
        if (!kDebugMode)
          FirebaseCrashlytics.instance.recordError(e, s, fatal: true);
      } finally {
        await initBaseConfiguration();
        await startRunApp();
      }
    },
    (e, s) {
      String error =
          "$localAppVersionText\nTerjadi masalah di logika aplikasi. Ditangkap oleh runZonedGuarded: $e";
      clog('🔴🔴 $error\n$s');
      addLogApp(
        level: ListLogAppLevel.critical.level,
        title: 'Error logika [Zona]',
        description: e.toString(),
        logs: s.toString().length > 3000
            ? s.toString().substring(0, 3000)
            : s.toString(),
      );
      if (!kDebugMode)
        FirebaseCrashlytics.instance.recordFlutterError(
          FlutterErrorDetails(exception: error, stack: s),
          fatal: true,
        );
    },
  );
}

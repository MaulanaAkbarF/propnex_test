import 'package:flutter/material.dart';

import '../../constant_values/constant_enum.dart';
import '../../local_storages/shared_preferences/app_lifecycle/shared_app_lifecycle.dart';
import 'app_lifecycle_observer.dart';

class AppLifecycleServices {
  final BuildContext context;
  AppLifecycleServices(this.context);

  final AppLifecyclesObserver _observer = AppLifecyclesObserver();

  void initialize(){
    _observer.initialize();
    _observer.addForegroundCallback(_onForegroundCallback);
    _observer.addBackgroundCallback(_onBackgroundCallback);
  }

  /// Fungsi ini akan dieksekusi saat aplikasi kembali ke foreground
  Future<void> _onForegroundCallback() async {
    SharedPrefAppLifecycle.getBackgroundChangeAtDashboard().then((value) async {
      if (value == NotificationCases.CASE1){

      } else if (value == NotificationCases.CASE2){

      }
      await Future.delayed(Duration(seconds: 3));
      await SharedPrefAppLifecycle.setBackgroundChangeAtDashboard(NotificationCases.CASE9999);
    });
  }

  /// Fungsi ini akan dieksekusi saat aplikasi masuk ke mode background
  Future<void> _onBackgroundCallback() async {
    SharedPrefAppLifecycle.getBackgroundChangeAtAllServices().then((value) async {
      if (value.$1 == NotificationCases.CASE1){

      } else if (value.$1 == NotificationCases.CASE2){

      }
      await Future.delayed(Duration(seconds: 3));
      await SharedPrefAppLifecycle.setBackgroundChangeAtAllServices(NotificationCases.CASE9999);
    });
  }

  void disposeLifecycle() => _observer.dispose();
}
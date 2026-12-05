import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../services/firebase/firebase_messaging.dart';
import '../add_logs_func.dart';
import '../logger_func.dart';

Future<bool> getNotificationPermission() async {
  Map<Permission, PermissionStatus> statuses = await [Permission.notification].request();
  statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
  return statuses[Permission.notification] == PermissionStatus.granted;
}

Future<bool?> getFlutterLocalNotificationPermission() async {
  try {
    /// Meminta izin notifikasi untuk platform Android
    if (Platform.isAndroid) {
      var androidImplementation = flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) return await androidImplementation.requestNotificationsPermission().then((value) => value);
      /// Meminta izin notifikasi untuk platform iOS
    } else if (Platform.isIOS) {
      var iosImplementation = flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (iosImplementation != null) return await iosImplementation.requestPermissions(alert: true, badge: true, sound: true).then((value) => value);
    }
    return false;
  } catch (e, s) {
    clog('Terjadi kesalahan saat request Izin Flutter Local Notification : $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}
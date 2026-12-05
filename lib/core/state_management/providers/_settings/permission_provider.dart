import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../../ui/_components/dialog/dialog_button/permission_dialog.dart';
import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/_setting_value/constant_permission.dart';
import '../../../constant_values/constant_enum.dart';
import '../../../global_values/_global_setting.dart';
import '../../../global_values/global_data.dart';
import '../../../services/firebase/firebase_messaging.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';
import '../../../utilities/functions/permission_func/hardware_permission.dart';
import '../../../utilities/functions/permission_func/notification_permission.dart';
import '../../../utilities/functions/permission_func/storage_permission.dart';

class PermissionSettingProvider extends ChangeNotifier{
  ListLocationPermission _locationPermission = ListLocationPermission.denied;
  ListNotificationPermission _notificationPermission = ListNotificationPermission.denied;
  ListCameraPermission _cameraPermission = ListCameraPermission.denied;
  ListGalleryPermission _galleryPermission = ListGalleryPermission.denied;
  ListStoragePermission _storagePermission = ListStoragePermission.denied;

  ListLocationPermission get locationPermission => _locationPermission;
  ListNotificationPermission get notificationPermission => _notificationPermission;
  ListCameraPermission get cameraPermission => _cameraPermission;
  ListGalleryPermission get galleryPermission => _galleryPermission;
  ListStoragePermission get storagePermission => _storagePermission;

  Future<void> getPermission() async {
    await Permission.camera.status.then((value) async => await getCameraPermissionStatus(statuses: value == PermissionStatus.granted ? true : false));
    await Permission.photos.status.then((value) async => await getGalleryPermissionStatus(statuses: value == PermissionStatus.granted ? true : false));
    if (GlobalDeviceInfo.versionSdkInt >= 30) {
      await getStoragePermissionStatus(statuses: true);
    } else {
      await Permission.manageExternalStorage.status.then((value) async => await getStoragePermissionStatus(statuses: value == PermissionStatus.granted ? true : false));
    }
    notifyListeners();
  }

  /// Mengecek status perizinan lokasi saat ini
  /// Jangan lupa menambahkan permission_func di AndroidManifest:
  /// - uses-permission_func android:name="android.permission_func.ACCESS_FINE_LOCATION"
  /// - uses-permission_func android:name="android.permission_func.ACCESS_COARSE_LOCATION"
  Future<ListLocationPermission> getLocationPermissionStatus() async {
    try {
      LocationPermission permission = LocationPermission.denied;
      permission = await Geolocator.checkPermission();
      // final resp = await getLocationPermission();
      // if (resp) permission_func = LocationPermission.whileInUse;
      clog('Status perizinan lokasi: $permission');
      switch (permission){
        case LocationPermission.whileInUse: _locationPermission = ListLocationPermission.whileInUse; break;
        case LocationPermission.denied: _locationPermission = ListLocationPermission.denied; break;
        case LocationPermission.deniedForever: _locationPermission = ListLocationPermission.deniedForever; break;
        case LocationPermission.always: _locationPermission = ListLocationPermission.whileInUse; break;
        case LocationPermission.unableToDetermine: _locationPermission = ListLocationPermission.unableToDetermine; break;
      }

      notifyListeners();
      return locationPermission;
    } catch (e, s) {
      clog('Terjadi masalah saat getLocationPermissionStatus: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return ListLocationPermission.denied;
    }
  }

  /// Fungsi untuk meminta izin penggunaan lokasi
  Future<bool> requestLocationPermission({BuildContext? context, bool? openSetting, bool? setRequest, bool? fromFirstRequest}) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context != null && context.mounted){
          showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.locationDisabled);
        } else if (openSetting == true){
          await AppSettings.openAppSettings(type: AppSettingsType.location).then((value) => value);
        } else {
          return false;
        }
      }
      ListLocationPermission permission = await getLocationPermissionStatus();
      switch (permission){
        case ListLocationPermission.whileInUse: return true;
        case ListLocationPermission.denied: {
          if (context != null && context.mounted) {
            if (fromFirstRequest == true) {
              clog("Request lokasi pertama. Tidak menampilkan dialog");
            } else {
              showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.locationDenied);
            }
          }
          if (setRequest == true) await Geolocator.requestPermission();
          break;
        }
        case ListLocationPermission.deniedForever:
          if (context == null || openSetting == true) {
            Platform.isIOS ? false : await openAppSettings();
          } else if (context.mounted) {
            showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.locationDeniedForever);
          }
          break;
        case ListLocationPermission.always: return true;
        case ListLocationPermission.unableToDetermine:
          if (context == null || openSetting == true) {
            Platform.isIOS ? false : await openAppSettings();
          } else if (context.mounted) {
            showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.locationDeniedForever);
          }
          break;
      }
      await Future.delayed(Duration(seconds: 1)).then((_) => getLocationPermissionStatus().then((value) => value));
      return false;
    } catch (e, s) {
      clog('Terjadi masalah saat requestLocationPermission: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Menginisiasi notifikasi global
  /// Jangan lupa menambahkan permission_func di AndroidManifest:
  /// - uses-permission_func android:name="android.permission_func.POST_NOTIFICATIONS"
  /// dan menambahkan : coreLibraryDesugaringEnabled true, pada app/build.gradle > android > compileOptions
  /// dan menambahkan :
  /// dependencies {
  ///     coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'
  /// }
  /// dibawah kode :
  /// flutter {
  ///     source = "../.."
  /// }
  Future<bool> initializeFlutterNotification({BuildContext? context}) async {
    try {
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      await flutterLocalNotificationsPlugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
          macOS: DarwinInitializationSettings(),
          linux: LinuxInitializationSettings(defaultActionName: 'Open notification'),
        ),
        onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: onDidReceiveNotificationResponse,
      );

      if (context != null && !context.mounted) return false;
      return await getNotificationPermissionStatus(context: context);
    } catch (e, s) {
      clog('Terjadi masalah saat initializeFlutterNotification: $e\n$s');
      await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk mengecek status perizinan notifikasi saat ini
  Future<bool> getNotificationPermissionStatus({BuildContext? context}) async {
    try {
      /// Mengecek perizinan notifikasi local dulu (Level perizinan OS)
      bool? localStatus = await getFlutterLocalNotificationPermission();
      clog('Status Permission Notifikasi Lokal: $localStatus');

      if (localStatus != true) {
        _notificationPermission = ListNotificationPermission.denied;
        notifyListeners();
        return false;
      }

      /// Mengecek perizinan notifikasi FCM (Level Cloud Service)
      fcmNotificationSetting = await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: GlobalSettingNotification.notificationSound, provisional: false, criticalAlert: true, announcement: true);
      clog('Status Permission Notifikasi FCM: ${fcmNotificationSetting?.authorizationStatus}');
      switch (fcmNotificationSetting?.authorizationStatus) {
        case AuthorizationStatus.authorized:
          _notificationPermission = ListNotificationPermission.authorized;
          notifyListeners();
          return true;
        case AuthorizationStatus.denied:
          _notificationPermission = ListNotificationPermission.denied;
          if (context != null && context.mounted) {
            showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.notificationFirebaseDenied);
          } else {
            await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: GlobalSettingNotification.notificationSound, provisional: false, criticalAlert: true, announcement: true).then((value) => fcmNotificationSetting = value);
          }
          break;
        case AuthorizationStatus.notDetermined:
          _notificationPermission = ListNotificationPermission.notDetermined;
          if (context != null && context.mounted) {
            showCustomCustomDialogPermission(context: context, getPermissionType: GetPermissionType.notificationFirebaseDenied);
          } else {
            await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: GlobalSettingNotification.notificationSound, provisional: false, criticalAlert: true, announcement: true).then((value) => fcmNotificationSetting = value);
          }
          break;
        case AuthorizationStatus.provisional:
          _notificationPermission = ListNotificationPermission.provisional;
          notifyListeners();
          return true;
        case AuthorizationStatus.deniedPermanently:
          _notificationPermission = ListNotificationPermission.denied;
          return false;
        case null: break;

      }
      notifyListeners();
      return false;
    } catch (e, s) {
      clog('Terjadi masalah saat getNotificationPermissionStatus: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk mengecek status perizinan kamera saat ini
  Future<bool> getCameraPermissionStatus({bool? statuses}) async {
    try {
      bool status = false;
      if (statuses == null) status = await getCameraPermission();
      if (statuses != null) status = statuses;
      clog('Status Permission Kamera: $status');
      if (status) {
        _cameraPermission = ListCameraPermission.authorized;
        notifyListeners();
        return status;
      } else {
        _cameraPermission = ListCameraPermission.denied;
        notifyListeners();
        return status;
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getCameraPermissionStatus: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk mengecek status perizinan galeri saat ini
  Future<bool> getGalleryPermissionStatus({bool? statuses}) async {
    try {
      bool status = false;
      if (statuses == null) status = await getGalleryPermissionLite();
      if (statuses != null) status = statuses;
      clog('Status Permission Galeri: $status');
      if (status) {
        _galleryPermission = ListGalleryPermission.authorized;
        notifyListeners();
        return status;
      } else {
        _galleryPermission = ListGalleryPermission.denied;
        notifyListeners();
        return status;
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getCameraPermissionStatus: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  /// Fungsi untuk mengecek status perizinan penyimpanan saat ini
  Future<bool> getStoragePermissionStatus({bool? statuses}) async {
    try {
      bool status = false;
      if (statuses == null) status = await getExternalStoragePermission();
      if (statuses != null) status = statuses;
      clog('Status Permission Penyimpanan: $status');
      if (status) {
        _storagePermission = ListStoragePermission.authorized;
        notifyListeners();
        return status;
      } else {
        _storagePermission = ListStoragePermission.denied;
        notifyListeners();
        return status;
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getCameraPermissionStatus: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }

  static PermissionSettingProvider read(BuildContext context) => context.read();
  static PermissionSettingProvider watch(BuildContext context) => context.watch();
}
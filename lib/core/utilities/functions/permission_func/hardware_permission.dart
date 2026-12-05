import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../logger_func.dart';

Future<bool> getLocationServiceStatus() async {
  bool serviceEnabled = await Permission.locationWhenInUse.serviceStatus.isEnabled;
  if (serviceEnabled) {
    return true;
  } else {
    openAppSettings();
    return false;
  }
}

Future<bool> getLocationPermission({bool? requestForWifiControl, bool? useLocationOnlyWhenUseApp}) async {
  bool isServiceEnable = await getLocationServiceStatus();
  if (isServiceEnable){
    Map<Permission, PermissionStatus> statuses;
    /// Ini dipakai ketika akses lokasi digunakan untuk mengakses wifi
    if (requestForWifiControl != null && requestForWifiControl) {
      statuses = await [Permission.locationWhenInUse, if (defaultTargetPlatform == TargetPlatform.android) Permission.nearbyWifiDevices].request();
      statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
      return statuses[Permission.locationWhenInUse] == PermissionStatus.granted
          && (defaultTargetPlatform == TargetPlatform.android ? statuses[Permission.nearbyWifiDevices] == PermissionStatus.granted : true);
      /// Ini dipakai ketika akses lokasi digunakan saat pengguna membuka/menggunakan aplikasi (When In Use)
    } else {
      statuses = await [Permission.locationWhenInUse].request();
      statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
      return statuses[Permission.locationWhenInUse] == PermissionStatus.granted;
    }
  } else {
    return false;
  }
}

/// Mengecek status perizinan kamera saat ini
/// Jangan lupa menambahkan permission_func di AndroidManifest (sesuaikan kebutuhan):
/// - <uses-permission_func android:name="android.permission_func.RECORD_AUDIO"
/// - <uses-permission_func android:name="android.permission_func.CAMERA"
/// - <uses-feature android:name="android.hardware.camera"
Future<bool> getCameraPermission({bool? requestVideo}) async {
  Map<Permission, PermissionStatus> statuses;
  /// Ini dipakai kalau memerlukan izin kamera yang bisa ambil video
  if (requestVideo != null && requestVideo) {
    statuses = await [Permission.camera, Permission.audio, Permission.microphone].request();
    statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
    return statuses[Permission.camera] == PermissionStatus.granted
        && statuses[Permission.audio] == PermissionStatus.granted
        && statuses[Permission.microphone] == PermissionStatus.granted;
  /// Ini adalah izin dasar
  /// Hanya bisa mengambil foto saja
  } else {
    statuses = await [Permission.camera].request();
    statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
    return statuses[Permission.camera] == PermissionStatus.granted;
  }
}

Future<bool> getAudioPermission() async {
  Map<Permission, PermissionStatus> statuses = await [Permission.audio, Permission.microphone].request();
  statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
  return statuses[Permission.audio] == PermissionStatus.granted && statuses[Permission.microphone] == PermissionStatus.granted;
}

Future<bool> getBluetoothServiceStatus({bool? canOpenAppSetting}) async {
  bool serviceEnabled = await Permission.bluetooth.serviceStatus.isEnabled;
  if (serviceEnabled) {
    return true;
  } else {
    if (canOpenAppSetting != null && canOpenAppSetting) openAppSettings();
    return false;
  }
}

Future<bool> getBluetoothPermission({bool? requestBluetoothScan}) async {
  bool isServiceEnable = await getBluetoothServiceStatus();
  if (isServiceEnable){
    Map<Permission, PermissionStatus> statuses;
    /// Ini dipakai ketika aplikasi memerlukan scanning bluetooth untuk mencari perangkat bluetooth
    if (requestBluetoothScan != null && requestBluetoothScan) {
      statuses = await [Permission.bluetooth, Permission.bluetoothConnect, Permission.bluetoothScan].request();
      statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
      return statuses[Permission.bluetooth] == PermissionStatus.granted
          && statuses[Permission.bluetoothConnect] == PermissionStatus.granted
          && statuses[Permission.bluetoothScan] == PermissionStatus.granted;
      /// Izin default untuk menggunakan fitur bluetooth
    } else {
      statuses = await [Permission.bluetooth, Permission.bluetoothConnect].request();
      statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
      return statuses[Permission.bluetooth] == PermissionStatus.granted && statuses[Permission.bluetoothConnect] == PermissionStatus.granted;
    }
  } else {
    return false;
  }
}
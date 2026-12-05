import 'package:permission_handler/permission_handler.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../global_values/global_data.dart';
import '../add_logs_func.dart';
import '../logger_func.dart';

/// Mengecek status perizinan membaca file manager saat ini
///
/// NOTE: Hati-hati! Izin ini cukup susah diimplementasikan bila aplikasi perlu diunggah ke Play Store
Future<bool> getExternalStoragePermission() async {
  try {
    if (GlobalDeviceInfo.versionSdkInt >= 30) {
      clog('Versi Android API Anda: ${GlobalDeviceInfo.versionSdkInt}, Android 10+ (API >= 30) tidak perlu permission_func untuk app-specific storage');
      return true;
    } else {
      final status = await Permission.storage.status;
      switch (status){
        case PermissionStatus.granted: return true;
        case PermissionStatus.denied: await Permission.storage.request(); break;
        case PermissionStatus.restricted: await Permission.storage.request(); break;
        case PermissionStatus.limited: await Permission.storage.request(); break;
        case PermissionStatus.permanentlyDenied: await openAppSettings();
        case PermissionStatus.provisional: await Permission.storage.request(); break;
      }
      clog('STORAGE permission_func: $status');
      return false;
    }
  } catch (e, s) {
    clog('Terjadi masalah saat getExternalStoragePermission: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
    return false;
  }
}

/// Mengecek status perizinan galeri saat ini
/// Jangan lupa menambahkan permission_func di AndroidManifest (sesuaikan kebutuhan):
/// NOTE: Hati-hati! Izin ini cukup susah diimplementasikan bila aplikasi perlu diunggah ke Play Store
/// Untuk Android API 33 kebawah:
/// - <uses-permission_func android:name="android.permission_func.READ_EXTERNAL_STORAGE"
// Future<bool> getGalleryPermission({bool? accessVideoFromGallery}) async {
//   Map<Permission, PermissionStatus> statuses;
//   if (GlobalDeviceInfo.versionSdkInt < 33){
//     var status = await Permission.storage.request();
//     return status.isGranted;
//     /// Ini dipakai kalau memerlukan izin galeri yang bisa mengakses video di dalam galeri
//   } else if (accessVideoFromGallery != null && accessVideoFromGallery) {
//     statuses = await [Permission.photos, Permission.videos].request();
//     statuses.forEach((permission_func, status) => clog('Permission: $permission_func, Status: $status'));
//     return statuses[Permission.photos] == PermissionStatus.granted
//         && statuses[Permission.videos] == PermissionStatus.granted;
//     /// Ini adalah izin dasar
//     /// Hanya bisa mengambil galeri foto saja
//   } else {
//     statuses = await [Permission.photos].request();
//     statuses.forEach((permission_func, status) => clog('Permission: $permission_func, Status: $status'));
//     return statuses[Permission.photos] == PermissionStatus.granted;
//   }
// }

/// Mengecek status perizinan galeri saat ini (lebih aman dan bisa diterima Google Play Store
/// Untuk Android API 33 kebawah:
/// - <uses-permission_func android:name="android.permission_func.READ_EXTERNAL_STORAGE"
Future<bool> getGalleryPermissionLite({bool? accessVideoFromGallery}) async {
  if (GlobalDeviceInfo.versionSdkInt >= 33) return true;
  if (GlobalDeviceInfo.versionSdkInt < 33) return await Permission.storage.request().isGranted;
  return false;
}

/// Mengecek status perizinan penyimpanan/storage saat ini
/// Jangan lupa menambahkan permission_func di AndroidManifest:
/// Untuk Android API 30 keatas, biasanya perlu menambahkan permission_func berikut (sesuaikan kebutuhan):
/// - <uses-permission_func android:name="android.permission_func.READ_MEDIA_AUDIO"
Future<bool> getStoragePermission({bool? manageExternalStorage}) async {
  Map<Permission, PermissionStatus> statuses;
  if (manageExternalStorage != null && manageExternalStorage) {
    statuses = await [Permission.storage, Permission.manageExternalStorage].request();
    statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
    return statuses[Permission.storage] == PermissionStatus.granted
        && statuses[Permission.manageExternalStorage] == PermissionStatus.granted;
    /// Ini adalah izin dasar
    /// Hanya bisa mengambil galeri foto saja
  } else {
    statuses = await [Permission.storage].request();
    statuses.forEach((permission, status) => clog('Permission: $permission, Status: $status'));
    return statuses[Permission.storage] == PermissionStatus.granted;
  }
}
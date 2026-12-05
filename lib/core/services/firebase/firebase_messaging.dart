import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../constant_values/_setting_value/constant_log_app.dart';
import '../../constant_values/_setting_value/constant_notification.dart';
import '../../global_values/_global_setting.dart';
import '../../global_values/global_data.dart';
import '../../state_management/providers/_settings/permission_provider.dart';
import '../../state_management/providers/_utilities/navigator_provider.dart';
import '../../utilities/functions/add_logs_func.dart';
import '../../utilities/functions/input_func.dart';
import '../../utilities/functions/logger_func.dart';
import '../../utilities/functions/system_func.dart';
import 'firebase_messaging_payload_handler.dart';

/// Fungsi untuk menampilkan banner notifikasi pada notification center
Future<void> showLocalNotification({required int id, required String title, required String description, required String payload}) async {
  try{
    bool isCustomSound = GlobalSettingNotification.notificationSound && GlobalSettingNotification.notificationSoundType == ListNotificationSoundType.custom.label;
    if (Platform.isIOS){
      var iOSPlatformChannelSpecifics = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: GlobalSettingNotification.notificationSound,
        sound: isCustomSound ? 'notif.caf' : null,
      );

      await flutterLocalNotificationsPlugin.show(id: id, title: title, body: description, payload: payload, notificationDetails: NotificationDetails(
        iOS: iOSPlatformChannelSpecifics,
      ));
    } else {
      var androidPlatformChannelSpecifics = AndroidNotificationDetails(
        GlobalSettingNotification.notificationChannelId,
        GlobalSettingNotification.notificationChannelName,
        channelDescription: 'channel_description',
        importance: Importance.max,
        priority: Priority.max,
        playSound: GlobalSettingNotification.notificationSound,
        sound: isCustomSound ? const RawResourceAndroidNotificationSound('notif') : null,
        enableVibration: GlobalSettingNotification.notificationVibration,
        vibrationPattern: GlobalSettingNotification.notificationVibration ? Int64List.fromList([0, 1000]) : null,
        icon: '@mipmap/ic_launcher',
        ticker: 'ticker',
      );

      await flutterLocalNotificationsPlugin.show(id: id, title: title, body: description, payload: payload, notificationDetails: NotificationDetails(
        android: androidPlatformChannelSpecifics
      ));
    }
  } catch (e, s) {
    clog('Terjadi kesalahan saat showLocalNotification: $e\n$s');
    await addLogApp(level: ListLogAppLevel.critical.level, title: e.toString(), logs: s.toString());
  }
}

/// Trigger notifikasi lokal (buat test notif)
Future<void> triggerLocalNotification({String? title, String? description, Map<String, dynamic>? payload}) async {
  if (GlobalData.isFcmHasInitialized){
    await showLocalNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000 % 100000,
      title: title ?? 'Judul notif nih',
      description: description ?? 'Ini deskripsi. Kalo ini muncul berarti udah aman sih',
      payload: payload != null ? json.encode(payload) : json.encode({
        'id': generateRandomString(20),
        'timestamp': DateTime.now().toIso8601String(),
      }),
    );
  } else {
    clog('FCM belum diinisialisasi. Tidak bisa menampilkan notifikasi. Status: ${GlobalData.isFcmHasInitialized}');
  }
}

Future<void> cancelLocalNotification(int id, {String? tag}) async => await flutterLocalNotificationsPlugin.cancel(id: id, tag: tag);

/// ------------------------------------------------------- FIREBASE MESSAGING FUNCTIONS -------------------------------------------------------

/// Inisiasi objek Notification
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
NotificationSettings? fcmNotificationSetting;

/// Menyimpan subscription FCM agar bisa di-cancel sebelum re-register,
/// mencegah listener zombie yang memegang context stale/unmounted
StreamSubscription<RemoteMessage>? _onMessageSubscription;
StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

/// Fungsi untuk memulai inisiasi FCM dengan retry mechanism untuk mengatasi masalah yang berkaitan dengan gagalnya membangun koneksi ke FCM
/// Sehingga jika gagal, pengguna tidak bisa mendapatkan notifikasi FCM
Future<void> startInitFcm(BuildContext? contexts) async {
  int retryCount = 0;
  while (retryCount < 5) {
    try {
      final conn = await checkInternetConnectivity();
      if (contexts != null && !contexts.mounted) return;
      if (conn){
        BuildContext? context = NavigatorProvider.context;
        if (contexts != null && contexts.mounted) context = contexts;
        if (!GlobalData.isFcmListenerHasInitialized) await fcmNotificationInit(context);
        if (contexts != null && !contexts.mounted) return;
        String fcmToken = await getFcmNotificationToken(context: context, register: true);
        if (fcmToken == '') throw Exception("Gagal mendapatkan FCM Token");
        GlobalData.isFcmHasInitialized = true;
        String logResult = "Sukses inisiasi FCM setelah $retryCount percobaan. FCM Token: $fcmToken";
        clog("✅✅ $logResult");
        addLogApp(level: ListLogAppLevel.negligible.level, title: logResult, logs: "");
        return;
      } else {
        clog('Status koneksi: $conn, Percobaan saat ini: $retryCount');
        addLogApp(level: ListLogAppLevel.severe.level, title: "Status koneksi: $conn", logs: "Percobaan saat ini: $retryCount");
        throw Exception("Status koneksi: $conn");
      }
    } catch (e, s) {
      clog('Terjadi masalah saat startInitFcm. Percobaan saat ini: $retryCount. Masalah: $e\n$s');
      addLogApp(level: ListLogAppLevel.severe.level, title: "Terjadi masalah saat startInitFcm. Percobaan saat ini: $retryCount. Masalah: $e\n$s", logs: s.toString());
      retryCount++;
      if (retryCount >= 5) rethrow;
      await Future.delayed(Duration(seconds: retryCount * 2));
    }
  }
  if (retryCount >= 5) {
    addLogApp(level: ListLogAppLevel.severe.level, title: "Gagal startInitFcm setelah $retryCount percobaan", logs: "");
    throw Exception("Gagal startInitFcm");
  }
}

/// Fungsi untuk menginisiasi notifikasi (kasarannya untuk mengaktifkan notifikasi) dan menangani berbagai kondisi pada notifikasi
Future<void> fcmNotificationInit(BuildContext? context) async {
  clog("INISIASI FCM NOTIFICATION");
  if (context == null || !context.mounted) {
    clog('Context tidak tersedia saat fcmNotificationInit. Tidak dapat melanjutkan inisiasi notifikasi.');
    addLogApp(level: ListLogAppLevel.severe.level, title: "Context tidak tersedia saat fcmNotificationInit. Tidak dapat melanjutkan inisiasi notifikasi.", logs: "");
    return;
  }
  await PermissionSettingProvider.read(context).initializeFlutterNotification(context: context).then((value){
    if (!value) clog('Perizinan notifikasi (Local dan FCM) belum diizinkan!');
    if (value){
      try {
        clog('Status perizinan notifikasi (Local dan FCM): ${value.toString()}');
        FirebaseMessaging.instance.getInitialMessage().then(_fcmListener);

        /// Cancel subscription lama sebelum register ulang untuk menghindari listener zombie
        _onMessageOpenedAppSubscription?.cancel();
        _onMessageOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(_fcmListener);

        /// Fungsi ini akan dijalankan ketika mendapatkan notifikasi saat kondisi aplikasi berada di latar depan [onForeground]
        /// PENTING: Jangan capture BuildContext di closure ini karena listener ini hidup sepanjang sesi aplikasi.
        /// Context yang di-capture bisa menjadi stale/unmounted setelah beberapa waktu.
        /// Selalu gunakan NavigatorProvider.context (fresh context) di dalam handler-nya.
        _onMessageSubscription?.cancel();
        _onMessageSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage? message) async {
          if (message == null) clog('Notifikasi FCM Kosong!');
          if (message != null) await onForegroundMessagePayloadHandler(message.data);
        });
        if (Platform.isIOS) {
          /// Fungsi ini untuk mengontrol bagaimana notifikasi ditampilkan saat aplikasi berada di foreground
          /// Fungsi ini khusus diimplementasikan untuk iOS karena mencakup konfigurasi UNUserNotificationCenter
          /// Pada Android, konfigurasi ini tidak dibutuhkan
          FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
            alert: true,
            badge: true,
            sound: true,
          );
        }
        GlobalData.isFcmListenerHasInitialized = true;
      } catch (e, s) {
        clog('Terjadi kesalahan saat fcmNotificationInit: $e\n$s');
        addLogApp(level: ListLogAppLevel.severe.level, title: "Terjadi kesalahan saat fcmNotificationInit: $e", logs: s.toString());
      }
    }
  });
}

/// Guard agar background handler hanya didaftarkan satu kali.
/// Mendaftarkan ulang FirebaseMessaging.onBackgroundMessage tidak menambah handler baru
/// (Firebase hanya menggunakan handler terakhir yang didaftarkan), namun guard ini
/// memberikan kejelasan niat dan menghindari pemanggilan yang tidak perlu.
bool _isBackgroundMessageRegistered = false;
void registerBackgroundMessage(BuildContext context) {
  if (_isBackgroundMessageRegistered) return;
  FirebaseMessaging.onBackgroundMessage(_fcmBackgroundHandler);
  _isBackgroundMessageRegistered = true;
}

/// Fungsi ini akan dijalankan ketika mendapatkan notifikasi saat kondisi aplikasi berada di latar belakang [onBackground]
@pragma('vm:entry-point')
Future<void> _fcmBackgroundHandler(RemoteMessage message) async {
  clog("🔵🔵🔵 FCM Background Data: ${message.data}");
  await onBackgroundMessagePayloadHandler(message.data);
}

/// Fungsi ini akan dijalankan ketika notifikasi di klik saat kondisi aplikasi berada di latar belakang [onBackground]
void _fcmListener(RemoteMessage? message) async {
  if (message == null) clog('Listener Notifikasi FCM Kosong!');
  if (message != null) await onPayloadMessageClickedHandler(message.data);
}

/// Fungsi ini akan dijalankan ketika notifikasi di klik saat kondisi aplikasi berada di latar depan [onForeground]
Future<void> onDidReceiveNotificationResponse(NotificationResponse message) async {
  try {
    final String? payload = message.payload;
    if (message.payload != null) {
      try {
        clog("Payload Notifikasi Mentah: $payload");
        if (payload == '') clog("Payload Notifikasi Kosong!");
        if (payload != '') await onPayloadMessageClickedHandler(jsonDecode(message.payload ?? "{}"));
      } catch (e, s) {
        clog('Terjadi kesalahan saat memparsing data notifikasi: $e\n$s');
        addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      }
    }
  } catch (e, s) {
    clog('Terjadi kesalahan saat onDidReceiveNotificationResponse: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
  }
}

/// Fungsi untuk mendapatkan token FCM (biasanya digunakan untuk test Send Notification melalui Firebase Console
Future<String> getFcmNotificationToken({BuildContext? context, bool? register}) async {
  if (context == null || !context.mounted) {
    clog('Context tidak tersedia saat getFcmNotificationToken. Tidak dapat melanjutkan inisiasi notifikasi.');
    addLogApp(level: ListLogAppLevel.severe.level, title: "Context tidak tersedia saat getFcmNotificationToken. Tidak dapat melanjutkan inisiasi notifikasi.", logs: "");
    return '';
  }
  try {
    String? token = await FirebaseMessaging.instance.getToken().timeout(Duration(seconds: 5));
    clog('Token Notifikasi FCM: $token');
    GlobalData.fcmToken = token;
    if (context.mounted && register != null && register && token != null && token != '') {

    }
    return token ?? '';
  } catch (e, s) {
    clog('Terjadi masalah saat mengambil FCM Token: $e\n$s');
    addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    return '';
  }
}
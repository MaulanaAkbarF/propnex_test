import 'package:boilerplate_2026/core/state_management/providers/_settings/permission_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../constant_values/_setting_value/constant_notification.dart';
import '../../../global_values/_global_setting.dart';
import '../../../local_storages/shared_preferences/_settings/shared_notification.dart';
import '../../../models/_settings_models/model_notification.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/input_func.dart';
import '../../../utilities/functions/logger_func.dart';

class NotificationSettingProvider extends ChangeNotifier{
  ListToggleNotification _notification = ListToggleNotification.active;
  bool _onUpdateProgress = false;
  ListToggleNotificationSound _notificationSound = ListToggleNotificationSound.deactive;
  ListToggleNotificationVibration _notificationVibration = ListToggleNotificationVibration.deactive;
  ListNotificationSoundType _notificationSoundType = ListNotificationSoundType.system;

  ListToggleNotification get notification => _notification;
  bool get onUpdateProgress => _onUpdateProgress;
  ListToggleNotificationSound get notificationSound => _notificationSound;
  ListToggleNotificationVibration get notificationVibration => _notificationVibration;
  ListNotificationSoundType get notificationSoundType => _notificationSoundType;

  /// Fungsi untuk mengaktifkan atau menonaktifkan notifikasi
  Future<void> toggleNotification(bool data) async {
    _notification = ListToggleNotification.values.firstWhere((item) => item.condition == data, orElse: () => ListToggleNotification.active);
    await updateModel();
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan atau menonaktifkan suara notifikasi
  Future<void> toggleNotificationSound(BuildContext? context, bool data) async {
    _notificationSound = ListToggleNotificationSound.values.firstWhere((item) => item.condition == data, orElse: () => ListToggleNotificationSound.deactive);
    GlobalSettingNotification.notificationSound = data;
    /// Channel ID dan Channel Name harus di generate ulang untuk implementasi perubahan setting di notifikasi
    GlobalSettingNotification.notificationChannelId = generateRandomString(10);
    GlobalSettingNotification.notificationChannelName = generateRandomString(10);
    if (context != null) await PermissionSettingProvider.read(context).getNotificationPermissionStatus(context: context);
    await updateModel();
    notifyListeners();
  }

  /// Fungsi untuk mengatur jenis suara notifikasi (default atau suara aplikasi)
  Future<void> setNotificationSoundType(BuildContext? context, String typeText) async {
    _notificationSoundType = ListNotificationSoundType.values.firstWhere((item) => item.label == typeText, orElse: () => ListNotificationSoundType.system);
    GlobalSettingNotification.notificationSoundType = _notificationSoundType.label;
    /// Channel ID dan Channel Name harus di generate ulang untuk implementasi perubahan setting di notifikasi
    GlobalSettingNotification.notificationChannelId = generateRandomString(10);
    GlobalSettingNotification.notificationChannelName = generateRandomString(10);
    if (context != null) await PermissionSettingProvider.read(context).getNotificationPermissionStatus(context: context);
    await updateModel();
    notifyListeners();
  }

  /// Fungsi untuk mengaktifkan atau menonaktifkan notifikasi getar
  Future<void> toggleNotificationVibration(BuildContext? context, bool data) async {
    _notificationVibration = ListToggleNotificationVibration.values.firstWhere((item) => item.condition == data, orElse: () => ListToggleNotificationVibration.deactive);
    GlobalSettingNotification.notificationVibration = data;
    /// Channel ID dan Channel Name harus di generate ulang untuk implementasi perubahan setting di notifikasi
    GlobalSettingNotification.notificationChannelId = generateRandomString(10);
    GlobalSettingNotification.notificationChannelName = generateRandomString(10);
    if (context != null) await PermissionSettingProvider.read(context).getNotificationPermissionStatus(context: context);
    await updateModel();
    notifyListeners();
  }

  /// Fungsi untuk memperbarui status notifikasi ke server
  Future<void> getNotificationStatusOnServer(BuildContext context) async {
    if (_onUpdateProgress == false){
      _onUpdateProgress = !_onUpdateProgress;
      // bool resp = await NotificationHttp(context).getNotificationStatus();
      bool resp = true;
      if (resp == ListToggleNotification.active.condition) {
        _notification = ListToggleNotification.active;
      } else {
        _notification = ListToggleNotification.deactive;
      }

      await updateModel();
      _onUpdateProgress = !_onUpdateProgress;
      notifyListeners();
    }
  }

  /// Fungsi untuk memperbarui status notifikasi ke server
  Future<void> updateNotificationStatusOnServer(BuildContext context, bool data) async {
    if (_onUpdateProgress == false){
      _onUpdateProgress = !_onUpdateProgress;
      // bool resp = await NotificationHttp(context).setNotificationStatus(data);
      bool resp = true;
      if (resp == ListToggleNotification.active.condition) {
        _notification = ListToggleNotification.active;
      } else {
        _notification = ListToggleNotification.deactive;
      }

      await updateModel();
      _onUpdateProgress = !_onUpdateProgress;
      notifyListeners();
    }
  }

  /// Memperbarui data pada Shared Preferences
  Future<void> updateModel() async {
    NotificationSettingModel pref = NotificationSettingModel(
      notification: _notification,
      notificationSound: _notificationSound,
      notificationVibration: _notificationVibration,
      notificationSoundType: _notificationSoundType,
    );

    await SharedPrefNotification.savePreferences(pref);
  }

  /// Mengambil data pada Shared Preferences
  Future<void> getData() async {
    try{
      NotificationSettingModel? pref = await SharedPrefNotification.getPreferences();
      if (pref != null){
        await toggleNotification(pref.notification.condition);
        await toggleNotificationSound(null, pref.notificationSound.condition);
        await toggleNotificationVibration(null, pref.notificationVibration.condition);
        await setNotificationSoundType(null, pref.notificationSoundType.label);
      } else {
        await toggleNotification(ListToggleNotification.active.condition);
        await toggleNotificationSound(null, ListToggleNotificationSound.deactive.condition);
        await toggleNotificationVibration(null, ListToggleNotificationVibration.deactive.condition);
        await setNotificationSoundType(null, ListNotificationSoundType.system.label);
      }
    } catch (e, s) {
      clog('Terjadi masalah saat getData: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
    }
  }

  static NotificationSettingProvider read(BuildContext context) => context.read();
  static NotificationSettingProvider watch(BuildContext context) => context.watch();
}
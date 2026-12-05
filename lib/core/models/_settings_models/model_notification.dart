import '../../constant_values/_setting_value/constant_notification.dart';

class NotificationSettingModel {
  final ListToggleNotification notification;
  final ListToggleNotificationSound notificationSound;
  final ListToggleNotificationVibration notificationVibration;
  final ListNotificationSoundType notificationSoundType;

  NotificationSettingModel({
    required this.notification,
    required this.notificationSound,
    required this.notificationVibration,
    this.notificationSoundType = ListNotificationSoundType.system,
  });

  NotificationSettingModel copyWith({
    ListToggleNotification? notification,
    ListToggleNotificationSound? notificationSound,
    ListToggleNotificationVibration? notificationVibration,
    ListNotificationSoundType? notificationSoundType,
  }) =>
      NotificationSettingModel(
        notification: notification ?? this.notification,
        notificationSound: notificationSound ?? this.notificationSound,
        notificationVibration: notificationVibration ?? this.notificationVibration,
        notificationSoundType: notificationSoundType ?? this.notificationSoundType,
      );

  Map<String, dynamic> toJson() {
    return {
      'notification': notification.name,
      'notificationSound': notificationSound.name,
      'notificationVibration': notificationVibration.name,
      'notificationSoundType': notificationSoundType.name,
    };
  }

  factory NotificationSettingModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingModel(
      notification: ListToggleNotification.values.firstWhere((e) => e.name == json['notification'], orElse: () => ListToggleNotification.active),
      notificationSound: ListToggleNotificationSound.values.firstWhere((e) => e.name == json['notificationSound'], orElse: () => ListToggleNotificationSound.deactive),
      notificationVibration: ListToggleNotificationVibration.values.firstWhere((e) => e.name == json['notificationVibration'], orElse: () => ListToggleNotificationVibration.deactive),
      notificationSoundType: ListNotificationSoundType.values.firstWhere((e) => e.name == json['notificationSoundType'], orElse: () => ListNotificationSoundType.system),
    );
  }
}
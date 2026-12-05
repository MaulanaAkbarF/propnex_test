import '../../utilities/functions/convert_response_func.dart';

class ServiceVerificationPayload {
  final int? id;
  final String? type;
  final String? title;
  final String? body;
  final String? description;
  final String? iconUrl;
  final String? clickAction;
  final String? deepLink;
  final String? image;
  final String? priority;
  final String? apnsPriority;

  ServiceVerificationPayload({
    this.id,
    this.type,
    this.title,
    this.body,
    this.description,
    this.iconUrl,
    this.clickAction,
    this.deepLink,
    this.image,
    this.priority,
    this.apnsPriority,
  });

  factory ServiceVerificationPayload.fromJson(Map<String, dynamic> json) => ServiceVerificationPayload(
    id: funcResponseToInt(json["notification_id"]),
    type: funcResponseToString(json["type"]),
    title: funcResponseToString(json["title"]),
    body: funcResponseToString(json["body"]),
    description: funcResponseToString(json["message"] ?? json["body"] ?? ''),
    iconUrl: funcResponseToString(json["icon_url"]),
    clickAction: funcResponseToString(json["click_action"]),
    deepLink: funcResponseToString(json["deep_link"]),
    image: funcResponseToString(json["image"]),
    priority: funcResponseToString(json["priority"]),
    apnsPriority: funcResponseToString(json["apns-priority"]),
  );

  Map<String, dynamic> toJson() => {
    "notification_id": id,
    "type": type,
    "title": title,
    "body": body,
    "message": description,
    "icon_url": iconUrl,
    "click_action": clickAction,
    "deep_link": deepLink,
    "image": image,
    "priority": priority,
    "apns-priority": apnsPriority,
  };
}
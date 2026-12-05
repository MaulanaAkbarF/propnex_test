import '../../utilities/functions/convert_func/convert_global_func.dart';
import '../../utilities/functions/convert_response_func.dart';

class UserAuth {
  String? token;
  User user;

  UserAuth({
    this.token,
    required this.user,
  });

  factory UserAuth.fromJson(Map<String, dynamic> json) => UserAuth(
    token: json["token"],
    user: User.fromJson(json["user"]),
  );

  Map<String, dynamic> toJson() => {
    "token": token,
    "user": user.toJson(),
  };
}

class User {
  final int id;
  final String uuid;
  final String? name;
  final String? email;
  final String? gender;
  final String? phoneNumber;
  final String? address;
  final String? latitude;
  final String? longitude;
  final String? avatarUrl;
  final String? fcmToken;
  final bool? appleAccount;

  User({
    required this.id,
    required this.uuid,
    this.name,
    this.email,
    this.gender,
    this.phoneNumber,
    this.address,
    this.latitude,
    this.longitude,
    this.avatarUrl,
    this.fcmToken,
    this.appleAccount,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: funcResponseToInt(json["id"] ?? json["member_status"]["member_id"]),
    uuid: json["uuid"],
    name: json["name"],
    email: json["email"],
    gender: json["gender"],
    // phoneNumber: json["phone_number"]?.toString() ?? "0",
    phoneNumber: json["phone_number"],
    address: json["address"],
    latitude: funcResponseToString(json["location_lat"]),
    longitude: funcResponseToString(json["location_lng"]),
    avatarUrl: checkValidMainStorageUrl(json["avatar_url"], true),
    fcmToken: json["fcm_token"],
    appleAccount: funcResponseToBool(json["apple_account"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "uuid": uuid,
    "name": name,
    "email": email,
    "gender": gender,
    "phone_number": phoneNumber,
    "address": address,
    "location_lat": latitude,
    "location_lng": longitude,
    "avatar_url": avatarUrl,
    "fcm_token": fcmToken,
    "apple_account": appleAccount,
  };

  User copyWith({
    int? id,
    String? uuid,
    String? name,
    String? email,
    String? gender,
    String? phoneNumber,
    String? address,
    String? latitude,
    String? longitude,
    String? avatarUrl,
    String? fcmToken,
    bool? appleAccount,
  }) {
    return User(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      appleAccount: appleAccount ?? this.appleAccount,
    );
  }
}
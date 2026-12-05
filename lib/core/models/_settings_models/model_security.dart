import '../../constant_values/_setting_value/constant_setting.dart';

class SecuritySettingModel {
  final ListLoginSecurity loginSecurity;

  SecuritySettingModel({
    required this.loginSecurity,
  });

  Map<String, dynamic> toJson() {
    return {
      'loginSecurity': loginSecurity.name,
    };
  }

  factory SecuritySettingModel.fromJson(Map<String, dynamic> json) {
    return SecuritySettingModel(
      loginSecurity: ListLoginSecurity.values.firstWhere((e) => e.name == json['loginSecurity'], orElse: () => ListLoginSecurity.nothing),
    );
  }
}
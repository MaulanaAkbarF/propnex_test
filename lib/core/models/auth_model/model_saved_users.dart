class SavedUsersModel {
  final String name;
  final String phoneNumber;

  SavedUsersModel({
    required this.name,
    required this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone_number': phoneNumber,
    };
  }

  factory SavedUsersModel.fromJson(Map<String, dynamic> json) {
    return SavedUsersModel(
      name: json['name'],
      phoneNumber: json['phone_number'],
    );
  }
}
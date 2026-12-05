import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../constant_values/_setting_value/constant_log_app.dart';
import '../../../models/auth_model/model_saved_users.dart';
import '../../../utilities/functions/add_logs_func.dart';
import '../../../utilities/functions/logger_func.dart';

class SharedPrefSavedUsers {
  static const String savedUsersKey = 'saved_users_key';

  static Future<void> saveNewSavedUser(BuildContext context, String name, String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();

    List<SavedUsersModel> existingUsers = await getNewSavedUsers() ?? [];
    final existingUserIndex = existingUsers.indexWhere((user) => user.phoneNumber == phoneNumber);
    if (existingUserIndex != -1) {
      existingUsers[existingUserIndex] = SavedUsersModel(name: name, phoneNumber: phoneNumber);
    } else {
      existingUsers.add(SavedUsersModel(name: name, phoneNumber: phoneNumber));
    }

    await prefs.setString(savedUsersKey, jsonEncode(existingUsers.map((user) => user.toJson()).toList()));
  }

  static Future<List<SavedUsersModel>?> getNewSavedUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(savedUsersKey);

    if (jsonString == null) return null;

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.where((json) {
        if (json is! Map) return false;
        final phone = json['phone_number'];
        if (phone == null) return false;
        final phoneStr = phone.toString().trim();
        return phoneStr.isNotEmpty && phoneStr.toLowerCase() != 'null';
      }).map((json) => SavedUsersModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e, s) {
      clog('Terjadi masalah saat decoding getNewSavedUsers: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return null;
    }
  }

  static Future<bool> removeSavedUser(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    List<SavedUsersModel> existingUsers = await getNewSavedUsers() ?? [];

    final initialLength = existingUsers.length;
    existingUsers = existingUsers.where((user) => user.phoneNumber != phoneNumber).toList();
    if (initialLength == existingUsers.length) {
      return false;
    }

    try {
      await prefs.setString(savedUsersKey, jsonEncode(existingUsers.map((user) => user.toJson()).toList()));
      return true;
    } catch (e, s) {
      clog('Terjadi masalah saat menghapus SavedUser: $e\n$s');
      await addLogApp(level: ListLogAppLevel.severe.level, title: e.toString(), logs: s.toString());
      return false;
    }
  }
}
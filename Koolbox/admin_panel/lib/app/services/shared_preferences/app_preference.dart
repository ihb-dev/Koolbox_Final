import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

class AppSharedPreference {
  static final AppSharedPreference appSharedPreference = AppSharedPreference._internal();
  static const languageCodeKey = "languageCodeKey";
  static const storedRoleId = "storedRoleId";

  factory AppSharedPreference() {
    return appSharedPreference;
  }

  AppSharedPreference._internal();

  static Future<String> getString(String key) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(key) ?? "";
  }

  static Future<void> setString(String key, String value) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.setString(key, value);
  }

  static Future<void> clearKeyData(String key) async {
    try {
      SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.remove(key);
    } catch (e, stack) {
      developer.log("Error:clearing key data from SharedPreferences:", error: e, stackTrace: stack);
    }
  }
}

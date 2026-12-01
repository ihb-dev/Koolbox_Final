// ignore_for_file: deprecated_member_use

import 'dart:developer' as developer;

import 'package:customer/app/models/currency_model.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GlobalController extends GetxController {
  Future<void> getSettingData() async {
    await FireStoreUtils().getSettings();
    AppThemeData.orange300 = HexColor.fromHex(Constant.appColor ?? '');
  }

  @override
  Future<void> onInit() async {
    await getSettingData();
    notificationInit();
    await getCurrentCurrency();
    super.onInit();
  }
}

Future<void> getCurrentCurrency() async {
  try {
    final value = await FireStoreUtils().getCurrency();
    if (value != null) {
      Constant.currencyModel = value;
    } else {
      Constant.currencyModel = CurrencyModel(
        id: "",
        code: "DZD",
        decimalDigits: 2,
        enable: true,
        name: "Algerian Dinar",
        symbol: "د.ج",
        symbolAtRight: false,
      );
    }
  } catch (e) {
    developer.log("Error fetching currency: $e");
    Constant.currencyModel = CurrencyModel(
      id: "",
      code: "DZD",
      decimalDigits: 2,
      enable: true,
      name: "Algerian Dinar",
      symbol: "د.ج",
      symbolAtRight: false,
    );
  }

  try {
    AppThemeData.orange300 = HexColor.fromHex(Constant.appColor ?? '');
  } catch (e) {
    developer.log("Error setting app color: $e");
  }
}

NotificationService notificationService = NotificationService();

Future<void> notificationInit() async {
  try {
    await notificationService.initInfo();
    String token = await NotificationService.getToken();

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final value = await FireStoreUtils.getUserProfile(
            FireStoreUtils.getCurrentUid()!);
        if (value != null) {
          UserModel userModel = value;
          userModel.fcmToken = token;
          await FireStoreUtils.updateUser(userModel);
        }
      } catch (e) {
        developer.log("Error updating user FCM token: $e");
      }
    }
  } catch (e) {
    developer.log("Error initializing notification: $e");
  }
}

extension HexColor on Color {
  /// Accepts opaque RGB/ARGB hex values with an optional leading "#".
  static Color fromHex(String hexString) {
    try {
      final normalized = hexString.trim().replaceFirst(RegExp(r'^#'), '');
      if (!RegExp(r'^(?:[0-9a-fA-F]{6}|[fF][fF][0-9a-fA-F]{6})$')
          .hasMatch(normalized)) {
        throw FormatException(
            'Expected an opaque 6-digit RGB or 8-digit ARGB color.');
      }

      final colorValue = normalized.length == 6 ? 'ff$normalized' : normalized;
      return Color(int.parse(colorValue, radix: 16));
    } catch (e) {
      developer.log("Invalid hex color: $hexString - Error: $e");
      return AppThemeData.brandPrimary;
    }
  }

  /// Prefixes a hash sign if [leadingHashSign] is set to `true` (default is `true`).
  String toHex({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${alpha.toRadixString(16).padLeft(2, '0')}'
      '${red.toRadixString(16).padLeft(2, '0')}'
      '${green.toRadixString(16).padLeft(2, '0')}'
      '${blue.toRadixString(16).padLeft(2, '0')}';
}

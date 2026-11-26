// ignore_for_file: deprecated_member_use
import 'dart:developer' as developer;
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/currency_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:restaurant/utils/notification_service.dart';

class GlobalSettingController extends GetxController {
  @override
  Future<void> onInit() async {
    super.onInit();
    developer.log("=================1");
    await getSettingData();
    developer.log("=================2");
    await getData();
    developer.log("=================3");
    await getCurrentCurrency();
    developer.log("=================4");
    await notificationInit();
    developer.log("=================5");
  }

  Future<void> getCurrentCurrency() async {
    try {
      final value = await FireStoreUtils().getCurrency();
      if (value != null) {
        Constant.currencyModel = value;
      } else {
        Constant.currencyModel = CurrencyModel(
          id: "",
          code: "USD",
          decimalDigits: 2,
          enable: true,
          name: "US Dollar",
          symbol: "\$",
          symbolAtRight: false,
        );
      }
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log("Error Current Currency:", error: e, stackTrace: stack);
      }
      Constant.currencyModel = CurrencyModel(
        id: "",
        code: "USD",
        decimalDigits: 2,
        enable: true,
        name: "US Dollar",
        symbol: "\$",
        symbolAtRight: false,
      );
    }
  }

  Future<void> getSettingData() async {
    try {
      await FireStoreUtils().getSettings();
      await FireStoreUtils().getPlatFormFeeSetting();
      await FireStoreUtils().getAdminCommission();
      await FireStoreUtils().getPayment();
      await FireStoreUtils().getAiSetting();
      AppThemeData.primary300 = HexColor.fromHex(Constant.appColor.toString());
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log("Error Setting Data:", error: e, stackTrace: stack);
      }
    }
  }

  Future<void> getData() async {
    try {
      final currentUid = FireStoreUtils.getCurrentUid();
      if (currentUid != null) {
        await FireStoreUtils.getOwnerProfile(currentUid);
        final vendorId = Constant.ownerModel?.vendorId;
        if (vendorId != null && vendorId.isNotEmpty) {
          Constant.vendorModel = await FireStoreUtils.getRestaurant(vendorId);
        }
      }
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log("Error getting data:", error: e, stackTrace: stack);
      }
    }
  }

  final NotificationService notificationService = NotificationService();

  Future<void> notificationInit() async {
    try {
      developer.log("notificationInit ▶ START");
      // Most likely hang point: initInfo waits for APNs token on iOS.
      await notificationService.initInfo().timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          developer.log("notificationInit ⏱ initInfo() TIMED OUT after 8s — skipping.");
        },
      );
      developer.log("notificationInit ▶ after initInfo");

      String? token;
      try {
        token = await NotificationService.getToken().timeout(
          const Duration(seconds: 8),
          onTimeout: () {
            developer.log("notificationInit ⏱ getToken() TIMED OUT after 8s.");
            return "";
          },
        );
        if (token.isEmpty) token = null;
      } catch (e) {
        developer.log("notificationInit ✗ getToken threw: $e");
      }
      developer.log("notificationInit ▶ after getToken (token=${token == null ? 'null' : 'present'})");

      final currentUser = FirebaseAuth.instance.currentUser;
      developer.log("notificationInit ▶ currentUser=${currentUser?.uid ?? 'null'}");

      if (currentUser != null) {
        final owner = await FireStoreUtils.getOwnerProfile(FireStoreUtils.getCurrentUid()!);
        developer.log("notificationInit ▶ owner=${owner?.id ?? 'null'}");
        if (owner != null && token != null) {
          owner.fcmToken = token;
          await FireStoreUtils.updateOwner(owner);
          developer.log("notificationInit ▶ owner FCM token saved");
        }
      }
      developer.log("notificationInit ✅ END");
    } catch (e, stack) {
      if (kDebugMode) {
        developer.log("Error Notification Init:", error: e, stackTrace: stack);
      }
    }
  }
}

extension HexColor on Color {
  /// String is in the format "aabbcc" or "ffaabbcc" with an optional leading "#".
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// Prefixes a hash sign if [leadingHashSign] is set to `true` (default is `true`).
  String toHex({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${alpha.toRadixString(16).padLeft(2, '0')}'
      '${red.toRadixString(16).padLeft(2, '0')}'
      '${green.toRadixString(16).padLeft(2, '0')}'
      '${blue.toRadixString(16).padLeft(2, '0')}';
}

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:driver/app/models/driver_user_model.dart';
import 'package:driver/app/models/language_model.dart';
import 'package:driver/app/modules/account_disabled_screen.dart';
import 'package:driver/app/modules/home_screen/views/home_screen_view.dart';
import 'package:driver/app/modules/landing_screen/views/landing_screen_view.dart';
import 'package:driver/app/modules/language_screen/views/language_screen_view.dart';
import 'package:driver/app/modules/permission/views/permission_view.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/services/localization_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/preferences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:driver/app/models/currency_model.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SplashScreenController extends GetxController {
  @override
  Future<void> onInit() async {
    super.onInit();
    await getCurrentCurrency();
    Timer(const Duration(seconds: 3), () => redirectScreen());
  }

  /// Compare two semantic version strings (e.g. "1.2.3")
  /// Returns true if [current] is older than [minimum]
  bool _isVersionOutdated(String current, String minimum) {
    final currentParts =
        current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final minimumParts =
        minimum.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    while (currentParts.length < 3) currentParts.add(0);
    while (minimumParts.length < 3) minimumParts.add(0);

    for (int i = 0; i < 3; i++) {
      if (currentParts[i] < minimumParts[i]) return true;
      if (currentParts[i] > minimumParts[i]) return false;
    }
    return false;
  }

  /// Check if app needs force update. Returns true if update is required.
  Future<bool> _checkForceUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final minVersion = Constant.appMinVersion;

      if (_isVersionOutdated(currentVersion, minVersion)) {
        _showForceUpdateDialog(packageInfo.packageName);
        return true;
      }
    } catch (_) {}
    return false;
  }

  void _showForceUpdateDialog(String packageName) {
    Get.dialog(
      PopScope(
        canPop: false,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: TextCustom(
              title: "Update Required".tr,
              fontSize: 20,
              fontWeight: FontWeight.w700),
          content: TextCustom(
            title:
                "A new version of the app is available. Please update to continue using the app."
                    .tr,
            fontSize: 15,
            maxLine: 3,
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemeData.primary300,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final url = Platform.isIOS
                      ? 'https://apps.apple.com/app/$packageName'
                      : 'https://play.google.com/store/apps/details?id=$packageName';
                  launchUrl(Uri.parse(url),
                      mode: LaunchMode.externalApplication);
                },
                child: TextCustom(
                    title: "Update Now".tr,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppThemeData.primaryWhite),
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> redirectScreen() async {
    try {
      // Check force update first
      final needsUpdate = await _checkForceUpdate();
      if (needsUpdate) return;

      final savedLang = Preferences.getString(Preferences.languageCodeKey);
      developer.log("==== > $savedLang");
      if (savedLang == "null" || savedLang.isEmpty) {
        Get.offAll(() => LanguageScreenView(isFirstTime: true));
        return;
      } else {
        final lang = LanguageModel.fromJson(jsonDecode(savedLang));
        LocalizationService().changeLocale(lang.code ?? "en");
      }

      final bool isLogin = await FireStoreUtils.isLogin();
      if (!isLogin) {
        return Get.offAll(() => LandingScreenView());
      }

      final String currentUid = FireStoreUtils.getCurrentUid();
      final DriverUserModel? driverUserModel =
          await FireStoreUtils.getDriverUserProfile(currentUid);

      if (driverUserModel == null || driverUserModel.active != true) {
        return Get.offAll(() => AccountDisabledScreen());
      }

      final bool permissionGiven = await Constant.isPermissionApplied();
      if (!permissionGiven) {
        return Get.offAll(() => PermissionView());
      }

      Get.offAll(() => HomeScreenView());
    } catch (e, stack) {
      developer.log("Error in redirectScreen", error: e, stackTrace: stack);
      Get.offAll(() => LandingScreenView());
    }
  }

  Future<void> getCurrentCurrency() async {
    try {
      Constant.currencyModel = await FireStoreUtils()
          .getCurrency()
          .timeout(const Duration(seconds: 8));
      if (Constant.currencyModel == null) {
        developer.log("No active currency is configured in Firestore.");
      }
    } catch (e, stack) {
      developer.log("Currency fetch failed", error: e, stackTrace: stack);
    }
  }
}

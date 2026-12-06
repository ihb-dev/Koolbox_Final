// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:restaurant/app/models/language_model.dart';
import 'package:restaurant/app/models/owner_model.dart';
import 'package:restaurant/app/modules/account_disabled_screen.dart';
import 'package:restaurant/app/modules/language_screen/views/language_screen_view.dart';
import 'package:restaurant/app/modules/subscription_plans/views/subscription_plans_view.dart';
import 'package:restaurant/app/routes/app_pages.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/services/localization_service.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:restaurant/utils/notification_service.dart';
import 'package:restaurant/utils/preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class SplashScreenController extends GetxController {
  @override
  Future<void> onInit() async {
    super.onInit();
    Future.delayed(const Duration(seconds: 3), () => redirectScreen());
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
      if (savedLang == "null" || savedLang.isEmpty) {
        Get.offAll(() => LanguageScreenView(isFirstTime: true));
        return;
      } else {
        final lang = LanguageModel.fromJson(jsonDecode(savedLang));
        LocalizationService().changeLocale(lang.code ?? "en");
      }
      bool isLogin = await FireStoreUtils.isLogin();
      if (isLogin == true) {
        OwnerModel? ownerModel = await FireStoreUtils.getOwnerProfile(
            FireStoreUtils.getCurrentUid()!);
        if (ownerModel != null && ownerModel.active == true) {
          if (ownerModel.vendorId != null && ownerModel.vendorId!.isNotEmpty) {
            try {
              final restaurant =
                  await FireStoreUtils.getRestaurant(ownerModel.vendorId!);
              Constant.vendorModel = restaurant;
              if (restaurant != null && restaurant.active == true) {
                bool needSubscription =
                    Constant.checkSubscriptionExpiredOrNot(ownerModel);
                if (needSubscription) {
                  Get.offAll(() => SubscriptionPlansView(isFromProfile: false));
                } else {
                  Get.offAllNamed(Routes.DASHBOARD_SCREEN);
                  checkNotificationRedirect();
                }
              } else {
                Get.offAll(AccountDisabledScreen());
              }
            } catch (e) {
              developer.log("Error fetching restaurant: $e");
              Get.offAll(AccountDisabledScreen());
            }
          } else {
            bool needSubscription =
                Constant.checkSubscriptionExpiredOrNot(ownerModel);
            if (needSubscription) {
              Get.offAll(() => SubscriptionPlansView(isFromProfile: false));
            } else {
              Get.offAllNamed(Routes.DASHBOARD_SCREEN);
              checkNotificationRedirect();
            }
          }
        } else {
          Get.offAll(AccountDisabledScreen());
        }
      } else {
        Get.offAllNamed(Routes.LANDING_SCREEN);
      }
    } catch (e, stack) {
      developer.log("Error in SplashScreenController: $e",
          error: e, stackTrace: stack);
      Get.offAllNamed(Routes.LANDING_SCREEN);
    }
  }

  Future<void> checkNotificationRedirect() async {
    bool hasNotification =
        Preferences.getBoolean(Preferences.notificationPlayload);

    if (!hasNotification) return;

    String data = Preferences.getString(Preferences.notificationData);
    if (data.isEmpty) return;

    Map<String, dynamic> payload = jsonDecode(data);

    // clear stored data
    await Preferences.setBoolean(Preferences.notificationPlayload, false);
    await Preferences.setString(Preferences.notificationData, '');

    // ensure UI & routes are ready
    await Future.delayed(const Duration(milliseconds: 500));

    NotificationService().handleMessageClick(payload: payload);
  }
}

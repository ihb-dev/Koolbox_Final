// ignore_for_file: depend_on_referenced_packages, unnecessary_import

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:customer/app/models/language_model.dart';
import 'package:customer/app/modules/account_disabled_screen.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/language_screen/views/language_screen_view.dart';
import 'package:customer/app/modules/signup_screen/views/enter_location_view.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/global_controller.dart';
import 'package:customer/services/localization_service.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

class SplashScreenController extends GetxController {
  @override
  Future<void> onInit() async {
    await getCurrentCurrency();
    Timer(
      const Duration(seconds: 3),
      () {
        redirectScreen();
      },
    );
    super.onInit();
  }

  Future<void> redirectScreen() async {
    try {
      // Check force update first
      final needsUpdate = await _checkForceUpdate();
      if (needsUpdate) return;

      final savedLang = Preferences.getString(Preferences.languageCodeKey);
      if (savedLang == "null" || savedLang.isEmpty) {
        Get.offAll(() => const LanguageScreenView(isFirstTime: true));
        return;
      } else {
        final lang = LanguageModel.fromJson(jsonDecode(savedLang));
        LocalizationService().changeLocale(lang.code ?? "en");
      }

      bool isLogin = await FireStoreUtils.isLogin();
      if (!isLogin) {
        await FirebaseAuth.instance.signOut();
        Get.to(EnterLocationView(isRedirectDashboard: true));
        return;
      }

      Constant.userModel = await FireStoreUtils.getUserProfile(FireStoreUtils.getCurrentUid()!);
      if (Constant.userModel == null) {
        await FirebaseAuth.instance.signOut();
        Get.to(EnterLocationView(isRedirectDashboard: true));
        return;
      }

      if (Constant.userModel!.isActive != true) {
        Get.offAll(const AccountDisabledScreen());
        return;
      }

      if (Constant.userModel!.addAddresses == null || Constant.userModel!.addAddresses!.isEmpty) {
        Get.to(EnterLocationView(isRedirectDashboard: true));
        return;
      }

      Get.offAll(const DashboardScreenView());
    } catch (e, stack) {
      developer.log("Error in redirectScreen: ", error: e, stackTrace: stack);
      Get.to(EnterLocationView(isRedirectDashboard: true));
    }
  }

  /// Compare two semantic version strings (e.g. "1.2.3")
  /// Returns true if [current] is older than [minimum]
  bool _isVersionOutdated(String current, String minimum) {
    final currentParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final minimumParts = minimum.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    // Pad to 3 parts
    while (currentParts.length < 3) currentParts.add(0);
    while (minimumParts.length < 3) minimumParts.add(0);

    for (int i = 0; i < 3; i++) {
      if (currentParts[i] < minimumParts[i]) return true;
      if (currentParts[i] > minimumParts[i]) return false;
    }
    return false; // equal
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: TextCustom(title: "Update Required".tr, fontSize: 20, fontWeight: FontWeight.w700),
          content: TextCustom(title: "A new version of the app is available. Please update to continue using the app.".tr, fontSize: 15, maxLine: 3),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemeData.orange300,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final url = Platform.isIOS ? 'https://apps.apple.com/app/$packageName' : 'https://play.google.com/store/apps/details?id=$packageName';
                  launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                },
                child: TextCustom(title: "Update Now".tr, fontSize: 16, fontWeight: FontWeight.w600, color: AppThemeData.primaryWhite),
              ),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }
}

// ignore_for_file: depend_on_referenced_packages, unnecessary_import

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:customer/app/models/language_model.dart';
import 'package:customer/app/modules/account_disabled_screen.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/language_screen/views/language_screen_view.dart';
import 'package:customer/app/modules/login_screen/views/login_screen_view.dart';
import 'package:customer/app/modules/signup_screen/views/signup_screen_view.dart';
import 'package:customer/app/models/user_model.dart';
import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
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
        Get.offAll(() => LanguageScreenView(isFirstTime: true));
        return;
      } else {
        final lang = LanguageModel.fromJson(jsonDecode(savedLang));
        LocalizationService().changeLocale(lang.code ?? "en");
      }

      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        final saved = Preferences.getString(Preferences.selectedAddressKey);
        if (saved.isNotEmpty) {
          try {
            final address = AddAddressModel.fromJson(
                jsonDecode(saved) as Map<String, dynamic>);
            if (address.location?.latitude != null &&
                address.location?.longitude != null) {
              Constant.currentLocation.value = address;
              Get.offAll(() => DashboardScreenView());
              return;
            }
          } catch (_) {
            // Malformed local data is not a usable address.
          }
        }
        Get.offAll(() => EnterLocationView(isRedirectDashboard: true));
        return;
      }

      // Only a confirmed server-side absence is eligible for profile repair.
      // An offline or denied read must not sign the user out or create data.
      final snapshot = await FireStoreUtils.fireStore
          .collection(CollectionName.customers)
          .doc(authUser.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 15));
      if (FirebaseAuth.instance.currentUser?.uid != authUser.uid) return;
      final data = snapshot.data();
      if (!snapshot.exists) {
        if (authUser.providerData.any((p) => p.providerId == 'password')) {
          Get.offAll(() => SignupScreenView(), arguments: {
            'type': Constant.emailLoginType,
            'email': authUser.email ?? '',
          });
        } else {
          Get.offAll(() => LoginScreenView());
        }
        return;
      }
      if (data == null) throw StateError('Customer profile is empty.');
      final profile = UserModel.fromJson(data);
      Constant.userModel = profile;
      if (profile.isActive != true) {
        Get.offAll(() => AccountDisabledScreen());
        return;
      }
      final addresses = profile.addAddresses ?? [];
      final valid = addresses
          .where((a) =>
              a.location?.latitude != null && a.location?.longitude != null)
          .toList();
      if (valid.isNotEmpty) {
        Constant.currentLocation.value = valid
            .firstWhere((a) => a.isDefault == true, orElse: () => valid.first);
      }
      // Do not force returning signed-in users to choose a location again.
      Get.offAll(() => DashboardScreenView());
    } catch (e, stack) {
      developer.log("Error in redirectScreen: ", error: e, stackTrace: stack);
      Get.offAll(() => LoginScreenView());
    }
  }

  /// Compare two semantic version strings (e.g. "1.2.3")
  /// Returns true if [current] is older than [minimum]
  bool _isVersionOutdated(String current, String minimum) {
    final currentParts =
        current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final minimumParts =
        minimum.split('.').map((e) => int.tryParse(e) ?? 0).toList();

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
              maxLine: 3),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemeData.orange300,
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
}

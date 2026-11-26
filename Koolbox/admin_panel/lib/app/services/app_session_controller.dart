// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/models/employee_model.dart';
import 'package:admin_panel/app/models/language_model.dart';
import 'package:admin_panel/app/services/shared_preferences/app_preference.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// App-wide session controller.
///
/// Holds the data the global app-bar (`LanguagePopUp` + `ProfilePopUp`)
/// depends on — currently the signed-in employee profile and the
/// selectable language list. Registered as a **permanent** Get instance
/// at app start so it survives every route navigation and the app-bar
/// never has to refetch profile / languages on each screen change.
///
/// Previously these were read off `DashboardScreenController`, which is
/// route-scoped: leaving the dashboard disposed it, so re-entering a new
/// screen reinstantiated the controller and re-ran a full `getData()` —
/// the user saw the language label and admin name "flash" on every
/// navigation. This controller exists purely to break that link.
class AppSessionController extends GetxController {
  /// Currently signed-in employee profile.
  Rx<EmployeeModel> employee = EmployeeModel().obs;

  /// All languages known to the app, fetched once from Firestore.
  RxList<LanguageModel> languageList = <LanguageModel>[].obs;

  /// The language selected by the admin (or the system default).
  Rx<LanguageModel> selectedLanguage = LanguageModel().obs;

  /// True once both `employee` and `languageList` have been populated at
  /// least once. Used by header widgets to render placeholders without
  /// triggering reloads.
  final RxBool isReady = false.obs;

  bool _profileLoaded = false;
  bool _languagesLoaded = false;

  StreamSubscription<User?>? _authSub;

  @override
  void onInit() {
    super.onInit();
    // Languages are not user-scoped — load them once at startup.
    loadLanguages();

    // Currency model is force-unwrapped by `Constant.amountShow` and
    // `Constant.calculateFinalAmount`. Load it eagerly here so every
    // detail / list screen can format prices regardless of which route
    // the admin landed on first.
    if (Constant.currencyModel == null) {
      Constant.getCurrencyData();
    }

    // Profile depends on the signed-in user. The controller is
    // registered as `permanent: true` in `main()` BEFORE login, so the
    // first `loadEmployeeProfile()` call sees an empty UID and bails.
    // Subscribing to auth state changes guarantees the profile loads
    // (or clears) the moment the admin signs in / out — no matter
    // which login path was used or which screen the navigation lands on.
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        loadEmployeeProfile(force: true);
      } else {
        // Logged out — wipe the cached profile so the next sign-in
        // doesn't briefly flash the previous admin's name.
        employee.value = EmployeeModel();
        _profileLoaded = false;
        isReady.value = false;
      }
    });

    // Cover the case where the user is *already* signed in when the
    // controller starts (warm refresh / persisted session) — the
    // authStateChanges stream emits async, so don't wait for it.
    if (FirebaseAuth.instance.currentUser != null) {
      loadEmployeeProfile();
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }

  /// Synchronously seed the cached profile.
  ///
  /// Login flows that already have an `EmployeeModel` in hand can call
  /// this to update the global app-bar instantly, instead of waiting on
  /// the auth-state listener to round-trip through Firestore again.
  void seedEmployee(EmployeeModel value) {
    employee.value = value;
    _profileLoaded = true;
    _markReadyIfDone();
  }

  /// Fetches the signed-in admin's profile.
  ///
  /// Idempotent — pass `force: true` to bust the cache (e.g. after the
  /// admin updates their own profile and we need the new avatar / name).
  Future<void> loadEmployeeProfile({bool force = false}) async {
    if (_profileLoaded && !force) return;
    try {
      final uid = FireStoreUtils.getCurrentUid();
      if (uid.isEmpty) return;
      final profile = await FireStoreUtils.getAdminProfile(uid);
      if (profile != null) {
        employee.value = profile;
        _profileLoaded = true;
        _markReadyIfDone();
      }
    } catch (e) {
      log("AppSessionController.loadEmployeeProfile error: $e");
    }
  }

  /// Fetches the language list and applies the saved / default locale.
  ///
  /// Same idempotency rule as `loadEmployeeProfile` — pass `force: true`
  /// to refetch (admin tooling rarely needs this).
  Future<void> loadLanguages({bool force = false}) async {
    if (_languagesLoaded && !force) return;
    try {
      final list = await FireStoreUtils.getLanguage();
      if (list.isEmpty) return;
      languageList.value = list;

      final pref = await AppSharedPreference.getString(
        AppSharedPreference.languageCodeKey,
      );

      LanguageModel selected;
      if (pref.isNotEmpty) {
        // User-picked language always wins.
        selected = LanguageModel.fromJson(jsonDecode(pref));
      } else {
        // First run — fall back to whichever language Firestore flags
        // as default (or the first entry in the list).
        selected = list.firstWhere(
          (l) => l.defaultLanguage == true,
          orElse: () => list.first,
        );
        await AppSharedPreference.setString(
          AppSharedPreference.languageCodeKey,
          jsonEncode(selected.toJson()),
        );
      }

      selectedLanguage.value = selected;
      Get.updateLocale(Locale(selected.code ?? "en"));
      _languagesLoaded = true;
      _markReadyIfDone();
    } catch (e) {
      log("AppSessionController.loadLanguages error: $e");
    }
  }

  /// Persists the admin's language pick and applies it globally.
  Future<void> changeLanguage(LanguageModel value) async {
    selectedLanguage.value = value;
    final code = value.code ?? 'en';
    Get.updateLocale(Locale(code));
    await AppSharedPreference.setString(
      AppSharedPreference.languageCodeKey,
      jsonEncode(value.toJson()),
    );
  }

  void _markReadyIfDone() {
    if (_profileLoaded && _languagesLoaded) isReady.value = true;
  }
}

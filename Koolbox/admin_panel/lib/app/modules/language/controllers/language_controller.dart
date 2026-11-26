// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'package:admin_panel/app/services/shared_preferences/app_preference.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/language_model.dart';
import 'package:admin_panel/app/modules/dashboard_screen/controllers/dashboard_screen_controller.dart';
import 'package:admin_panel/app/services/app_session_controller.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';

class LanguageController extends GetxController {
  RxString title = "Language".tr.obs;
  Rx<LanguageModel> languageModel = LanguageModel().obs;
  Rx<TextEditingController> languageController = TextEditingController().obs;
  Rx<TextEditingController> codeController = TextEditingController().obs;
  RxBool isEditing = false.obs;
  RxBool isLoading = false.obs;
  RxBool isActive = false.obs;
  RxBool isDefault = false.obs;
  RxList<LanguageModel> languageList = <LanguageModel>[].obs;
  DashboardScreenController dashboardScreenController = Get.put(DashboardScreenController());

  /// Permanent app-wide session controller. Refreshed whenever the
  /// language list changes here so the global app-bar's language picker
  /// stays in sync without having to refetch on every screen change.
  final AppSessionController _session = Get.find<AppSessionController>();

  Future<void> _refreshHeaderLanguages() async {
    await _session.loadLanguages(force: true);
  }

  @override
  Future<void> onInit() async {
    isLoading.value = true;
    await getData();
    isLoading.value = false;
    super.onInit();
  }

  Future<void> getData() async {
    try {
      languageList.clear();
      final data = await FireStoreUtils.getLanguage();
      languageList.addAll(data);
    } catch (e) {
      ShowToastDialog.errorToast("Failed to load languages".tr);
    }
  }

  void setDefaultData() {
    languageController.value.clear();
    codeController.value.clear();
    isActive.value = false;
    isDefault.value = false;
    isEditing.value = false;
    languageModel.value = LanguageModel();
  }

  Future<bool> setDefaultLanguage(LanguageModel selectedLang, bool value) async {
    if (!value) {
      final int defaultCount = languageList.where((e) => e.defaultLanguage == true).length;

      if (defaultCount <= 1 && selectedLang.defaultLanguage == true) {
        ShowToastDialog.errorToast(
          "At least one default language is required".tr,
        );
        return false;
      }

      selectedLang.defaultLanguage = false;
      await FireStoreUtils.updateLanguage(selectedLang);
      await dashboardScreenController.getLanguage();
      await _refreshHeaderLanguages();
      await getData();
      return true;
    }

    for (final lang in languageList) {
      if (lang.id == selectedLang.id) {
        lang.defaultLanguage = true;
        lang.active = true;
        await AppSharedPreference.setString(AppSharedPreference.languageCodeKey, jsonEncode(lang.toJson()));
      } else {
        lang.defaultLanguage = false;
      }

      await FireStoreUtils.updateLanguage(lang);
    }

    await dashboardScreenController.getLanguage();
    await _refreshHeaderLanguages();
    await getData();
    return true;
  }

  Future<void> addLanguage() async {
    Constant.waitingLoader();
    try {
      final String id = Constant.getRandomString(20);

      languageModel.value
        ..id = id
        ..name = languageController.value.text
        ..code = codeController.value.text
        ..active = isActive.value
        ..defaultLanguage = isDefault.value;

      await FireStoreUtils.addLanguage(languageModel.value);

      if (languageModel.value.defaultLanguage == true) {
        await setDefaultLanguage(languageModel.value, true);
      } else {
        await dashboardScreenController.getLanguage();
        await _refreshHeaderLanguages();
        await getData();
      }
      Get.back();
      ShowToastDialog.successToast("Language added successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> updateLanguage() async {
    Constant.waitingLoader();
    try {
      languageModel.value
        ..name = languageController.value.text
        ..code = codeController.value.text
        ..active = isActive.value
        ..defaultLanguage = isDefault.value;
      await FireStoreUtils.updateLanguage(languageModel.value);
      if (languageModel.value.defaultLanguage == true) {
        await setDefaultLanguage(languageModel.value, true);
      } else {
        await dashboardScreenController.getLanguage();
        await _refreshHeaderLanguages();
        await getData();
      }
      Get.back();
      ShowToastDialog.successToast("Language updated successfully".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Update failed".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  Future<void> removeLanguage(LanguageModel lang) async {
    if (lang.defaultLanguage == true) {
      ShowToastDialog.errorToast("Default language cannot be deleted".tr);
      return;
    }
    Constant.waitingLoader();
    try {
      await FirebaseFirestore.instance.collection(CollectionName.languages).doc(lang.id).delete();

      await getData();

      await dashboardScreenController.getLanguage();
      await _refreshHeaderLanguages();

      Get.back();

      ShowToastDialog.successToast("Language removed".tr);
    } catch (e) {
      ShowToastDialog.errorToast("Something went wrong".tr);
    } finally {
      ShowToastDialog.closeLoader();
    }
  }

  @override
  void onClose() {
    languageController.value.dispose();
    codeController.value.dispose();
    super.onClose();
  }
}

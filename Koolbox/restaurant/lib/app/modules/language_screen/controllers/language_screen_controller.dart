import 'dart:ui';

import 'package:get/get.dart';
import 'package:restaurant/app/models/language_model.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:restaurant/utils/preferences.dart';

import '../../../../themes/app_theme_data.dart' show AppThemeData;

class LanguageScreenController extends GetxController {
  RxBool isLoading = false.obs;

  RxList<LanguageModel> languageList = <LanguageModel>[].obs;
  Rx<LanguageModel> selectedLanguage = LanguageModel().obs;

  RxList<Color> lightModeColors = [
    AppThemeData.secondary50,
    AppThemeData.green50,
    AppThemeData.info50,
    AppThemeData.pending50
  ].obs;

  RxList<Color> darkModeColors = [
    AppThemeData.secondary600,
    AppThemeData.green600,
    AppThemeData.info600,
    AppThemeData.pending600
  ].obs;

  RxList<Color> activeColor = [
    AppThemeData.secondary300,
    AppThemeData.success300,
    AppThemeData.info300,
    AppThemeData.pending300
  ].obs;

  RxList<Color> textColorLightMode = [
    AppThemeData.secondary400,
    AppThemeData.success400,
    AppThemeData.info400,
    AppThemeData.pending400
  ].obs;

  RxList<Color> textColorDarkMode = [
    AppThemeData.secondary200,
    AppThemeData.success200,
    AppThemeData.info200,
    AppThemeData.pending200
  ].obs;

  @override
  void onInit() {
    getLanguage();
    super.onInit();
  }

  Future<void> getLanguage() async {
    final data = await FireStoreUtils.getLanguage();
    languageList.assignAll(data);
    languageList.sort((a, b) {
      if (a.defaultLanguage == true) return -1;
      if (b.defaultLanguage == true) return 1;
      return 0;
    });
    final savedLang = Preferences.getString(Preferences.languageCodeKey);

    // ✅ FIRST TIME (NO LANGUAGE SAVED)
    if (savedLang.isEmpty) {
      // ✅ SAFE DEFAULT CHECK
      final defaultLang = languageList.firstWhere(
        (e) => e.defaultLanguage == true,
        orElse: () => languageList.first,
      );

      selectedLanguage.value = defaultLang;
    }

    // ✅ LANGUAGE ALREADY SAVED
    else {
      final temp = Constant.getLanguage();

      final matched = languageList.firstWhere(
        (e) => e.id == temp.id,
        orElse: () => languageList.first,
      );

      selectedLanguage.value = matched;
    }

    isLoading.value = false;
  }
}

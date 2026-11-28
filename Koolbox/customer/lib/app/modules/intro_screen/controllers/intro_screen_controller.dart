// ignore_for_file: unnecessary_overrides

import 'package:customer/app/models/onboarding_model.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IntroScreenController extends GetxController {
  PageController pageController = PageController();
  RxInt currentPage = 0.obs;
  RxBool isLoading = true.obs;
  RxList<OnboardingScreenModel> onboardingList = <OnboardingScreenModel>[].obs;

  @override
  void onInit() {
    getOnboarding();
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> getOnboarding() async {
    isLoading.value = true;
    try {
      final onboarding = await FireStoreUtils.getOnboardingDataList();
      onboardingList.value =
          onboarding.isEmpty ? _fallbackOnboarding() : onboarding;
    } catch (error) {
      debugPrint("Error fetching onboarding data: $error");
      // Never leave the intro screen blank: fall back to built-in pages.
      onboardingList.value = _fallbackOnboarding();
    } finally {
      isLoading.value = false;
    }
  }

  List<OnboardingScreenModel> _fallbackOnboarding() {
    return [
      OnboardingScreenModel(
        id: "1",
        title: "Welcome to Koolbox",
        description:
            "Order your favourite meals from the best restaurants around you.",
        lightModeImage: "assets/images/landing_page.png",
        darkModeImage: "assets/images/landing_page.png",
      ),
      OnboardingScreenModel(
        id: "2",
        title: "Fast & fresh delivery",
        description:
            "Track your order live and get it delivered right to your door.",
        lightModeImage: "assets/images/food.png",
        darkModeImage: "assets/images/food.png",
      ),
    ];
  }
}

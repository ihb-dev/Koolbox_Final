import 'package:customer/app/models/onboarding_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/intro_screen_controller.dart';
import 'widgets/intro_page_view.dart';

class IntroScreenView extends StatelessWidget {
  const IntroScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
        init: IntroScreenController(),
        builder: (controller) {
          return Obx(
            () => Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                body: controller.onboardingList.isEmpty
                    ? const Center(
                        child:
                            CircularProgressIndicator(color: Color(0xFFFF790F)),
                      )
                    : PageView.builder(
                        controller: controller.pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: controller.onboardingList.length,
                        onPageChanged: (index) {
                          controller.currentPage.value = index;
                        },
                        itemBuilder: (context, index) {
                          OnboardingScreenModel item =
                              controller.onboardingList[index];
                          return IntroScreenPage(
                            title: item.title!,
                            body: item.description!,
                            textColor: Theme.of(context).colorScheme.onSurface,
                            image: item.lightModeImage!,
                            imageDarkMode: item.darkModeImage!,
                          );
                        })),
          );
        });
  }
}

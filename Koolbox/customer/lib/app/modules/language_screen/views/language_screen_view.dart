import 'dart:convert';
import 'package:customer/app/models/language_model.dart';
import 'package:customer/app/modules/intro_screen/views/intro_screen_view.dart';
import 'package:customer/app/modules/language_screen/controllers/language_screen_controller.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/services/localization_service.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/preferences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class LanguageScreenView extends GetView {
  final bool isFirstTime;

  const LanguageScreenView({super.key, this.isFirstTime = false});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<LanguageScreenController>(
        init: LanguageScreenController(),
        builder: (controller) {
          return Scaffold(
            appBar: isFirstTime
                ? null
                : UiInterface.customAppBar(context, themeChange, "",
                    backgroundColor: Colors.transparent),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: RoundShapeButton(
                    title: isFirstTime
                        ? (controller.selectedLanguage.value.code == 'ar'
                            ? 'التالي'
                            : controller.selectedLanguage.value.code == 'fr'
                                ? 'Suivant'
                                : 'Next')
                        : "Save".tr,
                    buttonColor: AppThemeData.orange300,
                    buttonTextColor: AppThemeData.primaryWhite,
                    onTap: () async {
                      LocalizationService().changeLocale(
                        controller.selectedLanguage.value.code.toString(),
                      );
                      await Preferences.setString(
                        Preferences.languageCodeKey,
                        jsonEncode(
                          controller.selectedLanguage.value.toJson(),
                        ),
                      );

                      ShowToastDialog.showToast(
                        "Language Changed Successfully.".tr,
                      );

                      if (isFirstTime) {
                        Get.offAll(() => IntroScreenView());
                      } else {
                        Get.back();
                      }
                    },
                    size: Size(
                      MediaQuery.of(context).size.width - 32,
                      52,
                    ),
                  ),
                ),
              ),
            ),
            body: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: 16, vertical: isFirstTime ? 48 : 24),
              child: Column(
                children: [
                  buildTopWidget(
                      context,
                      "Select Language".tr,
                      "Choose your preferred language for the app interface."
                          .tr),
                  spaceH(height: 32),
                  Expanded(
                    child: controller.isLoading.value
                        ? Constant.loader()
                        : GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 2.5),
                            itemCount: controller.languageList.length,
                            itemBuilder: (context, index) {
                              final bgColor = themeChange.isDarkTheme()
                                  ? controller.darkModeColors[
                                      index % controller.darkModeColors.length]
                                  : controller.lightModeColors[index %
                                      controller.lightModeColors.length];
                              return Obx(
                                () => Container(
                                  padding: EdgeInsets.only(left: 12),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                      child: RadioGroup<LanguageModel>(
                                    groupValue:
                                        controller.selectedLanguage.value,
                                    onChanged: (value) {
                                      controller.selectedLanguage.value =
                                          value!;
                                    },
                                    child: RadioListTile(
                                      dense: true,
                                      value: controller.languageList[index],
                                      contentPadding: EdgeInsets.zero,
                                      controlAffinity:
                                          ListTileControlAffinity.trailing,
                                      activeColor: controller.activeColor[
                                          index %
                                              controller.activeColor.length],
                                      title: TextCustom(
                                        title: controller
                                            .languageList[index].name
                                            .toString(),
                                        textAlign: TextAlign.start,
                                        fontSize: 16,
                                        color: themeChange.isDarkTheme()
                                            ? controller.textColorDarkMode[
                                                index %
                                                    controller.textColorDarkMode
                                                        .length]
                                            : controller.textColorLightMode[
                                                index %
                                                    controller
                                                        .textColorLightMode
                                                        .length],
                                        fontFamily: FontFamily.medium,
                                      ),
                                    ),
                                  )),
                                ),
                              );
                            }),
                  ),
                ],
              ),
            ),
          );
        });
  }
}

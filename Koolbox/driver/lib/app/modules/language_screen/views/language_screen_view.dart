import 'dart:convert';

import 'package:driver/app/models/language_model.dart';
import 'package:driver/app/modules/intro_screen/views/intro_screen_view.dart';
import 'package:driver/app/modules/language_screen/controllers/language_screen_controller.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/services/localization_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/preferences.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

class LanguageScreenView extends GetView<LanguageScreenController> {
  final bool isFirstTime;

  const LanguageScreenView({super.key, this.isFirstTime = false});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<LanguageScreenController>(
      init: LanguageScreenController(),
      builder: (controller) {
        return Container(
          width: Responsive.width(100, context),
          height: Responsive.height(100, context),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  stops: const [0.1, 0.3],
                  colors: themeChange.isDarkTheme()
                      ? [const Color(0xff01190B), const Color(0xff1C1C22)]
                      : [const Color(0xffE6FEF1), const Color(0xffFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: isFirstTime
                  ? null
                  : AppBar(
                      backgroundColor: Colors.transparent,
                      surfaceTintColor: Colors.transparent,
                      automaticallyImplyLeading: false,
                      title: Padding(
                        padding: paddingEdgeInsets(horizontal: 0, vertical: 34),
                        child: GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey900
                                  : AppThemeData.grey100,
                            ),
                            height: 34,
                            width: 34,
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                            ),
                          ),
                        ),
                      ),
                    ),
              bottomNavigationBar: Padding(
                padding: paddingEdgeInsets(vertical: 8, horizontal: 16),
                child: RoundShapeButton(
                  title: "Save".tr,
                  buttonColor: AppThemeData.primary300,
                  buttonTextColor: AppThemeData.primaryWhite,
                  onTap: () async {
                    LocalizationService().changeLocale(
                        controller.selectedLanguage.value.code.toString());
                    await Preferences.setString(
                      Preferences.languageCodeKey,
                      jsonEncode(controller.selectedLanguage.value.toJson()),
                    );

                    ShowToastDialog.showToast(
                        "Language Changed Successfully.".tr);

                    if (isFirstTime) {
                      Get.offAll(() => IntroScreenView());
                    } else {
                      Get.back();
                    }
                  },
                  size: Size(Responsive.width(45, context), 52),
                ),
              ),
              body: Padding(
                padding: paddingEdgeInsets(vertical: isFirstTime ? 48 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: "Select Language".tr,
                      fontSize: 28,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey1000,
                      fontFamily: FontFamily.bold,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 2),
                    TextCustom(
                      title:
                          "Choose your preferred language for the app interface."
                              .tr,
                      fontSize: 16,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      fontFamily: FontFamily.regular,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 32),
                    controller.isLoading.value
                        ? Constant.loader()
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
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
                                        fontSize: 16,
                                        textAlign: TextAlign.start,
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
                            })
                  ],
                ),
              )),
        );
      },
    );
  }
}

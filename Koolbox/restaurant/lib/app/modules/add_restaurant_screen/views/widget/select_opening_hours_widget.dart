// ignore_for_file: must_be_immutable, deprecated_member_use, depend_on_referenced_packages, use_super_parameters, use_build_context_synchronously

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/add_restaurant_screen/controllers/add_restaurant_screen_controller.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_field_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import '../../../../../constant_widgets/round_shape_button.dart';
import '../../../../../themes/screen_size.dart';

class SelectOpeningHoursWidget extends GetView<AddRestaurantScreenController> {
  const SelectOpeningHoursWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<AddRestaurantScreenController>(
      builder: (controller) {
        controller.validateOpeningHours();
        return Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: paddingEdgeInsets(),
              child: Form(
                key: controller.selectOpeningHoursFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      textAlign: TextAlign.start,
                      title: "Select Opening Hours".tr,
                      fontSize: 28,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey1000,
                      fontFamily: FontFamily.bold,
                    ),
                    spaceH(height: 2),
                    TextCustom(
                      textAlign: TextAlign.start,
                      title:
                          "Choose the days and times your restaurant is open for business."
                              .tr,
                      fontSize: 16,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      fontFamily: FontFamily.regular,
                    ),
                    spaceH(height: 32),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 7,
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextCustom(
                                  title: controller.getWeekDay(index).tr,
                                  fontSize: 16,
                                  fontFamily: FontFamily.medium,
                                ),
                                Obx(() => SizedBox(
                                      height: 26,
                                      child: FittedBox(
                                        child: CupertinoSwitch(
                                          activeTrackColor:
                                              AppThemeData.primary300,
                                          value: controller
                                              .daySwitches[index].value,
                                          onChanged: (value) {
                                            controller.toggleDaySwitch(index);
                                          },
                                        ),
                                      ),
                                    ))
                              ],
                            ),
                            Obx(() => Row(
                                  children: [
                                    // Opening
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          if (controller
                                              .daySwitches[index].value) {
                                            controller.selectOpeningHour(index);
                                          } else {
                                            ShowToastDialog.toast(
                                                "Please on the switch for pick time"
                                                    .tr);
                                          }
                                        },
                                        child: TextFieldWidget(
                                          validator: (value) => controller
                                                  .daySwitches[index].value
                                              ? (value != null &&
                                                      value.isNotEmpty)
                                                  ? null
                                                  : "This field required".tr
                                              : null,
                                          title: "Opening Hours".tr,
                                          hintText: "00:00",
                                          enable: false,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey900
                                              : AppThemeData.grey100,
                                          controller: controller
                                              .openingHoursController[index],
                                          suffix: SvgPicture.asset(
                                            "assets/icons/ic_clock.svg",
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey600
                                                : AppThemeData.grey400,
                                          ),
                                          onPress: () {},
                                        ),
                                      ),
                                    ),
                                    spaceW(width: 16),
                                    // Closing
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          if (controller
                                              .daySwitches[index].value) {
                                            controller.selectClosingHour(index);
                                          } else {
                                            ShowToastDialog.toast(
                                                "Please on the switch for pick time"
                                                    .tr);
                                          }
                                        },
                                        child: TextFieldWidget(
                                          validator: (value) => controller
                                                  .daySwitches[index].value
                                              ? (value != null &&
                                                      value.isNotEmpty)
                                                  ? null
                                                  : "This field required".tr
                                              : null,
                                          title: "Closing Hours".tr,
                                          hintText: "00:00",
                                          enable: false,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey900
                                              : AppThemeData.grey100,
                                          controller: controller
                                              .closingHoursController[index],
                                          suffix: SvgPicture.asset(
                                            "assets/icons/ic_clock.svg",
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey600
                                                : AppThemeData.grey400,
                                          ),
                                          onPress: () {},
                                        ),
                                      ),
                                    ),
                                  ],
                                )),
                            spaceH(),
                            Divider(
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey600
                                    : AppThemeData.grey400),
                            spaceH(),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: paddingEdgeInsets(vertical: 8),
            child: Obx(() {
              return RoundShapeButton(
                title: "Next".tr,
                buttonColor: controller.isAllOpeningHoursSelected.value
                    ? AppThemeData.primary300
                    : (themeChange.isDarkTheme()
                        ? AppThemeData.grey800
                        : AppThemeData.grey200),
                buttonTextColor: controller.isAllOpeningHoursSelected.value
                    ? AppThemeData.grey50
                    : AppThemeData.grey500,
                onTap: () async {
                  if (controller.selectOpeningHoursFormKey.currentState!
                      .validate()) {
                    controller.validateOpeningHours();
                    if (!controller.isAllOpeningHoursSelected.value) {
                      ShowToastDialog.toast(
                          "Please select at least one valid opening and closing hour."
                              .tr);
                      return;
                    }
                    await controller.openingHoursEntries();
                    controller.saveData();
                    controller.editPage.value = "";
                  }
                },
                size: Size(358, ScreenSize.height(6, context)),
              );
            }),
          ),
        );
      },
    );
  }
}

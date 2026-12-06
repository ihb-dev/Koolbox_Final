// ignore_for_file: deprecated_member_use

import 'dart:developer';

import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/custom_dialog_box.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import 'package:restaurant/themes/screen_size.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';

import '../../../../themes/app_fonts.dart';
import '../controllers/driver_order_assign_controller.dart';

class DriverOrderAssignView extends GetView<DriverOrderAssignController> {
  const DriverOrderAssignView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: DriverOrderAssignController(),
      builder: (controller) {
        return Container(
          width: responsive_ui.Responsive.width(100, context),
          height: responsive_ui.Responsive.height(100, context),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  stops: const [0.1, 0.3],
                  colors: themeChange.isDarkTheme()
                      ? [const Color(0xff1C1C22), const Color(0xff1C1C22)]
                      : [const Color(0xffFDE7E7), const Color(0xffFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: UiInterface.customAppBar(
              backgroundColor: Colors.transparent,
              context,
              themeChange,
              "".tr,
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: paddingEdgeInsets(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: "Assign Driver".tr,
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
                          "You can assign orders to drivers created by your restaurant. Select the driver of your choice to continue."
                              .tr,
                      fontSize: 16,
                      maxLine: 3,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      fontFamily: FontFamily.regular,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 24),
                    TextCustom(
                      title: "Selected Driver".tr,
                      fontSize: 16,
                      maxLine: 1,
                      fontFamily: FontFamily.medium,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 12),
                    Obx(
                      () {
                        if (controller.isLoading.value) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (controller.driverList.isEmpty) {
                          return NoDataView(
                              themeChange: themeChange,
                              title: "No drivers found".tr);
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: controller.driverList.length,
                          itemBuilder: (context, index) {
                            final driver = controller.driverList[index];
                            return Obx(
                              () => RadioGroup<DriverUserModel>(
                                groupValue: controller.driver.value,
                                onChanged: (value) {
                                  if (driver.status == 'busy') {
                                    ShowToastDialog.toast(
                                        "Driver is Busy, Please Select Another Driver."
                                            .tr);
                                  } else {
                                    controller.driver.value = value!;
                                  }
                                },
                                child: RadioListTile<DriverUserModel>(
                                  value: driver,
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  contentPadding: EdgeInsets.zero,
                                  activeColor: AppThemeData.primary300,
                                  title: Row(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey900
                                              : AppThemeData.grey50,
                                        ),
                                        height: 46,
                                        width: 46,
                                        child: Center(
                                          child: SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: SvgPicture.asset(
                                              "assets/icons/ic_selfdelivery.svg",
                                              color: AppThemeData.pending400,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: TextCustom(
                                                title: driver.fullNameString(),
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.primaryWhite
                                                    : AppThemeData.primaryBlack,
                                                fontSize: 14,
                                                maxLine: 2,
                                                textAlign: TextAlign.start,
                                                fontFamily: FontFamily.bold,
                                                textOverflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                            spaceW(width: 12),
                                            Container(
                                              padding: paddingEdgeInsets(
                                                  horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                  color: driver.status == 'free'
                                                      ? themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .success600
                                                          : AppThemeData
                                                              .success50
                                                      : themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .danger600
                                                          : AppThemeData
                                                              .danger50,
                                                  borderRadius:
                                                      BorderRadius.circular(4)),
                                              child: TextCustom(
                                                title: driver.status == 'free'
                                                    ? "Available".tr
                                                    : "On Order".tr,
                                                color: driver.status == 'free'
                                                    ? AppThemeData.success300
                                                    : AppThemeData.orange300,
                                                fontSize: 12,
                                                fontFamily: FontFamily.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    )
                  ],
                ),
              ),
            ),
            bottomNavigationBar: Padding(
              padding: paddingEdgeInsets(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                      child: RoundShapeButton(
                    title: "Cancel".tr,
                    buttonColor: themeChange.isDarkTheme()
                        ? AppThemeData.grey1000
                        : AppThemeData.grey100,
                    buttonTextColor: themeChange.isDarkTheme()
                        ? AppThemeData.grey100
                        : AppThemeData.grey900,
                    onTap: () {
                      showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return CustomDialogBox(
                              img: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey900
                                      : AppThemeData.grey50,
                                ),
                                height: 56,
                                width: 56,
                                child: Center(
                                  child: SvgPicture.asset(
                                    "assets/icons/ic_selfdelivery.svg",
                                    color: AppThemeData.pending400,
                                  ),
                                ),
                              ),
                              themeChange: themeChange,
                              title: "No Drivers Available".tr,
                              descriptions:
                                  "All drivers are currently busy or no drivers are available. You can wait or cancel the order."
                                      .tr,
                              positiveString: "Yes, Cancel".tr,
                              negativeString: "No".tr,
                              positiveClick: () async {
                                controller.rejectOrder();
                                Get.back();
                              },
                              negativeClick: () {
                                Navigator.pop(context);
                              },
                              positiveButtonColor: AppThemeData.danger300,
                              negativeButtonColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey1000
                                  : AppThemeData.grey50,
                              positiveButtonTextColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey1000
                                  : AppThemeData.grey50,
                              negativeButtonTextColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                              negativeButtonBorderColor:
                                  themeChange.isDarkTheme()
                                      ? AppThemeData.grey600
                                      : AppThemeData.grey400,
                            );
                          });
                    },
                    size: Size(358, ScreenSize.height(6, context)),
                  )),
                  spaceH(height: 16),
                  Expanded(
                    child: RoundShapeButton(
                      title: "Confirm".tr,
                      buttonColor: AppThemeData.primary300,
                      buttonTextColor: AppThemeData.primaryWhite,
                      onTap: () {
                        if (controller.driver.value.driverId != null &&
                            controller.driver.value.driverId!.isNotEmpty) {
                          log("Driver ID: ${controller.driver.value.driverId}");
                          log("Order ID: ${controller.orderModel.value.id}");
                          controller.selectedDriverOrderAssign(
                              controller.orderModel.value.id.toString(),
                              controller.driver.value.driverId.toString());
                        } else {
                          ShowToastDialog.toast(
                              "Please First Select the Driver..".tr);
                        }
                      },
                      size: Size(358, ScreenSize.height(6, context)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

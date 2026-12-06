// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';
import 'package:restaurant/app/modules/add_driver/views/add_driver_views.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/show_toast_dialogue.dart';
import 'package:restaurant/constant_widgets/no_data_view.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import '../../../../constant_widgets/custom_dialog_box.dart';
import '../../../../constant_widgets/round_shape_button.dart';
import '../../../../themes/app_fonts.dart';
import '../../../../themes/app_theme_data.dart';
import '../../../../themes/common_ui.dart';
import '../../../../themes/screen_size.dart';
import '../../../../utils/dark_theme_provider.dart';
import '../../../widget/global_widgets.dart';
import '../../../widget/text_widget.dart';
import '../controllers/driver_details_controllers.dart';

class DriverDetailsViews extends GetView<DriverDetailsControllers> {
  const DriverDetailsViews({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: DriverDetailsControllers(),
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
                      title: "Driver List".tr,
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
                          "Here you can see all registered drivers and manage their details."
                              .tr,
                      fontSize: 16,
                      maxLine: 2,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                      fontFamily: FontFamily.regular,
                      textAlign: TextAlign.start,
                    ),
                    spaceH(height: 24),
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
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.driverList.length,
                          itemBuilder: (context, index) {
                            final driver = controller.driverList[index];
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey800
                                    : AppThemeData.grey100,
                              ),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            TextCustom(
                                              title: "Name : ".tr,
                                              fontFamily: FontFamily.regular,
                                              textAlign: TextAlign.start,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey900,
                                              fontSize: 16,
                                            ),
                                            Expanded(
                                              child: TextCustom(
                                                title: driver.slug.toString(),
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey500,
                                                fontSize: 14,
                                                textAlign: TextAlign.start,
                                                maxLine: 1,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            TextCustom(
                                              title: "Email : ".tr,
                                              fontFamily: FontFamily.regular,
                                              textAlign: TextAlign.start,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey900,
                                              fontSize: 16,
                                            ),
                                            Expanded(
                                              child: TextCustom(
                                                title: driver.email.toString(),
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey500,
                                                fontSize: 14,
                                                maxLine: 1,
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            TextCustom(
                                              title: "Phone No. : ".tr,
                                              fontFamily: FontFamily.regular,
                                              textAlign: TextAlign.start,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey900,
                                              fontSize: 16,
                                            ),
                                            Expanded(
                                              child: TextCustom(
                                                title:
                                                    "${driver.countryCode} ${driver.phoneNumber}",
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey500,
                                                fontSize: 14,
                                                maxLine: 1,
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            TextCustom(
                                              title: "Model Name : ".tr,
                                              textAlign: TextAlign.start,
                                              fontFamily: FontFamily.regular,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey900,
                                              fontSize: 16,
                                            ),
                                            Expanded(
                                              child: TextCustom(
                                                title: driver
                                                    .driverVehicleDetails!
                                                    .modelName
                                                    .toString(),
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey500,
                                                fontSize: 14,
                                                maxLine: 1,
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            TextCustom(
                                              title: "Vehicle Type : ".tr,
                                              fontFamily: FontFamily.regular,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey900,
                                              fontSize: 16,
                                              textAlign: TextAlign.start,
                                            ),
                                            Expanded(
                                              child: TextCustom(
                                                title: driver
                                                    .driverVehicleDetails!
                                                    .vehicleTypeName
                                                    .toString(),
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey500,
                                                fontSize: 14,
                                                maxLine: 1,
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            TextCustom(
                                              title: "Vehicle Number : ".tr,
                                              fontFamily: FontFamily.regular,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey900,
                                              fontSize: 16,
                                              textAlign: TextAlign.start,
                                            ),
                                            Expanded(
                                              child: TextCustom(
                                                title: driver
                                                    .driverVehicleDetails!
                                                    .vehicleNumber
                                                    .toString(),
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey500,
                                                fontSize: 14,
                                                maxLine: 1,
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 12),
                                        padding: paddingEdgeInsets(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                            color: driver.status == 'free'
                                                ? themeChange.isDarkTheme()
                                                    ? AppThemeData.success600
                                                    : AppThemeData.success50
                                                : themeChange.isDarkTheme()
                                                    ? AppThemeData.danger600
                                                    : AppThemeData.danger50,
                                            borderRadius:
                                                BorderRadius.circular(4)),
                                        child: TextCustom(
                                          title: driver.status == 'free'
                                              ? "Available".tr
                                              : "On Order".tr,
                                          color: driver.status == 'free'
                                              ? AppThemeData.success300
                                              : AppThemeData.danger300,
                                          fontSize: 12,
                                          fontFamily: FontFamily.bold,
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GestureDetector(
                                            onTap: () async {
                                              await Get.to(
                                                  () => AddDriverView(),
                                                  arguments: {
                                                    "driverModel": driver,
                                                    'isEditing': true,
                                                  });
                                              controller.getData();
                                            },
                                            child: SvgPicture.asset(
                                              "assets/icons/ic_edit_2.svg",
                                              color: AppThemeData.secondary300,
                                            ),
                                          ),
                                          spaceW(width: 12),
                                          GestureDetector(
                                            onTap: () {
                                              showDialog(
                                                  context: context,
                                                  builder:
                                                      (BuildContext context) {
                                                    return CustomDialogBox(
                                                      img: Image.asset(
                                                        "assets/animation/am_delete.gif",
                                                        height: 64,
                                                        width: 64,
                                                      ),
                                                      themeChange: themeChange,
                                                      title: "Driver Delete".tr,
                                                      descriptions:
                                                          "Are you sure you want to delete your driver account? This action is permanent and cannot be undone."
                                                              .tr,
                                                      positiveString: "Yes".tr,
                                                      negativeString: "No".tr,
                                                      positiveClick: () async {
                                                        ShowToastDialog
                                                            .showLoader(
                                                                "Please Wait.."
                                                                    .tr);
                                                        controller
                                                            .deleteUserAccount(
                                                                driver.driverId
                                                                    .toString());
                                                        ShowToastDialog
                                                            .closeLoader();
                                                        Navigator.pop(context);
                                                      },
                                                      negativeClick: () {
                                                        Navigator.pop(context);
                                                      },
                                                      positiveButtonColor:
                                                          AppThemeData
                                                              .danger300,
                                                      negativeButtonColor:
                                                          themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey1000
                                                              : AppThemeData
                                                                  .grey50,
                                                      positiveButtonTextColor:
                                                          themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey1000
                                                              : AppThemeData
                                                                  .grey50,
                                                      negativeButtonTextColor:
                                                          themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey100
                                                              : AppThemeData
                                                                  .grey900,
                                                      negativeButtonBorderColor:
                                                          themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey600
                                                              : AppThemeData
                                                                  .grey400,
                                                    );
                                                  });
                                            },
                                            child: SvgPicture.asset(
                                              "assets/icons/ic_delete.svg",
                                              color: AppThemeData.danger300,
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: Padding(
              padding: paddingEdgeInsets(vertical: 8),
              child: RoundShapeButton(
                title: "Add".tr,
                buttonColor: AppThemeData.primary300,
                buttonTextColor: AppThemeData.primaryWhite,
                onTap: () async {
                  if (Constant.isSelfDelivery == true &&
                      Constant.vendorModel!.isSelfDelivery == true) {
                    bool result = await Get.to(AddDriverView());
                    if (result == true) {
                      controller.getData();
                    }
                  } else {
                    ShowToastDialog.toast("Delivery feature is disabled".tr);
                  }
                },
                size: Size(358, ScreenSize.height(6, context)),
              ),
            ),
          ),
        );
      },
    );
  }
}

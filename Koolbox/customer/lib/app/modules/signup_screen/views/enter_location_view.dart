// ignore_for_file: must_be_immutable

import 'package:customer/app/models/location_lat_lng.dart';
import 'package:customer/app/modules/dashboard_screen/views/dashboard_screen_view.dart';
import 'package:customer/app/modules/signup_screen/controllers/enter_location_controller.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/place_picker/location_picker_screen.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/screen_size.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'dart:convert';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/utils/preferences.dart';
import 'package:flutter/material.dart';

import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../constant/osm_place_picker/osm_location_picker_screen.dart'
    show OSMLocationPickerScreen;

class EnterLocationView extends GetView<EnterLocationController> {
  final bool? isRedirectDashboard;
  const EnterLocationView({super.key, required this.isRedirectDashboard});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: EnterLocationController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: themeChange.isDarkTheme()
                ? AppThemeData.grey1000
                : AppThemeData.grey50,
            body: Container(
              height: ScreenSize.height(100, context),
              width: ScreenSize.width(100, context),
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage(themeChange.isDarkTheme()
                          ? "assets/images/map-container-dark.png"
                          : "assets/images/map-container.png"),
                      fit: BoxFit.fill)),
              child: Padding(
                padding: paddingEdgeInsets(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top),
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
                          height: 42,
                          width: 42,
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey100
                                : AppThemeData.grey900,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    buildTopWidget(context),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: RoundShapeButton(
                            title: "Continue with Current Location".tr,
                            buttonColor: AppThemeData.orange300,
                            buttonTextColor: AppThemeData.primaryWhite,
                            onTap: () {
                              controller.getUserLocation();
                            },
                            size: Size(358, ScreenSize.height(6, context)),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () async {
                        Constant.checkPermission(
                          () async {
                            dynamic value;
                            if (Constant.selectedMap == "Google Map") {
                              value = await Get.to(LocationPickerScreen());
                            } else {
                              value = await Get.to(OSMLocationPickerScreen());
                            }

                            if (value == null) return;

                            final latLng = value.latLng;
                            final placeMark = await placemarkFromCoordinates(
                                latLng.latitude, latLng.longitude);
                            if (placeMark.isEmpty) return;

                            final result = placeMark.first;

                            final address =
                                "${result.name}, ${result.locality}, ${result.administrativeArea}, ${result.postalCode}, ${result.country}";

                            // Update controller data
                            controller.addressController.value.text = address;
                            controller.addAddressModel.value.locality =
                                result.locality;
                            controller.addAddressModel.value.landmark =
                                result.subLocality;
                            controller.addAddressModel.value.location =
                                LocationLatLng(
                                    latitude: latLng!.latitude,
                                    longitude: latLng!.longitude);
                            controller.addAddressModel.value.address =
                                controller.addressController.value.text;
                            controller.addAddressModel.value.id =
                                Constant.getUuid();
                            controller.addAddressModel.value.isDefault = true;
                            controller.addAddressModel.value.addressAs = "Home";
                            controller.addAddressModel.value.name =
                                Constant.userModel?.fullNameString();

                            Constant.currentLocation.value =
                                controller.addAddressModel.value;

                            // Save if logged in
                            if (FireStoreUtils.getCurrentUid() != null) {
                              await controller.saveAddress();
                            } else {
                              await Preferences.setString(
                                  Preferences.selectedAddressKey,
                                  jsonEncode(controller.addAddressModel.value
                                      .toJson()));
                            }

                            // Navigation
                            if (isRedirectDashboard == true) {
                              Get.offAll(() => DashboardScreenView());
                            } else {
                              Get.back(result: true);
                            }
                          },
                        );
                      },
                      child: Padding(
                        padding:
                            paddingEdgeInsets(horizontal: 16, vertical: 16),
                        child: Align(
                            alignment: Alignment.center,
                            child: TextCustom(
                              fontFamily: FontFamily.medium,
                              title: "Enter Manually".tr,
                              isUnderLine: true,
                              fontSize: 16,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                            )),
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }

  SizedBox buildTopWidget(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return SizedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextCustom(
            title: "Enter Your Location".tr,
            fontFamily: FontFamily.bold,
            fontSize: 28,
            color: themeChange.isDarkTheme()
                ? AppThemeData.grey50
                : AppThemeData.grey1000,
          ),
          TextCustom(
              title:
                  "Please provide your current location to find nearby restaurant."
                      .tr,
              fontSize: 16,
              fontFamily: FontFamily.regular,
              color: themeChange.isDarkTheme()
                  ? AppThemeData.grey400
                  : AppThemeData.grey600,
              textAlign: TextAlign.start),
        ],
      ),
    );
  }
}

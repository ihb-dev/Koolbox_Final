// ignore_for_file: deprecated_member_use, must_be_immutable, depend_on_referenced_packages

import 'dart:developer';

import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/location_lat_lng.dart';
import 'package:customer/app/modules/select_address/controllers/select_address_controller.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_field_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/osm_place_picker/osm_location_picker_screen.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/container_custom.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';

import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../constant/place_picker/location_picker_screen.dart';

class SelectAddressView extends GetView<SelectAddressController> {
  const SelectAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<SelectAddressController>(
        init: SelectAddressController(),
        builder: (controller) {
          return Scaffold(
            appBar: UiInterface.customAppBar(context, themeChange, "",
                backgroundColor: Colors.transparent),
            body: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    buildTopWidget(
                        context,
                        "Select Delivery Address".tr,
                        "Add, edit, or select your delivery address for a smooth ordering experience."
                            .tr),
                    spaceH(height: 24),
                    GestureDetector(
                      onTap: () {
                        Constant.checkPermission(
                          () async {
                            try {
                              dynamic value;
                              if (Constant.selectedMap == "Google Map") {
                                value = await Get.to(LocationPickerScreen());
                              } else {
                                value = await Get.to(OSMLocationPickerScreen());
                              }

                              if (value == null || value.latLng == null) {
                                ShowToastDialog.showToast(
                                    "Location not selected properly. Please try again."
                                        .tr);
                                return;
                              }
                              final latLng = value.latLng!;
                              final placeMark = await placemarkFromCoordinates(
                                  latLng.latitude, latLng.longitude);
                              if (placeMark.isNotEmpty) {
                                final result = placeMark.first;
                                controller.addressController.value.text =
                                    "${result.name}, ${result.locality}, ${result.administrativeArea}, ${result.postalCode}, ${result.country}";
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
                                controller.addAddressModel.value.isDefault =
                                    false;
                                controller.addAddressModel.value.name =
                                    Constant.userModel?.fullNameString();

                                final value = await Get.bottomSheet(
                                    isScrollControlled: true,
                                    backgroundColor: themeChange.isDarkTheme()
                                        ? AppThemeData.grey1000
                                        : AppThemeData.grey50,
                                    AddAddressBottomSheet(
                                      addressId: "",
                                      addressModel:
                                          controller.addAddressModel.value,
                                      addressController:
                                          controller.addressController.value,
                                      locationController:
                                          controller.locationController.value,
                                    ));
                                if (value == true) {
                                  controller.getData();
                                }
                              } else {
                                ShowToastDialog.showToast(
                                    "Could not determine address from coordinates."
                                        .tr);
                              }
                            } catch (e) {
                              ShowToastDialog.showToast(
                                  "Something went wrong while fetching address."
                                      .tr);
                            }
                          },
                        );
                      },
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            "assets/icons/ic_add.svg",
                            height: 24,
                          ),
                          spaceW(width: 12),
                          TextCustom(
                            title: "Add New Address".tr,
                            fontSize: 16,
                            fontFamily: FontFamily.regular,
                            color: AppThemeData.accessibleBrandAccent(
                                isDarkTheme: themeChange.isDarkTheme()),
                          ),
                        ],
                      ),
                    ),
                    spaceH(height: 20),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.addAddressModelList.length,
                      itemBuilder: (BuildContext context, int index) {
                        return Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
                            decoration: BoxDecoration(
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.surface1000
                                    : AppThemeData.surface50,
                                borderRadius: BorderRadius.circular(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 40,
                                      width: 40,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey700
                                                  : AppThemeData.grey300)),
                                      child: Center(
                                        child: SvgPicture.asset(
                                          controller.addAddressModelList[index]
                                                      .addressAs ==
                                                  "Home"
                                              ? "assets/icons/ic_home_outline.svg"
                                              : controller
                                                          .addAddressModelList[
                                                              index]
                                                          .addressAs ==
                                                      "Work"
                                                  ? "assets/icons/ic_work.svg"
                                                  : controller
                                                              .addAddressModelList[
                                                                  index]
                                                              .addressAs ==
                                                          "Friends and Family"
                                                      ? "assets/icons/ic_user.svg"
                                                      : "assets/icons/ic_location.svg",
                                          color: AppThemeData
                                              .accessibleBrandAccent(
                                                  isDarkTheme: themeChange
                                                      .isDarkTheme()),
                                        ),
                                      ),
                                    ),
                                    spaceW(width: 12),
                                    Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: controller
                                                  .addAddressModelList[index]
                                                  .addressAs
                                                  .toString(),
                                              textAlign: TextAlign.start,
                                              fontSize: 16,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                            TextCustom(
                                              title: controller
                                                  .addAddressModelList[index]
                                                  .address
                                                  .toString(),
                                              // + controller.addAddressModelList[index].locality.toString(),
                                              maxLine: 3,
                                              fontSize: 14,
                                              fontFamily: FontFamily.light,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey400
                                                  : AppThemeData.grey600,
                                              textAlign: TextAlign.start,
                                            ),
                                          ]),
                                    ),
                                    Obx(
                                      () => Radio(
                                        value: controller
                                            .addAddressModelList[index],
                                        groupValue:
                                            controller.selectedAddress.value,
                                        fillColor: WidgetStateProperty
                                            .resolveWith<Color>((states) {
                                          if (states
                                              .contains(WidgetState.selected)) {
                                            return AppThemeData.orange300;
                                          } else {
                                            return themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600;
                                          }
                                        }),
                                        onChanged: (selectedAddress) async {
                                          try {
                                            ShowToastDialog.showLoader(
                                                "Please Wait..".tr);
                                            Constant.currentLocation.value =
                                                selectedAddress;

                                            ShowToastDialog.closeLoader();
                                            log("====> ${Constant.currentLocation.value}");
                                            Get.back(result: true);
                                          } catch (e, stack) {
                                            log("Error in onChanged (address): $e",
                                                stackTrace: stack);
                                            ShowToastDialog.closeLoader();
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                controller.addAddressModelList[index].isDefault!
                                    ? Container(
                                        margin: const EdgeInsets.only(
                                            right: 10, bottom: 6),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 5),
                                        decoration: BoxDecoration(
                                            color: AppThemeData.orange300,
                                            borderRadius:
                                                BorderRadius.circular(20)),
                                        child: TextCustom(
                                            title: "Default".tr,
                                            fontFamily: FontFamily.medium,
                                            fontSize: 14,
                                            color:
                                                AppThemeData.readableForeground(
                                                    AppThemeData.orange300,
                                                    AppThemeData.primaryWhite)),
                                      )
                                    : SizedBox(),
                              ],
                            ));
                      },
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}

class AddAddressBottomSheet extends StatelessWidget {
  final String? addressId;
  final AddAddressModel? addressModel;
  final TextEditingController addressController;
  final TextEditingController locationController;

  const AddAddressBottomSheet(
      {super.key,
      this.addressId,
      required this.addressModel,
      required this.addressController,
      required this.locationController});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: SelectAddressController(),
      builder: (controller) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Form(
            key: controller.selectAddressFormKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  spaceH(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: AlignmentDirectional.center,
                      child: Container(
                        height: 8,
                        width: 72,
                        decoration: BoxDecoration(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.grey600
                                : AppThemeData.grey400,
                            borderRadius: BorderRadius.circular(100)),
                      ),
                    ),
                  ),
                  spaceH(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          spaceH(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextCustom(
                              title: addressId!.isNotEmpty
                                  ? "Edit Address".tr
                                  : "Add Address".tr,
                              fontSize: 20,
                              maxLine: 2,
                              textAlign: TextAlign.start,
                              fontFamily: FontFamily.bold,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey1000,
                            ),
                          ),
                          spaceH(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextCustom(
                              title:
                                  "To ensure accurate delivery or service, please provide your address details below."
                                      .tr,
                              fontSize: 16,
                              maxLine: 3,
                              fontFamily: FontFamily.regular,
                              textAlign: TextAlign.start,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey400
                                  : AppThemeData.grey600,
                            ),
                          ),
                          spaceH(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: ContainerCustom(
                              child: Row(
                                children: [
                                  Container(
                                    height: 40,
                                    width: 40,
                                    decoration: BoxDecoration(
                                      color: AppThemeData.orange300,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                        child: SvgPicture.asset(
                                            "assets/icons/ic_location.svg")),
                                  ),
                                  spaceW(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TextCustom(
                                          title: controller
                                              .selectedAddress.value.locality
                                              .toString(),
                                          fontSize: 16,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey50
                                              : AppThemeData.grey1000,
                                        ),
                                        TextCustom(
                                          title: controller
                                              .selectedAddress.value.address
                                              .toString(),
                                          fontSize: 14,
                                          fontFamily: FontFamily.light,
                                          textAlign: TextAlign.start,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey400
                                              : AppThemeData.grey600,
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          spaceH(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: TextCustom(
                              title: "Save as".tr,
                              fontSize: 16,
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey1000,
                            ),
                          ),
                          spaceH(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: SizedBox(
                              height: 48,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  CommonTile(
                                    title: "Home".tr,
                                    icon: "assets/icons/ic_home_outline.svg",
                                    textColor:
                                        controller.addressAs.value == "Home"
                                            ? AppThemeData.lightText
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                    iconColor:
                                        controller.addressAs.value == "Home"
                                            ? AppThemeData.primaryWhite
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                    backgroundColor:
                                        controller.addressAs.value == "Home"
                                            ? AppThemeData.secondary300
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey200,
                                    onPress: () {
                                      controller.addressAs.value = "Home";
                                    },
                                  ),
                                  CommonTile(
                                    title: "Work".tr,
                                    icon: "assets/icons/ic_work.svg",
                                    textColor:
                                        controller.addressAs.value == "Work"
                                            ? AppThemeData.lightText
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                    iconColor:
                                        controller.addressAs.value == "Work"
                                            ? AppThemeData.primaryWhite
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                    backgroundColor:
                                        controller.addressAs.value == "Work"
                                            ? AppThemeData.secondary300
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey200,
                                    onPress: () {
                                      controller.addressAs.value = "Work";
                                    },
                                  ),
                                  CommonTile(
                                    title: "Friends and Family".tr,
                                    icon: "assets/icons/ic_user.svg",
                                    textColor: controller.addressAs.value ==
                                            "Friends and Family"
                                        ? AppThemeData.lightText
                                        : themeChange.isDarkTheme()
                                            ? AppThemeData.grey400
                                            : AppThemeData.grey600,
                                    iconColor: controller.addressAs.value ==
                                            "Friends and Family"
                                        ? AppThemeData.primaryWhite
                                        : themeChange.isDarkTheme()
                                            ? AppThemeData.grey400
                                            : AppThemeData.grey600,
                                    backgroundColor:
                                        controller.addressAs.value ==
                                                "Friends and Family"
                                            ? AppThemeData.secondary300
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey200,
                                    onPress: () {
                                      controller.addressAs.value =
                                          "Friends and Family";
                                    },
                                  ),
                                  CommonTile(
                                    title: "Other".tr,
                                    icon: "assets/icons/ic_map_pin.svg",
                                    textColor:
                                        controller.addressAs.value == "Other"
                                            ? AppThemeData.lightText
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                    iconColor:
                                        controller.addressAs.value == "Other"
                                            ? AppThemeData.primaryWhite
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey400
                                                : AppThemeData.grey600,
                                    backgroundColor:
                                        controller.addressAs.value == "Other"
                                            ? AppThemeData.secondary300
                                            : themeChange.isDarkTheme()
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey200,
                                    onPress: () {
                                      controller.addressAs.value = "Other";
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // spaceH(height: 24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextFieldWidget(
                                  title: "House / Flat / Floor / Building".tr,
                                  hintText:
                                      "House / Flat / Floor / Building".tr,
                                  controller: locationController,
                                  onPress: () {},
                                ),
                                TextFieldWidget(
                                  title: "Area / Sector".tr,
                                  hintText: "Area / Sector".tr,
                                  controller: addressController,
                                  onPress: () {
                                    if (addressController.text.isEmpty) {
                                      Constant.checkPermission(
                                        () async {
                                          dynamic value;

                                          if (Constant.selectedMap ==
                                              "Google Map") {
                                            value =
                                                Get.to(LocationPickerScreen());
                                          } else {
                                            Get.to(OSMLocationPickerScreen());
                                          }

                                          if (value == null) return;
                                          final latLng = value.latLng;

                                          final placeMark =
                                              await placemarkFromCoordinates(
                                                  latLng.latitude,
                                                  latLng.longitude);

                                          if (placeMark.isEmpty) return;
                                          final result = placeMark.first;
                                          addressController.text =
                                              "${result.name}, ${result.locality}, ${result.administrativeArea}, ${result.postalCode}, ${result.country}";
                                          controller.addAddressModel.value
                                              .locality = result.locality;
                                          controller.addAddressModel.value
                                              .landmark = result.subLocality;
                                          controller.addAddressModel.value
                                                  .location =
                                              LocationLatLng(
                                                  latitude: latLng!.latitude,
                                                  longitude: latLng!.longitude);
                                          controller.addAddressModel.value
                                              .address = addressController.text;
                                          controller.addAddressModel.value.id =
                                              Constant.getUuid();
                                          controller.addAddressModel.value
                                              .isDefault = false;
                                          controller
                                                  .addAddressModel.value.name =
                                              Constant.userModel
                                                  ?.fullNameString();
                                        },
                                      );
                                    }
                                  },
                                ),
                                spaceH(height: 24),
                                RoundShapeButton(
                                    title: "Save".tr,
                                    buttonColor: AppThemeData.orange300,
                                    buttonTextColor: AppThemeData.primaryWhite,
                                    onTap: () async {
                                      if (!controller
                                          .selectAddressFormKey.currentState!
                                          .validate()) return;

                                      final updatedAddress = addressModel!
                                        ..addressAs = controller.addressAs.value
                                        ..address =
                                            "${locationController.text.trim()}, ${addressController.text.trim()}"
                                        ..id = addressModel!.id ??
                                            Constant.getUuid()
                                        ..isDefault = false
                                        ..name =
                                            Constant.userModel?.fullNameString()
                                        ..locality = controller.addAddressModel
                                                .value.locality ??
                                            addressModel!.locality
                                        ..landmark = controller.addAddressModel
                                                .value.landmark ??
                                            addressModel!.landmark
                                        ..location = controller.addAddressModel
                                                .value.location ??
                                            addressModel!.location;

                                      if (addressId == null ||
                                          addressId!.isEmpty) {
                                        await controller
                                            .saveAddress(updatedAddress);
                                      } else {
                                        await controller.updateAddress(
                                            addressId!, updatedAddress);
                                      }

                                      Get.back(result: true);
                                    },
                                    size: Size(358, 58))
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class CommonTile extends StatelessWidget {
  String? title;
  String? icon;
  Color? backgroundColor;
  Color? textColor;
  Color? iconColor;
  Function() onPress;

  CommonTile(
      {super.key,
      this.title,
      this.icon,
      this.backgroundColor,
      this.textColor,
      this.iconColor,
      required this.onPress});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onPress,
        child: Container(
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
              color: backgroundColor, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              SvgPicture.asset(
                icon!,
                color: iconColor,
              ),
              spaceW(width: 8),
              TextCustom(
                  title: title!,
                  fontFamily: FontFamily.medium,
                  fontSize: 14,
                  color: textColor),
            ],
          ),
        ),
      ),
    );
  }
}

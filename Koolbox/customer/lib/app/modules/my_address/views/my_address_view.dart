// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:customer/app/models/add_address_model.dart';
import 'package:customer/app/models/location_lat_lng.dart';
import 'package:customer/app/modules/my_address/controllers/my_address_controller.dart';
import 'package:customer/app/modules/select_address/views/select_address_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/osm_place_picker/osm_location_picker_screen.dart';
import 'package:customer/constant/place_picker/location_picker_screen.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/login_dialog.dart';
import 'package:customer/constant_widgets/no_data_view.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MyAddressView extends GetView<MyAddressController> {
  const MyAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<MyAddressController>(
        init: MyAddressController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.2, 0.4],
                    colors: themeChange.isDarkTheme()
                        ? [
                            AppThemeData.darkBackground,
                            AppThemeData.darkSurface
                          ]
                        : [
                            AppThemeData.lightBackground,
                            AppThemeData.lightSurface
                          ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: UiInterface.customAppBar(context, themeChange, "",
                  backgroundColor: Colors.transparent),
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: Column(
                    children: [
                      buildTopWidget(
                          context,
                          "My Address".tr,
                          "Add, edit, or select your delivery address for a smooth ordering experience."
                              .tr),
                      spaceH(height: 24),
                      GestureDetector(
                        onTap: () {
                          if (FireStoreUtils.getCurrentUid() != null) {
                            Constant.checkPermission(
                              () async {
                                try {
                                  dynamic value;

                                  if (false) {
                                    value =
                                        await Get.to(LocationPickerScreen());
                                  } else {
                                    value =
                                        await Get.to(OSMLocationPickerScreen());
                                  }

                                  if (value == null || value.latLng == null) {
                                    ShowToastDialog.showToast(
                                        "Location not selected properly. Please try again."
                                            .tr);
                                    return;
                                  }

                                  final latLng = value.latLng!;
                                  final placeMark =
                                      await placemarkFromCoordinates(
                                          latLng.latitude, latLng.longitude);
                                  if (placeMark.isNotEmpty) {
                                    final result = placeMark.first;

                                    controller.addressController.value.text =
                                        "${result.name}, ${result.locality}, ${result.administrativeArea}, ${result.postalCode}, ${result.country}";

                                    controller.addressModel.value.locality =
                                        result.locality;
                                    controller.addressModel.value.landmark =
                                        result.subLocality;
                                    controller.addressModel.value.location =
                                        LocationLatLng(
                                            latitude: latLng.latitude,
                                            longitude: latLng.longitude);
                                    controller.addressModel.value.address =
                                        controller.addressController.value.text;
                                    controller.addressModel.value.id =
                                        Constant.getUuid();
                                    controller.addressModel.value.isDefault =
                                        false;
                                    controller.addressModel.value.name =
                                        Constant.userModel?.fullNameString();

                                    final value = await Get.bottomSheet(
                                        isScrollControlled: true,
                                        backgroundColor:
                                            themeChange.isDarkTheme()
                                                ? AppThemeData.grey1000
                                                : AppThemeData.grey50,
                                        AddAddressBottomSheet(
                                          addressId: "",
                                          addressModel:
                                              controller.addressModel.value,
                                          addressController: controller
                                              .addressController.value,
                                          locationController: controller
                                              .locationController.value,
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
                          } else {
                            showDialog(
                                context: context,
                                builder: (context) {
                                  return Dialog(
                                    child: LoginDialog(),
                                  );
                                });
                          }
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
                      controller.isLoading.value
                          ? Constant.loader()
                          : controller.addressList.isEmpty
                              ? NoDataView(
                                  themeChange: themeChange,
                                  title: "No Address Added".tr)
                              : ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: controller.addressList.length,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    AddAddressModel address =
                                        controller.addressList[index];
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 20),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.surface1000
                                              : AppThemeData.surface50,
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey700
                                                        : AppThemeData
                                                            .grey300)),
                                            child: SvgPicture.asset(
                                              address.addressAs == "Home"
                                                  ? "assets/icons/ic_home_outline.svg"
                                                  : address.addressAs == "Work"
                                                      ? "assets/icons/ic_work.svg"
                                                      : address.addressAs ==
                                                              "Friends and Family"
                                                          ? "assets/icons/ic_user.svg"
                                                          : "assets/icons/ic_location.svg",
                                              color: AppThemeData
                                                  .accessibleBrandAccent(
                                                      isDarkTheme: themeChange
                                                          .isDarkTheme()),
                                            ),
                                          ),
                                          spaceW(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                TextCustom(
                                                  title: address.addressAs
                                                      .toString(),
                                                  fontSize: 16,
                                                  fontFamily: FontFamily.medium,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                ),
                                                TextCustom(
                                                  title: address.address
                                                      .toString(),
                                                  fontSize: 14,
                                                  maxLine: 3,
                                                  fontFamily: FontFamily.light,
                                                  textAlign: TextAlign.start,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey400
                                                      : AppThemeData.grey600,
                                                ),
                                                // spaceH(height: 8),
                                                Row(
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () async {
                                                        final value = await Get
                                                            .bottomSheet(
                                                                isScrollControlled:
                                                                    true,
                                                                backgroundColor: themeChange.isDarkTheme()
                                                                    ? AppThemeData
                                                                        .grey1000
                                                                    : AppThemeData
                                                                        .grey50,
                                                                AddAddressBottomSheet(
                                                                  addressId:
                                                                      address
                                                                          .id,
                                                                  addressModel:
                                                                      address,
                                                                  addressController:
                                                                      TextEditingController(
                                                                    text: address.address!.split(',').length >
                                                                            1
                                                                        ? address
                                                                            .address!
                                                                            .split(',')
                                                                            .sublist(1)
                                                                            .join(',')
                                                                        : "",
                                                                  ),
                                                                  locationController:
                                                                      TextEditingController(
                                                                    text: address.address?.split(',').isNotEmpty ==
                                                                            true
                                                                        ? address
                                                                            .address!
                                                                            .split(',')[0]
                                                                        : "",
                                                                  ),
                                                                ));
                                                        if (value == true) {
                                                          controller.getData();
                                                        }
                                                      },
                                                      child: SvgPicture.asset(
                                                          "assets/icons/ic_edit_2.svg"),
                                                    ),
                                                    spaceW(width: 12),
                                                    GestureDetector(
                                                      onTap: () {
                                                        if (controller
                                                                .addressList
                                                                .length ==
                                                            1) {
                                                          ShowToastDialog.showToast(
                                                              "Unable to delete this address."
                                                                  .tr);
                                                        } else {
                                                          controller
                                                              .deleteAddress(
                                                                  index);
                                                          ShowToastDialog.showToast(
                                                              "Address deleted successfully."
                                                                  .tr);
                                                          controller.getData();
                                                        }
                                                      },
                                                      child: SvgPicture.asset(
                                                          "assets/icons/ic_delete.svg"),
                                                    ),
                                                    Spacer(),
                                                    address.isDefault!
                                                        ? Container(
                                                            margin:
                                                                const EdgeInsets
                                                                    .only(
                                                                    right: 10,
                                                                    bottom: 6),
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        15,
                                                                    vertical:
                                                                        5),
                                                            decoration: BoxDecoration(
                                                                color: AppThemeData
                                                                    .orange300,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            20)),
                                                            child: TextCustom(
                                                                title: "Default"
                                                                    .tr,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .medium,
                                                                fontSize: 14,
                                                                color: AppThemeData
                                                                    .primaryWhite),
                                                          )
                                                        : PopupMenuButton(
                                                            padding:
                                                                EdgeInsets.zero,
                                                            icon: const Icon(
                                                                Icons
                                                                    .more_vert),
                                                            offset:
                                                                const Offset(
                                                                    -15, 35),
                                                            itemBuilder:
                                                                (BuildContext
                                                                    context) {
                                                              return [
                                                                PopupMenuItem<
                                                                    String>(
                                                                  height: 24,
                                                                  value:
                                                                      "Default"
                                                                          .tr,
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .start,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      TextCustom(
                                                                        title: "Set as Default"
                                                                            .tr,
                                                                        fontFamily:
                                                                            FontFamily.regular,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.primaryWhite
                                                                            : AppThemeData.primaryBlack,
                                                                        fontSize:
                                                                            14,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ];
                                                            },
                                                            onSelected:
                                                                (value) async {
                                                              if (value ==
                                                                  "Default") {
                                                                if (address
                                                                        .location ==
                                                                    null) {
                                                                  ShowToastDialog
                                                                      .showToast(
                                                                          "Invalid address location"
                                                                              .tr);
                                                                  return;
                                                                }
                                                                ShowToastDialog
                                                                    .showLoader(
                                                                        "Please Wait.."
                                                                            .tr);
                                                                for (var element
                                                                    in controller
                                                                        .addressList) {
                                                                  element.isDefault =
                                                                      false;
                                                                }
                                                                address.isDefault =
                                                                    true;

                                                                controller
                                                                        .addressModel
                                                                        .value =
                                                                    address;
                                                                controller
                                                                    .addressList
                                                                    .refresh();
                                                                final userAddresses =
                                                                    Constant
                                                                        .userModel
                                                                        ?.addAddresses;

                                                                final profile =
                                                                    Constant
                                                                        .userModel;
                                                                if (userAddresses !=
                                                                        null &&
                                                                    profile !=
                                                                        null) {
                                                                  for (var element
                                                                      in userAddresses) {
                                                                    element
                                                                        .isDefault = element
                                                                            .id ==
                                                                        address
                                                                            .id;
                                                                  }

                                                                  await FireStoreUtils
                                                                      .updateUser(
                                                                          profile);
                                                                }

                                                                Constant.currentLocation
                                                                        .value =
                                                                    address;

                                                                ShowToastDialog
                                                                    .closeLoader();
                                                              }
                                                            },
                                                          ),
                                                  ],
                                                )
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                    );
                                  })
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }
}

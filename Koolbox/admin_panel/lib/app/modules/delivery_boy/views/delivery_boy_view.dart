// ignore_for_file: deprecated_member_use, depend_on_referenced_packages, use_build_context_synchronously, strict_top_level_inference

import 'dart:io';
import 'dart:typed_data';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/driver_user_model.dart';
import 'package:admin_panel/app/models/verify_driver_model.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/container_custom.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/section_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../../../components/custom_button.dart';
import '../controllers/delivery_boy_controller.dart';
import 'package:intl/intl.dart';

class DeliveryBoyView extends GetView<DeliveryBoyController> {
  const DeliveryBoyView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<DeliveryBoyController>(
      init: DeliveryBoyController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
          drawer: Drawer(
            width: 270,
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            child: const MenuWidget(),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
              Expanded(
                child: Padding(
                    padding: paddingEdgeInsets(),
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        ScreenHeaderCard(
                          icon: Icons.delivery_dining_rounded,
                          title: controller.title.value.tr,
                          trailing: ResponsiveWidget.isDesktop(context)
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      width: 120,
                                      child: Obx(
                                        () => DropdownButtonFormField(
                                          borderRadius: BorderRadius.circular(15),
                                          isExpanded: true,
                                          style: TextStyle(
                                            fontFamily: FontFamily.medium,
                                            color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                          ),
                                          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                          onChanged: (String? statusType) async {
                                            final now = DateTime.now();
                                            controller.selectedDateOption.value = statusType ?? "All";
                                            switch (statusType) {
                                              case 'Last Month':
                                                controller.selectedDateRange.value = DateTimeRange(
                                                  start: now.subtract(const Duration(days: 30)),
                                                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                );
                                                await FireStoreUtils.countDriversWithMonth(
                                                  controller.selectedDateRange.value,
                                                );
                                                await controller.setPagination(controller.totalItemPerPage.value);
                                                break;
                                              case 'Last 6 Months':
                                                controller.selectedDateRange.value = DateTimeRange(
                                                  start: DateTime(now.year, now.month - 6, now.day),
                                                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                );
                                                await FireStoreUtils.countDriversWithMonth(
                                                  controller.selectedDateRange.value,
                                                );
                                                await controller.setPagination(controller.totalItemPerPage.value);
                                                break;
                                              case 'Last Year':
                                                controller.selectedDateRange.value = DateTimeRange(
                                                  start: DateTime(now.year - 1, now.month, now.day),
                                                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                );
                                                await FireStoreUtils.countDriversWithMonth(
                                                  controller.selectedDateRange.value,
                                                );
                                                await controller.setPagination(controller.totalItemPerPage.value);
                                                break;
                                              case 'Custom':
                                                showDateRangePicker(context);
                                                break;
                                              case 'All':
                                                controller.selectedDateRange.value = DateTimeRange(
                                                  start: DateTime(
                                                    DateTime.now().year,
                                                    DateTime.now().month - 5,
                                                    // Subtract 5 months
                                                    1, // Start of the month
                                                  ),
                                                  end: DateTime(
                                                    DateTime.now().year,
                                                    DateTime.now().month,
                                                    DateTime.now().day,
                                                    23,
                                                    59,
                                                    59,
                                                    999, // End of the day
                                                  ),
                                                );
                                                await FireStoreUtils.countDrivers();
                                                await controller.setPagination(controller.totalItemPerPage.value);

                                              default:
                                                controller.selectedDateRange.value = DateTimeRange(
                                                  start: DateTime(now.year, 1, 1),
                                                  end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                );
                                                break;
                                            }
                                          },
                                          value: controller.selectedDateOption.value,
                                          items: controller.dateOption.map<DropdownMenuItem<String>>((String value) {
                                            return DropdownMenuItem(
                                                value: value,
                                                child: TextCustom(
                                                  title: value.tr,
                                                  fontFamily: FontFamily.regular,
                                                  fontSize: 16,
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                ));
                                          }).toList(),
                                          decoration: Constant.DefaultInputDecoration(context),
                                        ),
                                      ),
                                    ),
                                    spaceW(),
                                    SizedBox(
                                      width: 120,
                                      child: Obx(
                                        () => DropdownButtonFormField(
                                          borderRadius: BorderRadius.circular(15),
                                          isExpanded: true,
                                          style: TextStyle(
                                            fontFamily: FontFamily.medium,
                                            color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                          ),
                                          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                          onChanged: (String? searchType) {
                                            controller.selectedSearchType.value = searchType ?? "Name";
                                            controller.getSearchType();
                                          },
                                          value: controller.selectedSearchType.value,
                                          items: controller.searchType.map<DropdownMenuItem<String>>((String value) {
                                            return DropdownMenuItem(
                                              value: value,
                                              child: TextCustom(
                                                title: value.tr,
                                                fontFamily: FontFamily.regular,
                                                fontSize: 16,
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                              ),
                                            );
                                          }).toList(),
                                          decoration: Constant.DefaultInputDecoration(context),
                                        ),
                                      ),
                                    ),
                                    spaceW(),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(minWidth: 150, maxWidth: 300),
                                      child: CustomTextFormField(
                                        hintText: "Search here".tr,
                                        controller: controller.searchController.value,
                                        onFieldSubmitted: (value) async {
                                          if (controller.isSearchEnable.value) {
                                            await FireStoreUtils.countSearchDrivers(controller.searchController.value.text, controller.selectedSearchTypeForData.value);
                                            controller.setPagination(controller.totalItemPerPage.value);
                                            controller.isSearchEnable.value = false;
                                          } else {
                                            controller.searchController.value.text = "";
                                            controller.getUser();
                                            controller.isSearchEnable.value = true;
                                          }
                                        },
                                        suffix: IconButton(
                                          onPressed: () async {
                                            if (controller.isSearchEnable.value) {
                                              await FireStoreUtils.countSearchDrivers(controller.searchController.value.text, controller.selectedSearchTypeForData.value);
                                              controller.setPagination(controller.totalItemPerPage.value);
                                              controller.isSearchEnable.value = false;
                                            } else {
                                              controller.searchController.value.text = "";
                                              controller.getUser();
                                              controller.isSearchEnable.value = true;
                                            }
                                          },
                                          icon: Icon(
                                            controller.isSearchEnable.value ? Icons.search : Icons.clear,
                                            color: AppThemeData.lynch400,
                                          ),
                                        ),
                                        title: '',
                                      ),
                                    ),
                                    spaceW(),
                                    NumberOfRowsDropDown(
                                      controller: controller,
                                    ),
                                    if (Constant.checkPermission("Delivery Boy", "isCreate"))
                                      CustomButtonWidget(
                                          title: "+ Add DeliveryBoy".tr,
                                          onPress: () {
                                            controller.setDefaultData();
                                            showDialog(context: context, builder: (context) => const AddDeliveryBoy());
                                          }).paddingOnly(right: 12),
                                    _downloadButton(context, controller, themeChange),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Obx(
                                            () => DropdownButtonFormField(
                                              borderRadius: BorderRadius.circular(15),
                                              isExpanded: true,
                                              style: TextStyle(
                                                fontFamily: FontFamily.medium,
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                              ),
                                              dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                              onChanged: (String? statusType) async {
                                                final now = DateTime.now();
                                                controller.selectedDateOption.value = statusType ?? "All";
                                                switch (statusType) {
                                                  case 'Last Month':
                                                    controller.selectedDateRange.value = DateTimeRange(
                                                      start: now.subtract(const Duration(days: 30)),
                                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                    );
                                                    await FireStoreUtils.countDriversWithMonth(
                                                      controller.selectedDateRange.value,
                                                    );
                                                    await controller.setPagination(controller.totalItemPerPage.value);
                                                    break;
                                                  case 'Last 6 Months':
                                                    controller.selectedDateRange.value = DateTimeRange(
                                                      start: DateTime(now.year, now.month - 6, now.day),
                                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                    );
                                                    await FireStoreUtils.countDriversWithMonth(
                                                      controller.selectedDateRange.value,
                                                    );
                                                    await controller.setPagination(controller.totalItemPerPage.value);
                                                    break;
                                                  case 'Last Year':
                                                    controller.selectedDateRange.value = DateTimeRange(
                                                      start: DateTime(now.year - 1, now.month, now.day),
                                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                    );
                                                    await FireStoreUtils.countDriversWithMonth(
                                                      controller.selectedDateRange.value,
                                                    );
                                                    await controller.setPagination(controller.totalItemPerPage.value);
                                                    break;
                                                  case 'Custom':
                                                    showDateRangePicker(context);
                                                    break;
                                                  case 'All':
                                                    controller.selectedDateRange.value = DateTimeRange(
                                                      start: DateTime(
                                                        DateTime.now().year,
                                                        DateTime.now().month - 5,
                                                        // Subtract 5 months
                                                        1, // Start of the month
                                                      ),
                                                      end: DateTime(
                                                        DateTime.now().year,
                                                        DateTime.now().month,
                                                        DateTime.now().day,
                                                        23,
                                                        59,
                                                        59,
                                                        999, // End of the day
                                                      ),
                                                    );
                                                    await FireStoreUtils.countDrivers();
                                                    await controller.setPagination(controller.totalItemPerPage.value);

                                                  default:
                                                    controller.selectedDateRange.value = DateTimeRange(
                                                      start: DateTime(now.year, 1, 1),
                                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                    );
                                                    break;
                                                }
                                              },
                                              value: controller.selectedDateOption.value,
                                              items: controller.dateOption.map<DropdownMenuItem<String>>((String value) {
                                                return DropdownMenuItem(
                                                    value: value,
                                                    child: TextCustom(
                                                      title: value.tr,
                                                      fontFamily: FontFamily.regular,
                                                      fontSize: 16,
                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                    ));
                                              }).toList(),
                                              decoration: Constant.DefaultInputDecoration(context),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Obx(
                                            () => DropdownButtonFormField(
                                              borderRadius: BorderRadius.circular(15),
                                              isExpanded: true,
                                              style: TextStyle(
                                                fontFamily: FontFamily.medium,
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                              ),
                                              dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                              onChanged: (String? searchType) {
                                                controller.selectedSearchType.value = searchType ?? "Name";
                                                controller.getSearchType();
                                              },
                                              value: controller.selectedSearchType.value,
                                              items: controller.searchType.map<DropdownMenuItem<String>>((String value) {
                                                return DropdownMenuItem(
                                                  value: value,
                                                  child: TextCustom(
                                                    title: value.tr,
                                                    fontFamily: FontFamily.regular,
                                                    fontSize: 16,
                                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                  ),
                                                );
                                              }).toList(),
                                              decoration: Constant.DefaultInputDecoration(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    CustomTextFormField(
                                      hintText: "Search here".tr,
                                      controller: controller.searchController.value,
                                      onFieldSubmitted: (value) async {
                                        if (controller.isSearchEnable.value) {
                                          await FireStoreUtils.countSearchDrivers(controller.searchController.value.text, controller.selectedSearchTypeForData.value);
                                          controller.setPagination(controller.totalItemPerPage.value);
                                          controller.isSearchEnable.value = false;
                                        } else {
                                          controller.searchController.value.text = "";
                                          controller.getUser();
                                          controller.isSearchEnable.value = true;
                                        }
                                      },
                                      suffix: IconButton(
                                        onPressed: () async {
                                          if (controller.isSearchEnable.value) {
                                            await FireStoreUtils.countSearchDrivers(controller.searchController.value.text, controller.selectedSearchTypeForData.value);
                                            controller.setPagination(controller.totalItemPerPage.value);
                                            controller.isSearchEnable.value = false;
                                          } else {
                                            controller.searchController.value.text = "";
                                            controller.getUser();
                                            controller.isSearchEnable.value = true;
                                          }
                                        },
                                        icon: Icon(
                                          controller.isSearchEnable.value ? Icons.search : Icons.clear,
                                          color: AppThemeData.lynch400,
                                        ),
                                      ),
                                      title: '',
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        NumberOfRowsDropDown(
                                          controller: controller,
                                        ),
                                        const SizedBox(width: 10),
                                        _downloadButton(context, controller, themeChange),
                                      ],
                                    ),
                                    if (Constant.checkPermission("Delivery Boy", "isCreate")) ...[
                                      const SizedBox(height: 10),
                                      CustomButtonWidget(
                                          title: "+ Add DeliveryBoy".tr,
                                          onPress: () {
                                            controller.setDefaultData();
                                            showDialog(context: context, builder: (context) => const AddDeliveryBoy());
                                          }),
                                    ],
                                  ],
                                ),
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          child: Column(children: [
                            spaceH(height: 20),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: Constant.tableWidth(context),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: controller.isLoading.value
                                      ? Padding(
                                          padding: paddingEdgeInsets(),
                                          child: Constant.loader(),
                                        )
                                      : controller.currentPageDriver.isEmpty
                                          ? TextCustom(
                                              title: "No Data Available".tr,
                                              textAlign: TextAlign.center,
                                            )
                                          : DataTable(
                                              horizontalMargin: 20,
                                              columnSpacing: 30,
                                              dataRowMaxHeight: 65,
                                              headingRowHeight: 65,
                                              border: TableBorder.all(
                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              headingRowColor:
                                                  MaterialStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                              columns: [
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Profile Image".tr, width: ResponsiveWidget.isMobile(context) ? 80 : Constant.tableWidth(context) * 0.05),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.13),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Mobile Number".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.12),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Email".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.12),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Vehicle Type".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.08),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Verification Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.08),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.06),
                                                CommonUI.dataColumnWidget(context,
                                                    columnTitle: "Created Date".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.08),
                                                if (Constant.checkPermission("Delivery Boy", "isView") ||
                                                    Constant.checkPermission("Delivery Boy", "isUpdate") ||
                                                    Constant.checkPermission("Delivery Boy", "isDelete"))
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.08),
                                              ],
                                              rows: controller.currentPageDriver
                                                  .map((driverModel) => DataRow(cells: [
                                                        DataCell(NetworkImageWidget(
                                                          imageUrl: driverModel.profileImage.toString(),
                                                          height: 32,
                                                          width: 32,
                                                        )),
                                                        DataCell(InkWell(
                                                            onTap: () async {
                                                              Get.toNamed("${Routes.DELIVERY_BOY_DETAILS}/${driverModel.driverId}");
                                                            },
                                                            child: TextCustom(title: driverModel.fullNameString()))),
                                                        DataCell(TextCustom(
                                                          title: Constant.maskMobileNumber(
                                                              countryCode: driverModel.countryCode.toString(), mobileNumber: driverModel.phoneNumber.toString()),
                                                        )),
                                                        DataCell(TextCustom(
                                                          title: Constant.maskEmail(email: driverModel.email.toString()),
                                                        )),
                                                        DataCell(TextCustom(title: driverModel.driverVehicleDetails!.vehicleTypeName == "bike" ? "Bike" : "Scooter")),
                                                        DataCell(TextCustom(
                                                          title: controller.getDriverVerificationStatus(driverModel).tr,
                                                          color: controller.getDriverVerificationColor(driverModel),
                                                        )),
                                                        DataCell(
                                                          Transform.scale(
                                                            scale: 0.8,
                                                            child: CupertinoSwitch(
                                                              activeColor: AppThemeData.primary500,
                                                              value: driverModel.active ?? false,
                                                              onChanged: (value) async {
                                                                if (Constant.isDemo) {
                                                                  DialogBox.demoDialogBox();
                                                                } else {
                                                                  if (Constant.checkPermission("Delivery Boy", "isUpdate") == false) {
                                                                    ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                    return;
                                                                  }
                                                                  driverModel.active = value;
                                                                  await FireStoreUtils.updateDriver(driverModel);
                                                                  controller.getUser();
                                                                }
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        DataCell(TextCustom(title: Constant.timestampToDate(driverModel.createdAt!))),
                                                        if (Constant.checkPermission("Delivery Boy", "isView") ||
                                                            Constant.checkPermission("Delivery Boy", "isUpdate") ||
                                                            Constant.checkPermission("Delivery Boy", "isDelete"))
                                                          DataCell(
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.start,
                                                              children: [
                                                                if (Constant.checkPermission("Delivery Boy", "isView"))
                                                                  InkWell(
                                                                    onTap: () async {
                                                                      Get.toNamed("${Routes.DELIVERY_BOY_DETAILS}/${driverModel.driverId}");
                                                                    },
                                                                    child: SvgPicture.asset(
                                                                      "assets/icons/ic_eye.svg",
                                                                      color: AppThemeData.lynch400,
                                                                      height: 16,
                                                                      width: 16,
                                                                    ),
                                                                  ),
                                                                spaceW(width: 20),
                                                                if (Constant.checkPermission("Delivery Boy", "isUpdate"))
                                                                  InkWell(
                                                                    onTap: () {
                                                                      // controller.isEditing.value = true;
                                                                      // controller.getArgument(driverModel);
                                                                      showDialog(
                                                                          context: context,
                                                                          builder: (context) => AddDeliveryBoy(
                                                                                driverUserModel: driverModel,
                                                                                isEditing: true,
                                                                              ));
                                                                    },
                                                                    child: SvgPicture.asset(
                                                                      "assets/icons/ic_edit.svg",
                                                                      color: AppThemeData.lynch400,
                                                                      height: 16,
                                                                      width: 16,
                                                                    ),
                                                                  ),
                                                                spaceW(width: 20),
                                                                if (Constant.checkPermission("Delivery Boy", "isDelete"))
                                                                  InkWell(
                                                                    onTap: () async {
                                                                      if (Constant.isDemo) {
                                                                        DialogBox.demoDialogBox();
                                                                      } else {
                                                                        // await controller.removePassengers(userModel);
                                                                        // controller.getUser();
                                                                        bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                        if (confirmDelete) {
                                                                          await controller.removeDeliveryBoy(driverModel);
                                                                        }
                                                                      }
                                                                    },
                                                                    child: SvgPicture.asset(
                                                                      "assets/icons/ic_delete.svg",
                                                                      //color: AppThemeData.lynch400,
                                                                      height: 16,
                                                                      width: 16,
                                                                    ),
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                      ]))
                                                  .toList()),
                                ),
                              ),
                            ),
                            spaceH(),
                            ResponsiveWidget.isMobile(context)
                                ? Visibility(
                                    visible: controller.totalPage.value > 1,
                                    child: SingleChildScrollView(
                                      // Wrap the Row with SingleChildScrollView
                                      scrollDirection: Axis.horizontal,
                                      // Enable horizontal scrolling
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          WebPagination(
                                            currentPage: controller.currentPage.value,
                                            totalPage: controller.totalPage.value,
                                            displayItemCount: controller.pageValue("5"),
                                            onPageChanged: (page) {
                                              controller.currentPage.value = page;
                                              controller.setPagination(controller.totalItemPerPage.value);
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Visibility(
                                    visible: controller.totalPage.value > 1,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: WebPagination(
                                              currentPage: controller.currentPage.value,
                                              totalPage: controller.totalPage.value,
                                              displayItemCount: controller.pageValue("5"),
                                              onPageChanged: (page) {
                                                controller.currentPage.value = page;
                                                controller.setPagination(controller.totalItemPerPage.value);
                                              }),
                                        )
                                      ],
                                    ),
                                  ),
                          ]),
                        )
                      ]),
                    )),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _downloadButton(BuildContext context, DeliveryBoyController controller, DarkThemeProvider themeChange) {
    return ContainerCustom(
        padding: paddingEdgeInsets(horizontal: 0, vertical: 0),
        color: AppThemeData.primary500,
        child: IconButton(
          onPressed: () {
            controller.dateRangeController.value.text = "";
            controller.selectedDateOptionForPdf.value = "All";
            showDialog(
                context: context,
                builder: (context) => CustomDialog(
                      controller: controller,
                      title: "Delivery Boy Statement Download".tr,
                      widgetList: [
                        TextCustom(
                          title: "Select Time".tr,
                          fontFamily: FontFamily.regular,
                          fontSize: 16,
                        ),
                        spaceH(),
                        SizedBox(
                          width: 200,
                          child: Obx(
                            () => DropdownButtonFormField(
                              borderRadius: BorderRadius.circular(15),
                              isExpanded: true,
                              style: TextStyle(
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                              ),
                              dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                              onChanged: (String? statusType) {
                                // controller.selectedDateOption.value = statusType ?? "All";
                                // if (statusType == 'Custom') {
                                //   controller.isCustomVisible.value = true;
                                // } else {
                                //   controller.isCustomVisible.value = false;
                                // }
                                // controller.getBookingDataByBookingStatus();
                                final now = DateTime.now();
                                controller.selectedDateOptionForPdf.value = statusType ?? "All";
                                switch (statusType) {
                                  case 'Last Month':
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: now.subtract(const Duration(days: 30)),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    break;
                                  case 'Last 6 Months':
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: DateTime(now.year, now.month - 6, now.day),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    break;
                                  case 'Last Year':
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: DateTime(now.year - 1, now.month, now.day),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    break;
                                  case 'Custom':
                                    controller.isCustomVisible.value = true;
                                    break;
                                  case 'All':
                                  default:
                                    // No specific filter, maybe assign null or a full year
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: DateTime(now.year, 1, 1),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    break;
                                }

                                controller.isCustomVisible.value = statusType == 'Custom'; // if needed
                              },
                              value: controller.selectedDateOptionForPdf.value,
                              items: controller.dateOption.map<DropdownMenuItem<String>>((String value) {
                                return DropdownMenuItem(
                                    value: value,
                                    child: TextCustom(
                                      title: value.tr,
                                      fontFamily: FontFamily.regular,
                                      fontSize: 16,
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                    ));
                              }).toList(),
                              decoration: Constant.DefaultInputDecoration(context),
                            ),
                          ),
                        ),
                        spaceH(),
                        Obx(
                          () => Visibility(
                            visible: controller.isCustomVisible.value,
                            child: CustomTextFormField(
                              validator: (value) => value != null && value.isNotEmpty ? null : "Start & End Date Required".tr,
                              hintText: "Select Start & End Date".tr,
                              controller: controller.dateRangeController.value,
                              title: "Start & End Date".tr,
                              onPress: () {
                                showDateRangePickerForPdf(context);
                              },
                              // isReadOnly: true,
                              suffix: const Icon(
                                Icons.calendar_month_outlined,
                                color: AppThemeData.lynch500,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ],
                      bottomWidgetList: [
                        CustomButtonWidget(
                          textColor: themeChange.isDarkTheme() ? Colors.white : Colors.black,
                          buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                          onPress: () {
                            Navigator.pop(context);
                          },
                          title: "Close".tr,
                        ),
                        spaceW(),
                        Obx(
                          () => controller.isHistoryDownload.value
                              ? Constant.circularProgressIndicatourLoader()
                              : CustomButtonWidget(
                                  onPress: () {
                                    if (Constant.isDemo) {
                                      DialogBox.demoDialogBox();
                                    } else {
                                      if (controller.selectedDateOptionForPdf.value == 'Custom' && controller.dateRangeController.value.text.isEmpty) {
                                        ShowToastDialog.errorToast("Please select both a start and end date.".tr);
                                        return;
                                      } else {
                                        controller.downloadOrdersPdf(context);
                                      }
                                      // Add your download logic here
                                    }
                                  },
                                  title: "Download".tr,
                                ),
                        ),
                      ],
                    ));
          },
          icon: SvgPicture.asset(
            "assets/icons/ic_download.svg",
            color: AppThemeData.primaryWhite,
            height: 24,
            width: 24,
          ),
        ));
  }

  Future<void> showDateRangePicker(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: TextCustom(title: "Select Date".tr),
          content: SizedBox(
            height: 300,
            width: 300,
            child: SfDateRangePicker(
              initialDisplayDate: DateTime.now(),
              maxDate: DateTime.now(),
              selectionMode: DateRangePickerSelectionMode.range,
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) async {
                if (args.value is PickerDateRange) {
                  controller.startDate = (args.value as PickerDateRange).startDate;
                  controller.endDate = (args.value as PickerDateRange).endDate;
                  controller.selectedDateRange.value =
                      DateTimeRange(start: controller.startDate!, end: DateTime(controller.endDate!.year, controller.endDate!.month, controller.endDate!.day, 23, 59, 0, 0));
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () async {
                  controller.selectedDateRange.value = DateTimeRange(
                    start: DateTime(
                      DateTime.now().year,
                      DateTime.now().month - 5, // Subtract 5 months
                      1, // Start of the month
                    ),
                    end: DateTime(
                      DateTime.now().year,
                      DateTime.now().month,
                      DateTime.now().day,
                      23,
                      59,
                      59,
                      999, // End of the day
                    ),
                  );
                  await FireStoreUtils.countDriversWithMonth(
                    controller.selectedDateRange.value,
                  );
                  await controller.setPagination(controller.totalItemPerPage.value);

                  Navigator.of(context).pop();
                },
                child: TextCustom(title: "clear".tr)),
            TextButton(
              onPressed: () async {
                await FireStoreUtils.countDriversWithMonth(
                  controller.selectedDateRange.value,
                );
                if (controller.startDate != null && controller.endDate != null) {
                  await FireStoreUtils.countDriversWithMonth(
                    controller.selectedDateRange.value,
                  );
                  await controller.setPagination(controller.totalItemPerPage.value);
                }
                Navigator.of(context).pop();
              },
              child: TextCustom(title: "OK".tr),
            ),
          ],
        );
      },
    );
  }

  Future<void> showDateRangePickerForPdf(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: TextCustom(title: "Select Date".tr),
          content: SizedBox(
            height: 300,
            width: 300,
            child: SfDateRangePicker(
              initialDisplayDate: DateTime.now(),
              maxDate: DateTime.now(),
              selectionMode: DateRangePickerSelectionMode.range,
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) async {
                if (args.value is PickerDateRange) {
                  controller.startDateForPdf = (args.value as PickerDateRange).startDate;
                  controller.endDateForPdf = (args.value as PickerDateRange).endDate;
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () {
                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                      start: DateTime(DateTime.now().year, DateTime.january, 1), end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 0, 0));
                  Navigator.of(context).pop();
                },
                child: TextCustom(title: "clear".tr)),
            TextButton(
              onPressed: () async {
                if (controller.startDateForPdf != null && controller.endDateForPdf != null) {
                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                      start: controller.startDateForPdf!,
                      end: DateTime(controller.endDateForPdf!.year, controller.endDateForPdf!.month, controller.endDateForPdf!.day, 23, 59, 0, 0));
                  controller.dateRangeController.value.text =
                      "${DateFormat('dd/MM/yyyy').format(controller.selectedDateRangeForPdf.value.start)} to ${DateFormat('dd/MM/yyyy').format(controller.selectedDateRangeForPdf.value.end)}";
                }
                Navigator.of(context).pop();
              },
              child: TextCustom(title: "OK".tr),
            ),
          ],
        );
      },
    );
  }
}

class AddDeliveryBoy extends StatelessWidget {
  final DriverUserModel? driverUserModel;
  final bool isEditing;

  const AddDeliveryBoy({super.key, this.driverUserModel, this.isEditing = false});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final controller = Get.put(DeliveryBoyController());
    if (isEditing == true && driverUserModel != null) {
      controller.getArgument(driverUserModel!);
    }
    return GetX<DeliveryBoyController>(builder: (_) {
      return CustomDialog(
        width: ResponsiveWidget.isDesktop(context) ? MediaQuery.of(context).size.width * .6 : MediaQuery.of(context).size.width * .8,
        title: controller.isEditing.value == true ? "Edit Delivery Boy".tr : "Add Delivery Boy".tr,
        widgetList: [
          Row(
            children: [
              SvgPicture.asset(
                "assets/icons/ic_user_fill.svg",
                color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
              ),
              spaceW(width: 8),
              TextCustom(title: "Personal Info".tr, fontSize: 16, fontFamily: FontFamily.medium),
            ],
          ),
          spaceH(height: 24),
          // profile image
          Center(
            child: controller.isEditing.value == true
                ? InkWell(
                    onTap: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        ImagePicker picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                        if (img != null) {
                          final allowedExtensions = ['jpg', 'jpeg', 'png'];
                          String fileExtension = img.name.split('.').last.toLowerCase();

                          if (!allowedExtensions.contains(fileExtension)) {
                            ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                            return;
                          }
                          File imageFile = File(img.path);
                          controller.profileImageController.value.text = img.name;
                          controller.profileImage.value = imageFile;
                          controller.mimeType.value = "${img.mimeType}";
                          controller.isProfileUpdated.value = true;
                        }
                      }
                    },
                    child: DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                        dashPattern: const [6, 6, 6, 6],
                        color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                        radius: const Radius.circular(12),
                      ),
                      child: Container(
                          height: 150.h,
                          width: 250.h,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: NetworkImageWidget(
                              imageUrl: controller.profileImage.value.path.isEmpty ? controller.profileImageURL.value : controller.profileImage.value.path,
                              height: 150.h,
                              fit: BoxFit.contain,
                            ),
                          )),
                    ),
                  )
                : InkWell(
                    onTap: () async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                      } else {
                        ImagePicker picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                        if (img != null) {
                          final allowedExtensions = ['jpg', 'jpeg', 'png'];
                          String fileExtension = img.name.split('.').last.toLowerCase();

                          if (!allowedExtensions.contains(fileExtension)) {
                            ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                            return;
                          }
                          File imageFile = File(img.path);
                          controller.profileImageController.value.text = img.name;
                          controller.profileImage.value = imageFile;
                          controller.mimeType.value = "${img.mimeType}";
                          controller.isProfileUpdated.value = true;
                        }
                      }
                    },
                    child: DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                        dashPattern: const [6, 6, 6, 6],
                        color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                        radius: const Radius.circular(12),
                      ),
                      child: Container(
                          height: 150.h,
                          width: 250.h,
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: controller.profileImage.value.path.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: controller.profileImage.value.path,
                                    height: 150.h,
                                    fit: BoxFit.contain,
                                  ),
                                )
                              : Padding(
                                  padding: paddingEdgeInsets(),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          "assets/icons/ic_upload.svg",
                                          color: AppThemeData.lynch500,
                                        ),
                                        spaceH(height: 16),
                                        TextCustom(
                                          title: "Upload the Delivery Boy Profile".tr,
                                          maxLine: 2,
                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                          fontFamily: FontFamily.regular,
                                        ),
                                        TextCustom(
                                          title: "image must be a .jpg, .jpeg".tr,
                                          maxLine: 1,
                                          fontSize: 12,
                                          color: AppThemeData.secondary300,
                                          fontFamily: FontFamily.light,
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                    ),
                  ),
          ),
          spaceH(height: 16),
          (ResponsiveWidget.isDesktop(context) || ResponsiveWidget.isTablet(context))
              ? Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomTextFormField(
                          hintText: "Enter First Name".tr,
                          title: "First Name".tr,
                          controller: controller.firstNameController.value,
                        ).expand(),
                        spaceW(width: 20),
                        CustomTextFormField(
                          hintText: "Enter Last Name".tr,
                          title: "Last Name".tr,
                          controller: controller.lastNameController.value,
                        ).expand(),
                      ],
                    ),
                    spaceH(height: 16),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomTextFormField(
                          hintText: "Enter Email".tr,
                          title: "Email".tr,
                          readOnly: controller.isEditing.value,
                          controller: controller.emailController.value,
                          validator: (value) => Constant.validateEmail(value),
                        ).expand(),
                        spaceW(width: 20),
                        controller.isEditing.value
                            ? MobileNumberTextField(
                                controller: controller.phoneNumberController.value,
                                countryCode: controller.countryCode.value!,
                                onPress: () {},
                                onCountryCodeChanged: (code) {
                                  controller.countryCode.value = code;
                                },
                                title: "Phone Number".tr,
                                readOnly: controller.isEditing.value,
                              ).expand()
                            : CustomTextFormField(
                                hintText: "Enter Password".tr,
                                title: "Password".tr,
                                readOnly: controller.isEditing.value,
                                controller: controller.passwordController.value,
                                validator: (value) => Constant.validatePassword(value),
                                obscureText: controller.isPasswordVisible.value,
                                suffix: Icon(
                                  controller.isPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                                  color: AppThemeData.gallery500,
                                ).onTap(() {
                                  controller.isPasswordVisible.value = !controller.isPasswordVisible.value;
                                }),
                              ).expand(),
                      ],
                    ),
                    spaceH(height: 16),
                    // Show Mobile Number in a separate row when isEditing is false
                    if (!controller.isEditing.value)
                      Row(
                        children: [
                          MobileNumberTextField(
                            controller: controller.phoneNumberController.value,
                            countryCode: controller.countryCode.value!,
                            onPress: () {},
                            onCountryCodeChanged: (code) {
                              controller.countryCode.value = code;
                            },
                            title: "Phone Number".tr,
                            readOnly: controller.isEditing.value,
                          ).expand(),
                          spaceW(width: 20),
                          const SizedBox().expand(),
                        ],
                      ),
                  ],
                )
              : Column(
                  children: [
                    CustomTextFormField(hintText: "Enter First Name".tr, title: "First Name".tr, controller: controller.firstNameController.value),
                    spaceH(height: 16),
                    CustomTextFormField(hintText: "Enter Last Name".tr, title: "Last Name".tr, controller: controller.lastNameController.value),
                    spaceH(height: 16),
                    CustomTextFormField(
                      hintText: "Enter Email".tr,
                      title: "Email".tr,
                      readOnly: controller.isEditing.value == true ? true : false,
                      controller: controller.emailController.value,
                      validator: (value) => Constant.validateEmail(value),
                    ),
                    spaceH(height: 16),
                    Visibility(
                      visible: !controller.isEditing.value,
                      child: CustomTextFormField(
                        hintText: "Enter Password".tr,
                        title: "Password".tr,
                        readOnly: controller.isEditing.value == true ? true : false,
                        controller: controller.passwordController.value,
                        validator: (value) => Constant.validatePassword(value),
                        obscureText: controller.isPasswordVisible.value,
                        suffix: Icon(
                          controller.isPasswordVisible.value ? Icons.visibility_off : Icons.visibility,
                          color: AppThemeData.gallery500,
                        ).onTap(() {
                          controller.isPasswordVisible.value = !controller.isPasswordVisible.value;
                        }),
                      ).expand().paddingOnly(bottom: 16),
                    ),
                    MobileNumberTextField(
                      controller: controller.phoneNumberController.value,
                      countryCode: controller.countryCode.value!,
                      onPress: () {},
                      onCountryCodeChanged: (code) {
                        controller.countryCode.value = code;
                      },
                      title: "Phone Number".tr,
                      readOnly: controller.isEditing.value == true ? true : false,
                    )
                  ],
                ),
          spaceH(height: 24),
          Row(
            children: [
              SvgPicture.asset(
                "assets/icons/ic_user_fill.svg",
                color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
              ),
              spaceW(width: 8),
              TextCustom(title: "Vehicle Information".tr, fontSize: 16, fontFamily: FontFamily.medium),
            ],
          ),
          spaceH(height: 16),
          (ResponsiveWidget.isDesktop(context) || ResponsiveWidget.isTablet(context))
              ? Row(
                  children: [
                    // InkWell(
                    //   onTap: () async {
                    //     if (Constant.isDemo) {
                    //       DialogBox.demoDialogBox();
                    //     } else {
                    //       ImagePicker picker = ImagePicker();
                    //       final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    //       if (img != null) {
                    //         final allowedExtensions = ['jpg', 'jpeg', 'png'];
                    //         String fileExtension = img.name.split('.').last.toLowerCase();
                    //
                    //         if (!allowedExtensions.contains(fileExtension)) {
                    //           ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                    //           return;
                    //         }
                    //         File imageFile = File(img.path);
                    //         controller.vehicleImageController.value.text = img.name;
                    //         controller.vehicleImage.value = imageFile;
                    //         controller.mimeType.value = "${img.mimeType}";
                    //         controller.isImageUpdated.value = true;
                    //       }
                    //     }
                    //   },
                    //   child: DottedBorder(
                    //     options: RoundedRectDottedBorderOptions(
                    //       dashPattern: const [6, 6, 6, 6],
                    //       color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                    //       radius: const Radius.circular(12),
                    //     ),
                    //     child: Container(
                    //       height: 130.h,
                    //       width: 245.h,
                    //       decoration: const BoxDecoration(
                    //         borderRadius: BorderRadius.all(Radius.circular(12)),
                    //       ),
                    //       child: Obx(() {
                    //         final filePath = controller.vehicleImage.value.path;
                    //         final imageUrl = filePath.isNotEmpty ? filePath : controller.vehicleImageUrl.value;
                    //
                    //         return filePath.isNotEmpty || controller.vehicleImageUrl.value.isNotEmpty
                    //             ? ClipRRect(
                    //                 borderRadius: BorderRadius.circular(12),
                    //                 child: CachedNetworkImage(
                    //                   imageUrl: imageUrl,
                    //                   height: 130.h,
                    //                   fit: BoxFit.contain,
                    //                   errorWidget: (context, url, error) => const Icon(Icons.error),
                    //                 ),
                    //               )
                    //             : Padding(
                    //                 padding: paddingEdgeInsets(),
                    //                 child: Center(
                    //                   child: Column(
                    //                     mainAxisAlignment: MainAxisAlignment.center,
                    //                     children: [
                    //                       SvgPicture.asset(
                    //                         "assets/icons/ic_upload.svg",
                    //                         color: AppThemeData.lynch500,
                    //                       ),
                    //                       spaceH(height: 16),
                    //                       TextCustom(
                    //                         title: "Upload the Driving License".tr,
                    //                         maxLine: 2,
                    //                         color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                    //                         fontFamily: FontFamily.regular,
                    //                       ),
                    //                       TextCustom(
                    //                         title: "image must be a .jpg, .jpeg".tr,
                    //                         maxLine: 1,
                    //                         fontSize: 12,
                    //                         color: AppThemeData.secondary300,
                    //                         fontFamily: FontFamily.light,
                    //                       ),
                    //                     ],
                    //                   ),
                    //                 ),
                    //               );
                    //       }),
                    //     ),
                    //   ),
                    // ),
                    // spaceW(width: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Vehicle Type".tr,
                          fontSize: 14,
                        ),
                        spaceH(height: 10),
                        DropdownButtonFormField(
                          isExpanded: true,
                          onChanged: (value) {
                            controller.selectedVehicleType.value = value!;
                          },
                          value: controller.selectedVehicleType.value,
                          items: controller.vehicleType.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: TextCustom(
                                title: item,
                                fontFamily: FontFamily.regular,
                                fontSize: 14,
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch200 : AppThemeData.lynch800,
                              ),
                            );
                          }).toList(),
                          validator: (value) => value != null ? null : "This field required".tr,
                          icon: const Icon(Icons.keyboard_arrow_down_outlined),
                          focusColor: Colors.transparent,
                          elevation: 0,
                          hint: TextCustom(title: "Select Vehicle Type".tr, fontSize: 14, fontFamily: FontFamily.regular),
                          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch200,
                          decoration: Constant.DefaultInputDecoration(context),
                        ),
                        spaceH(height: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomTextFormField(
                              hintText: "Enter Vehicle Model Name".tr,
                              title: "Vehicle Model".tr,
                              controller: controller.vehicleModelController.value,
                            ).expand(),
                            spaceW(width: 16),
                            CustomTextFormField(
                              hintText: "Enter Vehicle Number".tr,
                              title: "Vehicle Number".tr,
                              controller: controller.vehicleNumberController.value,
                            ).expand(),
                          ],
                        ),
                      ],
                    ).expand(),
                  ],
                )
              : Column(
                  children: [
                    // controller.isEditing.value == true
                    //     ? InkWell(
                    //         onTap: () async {
                    //           if (Constant.isDemo) {
                    //             DialogBox.demoDialogBox();
                    //           } else {
                    //             ImagePicker picker = ImagePicker();
                    //             final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    //             if (img != null) {
                    //               final allowedExtensions = ['jpg', 'jpeg', 'png'];
                    //               String fileExtension = img.name.split('.').last.toLowerCase();
                    //
                    //               if (!allowedExtensions.contains(fileExtension)) {
                    //                 ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                    //                 return;
                    //               }
                    //               File imageFile = File(img.path);
                    //               controller.vehicleImageController.value.text = img.name;
                    //               controller.vehicleImage.value = imageFile;
                    //               controller.mimeType.value = "${img.mimeType}";
                    //               controller.isImageUpdated.value = true;
                    //             }
                    //           }
                    //         },
                    //         child: DottedBorder(
                    //           options: RoundedRectDottedBorderOptions(
                    //             dashPattern: const [6, 6, 6, 6],
                    //             color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                    //             radius: const Radius.circular(12),
                    //           ),
                    //           child: Container(
                    //               height: 124.h,
                    //               width: 333.h,
                    //               decoration: const BoxDecoration(
                    //                 borderRadius: BorderRadius.all(Radius.circular(12)),
                    //               ),
                    //               child: ClipRRect(
                    //                 borderRadius: BorderRadius.circular(12),
                    //                 child: CachedNetworkImage(
                    //                   imageUrl: controller.vehicleImage.value.path.isEmpty ? controller.vehicleImageUrl.value : controller.vehicleImage.value.path,
                    //                   height: 124.h,
                    //                   fit: BoxFit.contain,
                    //                 ),
                    //               )),
                    //         ),
                    //       )
                    //     : InkWell(
                    //         onTap: () async {
                    //           if (Constant.isDemo) {
                    //             DialogBox.demoDialogBox();
                    //           } else {
                    //             ImagePicker picker = ImagePicker();
                    //             final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    //             if (img != null) {
                    //               final allowedExtensions = ['jpg', 'jpeg', 'png'];
                    //               String fileExtension = img.name.split('.').last.toLowerCase();
                    //
                    //               if (!allowedExtensions.contains(fileExtension)) {
                    //                 ShowToastDialog.errorToast("Invalid file type. Please select a .jpg, .jpeg, or .png image.".tr);
                    //                 return;
                    //               }
                    //               File imageFile = File(img.path);
                    //               controller.vehicleImageController.value.text = img.name;
                    //               controller.vehicleImage.value = imageFile;
                    //               controller.mimeType.value = "${img.mimeType}";
                    //               controller.isImageUpdated.value = true;
                    //             }
                    //           }
                    //         },
                    //         child: DottedBorder(
                    //           options: RoundedRectDottedBorderOptions(
                    //             dashPattern: const [6, 6, 6, 6],
                    //             color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
                    //             radius: const Radius.circular(12),
                    //           ),
                    //           child: Container(
                    //               height: 124.h,
                    //               width: 333.h,
                    //               decoration: const BoxDecoration(
                    //                 borderRadius: BorderRadius.all(Radius.circular(12)),
                    //               ),
                    //               child: controller.vehicleImage.value.path.isNotEmpty
                    //                   ? ClipRRect(
                    //                       borderRadius: BorderRadius.circular(12),
                    //                       child: CachedNetworkImage(
                    //                         imageUrl: controller.vehicleImage.value.path,
                    //                         height: 124.h,
                    //                         fit: BoxFit.contain,
                    //                       ),
                    //                     )
                    //                   : Padding(
                    //                       padding: paddingEdgeInsets(),
                    //                       child: Center(
                    //                         child: Column(
                    //                           mainAxisAlignment: MainAxisAlignment.center,
                    //                           children: [
                    //                             SvgPicture.asset(
                    //                               "assets/icons/ic_upload.svg",
                    //                               color: AppThemeData.lynch500,
                    //                             ),
                    //                             spaceH(height: 16),
                    //                             TextCustom(
                    //                               title: "Upload the Driving License".tr,
                    //                               maxLine: 2,
                    //                               color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                    //                               fontFamily: FontFamily.regular,
                    //                             ),
                    //                             TextCustom(
                    //                               title: "image must be a .jpg, .jpeg".tr,
                    //                               maxLine: 1,
                    //                               fontSize: 12,
                    //                               color: AppThemeData.secondary300,
                    //                               fontFamily: FontFamily.light,
                    //                             ),
                    //                           ],
                    //                         ),
                    //                       ),
                    //                     )),
                    //         ),
                    //       ),
                    // spaceH(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextCustom(
                          title: "Vehicle Type".tr,
                          fontSize: 14,
                        ),
                        spaceH(height: 10),
                        DropdownButtonFormField(
                          isExpanded: true,
                          onChanged: (value) {
                            controller.selectedVehicleType.value = value!;
                          },
                          value: controller.selectedVehicleType.value,
                          items: controller.vehicleType.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: TextCustom(
                                title: item,
                                fontFamily: FontFamily.regular,
                                fontSize: 14,
                                color: themeChange.isDarkTheme() ? AppThemeData.lynch200 : AppThemeData.lynch800,
                              ),
                            );
                          }).toList(),
                          validator: (value) => value != null ? null : "This field required".tr,
                          icon: const Icon(Icons.keyboard_arrow_down_outlined),
                          focusColor: Colors.transparent,
                          elevation: 0,
                          hint: TextCustom(title: "Select Vehicle Type".tr, fontSize: 14, fontFamily: FontFamily.regular),
                          dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch200,
                          decoration: Constant.DefaultInputDecoration(context),
                        ),
                        spaceH(height: 16),
                        CustomTextFormField(hintText: "Enter Vehicle Model Name".tr, title: "Vehicle Model".tr, controller: controller.vehicleModelController.value),
                        spaceH(height: 16),
                        CustomTextFormField(hintText: "Enter Vehicle Number".tr, title: "Vehicle Number".tr, controller: controller.vehicleNumberController.value),
                      ],
                    ),
                  ],
                ),
          spaceH(height: 24),
          Row(
            children: [
              SvgPicture.asset(
                "assets/icons/ic_zone_fill.svg",
                width: 24,
                height: 24,
                color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
              ),
              spaceW(width: 8),
              TextCustom(title: "Select Delivery Zones".tr, fontSize: 16, fontFamily: FontFamily.medium),
            ],
          ),
          spaceH(height: 12),
          Obx(() {
            return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: controller.availableZones.map((zone) {
                  final isSelected = controller.selectedZones.any((e) => e.id == zone.id);

                  return GestureDetector(
                    onTap: () => controller.toggleZone(zone),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppThemeData.primary500
                            : themeChange.isDarkTheme()
                                ? AppThemeData.lynch800
                                : AppThemeData.lynch100,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected)
                            const Icon(Icons.check, size: 16, color: AppThemeData.lynch50)
                          else
                            Icon(Icons.add, size: 16, color: themeChange.isDarkTheme() ? AppThemeData.lynch400 : AppThemeData.lynch600),
                          const SizedBox(width: 6),
                          TextCustom(
                            title: zone.name ?? "",
                            color: isSelected
                                ? AppThemeData.lynch50
                                : themeChange.isDarkTheme()
                                    ? AppThemeData.lynch400
                                    : AppThemeData.lynch600,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList());
          }),
          spaceH(height: 24),
          if (Constant.isDriverDocumentVerification == true)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      "assets/icons/ic_document.svg",
                      color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                    ),
                    spaceW(width: 8),
                    TextCustom(title: "Upload Document".tr, fontSize: 16, fontFamily: FontFamily.medium),
                  ],
                ),
                spaceH(height: 24),
                ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: controller.verifyDocumentList.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    VerifyDocumentModel documentModel = controller.verifyDocumentList[index];
                    String title = index < controller.documentsList.length ? controller.documentsList[index].title ?? "Unknown Document".tr : "Unknown Document".tr;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextCustom(
                            title: title.tr,
                            color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch900,
                            fontFamily: FontFamily.medium,
                          ),
                          spaceH(height: 12),
                          Row(
                            children: [
                              Expanded(child: buildDocumentTile(themeChange: themeChange, index: index, documentModel: documentModel, imageIndex: 0, controller: controller)),

                              /// BACK SIDE if isTwoSide == true
                              if (documentModel.isTwoSide == true) ...[
                                spaceW(width: 10),
                                Expanded(child: buildDocumentTile(themeChange: themeChange, index: index, documentModel: documentModel, imageIndex: 1, controller: controller)),
                              ]
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                )
              ],
            )
        ],
        bottomWidgetList: [
          CustomButtonWidget(
            title: "Close".tr,
            buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
            onPress: () {
              Navigator.pop(context);
            },
          ),
          spaceW(),
          CustomButtonWidget(
            title: "Save".tr,
            buttonColor: AppThemeData.primary500,
            onPress: () {
              if (Constant.isDemo) {
                DialogBox.demoDialogBox();
              } else {
                bool areImagesUploaded = controller.verifyDocumentList.every((doc) => doc.documentImage!.isNotEmpty);
                if (controller.firstNameController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter First Name..".tr);
                } else if (controller.lastNameController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter Last Name..".tr);
                } else if (controller.isEditing.value != true && controller.phoneNumberController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter Phone Number..".tr);
                } else if (controller.isEditing.value == false && controller.emailController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter Email..".tr);
                } else if (controller.isEditing.value == false && controller.passwordController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter Password..".tr);
                } else if (controller.selectedVehicleType.value.isEmpty) {
                  ShowToastDialog.errorToast("Please Select Vehicle Type..".tr);
                } else if (controller.vehicleModelController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter Vehicle Model..".tr);
                } else if (controller.vehicleNumberController.value.text.isEmpty) {
                  ShowToastDialog.errorToast("Please Enter Vehicle Number".tr);
                } else if (Constant.isDriverDocumentVerification == true && areImagesUploaded == false) {
                  ShowToastDialog.errorToast("Please Upload Document..".tr);
                } else if (controller.selectedZones.isEmpty) {
                  ShowToastDialog.errorToast("Please select at least one delivery zone".tr);
                } else {
                  Get.back();
                  Future.delayed(const Duration(milliseconds: 150), () {
                    Constant.waitingLoader();
                    controller.isEditing.value == true ? controller.updateDeliveryBoy() : controller.addDeliveryBoy();
                  });
                }
              }
            },
          ),
        ],
      );
    });
  }

  Widget buildDocumentTile({
    required themeChange,
    required int index,
    required VerifyDocumentModel documentModel,
    required int imageIndex,
    required DeliveryBoyController controller,
  }) {
    final isEditing = controller.isEditing.value;
    final verifyDocs = controller.driverModel.value.verifyDocument;

    String? networkImage;
    Uint8List? localImage;

    if (isEditing &&
        verifyDocs != null &&
        index < verifyDocs.length &&
        verifyDocs[index].documentImage != null &&
        verifyDocs[index].documentImage!.length > imageIndex &&
        verifyDocs[index].documentImage![imageIndex] != null) {
      networkImage = verifyDocs[index].documentImage![imageIndex];
    } else if (documentModel.documentImage != null && documentModel.documentImage!.length > imageIndex && documentModel.documentImage![imageIndex] != null) {
      localImage = documentModel.documentImage![imageIndex];
    }

    return InkWell(
      onTap: () {
        controller.documentPickFile(
          imageIndex: imageIndex,
          docIndex: index,
          source: ImageSource.gallery,
          verifyDocumentModel: documentModel,
        );
      },
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          dashPattern: const [6, 6, 6, 6],
          color: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch300,
          radius: const Radius.circular(12),
        ),
        child: Container(
          width: double.infinity,
          height: 150.h,
          padding: paddingEdgeInsets(),
          child: networkImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: CachedNetworkImage(
                    imageUrl: networkImage,
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                )
              : localImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.memory(
                        localImage,
                        fit: BoxFit.contain,
                        width: double.infinity,
                      ),
                    )
                  : buildUploadPlaceholder(themeChange),
        ),
      ),
    );
  }

  Widget buildUploadPlaceholder(themeChange) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          "assets/icons/ic_upload.svg",
          height: 25,
          width: 18,
        ),
        spaceH(height: 16),
        TextCustom(
          title: "Upload Document".tr,
          color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch900,
          fontFamily: FontFamily.regular,
        ),
        TextCustom(
          title: "image must be a .jpg, .jpeg".tr,
          fontSize: 12,
          color: AppThemeData.secondary300,
          fontFamily: FontFamily.light,
        ),
      ],
    );
  }
}

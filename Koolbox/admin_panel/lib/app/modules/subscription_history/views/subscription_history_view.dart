import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/owner_model.dart';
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
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../controllers/subscription_history_controller.dart';

class SubscriptionHistoryView extends GetView<SubscriptionHistoryController> {
  const SubscriptionHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return GetX<SubscriptionHistoryController>(
        init: SubscriptionHistoryController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
            appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
            drawer: Drawer(
              width: 270,
              backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
              child: const MenuWidget(isDrawer: true),
            ),
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ResponsiveWidget.isDesktop(context)) ...{const MenuWidget()},
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: paddingEdgeInsets(),
                          child: Column(
                            children: [
                              ScreenHeaderCard(
                                icon: Icons.history_rounded,
                                title: controller.title.value.tr,
                                trailing: ResponsiveWidget.isDesktop(context)
                                    ? Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        mainAxisSize: MainAxisSize.max,
                                        children: [
                                          Row(
                                            children: [
                                              Center(
                                                child: SizedBox(
                                                  width: 160,
                                                  child: DropdownSearch<OwnerModel>(
                                                    items: (f, cs) => controller.allOwnerList,
                                                    itemAsString: (OwnerModel item) => item.fullNameString(),
                                                    compareFn: (item, selectedItem) => item.id == selectedItem.id,
                                                    onSelected: (OwnerModel? selectedItem) async {
                                                      controller.ownerId.value = selectedItem!.id!;
                                                      if (selectedItem.id == 'All') {
                                                        controller.ownerId.value = 'All';
                                                        await FireStoreUtils.countSubscriptionPlan(
                                                          'All',
                                                          controller.selectedDateRange.value,
                                                        );
                                                        await controller.setPagination(controller.totalItemPerPage.value);
                                                      } else {
                                                        await FireStoreUtils.countSubscriptionPlan(
                                                          controller.ownerId.value,
                                                          controller.selectedDateRange.value,
                                                        );
                                                        await controller.setPagination(controller.totalItemPerPage.value);
                                                      }
                                                    },
                                                    dropdownBuilder: (context, selectedItem) {
                                                      return TextCustom(
                                                        title: selectedItem != null ? selectedItem.fullNameString() : 'All Owner',
                                                        fontFamily: FontFamily.regular,
                                                        fontSize: 16,
                                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                      );
                                                    },
                                                    suffixProps: const DropdownSuffixProps(
                                                        dropdownButtonProps: DropdownButtonProps(
                                                      iconClosed: Icon(
                                                        Icons.arrow_drop_down,
                                                        color: AppThemeData.lynch500,
                                                      ),
                                                      iconOpened: Icon(
                                                        Icons.arrow_drop_up,
                                                        color: AppThemeData.lynch500,
                                                      ),
                                                    )),
                                                    popupProps: PopupProps.menu(
                                                        showSearchBox: true,
                                                        showSelectedItems: true,
                                                        constraints: const BoxConstraints(maxHeight: 300),
                                                        menuProps: MenuProps(
                                                          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                                          elevation: 2,
                                                          borderRadius: BorderRadius.circular(10),
                                                        ),
                                                        searchFieldProps: TextFieldProps(
                                                            cursorColor: AppThemeData.primary500,
                                                            style: TextStyle(fontSize: 16, color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800),
                                                            decoration: InputDecoration(
                                                              fillColor: themeChange.isDarkTheme() ? AppThemeData.background : AppThemeData.lynch500,
                                                              contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                                              hintText: "Search Owner".tr,
                                                              hintStyle: TextStyle(
                                                                fontFamily: FontFamily.regular,
                                                                fontSize: 16,
                                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch800,
                                                              ),
                                                              focusedBorder: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(10),
                                                                borderSide: BorderSide(
                                                                  width: 0.5,
                                                                  color: AppThemeData.primary500,
                                                                ),
                                                              ),
                                                              border: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(10),
                                                                borderSide: BorderSide(
                                                                  width: 0.5,
                                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.lynch900,
                                                                ),
                                                              ),
                                                              errorBorder: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(10),
                                                                borderSide: const BorderSide(width: 0.5, color: AppThemeData.red500),
                                                              ),
                                                            )),
                                                        itemBuilder: (context, item, isDisabled, isSelected) {
                                                          return Padding(
                                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                            child: Text('${item.firstName}',
                                                                style: TextStyle(
                                                                  fontFamily: FontFamily.regular,
                                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                                )),
                                                          );
                                                        }),
                                                    decoratorProps: DropDownDecoratorProps(decoration: defaultInputDecorationForSearchDropDown(context)),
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
                                                    onChanged: (String? statusType) async {
                                                      final now = DateTime.now();
                                                      controller.selectedDateOption.value = statusType ?? "All";
                                                      switch (statusType) {
                                                        case 'Last Month':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: now.subtract(const Duration(days: 30)),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          await FireStoreUtils.countSubscriptionPlan(
                                                            controller.ownerId.value,
                                                            controller.selectedDateRange.value,
                                                          );
                                                          await controller.setPagination(controller.totalItemPerPage.value);
                                                          break;
                                                        case 'Last 6 Months':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year, now.month - 6, now.day),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          await FireStoreUtils.countSubscriptionPlan(
                                                            controller.ownerId.value,
                                                            controller.selectedDateRange.value,
                                                          );
                                                          await controller.setPagination(controller.totalItemPerPage.value);
                                                          break;
                                                        case 'Last Year':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year - 1, now.month, now.day),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          await FireStoreUtils.countSubscriptionPlan(
                                                            controller.ownerId.value,
                                                            controller.selectedDateRange.value,
                                                          );
                                                          await controller.setPagination(controller.totalItemPerPage.value);
                                                          break;
                                                        case 'Custom':
                                                          showDateRangePicker(context);
                                                          break;
                                                        case 'All':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year, 1, 1),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          break;

                                                        default:
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year, 1, 1),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          break;
                                                      }
                                                    },
                                                    initialValue: controller.selectedDateOption.value,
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
                                              NumberOfRowsDropDown(
                                                controller: controller,
                                              ),
                                              ContainerCustom(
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
                                                                title: "Subscription History Download".tr,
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
                                                                              controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                                                start: DateTime(now.year, 1, 1),
                                                                                end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                                              );
                                                                              break;
                                                                          }

                                                                          controller.isCustomVisible.value = statusType == 'Custom'; // if needed
                                                                        },
                                                                        initialValue: controller.selectedDateOptionForPdf.value,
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
                                                                                if (controller.selectedDateOptionForPdf.value == 'Custom' &&
                                                                                    controller.dateRangeController.value.text.isEmpty) {
                                                                                  ShowToastDialog.errorToast("Please select both a start and end date.".tr);
                                                                                  return;
                                                                                } else {
                                                                                  controller.downloadSubscriptionHistoryPdf(context);
                                                                                }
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
                                                  )),
                                            ],
                                          )
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              ContainerCustom(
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
                                                                title: "Subscription History Download".tr,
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
                                                                              controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                                                start: DateTime(now.year, 1, 1),
                                                                                end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                                              );
                                                                              break;
                                                                          }

                                                                          controller.isCustomVisible.value = statusType == 'Custom'; // if needed
                                                                        },
                                                                        initialValue: controller.selectedDateOptionForPdf.value,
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
                                                                                if (controller.selectedDateOptionForPdf.value == 'Custom' &&
                                                                                    controller.dateRangeController.value.text.isEmpty) {
                                                                                  ShowToastDialog.errorToast("Please select both a start and end date.".tr);
                                                                                  return;
                                                                                } else {
                                                                                  controller.downloadSubscriptionHistoryPdf(context);
                                                                                }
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
                                                  )),
                                            ],
                                          ),
                                          spaceH(height: 16),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: DropdownSearch<OwnerModel>(
                                                  items: (f, cs) => controller.allOwnerList,
                                                  itemAsString: (OwnerModel item) => item.fullNameString(),
                                                  compareFn: (item, selectedItem) => item.id == selectedItem.id,
                                                  onSelected: (OwnerModel? selectedItem) async {
                                                    controller.ownerId.value = selectedItem!.id!;
                                                    if (selectedItem.id == 'All') {
                                                      controller.ownerId.value = 'All';
                                                      await FireStoreUtils.countSubscriptionPlan(
                                                        'All',
                                                        controller.selectedDateRange.value,
                                                      );
                                                      await controller.setPagination(controller.totalItemPerPage.value);
                                                    } else {
                                                      await FireStoreUtils.countSubscriptionPlan(
                                                        controller.ownerId.value,
                                                        controller.selectedDateRange.value,
                                                      );
                                                      await controller.setPagination(controller.totalItemPerPage.value);
                                                    }
                                                  },
                                                  dropdownBuilder: (context, selectedItem) {
                                                    return TextCustom(
                                                      title: selectedItem != null ? selectedItem.fullNameString() : 'All Owner',
                                                      fontFamily: FontFamily.regular,
                                                      fontSize: 16,
                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                    );
                                                  },
                                                  suffixProps: const DropdownSuffixProps(
                                                      dropdownButtonProps: DropdownButtonProps(
                                                    iconClosed: Icon(
                                                      Icons.arrow_drop_down,
                                                      color: AppThemeData.lynch500,
                                                    ),
                                                    iconOpened: Icon(
                                                      Icons.arrow_drop_up,
                                                      color: AppThemeData.lynch500,
                                                    ),
                                                  )),
                                                  popupProps: PopupProps.menu(
                                                      showSearchBox: true,
                                                      showSelectedItems: true,
                                                      constraints: const BoxConstraints(maxHeight: 300),
                                                      menuProps: MenuProps(
                                                        backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                                        elevation: 2,
                                                        borderRadius: BorderRadius.circular(10),
                                                      ),
                                                      searchFieldProps: TextFieldProps(
                                                          cursorColor: AppThemeData.primary500,
                                                          style: TextStyle(fontSize: 16, color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800),
                                                          decoration: InputDecoration(
                                                            fillColor: themeChange.isDarkTheme() ? AppThemeData.background : AppThemeData.lynch500,
                                                            contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                                            hintText: "Search Owner".tr,
                                                            hintStyle: TextStyle(
                                                              fontFamily: FontFamily.regular,
                                                              fontSize: 16,
                                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch800,
                                                            ),
                                                            focusedBorder: OutlineInputBorder(
                                                              borderRadius: BorderRadius.circular(10),
                                                              borderSide: BorderSide(
                                                                width: 0.5,
                                                                color: AppThemeData.primary500,
                                                              ),
                                                            ),
                                                            border: OutlineInputBorder(
                                                              borderRadius: BorderRadius.circular(10),
                                                              borderSide: BorderSide(
                                                                width: 0.5,
                                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.lynch900,
                                                              ),
                                                            ),
                                                            errorBorder: OutlineInputBorder(
                                                              borderRadius: BorderRadius.circular(10),
                                                              borderSide: const BorderSide(width: 0.5, color: AppThemeData.red500),
                                                            ),
                                                          )),
                                                      itemBuilder: (context, item, isDisabled, isSelected) {
                                                        return Padding(
                                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                          child: Text('${item.firstName}',
                                                              style: TextStyle(
                                                                fontFamily: FontFamily.regular,
                                                                color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                              )),
                                                        );
                                                      }),
                                                  decoratorProps: DropDownDecoratorProps(decoration: defaultInputDecorationForSearchDropDown(context)),
                                                ),
                                              ),
                                              spaceW(),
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
                                                          await FireStoreUtils.countSubscriptionPlan(
                                                            controller.ownerId.value,
                                                            controller.selectedDateRange.value,
                                                          );
                                                          await controller.setPagination(controller.totalItemPerPage.value);
                                                          break;
                                                        case 'Last 6 Months':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year, now.month - 6, now.day),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          await FireStoreUtils.countSubscriptionPlan(
                                                            controller.ownerId.value,
                                                            controller.selectedDateRange.value,
                                                          );
                                                          await controller.setPagination(controller.totalItemPerPage.value);
                                                          break;
                                                        case 'Last Year':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year - 1, now.month, now.day),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          await FireStoreUtils.countSubscriptionPlan(
                                                            controller.ownerId.value,
                                                            controller.selectedDateRange.value,
                                                          );
                                                          await controller.setPagination(controller.totalItemPerPage.value);
                                                          break;
                                                        case 'Custom':
                                                          showDateRangePicker(context);
                                                          break;
                                                        case 'All':
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year, 1, 1),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          break;

                                                        default:
                                                          controller.selectedDateRange.value = DateTimeRange(
                                                            start: DateTime(now.year, 1, 1),
                                                            end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                          );
                                                          break;
                                                      }
                                                    },
                                                    initialValue: controller.selectedDateOption.value,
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
                                              NumberOfRowsDropDown(
                                                controller: controller,
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                              ),
                              const SizedBox(height: 16),
                              SectionCard(
                                child: Column(
                                  children: [
                                    SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            minWidth: Constant.tableWidth(context),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: controller.isLoading.value
                                                ? Constant.loader()
                                                : controller.currentPageHistory.isEmpty
                                                    ? TextCustom(
                                                        title: "No Purchased Subscription History Available".tr,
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
                                                            WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                        columns: [
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Name".tr, width: 180),
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Subscription Name".tr, width: 200),
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Price".tr, width: 100),
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Payment Type".tr, width: 160),
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Status".tr, width: 100),
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Expiry Date".tr, width: 160),
                                                          CommonUI.dataColumnWidget(context, columnTitle: "Created Date".tr, width: 160),
                                                        ],
                                                        rows: controller.currentPageHistory
                                                            .map(
                                                              (subscription) => DataRow(cells: [
                                                                DataCell(
                                                                  FutureBuilder<OwnerModel?>(
                                                                      future: FireStoreUtils.getOwnerByOwnerId(subscription.ownerId.toString()), // async work
                                                                      builder: (BuildContext context, AsyncSnapshot<OwnerModel?> snapshot) {
                                                                        switch (snapshot.connectionState) {
                                                                          case ConnectionState.waiting:
                                                                            return const SizedBox();
                                                                          default:
                                                                            if (snapshot.hasError) {
                                                                              return TextCustom(
                                                                                title: 'Error: ${snapshot.error}',
                                                                              );
                                                                            } else {
                                                                              OwnerModel owner = snapshot.data!;
                                                                              return Container(
                                                                                alignment: Alignment.centerLeft,
                                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                                child: TextButton(
                                                                                  onPressed: () {},
                                                                                  child: TextCustom(
                                                                                    title: owner.fullNameString().isEmpty
                                                                                        ? "N/A"
                                                                                        : owner.fullNameString() == "Unknown User"
                                                                                            ? "User Deleted".tr
                                                                                            : owner.fullNameString(),
                                                                                  ),
                                                                                ),
                                                                              );
                                                                            }
                                                                        }
                                                                      }),
                                                                ),
                                                                DataCell(
                                                                  Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(title: subscription.subscriptionPlan!.title.toString())),
                                                                ),
                                                                DataCell(
                                                                  Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(title: Constant.amountShow(amount: subscription.subscriptionPlan!.price.toString()))),
                                                                ),
                                                                DataCell(
                                                                  Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(
                                                                          title: subscription.paymentType == null || subscription.paymentType!.isEmpty
                                                                              ? "Free Plan".tr
                                                                              : subscription.paymentType!)),
                                                                ),
                                                                DataCell(
                                                                  Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(
                                                                        title: (subscription.expireDate == null || subscription.expireDate!.toDate().isAfter(DateTime.now()))
                                                                            ? "Active".tr
                                                                            : "Expired".tr,
                                                                        color: (subscription.expireDate == null || subscription.expireDate!.toDate().isAfter(DateTime.now()))
                                                                            ? AppThemeData.success300
                                                                            : AppThemeData.red300,
                                                                      )),
                                                                ),
                                                                DataCell(
                                                                  Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(
                                                                          title: subscription.expireDate == null
                                                                              ? "Unlimited Days".tr
                                                                              : Constant.timestampToDateTime(subscription.expireDate!))),
                                                                ),
                                                                DataCell(
                                                                  Container(
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(title: Constant.timestampToDateTime(subscription.createdAt!))),
                                                                ),
                                                              ]),
                                                            )
                                                            .toList(),
                                                      ),
                                          ),
                                        )),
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
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          );
        });
  }

  Future<void> showDateRangePicker(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Select Date".tr),
          content: SizedBox(
            height: 300,
            width: 300,
            child: SfDateRangePicker(
                initialDisplayDate: DateTime.now(),
                maxDate: DateTime.now(),
                selectionMode: DateRangePickerSelectionMode.range,
                onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                  if (args.value is PickerDateRange) {
                    final PickerDateRange range = args.value;

                    controller.startDate = range.startDate;
                    controller.endDate = range.endDate ?? range.startDate;

                    if (controller.startDate != null && controller.endDate != null) {
                      controller.selectedDateRange.value = DateTimeRange(
                        start: controller.startDate!,
                        end: DateTime(controller.endDate!.year, controller.endDate!.month, controller.endDate!.day, 23, 59, 59),
                      );
                    }
                  }
                }),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () async {
                  controller.selectedDateRange.value = DateTimeRange(
                    start: DateTime(DateTime.now().year, DateTime.now().month - 5, 1),
                    end: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, 23, 59, 59, 999),
                  );
                  Navigator.of(context).pop();
                },
                child: Text("clear".tr)),
            TextButton(
              onPressed: () async {
                await FireStoreUtils.countSubscriptionPlan(
                  controller.ownerId.value,
                  controller.selectedDateRange.value,
                );
                await controller.setPagination(controller.totalItemPerPage.value);
                Navigator.of(context).pop();
              },
              child: Text("OK".tr),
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
          title: Text("Select Date".tr),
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
                child: Text("clear".tr)),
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
              child: Text("OK".tr),
            ),
          ],
        );
      },
    );
  }
}

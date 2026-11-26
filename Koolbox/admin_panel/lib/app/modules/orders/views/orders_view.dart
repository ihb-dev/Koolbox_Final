// ignore_for_file: deprecated_member_use, depend_on_referenced_packages, use_build_context_synchronously

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/send_notification.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/order_model.dart';
import 'package:admin_panel/app/models/owner_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/models/vendor_model.dart';
import 'package:admin_panel/app/models/wallet_transaction_model.dart';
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
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import '../../../models/driver_user_model.dart';
import '../controllers/orders_controller.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:intl/intl.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<OrdersController>(
      init: OrdersController(),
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
                            icon: Icons.receipt_long_rounded,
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
                                                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                    start: now.subtract(const Duration(days: 30)),
                                                    end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                  );
                                                  await FireStoreUtils.countStatusWiseBooking(
                                                      driverId: controller.driverId.value,
                                                      status: controller.selectedOrderStatusForData.value,
                                                      dateTimeRange: controller.selectedDateRange.value,
                                                      restaurantId: controller.restaurantId.value);
                                                  await controller.setPagination(controller.totalItemPerPage.value);
                                                  break;
                                                case 'Last 6 Months':
                                                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                    start: DateTime(now.year, now.month - 6, now.day),
                                                    end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                  );
                                                  await FireStoreUtils.countStatusWiseBooking(
                                                      driverId: controller.driverId.value,
                                                      status: controller.selectedOrderStatusForData.value,
                                                      dateTimeRange: controller.selectedDateRange.value,
                                                      restaurantId: controller.restaurantId.value);
                                                  await controller.setPagination(controller.totalItemPerPage.value);
                                                  break;
                                                case 'Last Year':
                                                  controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                    start: DateTime(now.year - 1, now.month, now.day),
                                                    end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                  );
                                                  await FireStoreUtils.countStatusWiseBooking(
                                                      driverId: controller.driverId.value,
                                                      status: controller.selectedOrderStatusForData.value,
                                                      dateTimeRange: controller.selectedDateRange.value,
                                                      restaurantId: controller.restaurantId.value);
                                                  await controller.setPagination(controller.totalItemPerPage.value);
                                                  break;
                                                case 'Custom':
                                                  showDateRangePicker(context);
                                                  break;
                                                case 'All':
                                                default:
                                                  controller.selectedDateRangeForPdf.value = DateTimeRange(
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
                                      SizedBox(
                                        width: 160,
                                        child: DropdownSearch<DriverUserModel>(
                                          items: (f, cs) => controller.allDriverList,
                                          itemAsString: (DriverUserModel item) => '${item.firstName}',
                                          compareFn: (item, selectedItem) => item.driverId == selectedItem.driverId,
                                          onSelected: (DriverUserModel? selectedItem) async {
                                            controller.driverId.value = selectedItem!.driverId!;
                                            if (selectedItem.driverId == 'All') {
                                              controller.driverId.value = 'All';
                                              await FireStoreUtils.countStatusWiseBooking(
                                                driverId: 'All',
                                                status: controller.selectedBookingStatusForData.value,
                                                dateTimeRange: controller.selectedDateRange.value,
                                                restaurantId: controller.restaurantId.value,
                                              );
                                              await controller.setPagination(controller.totalItemPerPage.value);
                                            } else {
                                              await FireStoreUtils.countStatusWiseBooking(
                                                driverId: controller.driverId.value,
                                                status: controller.selectedBookingStatusForData.value,
                                                dateTimeRange: controller.selectedDateRange.value,
                                                restaurantId: controller.restaurantId.value,
                                              );
                                              await controller.setPagination(controller.totalItemPerPage.value);
                                            }
                                          },
                                          dropdownBuilder: (context, selectedItem) {
                                            return TextCustom(
                                              title: selectedItem != null ? '${selectedItem.firstName}' : 'All Driver'.tr,
                                              fontFamily: FontFamily.regular,
                                              fontSize: 16,
                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                            );
                                          },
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
                                                style: TextStyle(
                                                  color: AppThemeData.lynch200,
                                                  fontFamily: FontFamily.regular,
                                                  fontSize: 16,
                                                ),
                                                decoration: InputDecoration(
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                                  hintText: "Search Driver".tr,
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
                                                    borderSide: const BorderSide(
                                                      width: 0.5,
                                                    ),
                                                  ),
                                                )),
                                            itemBuilder: (context, item, isDisabled, isSelected) {
                                              return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                child: TextCustom(
                                                  title: item.firstName.toString(),
                                                  textAlign: TextAlign.start,
                                                  fontFamily: FontFamily.regular,
                                                  fontSize: 16,
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                ),
                                              );
                                            },
                                          ),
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
                                          decoratorProps: DropDownDecoratorProps(decoration: defaultInputDecorationForSearchDropDown(context)),
                                        ),
                                      ),
                                      spaceW(),
                                      SizedBox(
                                        width: 160,
                                        child: DropdownSearch<VendorModel>(
                                          items: (f, cs) => controller.allRestaurantList,
                                          itemAsString: (VendorModel item) => item.vendorName.toString(),
                                          compareFn: (item, selectedItem) => item.id == selectedItem.id,
                                          onSelected: (VendorModel? selectedItem) async {
                                            final selectedId = selectedItem?.id ?? 'All';
                                            controller.restaurantId.value = selectedId;
                                            await FireStoreUtils.countStatusWiseBooking(
                                              driverId: controller.driverId.value,
                                              status: controller.selectedBookingStatusForData.value,
                                              dateTimeRange: controller.selectedDateRange.value,
                                              restaurantId: selectedId,
                                            );

                                            await controller.setPagination(controller.totalItemPerPage.value);
                                          },
                                          dropdownBuilder: (context, selectedItem) {
                                            return TextCustom(
                                              title: selectedItem != null ? selectedItem.vendorName.toString() : 'All Restaurant'.tr,
                                              fontFamily: FontFamily.regular,
                                              fontSize: 16,
                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                            );
                                          },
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
                                              style: TextStyle(
                                                color: AppThemeData.lynch200,
                                                fontFamily: FontFamily.regular,
                                                fontSize: 16,
                                              ),
                                              decoration: InputDecoration(
                                                contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                                hintText: "Search Restaurant".tr,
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
                                                  borderSide: const BorderSide(width: 0.5, color: AppThemeData.danger400),
                                                ),
                                              ),
                                            ),
                                            itemBuilder: (context, item, isDisabled, isSelected) {
                                              return Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                child: TextCustom(
                                                  title: item.vendorName.toString(),
                                                  fontFamily: FontFamily.regular,
                                                  textAlign: TextAlign.start,
                                                  fontSize: 16,
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                ),
                                              );
                                            },
                                          ),
                                          suffixProps: const DropdownSuffixProps(
                                            dropdownButtonProps: DropdownButtonProps(
                                              iconClosed: Icon(Icons.arrow_drop_down, color: AppThemeData.lynch500),
                                              iconOpened: Icon(Icons.arrow_drop_up, color: AppThemeData.lynch500),
                                            ),
                                          ),
                                          decoratorProps: DropDownDecoratorProps(
                                            decoration: defaultInputDecorationForSearchDropDown(context),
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
                                            onChanged: (String? statusType) {
                                              controller.selectedOrderStatus.value = statusType ?? "All";
                                              controller.getOrderDataByOrderStatus();
                                            },
                                            value: controller.selectedOrderStatus.value,
                                            items: controller.orderStatus.map<DropdownMenuItem<String>>((String value) {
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
                                      NumberOfRowsDropDown(controller: controller),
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
                                                      controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                        start: now.subtract(const Duration(days: 30)),
                                                        end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                      );
                                                      await FireStoreUtils.countStatusWiseBooking(
                                                          driverId: controller.driverId.value,
                                                          status: controller.selectedOrderStatusForData.value,
                                                          dateTimeRange: controller.selectedDateRange.value,
                                                          restaurantId: controller.restaurantId.value);
                                                      await controller.setPagination(controller.totalItemPerPage.value);
                                                      break;
                                                    case 'Last 6 Months':
                                                      controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                        start: DateTime(now.year, now.month - 6, now.day),
                                                        end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                      );
                                                      await FireStoreUtils.countStatusWiseBooking(
                                                          driverId: controller.driverId.value,
                                                          status: controller.selectedOrderStatusForData.value,
                                                          dateTimeRange: controller.selectedDateRange.value,
                                                          restaurantId: controller.restaurantId.value);
                                                      await controller.setPagination(controller.totalItemPerPage.value);
                                                      break;
                                                    case 'Last Year':
                                                      controller.selectedDateRangeForPdf.value = DateTimeRange(
                                                        start: DateTime(now.year - 1, now.month, now.day),
                                                        end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                                      );
                                                      await FireStoreUtils.countStatusWiseBooking(
                                                          driverId: controller.driverId.value,
                                                          status: controller.selectedOrderStatusForData.value,
                                                          dateTimeRange: controller.selectedDateRange.value,
                                                          restaurantId: controller.restaurantId.value);
                                                      await controller.setPagination(controller.totalItemPerPage.value);
                                                      break;
                                                    case 'Custom':
                                                      showDateRangePicker(context);
                                                      break;
                                                    case 'All':
                                                    default:
                                                      controller.selectedDateRangeForPdf.value = DateTimeRange(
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
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: DropdownSearch<DriverUserModel>(
                                              items: (f, cs) => controller.allDriverList,
                                              itemAsString: (DriverUserModel item) => '${item.firstName}',
                                              compareFn: (item, selectedItem) => item.driverId == selectedItem.driverId,
                                              onSelected: (DriverUserModel? selectedItem) async {
                                                controller.driverId.value = selectedItem!.driverId!;
                                                if (selectedItem.driverId == 'All') {
                                                  controller.driverId.value = 'All';
                                                  await FireStoreUtils.countStatusWiseBooking(
                                                    driverId: 'All',
                                                    status: controller.selectedBookingStatusForData.value,
                                                    dateTimeRange: controller.selectedDateRange.value,
                                                    restaurantId: controller.restaurantId.value,
                                                  );
                                                  await controller.setPagination(controller.totalItemPerPage.value);
                                                } else {
                                                  await FireStoreUtils.countStatusWiseBooking(
                                                    driverId: controller.driverId.value,
                                                    status: controller.selectedBookingStatusForData.value,
                                                    dateTimeRange: controller.selectedDateRange.value,
                                                    restaurantId: controller.restaurantId.value,
                                                  );
                                                  await controller.setPagination(controller.totalItemPerPage.value);
                                                }
                                              },
                                              dropdownBuilder: (context, selectedItem) {
                                                return TextCustom(
                                                  title: selectedItem != null ? '${selectedItem.firstName}' : 'All Driver'.tr,
                                                  fontFamily: FontFamily.regular,
                                                  fontSize: 16,
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                );
                                              },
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
                                                    style: TextStyle(
                                                      color: AppThemeData.lynch200,
                                                      fontFamily: FontFamily.regular,
                                                      fontSize: 16,
                                                    ),
                                                    decoration: InputDecoration(
                                                      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                                      hintText: "Search Driver".tr,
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
                                                        borderSide: const BorderSide(
                                                          width: 0.5,
                                                        ),
                                                      ),
                                                    )),
                                                itemBuilder: (context, item, isDisabled, isSelected) {
                                                  return Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                    child: TextCustom(
                                                      title: item.firstName.toString(),
                                                      textAlign: TextAlign.start,
                                                      fontFamily: FontFamily.regular,
                                                      fontSize: 16,
                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                    ),
                                                  );
                                                },
                                              ),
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
                                              decoratorProps: DropDownDecoratorProps(decoration: defaultInputDecorationForSearchDropDown(context)),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: DropdownSearch<VendorModel>(
                                              items: (f, cs) => controller.allRestaurantList,
                                              itemAsString: (VendorModel item) => item.vendorName.toString(),
                                              compareFn: (item, selectedItem) => item.id == selectedItem.id,
                                              onSelected: (VendorModel? selectedItem) async {
                                                final selectedId = selectedItem?.id ?? 'All';
                                                controller.restaurantId.value = selectedId;
                                                await FireStoreUtils.countStatusWiseBooking(
                                                  driverId: controller.driverId.value,
                                                  status: controller.selectedBookingStatusForData.value,
                                                  dateTimeRange: controller.selectedDateRange.value,
                                                  restaurantId: selectedId,
                                                );

                                                await controller.setPagination(controller.totalItemPerPage.value);
                                              },
                                              dropdownBuilder: (context, selectedItem) {
                                                return TextCustom(
                                                  title: selectedItem != null ? selectedItem.vendorName.toString() : 'All Restaurant'.tr,
                                                  fontFamily: FontFamily.regular,
                                                  fontSize: 16,
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                );
                                              },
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
                                                  style: TextStyle(
                                                    color: AppThemeData.lynch200,
                                                    fontFamily: FontFamily.regular,
                                                    fontSize: 16,
                                                  ),
                                                  decoration: InputDecoration(
                                                    contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                                    hintText: "Search Restaurant".tr,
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
                                                      borderSide: const BorderSide(width: 0.5, color: AppThemeData.danger400),
                                                    ),
                                                  ),
                                                ),
                                                itemBuilder: (context, item, isDisabled, isSelected) {
                                                  return Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                    child: TextCustom(
                                                      title: item.vendorName.toString(),
                                                      fontFamily: FontFamily.regular,
                                                      textAlign: TextAlign.start,
                                                      fontSize: 16,
                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                    ),
                                                  );
                                                },
                                              ),
                                              suffixProps: const DropdownSuffixProps(
                                                dropdownButtonProps: DropdownButtonProps(
                                                  iconClosed: Icon(Icons.arrow_drop_down, color: AppThemeData.lynch500),
                                                  iconOpened: Icon(Icons.arrow_drop_up, color: AppThemeData.lynch500),
                                                ),
                                              ),
                                              decoratorProps: DropDownDecoratorProps(
                                                decoration: defaultInputDecorationForSearchDropDown(context),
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
                                                onChanged: (String? statusType) {
                                                  controller.selectedOrderStatus.value = statusType ?? "All";
                                                  controller.getOrderDataByOrderStatus();
                                                },
                                                value: controller.selectedOrderStatus.value,
                                                items: controller.orderStatus.map<DropdownMenuItem<String>>((String value) {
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
                                      Row(
                                        children: [
                                          NumberOfRowsDropDown(controller: controller),
                                          const SizedBox(width: 10),
                                          _downloadButton(context, controller, themeChange),
                                        ],
                                      ),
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
                                        : controller.currentPageBooking.isEmpty
                                            ? TextCustom(
                                                title: "No Data available".tr,
                                                textAlign: TextAlign.center,
                                              )
                                            : DataTable(
                                                horizontalMargin: 20,
                                                columnSpacing: 30,
                                                dataRowMaxHeight: 80,
                                                headingRowHeight: 65,
                                                border: TableBorder.all(
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                headingRowColor:
                                                    WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                columns: [
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Order Id".tr, width: 100),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Customer Name".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.10),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Items".tr, width: ResponsiveWidget.isMobile(context) ? 300 : Constant.tableWidth(context) * 0.15),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Restaurant".tr, width: ResponsiveWidget.isMobile(context) ? 300 : Constant.tableWidth(context) * 0.08),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Date".tr, width: ResponsiveWidget.isMobile(context) ? 220 : Constant.tableWidth(context) * 0.12),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Delivery Type".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.09),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Booking Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : Constant.tableWidth(context) * 0.07),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Payment Type".tr, width: ResponsiveWidget.isMobile(context) ? 220 : Constant.tableWidth(context) * 0.08),
                                                  CommonUI.dataColumnWidget(context,
                                                      columnTitle: "Payment Status".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.07),
                                                  CommonUI.dataColumnWidget(context, columnTitle: "Total".tr, width: 120),
                                                  if (Constant.checkPermission("Orders", "isView") || Constant.checkPermission("Orders", "isDelete"))
                                                    CommonUI.dataColumnWidget(context, columnTitle: "Action".tr, width: 100),
                                                ],
                                                rows: controller.currentPageBooking.map(
                                                  (orderModel) {
                                                    controller.selectedStatus.value = orderModel.orderStatus!;
                                                    bool isDropdownOpen = controller.selectedStatus.value == OrderStatus.orderRejected ||
                                                        controller.selectedStatus.value == OrderStatus.orderComplete ||
                                                        controller.selectedStatus.value == OrderStatus.orderCancel ||
                                                        controller.selectedStatus.value == OrderStatus.driverRejected ||
                                                        controller.selectedStatus.value == OrderStatus.driverAssigned ||
                                                        controller.selectedStatus.value == OrderStatus.driverPickup ||
                                                        controller.selectedStatus.value == OrderStatus.orderOnReady;
                                                    return DataRow(cells: [
                                                      DataCell(
                                                        InkWell(
                                                          onTap: () async {
                                                            Get.toNamed("${Routes.ORDER_DETAIL_SCREEN}/${orderModel.id}");
                                                          },
                                                          child: TextCustom(
                                                            title: orderModel.id!.isEmpty ? "N/A".tr : "#${orderModel.id!.substring(0, 4)}",
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        FutureBuilder<UserModel?>(
                                                            future: FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString()),
                                                            builder: (BuildContext context, AsyncSnapshot<UserModel?> snapshot) {
                                                              switch (snapshot.connectionState) {
                                                                case ConnectionState.waiting:
                                                                  return const TextShimmer();
                                                                default:
                                                                  if (snapshot.hasError) {
                                                                    return TextCustom(
                                                                      title: 'Error: ${snapshot.error}',
                                                                    );
                                                                  } else {
                                                                    UserModel userModel = snapshot.data!;
                                                                    return Container(
                                                                      alignment: Alignment.centerLeft,
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(
                                                                        title: userModel.firstName!.isEmpty
                                                                            ? "N/A".tr
                                                                            : userModel.firstName.toString() == "Unknown User".tr
                                                                                ? "User Deleted".tr
                                                                                : userModel.firstName.toString(),
                                                                      ),
                                                                    );
                                                                  }
                                                              }
                                                            }),
                                                      ),
                                                      DataCell(SizedBox(
                                                        width: ResponsiveWidget.isMobile(context) ? 300 : Constant.tableWidth(context) * 0.15,
                                                        child: Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                                          child: ListView.builder(
                                                              shrinkWrap: true,
                                                              primary: true,
                                                              itemCount: orderModel.items!.length,
                                                              itemBuilder: (context, index) {
                                                                return Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: [
                                                                    TextCustom(title: orderModel.items![index].productName.toString()),
                                                                    if (index != orderModel.items!.length - 1) 10.height,
                                                                  ],
                                                                );
                                                              }),
                                                        ),
                                                      )),
                                                      DataCell(
                                                        FutureBuilder<VendorModel?>(
                                                            future: FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString()),
                                                            builder: (BuildContext context, AsyncSnapshot<VendorModel?> snapshot) {
                                                              switch (snapshot.connectionState) {
                                                                case ConnectionState.waiting:
                                                                  return const TextShimmer();
                                                                default:
                                                                  if (snapshot.hasError) {
                                                                    return TextCustom(
                                                                      title: 'Error: ${snapshot.error}',
                                                                    );
                                                                  } else {
                                                                    final vendorModel = snapshot.data;
                                                                    String vendorName;
                                                                    if (vendorModel == null) {
                                                                      vendorName = "User Deleted".tr; // vendor is deleted
                                                                    } else if (vendorModel.vendorName == null || vendorModel.vendorName!.trim().isEmpty) {
                                                                      vendorName = "N/A".tr; // name not available
                                                                    } else if (vendorModel.vendorName == "Unknown User".tr) {
                                                                      vendorName = "User Deleted".tr;
                                                                    } else {
                                                                      vendorName = vendorModel.vendorName!;
                                                                    }
                                                                    return Container(
                                                                      alignment: Alignment.centerLeft,
                                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                      child: TextCustom(title: vendorName),
                                                                    );
                                                                  }
                                                              }
                                                            }),
                                                      ),
                                                      DataCell(TextCustom(title: orderModel.createdAt == null ? '' : Constant.timestampToDateTime(orderModel.createdAt!))),
                                                      DataCell(TextCustom(title: orderModel.deliveryType.toString() == "take_away" ? "Take Away" : "Home Delivery")),
                                                      DataCell(
                                                        FutureBuilder<VendorModel?>(
                                                          future: FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString()),
                                                          builder: (context, vendorSnap) {
                                                            if (vendorSnap.connectionState == ConnectionState.waiting) {
                                                              return const TextShimmer();
                                                            }
                                                            if (!vendorSnap.hasData || vendorSnap.data == null) {
                                                              return const TextCustom(title: "Vendor not found");
                                                            }
                                                            VendorModel vendorModel = vendorSnap.data!;

                                                            return AbsorbPointer(
                                                              absorbing: isDropdownOpen,
                                                              child: Builder(builder: (context) {
                                                                final currentStatus = orderModel.orderStatus.toString();

                                                                final nextStatuses = controller.getNextValidStatuses(
                                                                  currentStatus: currentStatus,
                                                                  deliveryType: orderModel.deliveryType.toString(),
                                                                );
                                                                final dropdownStatuses = [currentStatus, ...nextStatuses];
                                                                return DropdownButton<String>(
                                                                    style: TextStyle(
                                                                      fontFamily: FontFamily.medium,
                                                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                                    ),
                                                                    dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                                                                    value: currentStatus,
                                                                    underline: const SizedBox(),
                                                                    icon: isDropdownOpen ? const SizedBox() : const Icon(Icons.arrow_drop_down),
                                                                    items: dropdownStatuses.map((status) {
                                                                      final driverStatuses = [OrderStatus.driverAssigned, OrderStatus.driverPickup, OrderStatus.driverRejected];

                                                                      return DropdownMenuItem<String>(
                                                                        value: status,
                                                                        enabled: status != currentStatus && !driverStatuses.contains(status),
                                                                        child: TextCustom(
                                                                          title: OrderStatus.getOrderStatusTitle(status),
                                                                          color: OrderStatus.getOrderStatusTitleColor(status, context),
                                                                        ),
                                                                      );
                                                                    }).toList(),
                                                                    onChanged: (value) async {
                                                                      if (value == null) return;
                                                                      if (Constant.checkPermission("Orders", "isUpdate") == false) {
                                                                        ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                                        return;
                                                                      }
                                                                      String currentStatus = orderModel.orderStatus.toString();
                                                                      if (currentStatus == OrderStatus.orderPending) {
                                                                        if (value != OrderStatus.orderAccepted &&
                                                                            value != OrderStatus.orderRejected &&
                                                                            value != OrderStatus.orderCancel) {
                                                                          ShowToastDialog.errorToast(
                                                                            "Only Accept, Reject, or Cancel allowed.".tr,
                                                                          );
                                                                          return;
                                                                        }
                                                                      } else if (currentStatus == OrderStatus.orderAccepted) {
                                                                        if (orderModel.deliveryType == "take_away") {
                                                                          if (value != OrderStatus.orderOnReady) {
                                                                            ShowToastDialog.errorToast("Please mark order as Ready.".tr);
                                                                            return;
                                                                          }
                                                                        } else if (Constant.isSelfDelivery == true && vendorModel.isSelfDelivery == true) {
                                                                          controller.getSelfDeliveryDriversByOrder(orderModel);
                                                                          showDialog(
                                                                            context: context,
                                                                            builder: (_) => SelfDeliveryDriverDialog(
                                                                              order: orderModel,
                                                                              controller: controller,
                                                                            ),
                                                                          );
                                                                        } else {
                                                                          if (value != OrderStatus.driverAssigned) {
                                                                            ShowToastDialog.errorToast("Please assign a driver first.".tr);
                                                                            return;
                                                                          }
                                                                        }
                                                                      } else if (currentStatus == OrderStatus.driverAssigned) {
                                                                        if (value != OrderStatus.driverAssigned && value != OrderStatus.driverRejected) {
                                                                          ShowToastDialog.errorToast(
                                                                            "Only Driver Assign or Reject allowed.".tr,
                                                                          );
                                                                          return;
                                                                        }
                                                                      } else if (currentStatus == OrderStatus.driverAccepted) {
                                                                        if (value != OrderStatus.orderOnReady) {
                                                                          ShowToastDialog.errorToast(
                                                                            "Mark order as Ready.".tr,
                                                                          );
                                                                          return;
                                                                        }
                                                                      } else if (currentStatus == OrderStatus.orderOnReady) {
                                                                        if (orderModel.deliveryType == "take_away") {
                                                                          if (value != OrderStatus.orderComplete) {
                                                                            ShowToastDialog.errorToast(
                                                                              "Only Completed allowed for take away order.".tr,
                                                                            );
                                                                            return;
                                                                          }
                                                                        } else {
                                                                          if (value != OrderStatus.driverPickup) {
                                                                            ShowToastDialog.errorToast(
                                                                              "Only Driver Pickup allowed.".tr,
                                                                            );
                                                                            return;
                                                                          }
                                                                        }
                                                                      } else if (currentStatus == OrderStatus.driverPickup) {
                                                                        if (value != OrderStatus.orderComplete) {
                                                                          ShowToastDialog.errorToast(
                                                                            "Only Complete action allowed.".tr,
                                                                          );
                                                                          return;
                                                                        }
                                                                      } else {
                                                                        ShowToastDialog.errorToast(
                                                                          "Invalid status change.".tr,
                                                                        );
                                                                        return;
                                                                      }

                                                                      if (value == OrderStatus.orderAccepted) {
                                                                        if (orderModel.deliveryType != "take_away" &&
                                                                            Constant.isSelfDelivery == true &&
                                                                            vendorModel.isSelfDelivery == true) {
                                                                          controller.getSelfDeliveryDriversByOrder(orderModel);
                                                                          showDialog(
                                                                            context: context,
                                                                            builder: (_) => SelfDeliveryDriverDialog(
                                                                              order: orderModel,
                                                                              controller: controller,
                                                                            ),
                                                                          );
                                                                          return;
                                                                        }
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => AlertDialog(
                                                                            title: TextCustom(
                                                                              title: "Accept Order".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              textAlign: TextAlign.start,
                                                                              fontFamily: FontFamily.bold,
                                                                              fontSize: 16,
                                                                            ),
                                                                            content: TextCustom(
                                                                              title: "Are you sure you want to accept this order?".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              fontSize: 14,
                                                                              textAlign: TextAlign.start,
                                                                              maxLine: 3,
                                                                              fontFamily: FontFamily.medium,
                                                                            ),
                                                                            actions: [
                                                                              TextButton(
                                                                                  style: TextButton.styleFrom(
                                                                                    backgroundColor: Colors.red.withOpacity(0.1),
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  onPressed: () => Get.back(),
                                                                                  child: TextCustom(
                                                                                    title: "Cancel".tr,
                                                                                    color: Colors.red,
                                                                                    fontFamily: FontFamily.bold,
                                                                                    fontSize: 14,
                                                                                  )),
                                                                              TextButton(
                                                                                style: TextButton.styleFrom(
                                                                                  backgroundColor: AppThemeData.primary500,
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                ),
                                                                                onPressed: () async {
                                                                                  Get.back();
                                                                                  Constant.waitingLoader();
                                                                                  try {
                                                                                    orderModel.orderStatus = OrderStatus.orderAccepted;
                                                                                    orderModel.foodIsReadyToPickup = false;
                                                                                    controller.computeAndSaveEtaLocalFallback(orderModel);
                                                                                    UserModel? userModel =
                                                                                        await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                                                    if (userModel != null) {
                                                                                      Map<String, dynamic> payLoad = {
                                                                                        "orderId": orderModel.id,
                                                                                        'type': 'order',
                                                                                        'customerId': userModel.id,
                                                                                        'senderId': FireStoreUtils.getCurrentUid(),
                                                                                        'userType': Constant.user
                                                                                      };
                                                                                      await SendNotification.sendOneNotification(
                                                                                        isSaveNotification: true,
                                                                                        token: userModel.fcmToken.toString(),
                                                                                        title: "Order Accepted by Restaurant",
                                                                                        body:
                                                                                            'Your Order #${orderModel.id.toString().substring(0, 5)} has been accepted by the restaurant.',
                                                                                        payload: payLoad,
                                                                                        isNewOrder: false,
                                                                                      );
                                                                                    }
                                                                                    Get.back();
                                                                                    ShowToastDialog.successToast("✅ Order accepted successfully.".tr);
                                                                                    controller.getOrders();
                                                                                  } catch (e) {
                                                                                    Get.back();
                                                                                  }
                                                                                },
                                                                                child: TextCustom(title: "Accept".tr),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                        return;
                                                                      }

                                                                      if (value == OrderStatus.orderCancel) {
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => AlertDialog(
                                                                            title: TextCustom(
                                                                              title: "Cancel Order".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              textAlign: TextAlign.start,
                                                                              fontFamily: FontFamily.bold,
                                                                              fontSize: 16,
                                                                            ),
                                                                            content: TextCustom(
                                                                              title: "Are you sure you want to cancel this order? This action cannot be undone.".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              fontSize: 14,
                                                                              textAlign: TextAlign.start,
                                                                              maxLine: 3,
                                                                              fontFamily: FontFamily.medium,
                                                                            ),
                                                                            actions: [
                                                                              TextButton(
                                                                                  style: TextButton.styleFrom(
                                                                                    backgroundColor: Colors.red.withOpacity(0.1),
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  onPressed: () => Get.back(),
                                                                                  child: TextCustom(
                                                                                    title: "No".tr,
                                                                                    color: Colors.red,
                                                                                    fontFamily: FontFamily.bold,
                                                                                    fontSize: 14,
                                                                                  )),
                                                                              TextButton(
                                                                                style: TextButton.styleFrom(
                                                                                  backgroundColor: AppThemeData.primary500,
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                ),
                                                                                onPressed: () async {
                                                                                  Get.back();
                                                                                  Constant.waitingLoader();
                                                                                  try {
                                                                                    UserModel? userModel =
                                                                                        await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                                                    orderModel.orderStatus = OrderStatus.orderCancel;
                                                                                    orderModel.cancelledBy = userModel!.id;
                                                                                    await FireStoreUtils.updateOrder(orderModel);
                                                                                    if (orderModel.paymentStatus == true) {
                                                                                      WalletTransactionModel transactionModel = WalletTransactionModel(
                                                                                          id: Constant.getUuid(),
                                                                                          amount: orderModel.totalAmount,
                                                                                          createdDate: Timestamp.now(),
                                                                                          paymentType: orderModel.paymentStatus.toString(),
                                                                                          transactionId: Constant.getUuid(),
                                                                                          userId: userModel.id,
                                                                                          isCredit: true,
                                                                                          type: Constant.user,
                                                                                          note: "Order Cancelled");

                                                                                      await FireStoreUtils.setWalletTransaction(transactionModel);
                                                                                      await FireStoreUtils.updateUserWallet(
                                                                                          amount: orderModel.totalAmount.toString(), userId: userModel.id.toString());
                                                                                    }

                                                                                    Map<String, dynamic> playLoad = {
                                                                                      "orderId": orderModel.id,
                                                                                      'customerId': userModel.id,
                                                                                      'senderId': FireStoreUtils.getCurrentUid(),
                                                                                      'type': 'order',
                                                                                      'userType': Constant.user
                                                                                    };

                                                                                    await SendNotification.sendOneNotification(
                                                                                      isSaveNotification: false,
                                                                                      token: userModel.fcmToken.toString(),
                                                                                      title: 'Cancel the order ❌',
                                                                                      body: 'Cancel for this order#${orderModel.id.toString().substring(0, 5)}',
                                                                                      payload: playLoad,
                                                                                      isNewOrder: false,
                                                                                    );
                                                                                    Get.back();
                                                                                    ShowToastDialog.successToast("❌ Order cancelled successfully.".tr);
                                                                                    controller.getOrders();
                                                                                  } catch (e) {
                                                                                    Get.back();
                                                                                  }
                                                                                },
                                                                                child: TextCustom(title: "Yes".tr),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                        return;
                                                                      }

                                                                      if (value == OrderStatus.orderRejected) {
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => AlertDialog(
                                                                            title: TextCustom(
                                                                              title: "Reject Order".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              textAlign: TextAlign.start,
                                                                              fontFamily: FontFamily.bold,
                                                                              fontSize: 16,
                                                                            ),
                                                                            content: TextCustom(
                                                                              title: "Are you sure you want to reject this order?".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              fontSize: 14,
                                                                              textAlign: TextAlign.start,
                                                                              maxLine: 3,
                                                                              fontFamily: FontFamily.medium,
                                                                            ),
                                                                            actions: [
                                                                              TextButton(
                                                                                  style: TextButton.styleFrom(
                                                                                    backgroundColor: Colors.red.withOpacity(0.1),
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  onPressed: () => Get.back(),
                                                                                  child: TextCustom(
                                                                                    title: "No".tr,
                                                                                    color: Colors.red,
                                                                                    fontFamily: FontFamily.bold,
                                                                                    fontSize: 14,
                                                                                  )),
                                                                              TextButton(
                                                                                style: TextButton.styleFrom(
                                                                                  backgroundColor: AppThemeData.primary500,
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                ),
                                                                                onPressed: () async {
                                                                                  Get.back();
                                                                                  Constant.waitingLoader();
                                                                                  try {
                                                                                    orderModel.orderStatus = OrderStatus.orderRejected;
                                                                                    await FireStoreUtils.updateOrder(orderModel);
                                                                                    if (orderModel.paymentStatus == true) {
                                                                                      WalletTransactionModel userTransactionModel = WalletTransactionModel(
                                                                                        id: Constant.getUuid(),
                                                                                        amount: orderModel.totalAmount.toString(),
                                                                                        createdDate: Timestamp.now(),
                                                                                        paymentType: 'Wallet',
                                                                                        transactionId: orderModel.id,
                                                                                        isCredit: true,
                                                                                        type: "user",
                                                                                        userId: orderModel.customerId!.toString(),
                                                                                        note: "Order Cancelled",
                                                                                      );

                                                                                      await FireStoreUtils.setWalletTransaction(userTransactionModel);
                                                                                      await FireStoreUtils.updateUserWallet(
                                                                                          amount: "+${orderModel.totalAmount}", userId: orderModel.customerId!.toString());
                                                                                    }
                                                                                    Get.back();
                                                                                    ShowToastDialog.successToast("🚫 Order rejected successfully.".tr);
                                                                                    controller.getOrders();
                                                                                  } catch (e) {
                                                                                    Get.back();
                                                                                  }
                                                                                },
                                                                                child: TextCustom(title: "Yes".tr),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                        return;
                                                                      }

                                                                      if (value == OrderStatus.orderOnReady) {
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => AlertDialog(
                                                                            title: TextCustom(
                                                                              title: "Mark Order as Ready".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              textAlign: TextAlign.start,
                                                                              fontFamily: FontFamily.bold,
                                                                              fontSize: 16,
                                                                            ),
                                                                            content: TextCustom(
                                                                              title: "Confirm that the order is ready for pickup.".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              fontSize: 14,
                                                                              textAlign: TextAlign.start,
                                                                              maxLine: 3,
                                                                              fontFamily: FontFamily.medium,
                                                                            ),
                                                                            actions: [
                                                                              TextButton(
                                                                                  style: TextButton.styleFrom(
                                                                                    backgroundColor: Colors.red.withOpacity(0.1),
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  onPressed: () => Get.back(),
                                                                                  child: TextCustom(
                                                                                    title: "No".tr,
                                                                                    color: Colors.red,
                                                                                    fontFamily: FontFamily.bold,
                                                                                    fontSize: 14,
                                                                                  )),
                                                                              TextButton(
                                                                                style: TextButton.styleFrom(
                                                                                  backgroundColor: AppThemeData.primary500,
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                ),
                                                                                onPressed: () async {
                                                                                  Get.back();
                                                                                  Constant.waitingLoader();
                                                                                  try {
                                                                                    if (!(orderModel.foodIsReadyToPickup ?? false)) {
                                                                                      orderModel.orderStatus = OrderStatus.orderOnReady;
                                                                                      orderModel.foodIsReadyToPickup = true;
                                                                                      await FireStoreUtils.updateOrder(orderModel);
                                                                                      VendorModel? vendorModel =
                                                                                          await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());

                                                                                      if (orderModel.deliveryType == "take_away") {
                                                                                        UserModel? userModel =
                                                                                            await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());

                                                                                        await SendNotification.sendOneNotification(
                                                                                          isSaveNotification: true,
                                                                                          token: userModel?.fcmToken ?? "",
                                                                                          title: "Order Ready to Pickup ✅",
                                                                                          body: "Your take away order from ${vendorModel?.vendorName} is ready for pickup.",
                                                                                          payload: {
                                                                                            "orderId": orderModel.id,
                                                                                            "senderId": FireStoreUtils.getCurrentUid(),
                                                                                            "customerId": orderModel.customerId,
                                                                                            'type': 'order',
                                                                                            'userType': Constant.user
                                                                                          },
                                                                                          isNewOrder: false,
                                                                                        );
                                                                                      } else {
                                                                                        DriverUserModel? driverModel =
                                                                                            await FireStoreUtils.getDriverByDriverID(orderModel.driverId.toString());
                                                                                        VendorModel? vendorModel =
                                                                                            await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());

                                                                                        if (driverModel != null) {
                                                                                          await SendNotification.sendOneNotification(
                                                                                            isSaveNotification: true,
                                                                                            token: driverModel.fcmToken.toString(),
                                                                                            title: "Order Ready to Pickup ✅",
                                                                                            body: 'The order from ${vendorModel?.vendorName} is ready for pickup.',
                                                                                            payload: {
                                                                                              "orderId": orderModel.id,
                                                                                              "senderId": vendorModel!.id,
                                                                                              "driverId": orderModel.driverId,
                                                                                              'type': 'order',
                                                                                              'userType': Constant.driver
                                                                                            },
                                                                                            isNewOrder: false,
                                                                                          );
                                                                                        }
                                                                                      }
                                                                                    } else if (orderModel.orderStatus == OrderStatus.orderOnReady &&
                                                                                        orderModel.deliveryType == "take_away") {
                                                                                      orderModel.orderStatus = OrderStatus.orderComplete;
                                                                                      orderModel.paymentStatus = true;
                                                                                      await FireStoreUtils.updateOrder(orderModel);

                                                                                      UserModel? userModel =
                                                                                          await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                                                      VendorModel? vendorModel =
                                                                                          await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());

                                                                                      await SendNotification.sendOneNotification(
                                                                                        isSaveNotification: true,
                                                                                        token: userModel?.fcmToken ?? "",
                                                                                        title: "Order Completed ✅",
                                                                                        body:
                                                                                            "Your take away order from ${vendorModel?.vendorName} has been picked up. Enjoy your meal!",
                                                                                        payload: {
                                                                                          "orderId": orderModel.id,
                                                                                          "customerId": orderModel.customerId,
                                                                                          "senderId": FireStoreUtils.getCurrentUid(),
                                                                                          'type': 'order',
                                                                                          'userType': Constant.user
                                                                                        },
                                                                                        isNewOrder: false,
                                                                                      );
                                                                                    }
                                                                                    Get.back();
                                                                                    ShowToastDialog.successToast("🍽️ Order is ready for pickup.".tr);
                                                                                    controller.getOrders();
                                                                                  } catch (e) {
                                                                                    Get.back();
                                                                                  }
                                                                                },
                                                                                child: TextCustom(title: "Yes".tr),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                        return;
                                                                      }

                                                                      if (value == OrderStatus.driverPickup) {
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => AlertDialog(
                                                                            title: TextCustom(
                                                                              title: "Pickup Completed".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              textAlign: TextAlign.start,
                                                                              fontFamily: FontFamily.bold,
                                                                              fontSize: 16,
                                                                            ),
                                                                            content: TextCustom(
                                                                              title: "Confirm that the driver has picked up the order.".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              fontSize: 14,
                                                                              textAlign: TextAlign.start,
                                                                              maxLine: 3,
                                                                              fontFamily: FontFamily.medium,
                                                                            ),
                                                                            actions: [
                                                                              TextButton(
                                                                                  style: TextButton.styleFrom(
                                                                                    backgroundColor: Colors.red.withOpacity(0.1),
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  onPressed: () => Get.back(),
                                                                                  child: TextCustom(
                                                                                    title: "No".tr,
                                                                                    color: Colors.red,
                                                                                    fontFamily: FontFamily.bold,
                                                                                    fontSize: 14,
                                                                                  )),
                                                                              TextButton(
                                                                                style: TextButton.styleFrom(
                                                                                  backgroundColor: AppThemeData.primary500,
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                ),
                                                                                onPressed: () async {
                                                                                  Get.back();
                                                                                  Constant.waitingLoader();
                                                                                  try {
                                                                                    if (orderModel.foodIsReadyToPickup == true) {
                                                                                      UserModel? userModel =
                                                                                          await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());

                                                                                      SendNotification.sendOneNotification(
                                                                                        isSaveNotification: true,
                                                                                        token: userModel?.fcmToken ?? "",
                                                                                        title: 'Order pickup completed 🍽️',
                                                                                        body: 'Order pickup completed 🍽️ order#${orderModel.id.toString().substring(0, 4)}',
                                                                                        payload: {
                                                                                          "orderId": orderModel.id,
                                                                                          "senderId": FireStoreUtils.getCurrentUid(),
                                                                                          "customerId": userModel!.id.toString(),
                                                                                          'type': 'order',
                                                                                          'userType': Constant.user
                                                                                        },
                                                                                        isNewOrder: false,
                                                                                      );

                                                                                      OwnerModel? ownerModel;
                                                                                      await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString())
                                                                                          .then((value) async {
                                                                                        if (value != null) {
                                                                                          await FireStoreUtils.getOwnerByOwnerId(value.ownerId.toString()).then((value) {
                                                                                            if (value != null) {
                                                                                              ownerModel = value;
                                                                                            }
                                                                                          });
                                                                                        }
                                                                                      });

                                                                                      DriverUserModel? driverUserModel =
                                                                                          await FireStoreUtils.getDriverByDriverID(orderModel.driverId.toString());

                                                                                      SendNotification.sendOneNotification(
                                                                                        isSaveNotification: true,
                                                                                        token: ownerModel!.fcmToken.toString(),
                                                                                        title: 'Order pickup completed 🍽️',
                                                                                        body: 'Order pickup completed 🍽️ order#${orderModel.id.toString().substring(0, 4)}',
                                                                                        payload: {
                                                                                          "orderId": orderModel.id,
                                                                                          "senderId": FireStoreUtils.getCurrentUid(),
                                                                                          "ownerId": ownerModel!.id.toString(),
                                                                                          'type': 'order',
                                                                                          'userType': Constant.restaurant
                                                                                        },
                                                                                        isNewOrder: false,
                                                                                      );

                                                                                      orderModel.orderStatus = OrderStatus.driverPickup;
                                                                                      await FireStoreUtils.updateOrder(orderModel);

                                                                                      if (driverUserModel!.location != null) {
                                                                                        await Constant.updateEtaFromDriverLocation(
                                                                                          driverId: driverUserModel.driverId.toString(),
                                                                                          driverLat: driverUserModel.location!.latitude ?? 0.0,
                                                                                          driverLng: driverUserModel.location!.longitude ?? 0.0,
                                                                                        );
                                                                                      } else {
                                                                                        if (kDebugMode) {
                                                                                          print('PickupComplete: driver location is null, cannot update ETA yet');
                                                                                        }
                                                                                      }
                                                                                    }
                                                                                    Get.back();
                                                                                    ShowToastDialog.successToast("🚚 Driver pickup completed successfully.".tr);
                                                                                    controller.getOrders();
                                                                                  } catch (e) {
                                                                                    Get.back();
                                                                                  }
                                                                                },
                                                                                child: TextCustom(title: "Yes".tr),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                        return;
                                                                      }

                                                                      if (value == OrderStatus.driverAssigned) {
                                                                        if (orderModel.orderStatus == OrderStatus.driverAssigned) {
                                                                          await controller.getNearestDrivers(
                                                                              orderModel.vendorAddress!.location!.latitude!, orderModel.vendorAddress!.location!.longitude!);
                                                                          if (controller.availableDriverList.isEmpty) {
                                                                            ShowToastDialog.errorToast("No drivers available nearby".tr);
                                                                            return;
                                                                          }
                                                                          showDialog(
                                                                            context: context,
                                                                            builder: (_) => DriverAssignDialog(
                                                                              order: orderModel,
                                                                              controller: controller,
                                                                            ),
                                                                          );
                                                                          return;
                                                                        }
                                                                      }

                                                                      if (value == OrderStatus.orderComplete) {
                                                                        showDialog(
                                                                          context: context,
                                                                          builder: (_) => AlertDialog(
                                                                            title: TextCustom(
                                                                              title: "Complete Order".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              textAlign: TextAlign.start,
                                                                              fontFamily: FontFamily.bold,
                                                                              fontSize: 16,
                                                                            ),
                                                                            content: TextCustom(
                                                                              title: "Are you sure you want to complete this order?".tr,
                                                                              color: AppThemeData.primaryBlack,
                                                                              fontSize: 14,
                                                                              textAlign: TextAlign.start,
                                                                              maxLine: 3,
                                                                              fontFamily: FontFamily.medium,
                                                                            ),
                                                                            actions: [
                                                                              TextButton(
                                                                                  style: TextButton.styleFrom(
                                                                                    backgroundColor: Colors.red.withOpacity(0.1),
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                    shape: RoundedRectangleBorder(
                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                  ),
                                                                                  onPressed: () => Get.back(),
                                                                                  child: TextCustom(
                                                                                    title: "Cancel".tr,
                                                                                    color: Colors.red,
                                                                                    fontFamily: FontFamily.bold,
                                                                                    fontSize: 14,
                                                                                  )),
                                                                              TextButton(
                                                                                style: TextButton.styleFrom(
                                                                                  backgroundColor: AppThemeData.primary500,
                                                                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                                                                  shape: RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(8),
                                                                                  ),
                                                                                ),
                                                                                onPressed: () async {
                                                                                  Get.back();
                                                                                  Constant.waitingLoader();
                                                                                  try {
                                                                                    if (orderModel.deliveryType == "take_away") {
                                                                                      orderModel.orderStatus = OrderStatus.orderComplete;
                                                                                      orderModel.paymentStatus = true;
                                                                                      await FireStoreUtils.updateOrder(orderModel);
                                                                                      await controller.addPaymentInWalletForRestaurant(orderModel);

                                                                                      UserModel? userModel =
                                                                                          await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                                                      VendorModel? vendorModel =
                                                                                          await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());

                                                                                      await SendNotification.sendOneNotification(
                                                                                        isSaveNotification: true,
                                                                                        token: userModel?.fcmToken ?? "",
                                                                                        title: "Order Completed ✅",
                                                                                        body:
                                                                                            "Your take away order from ${vendorModel?.vendorName} has been picked up. Enjoy your meal!",
                                                                                        payload: {
                                                                                          "orderId": orderModel.id,
                                                                                          "customerId": orderModel.customerId,
                                                                                          "senderId": FireStoreUtils.getCurrentUid(),
                                                                                          'type': 'order',
                                                                                          'userType': Constant.user
                                                                                        },
                                                                                        isNewOrder: false,
                                                                                      );
                                                                                    } else {
                                                                                      await controller.completeOrder(orderModel);
                                                                                    }
                                                                                    Get.back();
                                                                                    controller.getOrders();
                                                                                  } catch (e) {
                                                                                    Get.back();
                                                                                  }
                                                                                },
                                                                                child: TextCustom(title: "Complete".tr),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                        return;
                                                                      }
                                                                    });
                                                              }),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                      // DataCell(
                                                      //   AbsorbPointer(
                                                      //     absorbing: isDropdownOpen,
                                                      //     child: DropdownButton<String>(
                                                      //         style: TextStyle(
                                                      //           fontFamily: FontFamily.medium,
                                                      //           color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                                      //         ),
                                                      //         dropdownColor: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch50,
                                                      //         value: controller.selectedStatus.value,
                                                      //         underline: const SizedBox(),
                                                      //         icon: isDropdownOpen ? const SizedBox() : const Icon(Icons.arrow_drop_down),
                                                      //         items: controller.orderStatusList.map((status) {
                                                      //           return DropdownMenuItem<String>(
                                                      //             value: status,
                                                      //             child: TextCustom(
                                                      //               title: OrderStatus.getOrderStatusTitle(status),
                                                      //               color: OrderStatus.getOrderStatusTitleColor(status, context),
                                                      //             ),
                                                      //           );
                                                      //         }).toList(),
                                                      //         onChanged: (value) async {
                                                      //           if (value == null) return;
                                                      //           if (Constant.checkPermission("Orders", "isUpdate") == false) {
                                                      //             ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                                                      //             return;
                                                      //           }
                                                      //           String currentStatus = orderModel.orderStatus.toString();
                                                      //           if (currentStatus == OrderStatus.orderPending) {
                                                      //             if (value != OrderStatus.orderAccepted &&
                                                      //                 value != OrderStatus.orderRejected &&
                                                      //                 value != OrderStatus.orderCancel) {
                                                      //               ShowToastDialog.errorToast(
                                                      //                 "Only Accept, Reject, or Cancel allowed.".tr,
                                                      //               );
                                                      //               return;
                                                      //             }
                                                      //           } else if (currentStatus == OrderStatus.orderAccepted) {
                                                      //             if (orderModel.deliveryType == "take_away") {
                                                      //               if (value != OrderStatus.orderOnReady) {
                                                      //                 ShowToastDialog.errorToast("Please mark order as Ready.".tr);
                                                      //
                                                      //                 return;
                                                      //               }
                                                      //             } else {
                                                      //               if (value != OrderStatus.driverAssigned) {
                                                      //                 ShowToastDialog.errorToast("Please assign a driver first.".tr);
                                                      //
                                                      //                 return;
                                                      //               }
                                                      //             }
                                                      //           } else if (currentStatus == OrderStatus.driverAssigned) {
                                                      //             if (value != OrderStatus.driverAssigned && value != OrderStatus.driverRejected) {
                                                      //               ShowToastDialog.errorToast(
                                                      //                 "Only Driver Assign or Reject allowed.".tr,
                                                      //               );
                                                      //               return;
                                                      //             }
                                                      //           } else if (currentStatus == OrderStatus.driverAccepted) {
                                                      //             if (value != OrderStatus.orderOnReady) {
                                                      //               ShowToastDialog.errorToast(
                                                      //                 "Mark order as Ready.".tr,
                                                      //               );
                                                      //               return;
                                                      //             }
                                                      //           } else if (currentStatus == OrderStatus.orderOnReady) {
                                                      //             if (orderModel.deliveryType == "take_away") {
                                                      //               if (value != OrderStatus.orderComplete) {
                                                      //                 ShowToastDialog.errorToast(
                                                      //                   "Only Completed allowed for take away order.".tr,
                                                      //                 );
                                                      //                 return;
                                                      //               }
                                                      //             } else {
                                                      //               if (value != OrderStatus.driverPickup) {
                                                      //                 ShowToastDialog.errorToast(
                                                      //                   "Only Driver Pickup allowed.".tr,
                                                      //                 );
                                                      //                 return;
                                                      //               }
                                                      //             }
                                                      //           } else if (currentStatus == OrderStatus.driverPickup) {
                                                      //             if (value != OrderStatus.orderComplete) {
                                                      //               ShowToastDialog.errorToast(
                                                      //                 "Only Complete action allowed.".tr,
                                                      //               );
                                                      //               return;
                                                      //             }
                                                      //           } else {
                                                      //             ShowToastDialog.errorToast(
                                                      //               "Invalid status change.".tr,
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.orderAccepted) {
                                                      //             showDialog(
                                                      //               context: context,
                                                      //               builder: (_) => AlertDialog(
                                                      //                 title: Text("Accept Order".tr),
                                                      //                 content: Text("Are you sure you want to accept this order?".tr),
                                                      //                 actions: [
                                                      //                   TextButton(onPressed: () => Get.back(), child: Text("Cancel")),
                                                      //                   TextButton(
                                                      //                     onPressed: () async {
                                                      //                       Get.back();
                                                      //                       Constant.waitingLoader();
                                                      //                       try {
                                                      //                         orderModel.orderStatus = OrderStatus.orderAccepted;
                                                      //                         orderModel.foodIsReadyToPickup = false;
                                                      //                         controller.computeAndSaveEtaLocalFallback(orderModel);
                                                      //                         UserModel? userModel = await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                      //                         if (userModel != null) {
                                                      //                           Map<String, dynamic> payLoad = {
                                                      //                             "orderId": orderModel.id,
                                                      //                             'type': 'order',
                                                      //                             'customerId': userModel.id,
                                                      //                             'senderId': FireStoreUtils.getCurrentUid(),
                                                      //                             'userType': Constant.user
                                                      //                           };
                                                      //
                                                      //                           await SendNotification.sendOneNotification(
                                                      //                             isSaveNotification: true,
                                                      //                             token: userModel.fcmToken.toString(),
                                                      //                             title: "Order Accepted by Restaurant",
                                                      //                             body:
                                                      //                                 'Your Order #${orderModel.id.toString().substring(0, 5)} has been accepted by the restaurant.',
                                                      //                             payload: payLoad,
                                                      //                             isNewOrder: false,
                                                      //                           );
                                                      //                         }
                                                      //                         Get.back();
                                                      //                         ShowToastDialog.successToast("✅ Order accepted successfully.".tr);
                                                      //                         controller.getOrders();
                                                      //                       } catch (e) {
                                                      //                         Get.back();
                                                      //                       }
                                                      //                     },
                                                      //                     child: Text("Accept".tr),
                                                      //                   ),
                                                      //                 ],
                                                      //               ),
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.orderCancel) {
                                                      //             showDialog(
                                                      //               context: context,
                                                      //               builder: (_) => AlertDialog(
                                                      //                 title: Text("Cancel Order".tr),
                                                      //                 content: Text("Are you sure you want to cancel this order? This action cannot be undone.".tr),
                                                      //                 actions: [
                                                      //                   TextButton(onPressed: () => Get.back(), child: Text("No".tr)),
                                                      //                   TextButton(
                                                      //                     onPressed: () async {
                                                      //                       Get.back();
                                                      //                       Constant.waitingLoader();
                                                      //                       try {
                                                      //                         UserModel? userModel = await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                      //                         orderModel.orderStatus = OrderStatus.orderCancel;
                                                      //                         orderModel.cancelledBy = userModel!.id;
                                                      //                         await FireStoreUtils.updateOrder(orderModel);
                                                      //                         if (orderModel.paymentStatus == true) {
                                                      //                           WalletTransactionModel transactionModel = WalletTransactionModel(
                                                      //                               id: Constant.getUuid(),
                                                      //                               amount: orderModel.totalAmount,
                                                      //                               createdDate: Timestamp.now(),
                                                      //                               paymentType: orderModel.paymentStatus.toString(),
                                                      //                               transactionId: Constant.getUuid(),
                                                      //                               userId: userModel.id,
                                                      //                               isCredit: true,
                                                      //                               type: Constant.user,
                                                      //                               note: "Order Cancelled");
                                                      //
                                                      //                           await FireStoreUtils.setWalletTransaction(transactionModel);
                                                      //                           await FireStoreUtils.updateUserWallet(
                                                      //                               amount: orderModel.totalAmount.toString(), userId: userModel.id.toString());
                                                      //                         }
                                                      //
                                                      //                         Map<String, dynamic> playLoad = {
                                                      //                           "orderId": orderModel.id,
                                                      //                           'customerId': userModel.id,
                                                      //                           'senderId': FireStoreUtils.getCurrentUid(),
                                                      //                           'type': 'order',
                                                      //                           'userType': Constant.user
                                                      //                         };
                                                      //
                                                      //                         await SendNotification.sendOneNotification(
                                                      //                           isSaveNotification: false,
                                                      //                           token: userModel.fcmToken.toString(),
                                                      //                           title: 'Cancel the order ❌'.tr,
                                                      //                           body: 'Cancel for this order#${orderModel.id.toString().substring(0, 5)}',
                                                      //                           payload: playLoad,
                                                      //                           isNewOrder: false,
                                                      //                         );
                                                      //                         Get.back();
                                                      //                         ShowToastDialog.successToast("❌ Order cancelled successfully.".tr);
                                                      //                         controller.getOrders();
                                                      //                       } catch (e) {
                                                      //                         Get.back();
                                                      //                       }
                                                      //                     },
                                                      //                     child: Text("Yes".tr),
                                                      //                   ),
                                                      //                 ],
                                                      //               ),
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.orderRejected) {
                                                      //             showDialog(
                                                      //               context: context,
                                                      //               builder: (_) => AlertDialog(
                                                      //                 title: Text("Reject Order".tr),
                                                      //                 content: Text("Are you sure you want to reject this order?".tr),
                                                      //                 actions: [
                                                      //                   TextButton(onPressed: () => Get.back(), child: Text("No".tr)),
                                                      //                   TextButton(
                                                      //                     onPressed: () async {
                                                      //                       Get.back();
                                                      //                       Constant.waitingLoader();
                                                      //                       try {
                                                      //                         orderModel.orderStatus = OrderStatus.orderRejected;
                                                      //                         await FireStoreUtils.updateOrder(orderModel);
                                                      //                         if (orderModel.paymentStatus == true) {
                                                      //                           WalletTransactionModel userTransactionModel = WalletTransactionModel(
                                                      //                             id: Constant.getUuid(),
                                                      //                             amount: orderModel.totalAmount.toString(),
                                                      //                             createdDate: Timestamp.now(),
                                                      //                             paymentType: 'Wallet',
                                                      //                             transactionId: orderModel.id,
                                                      //                             isCredit: true,
                                                      //                             type: "user",
                                                      //                             userId: orderModel.customerId!.toString(),
                                                      //                             note: "Order Cancelled",
                                                      //                           );
                                                      //
                                                      //                           await FireStoreUtils.setWalletTransaction(userTransactionModel);
                                                      //                           await FireStoreUtils.updateUserWallet(
                                                      //                               amount: "+${orderModel.totalAmount}", userId: orderModel.customerId!.toString());
                                                      //                         }
                                                      //                         Get.back();
                                                      //                         ShowToastDialog.successToast("🚫 Order rejected successfully.".tr);
                                                      //                         controller.getOrders();
                                                      //                       } catch (e) {
                                                      //                         Get.back();
                                                      //                       }
                                                      //                     },
                                                      //                     child: Text("Yes".tr),
                                                      //                   ),
                                                      //                 ],
                                                      //               ),
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.orderOnReady) {
                                                      //             showDialog(
                                                      //               context: context,
                                                      //               builder: (_) => AlertDialog(
                                                      //                 title: Text("Mark Order as Ready".tr),
                                                      //                 content: Text("Confirm that the order is ready for pickup.".tr),
                                                      //                 actions: [
                                                      //                   TextButton(onPressed: () => Get.back(), child: Text("No".tr)),
                                                      //                   TextButton(
                                                      //                     onPressed: () async {
                                                      //                       Get.back();
                                                      //                       Constant.waitingLoader();
                                                      //                       try {
                                                      //                         if (!(orderModel.foodIsReadyToPickup ?? false)) {
                                                      //                           orderModel.orderStatus = OrderStatus.orderOnReady;
                                                      //                           orderModel.foodIsReadyToPickup = true;
                                                      //                           await FireStoreUtils.updateOrder(orderModel);
                                                      //                           VendorModel? vendorModel =
                                                      //                               await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());
                                                      //
                                                      //                           if (orderModel.deliveryType == "take_away") {
                                                      //                             UserModel? userModel =
                                                      //                                 await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                      //
                                                      //                             await SendNotification.sendOneNotification(
                                                      //                               isSaveNotification: true,
                                                      //                               token: userModel?.fcmToken ?? "",
                                                      //                               title: "Order Ready to Pickup ✅",
                                                      //                               body: "Your take away order from ${vendorModel?.vendorName} is ready for pickup.",
                                                      //                               payload: {
                                                      //                                 "orderId": orderModel.id,
                                                      //                                 "senderId": FireStoreUtils.getCurrentUid(),
                                                      //                                 "customerId": orderModel.customerId,
                                                      //                                 'type': 'order',
                                                      //                                 'userType': Constant.user
                                                      //                               },
                                                      //                               isNewOrder: false,
                                                      //                             );
                                                      //                           } else {
                                                      //                             DriverUserModel? driverModel =
                                                      //                                 await FireStoreUtils.getDriverByDriverID(orderModel.driverId.toString());
                                                      //                             VendorModel? vendorModel =
                                                      //                                 await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());
                                                      //
                                                      //                             if (driverModel != null) {
                                                      //                               await SendNotification.sendOneNotification(
                                                      //                                 isSaveNotification: true,
                                                      //                                 token: driverModel.fcmToken.toString(),
                                                      //                                 title: "Order Ready to Pickup ✅",
                                                      //                                 body: 'The order from ${vendorModel?.vendorName} is ready for pickup.',
                                                      //                                 payload: {
                                                      //                                   "orderId": orderModel.id,
                                                      //                                   "senderId": vendorModel!.id,
                                                      //                                   "driverId": orderModel.driverId,
                                                      //                                   'type': 'order',
                                                      //                                   'userType': Constant.driver
                                                      //                                 },
                                                      //                                 isNewOrder: false,
                                                      //                               );
                                                      //                             }
                                                      //                           }
                                                      //                         } else if (orderModel.orderStatus == OrderStatus.orderOnReady &&
                                                      //                             orderModel.deliveryType == "take_away") {
                                                      //                           orderModel.orderStatus = OrderStatus.orderComplete;
                                                      //                           orderModel.paymentStatus = true;
                                                      //                           await FireStoreUtils.updateOrder(orderModel);
                                                      //
                                                      //                           UserModel? userModel =
                                                      //                               await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                      //                           VendorModel? vendorModel =
                                                      //                               await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());
                                                      //
                                                      //                           await SendNotification.sendOneNotification(
                                                      //                             isSaveNotification: true,
                                                      //                             token: userModel?.fcmToken ?? "",
                                                      //                             title: "Order Completed ✅",
                                                      //                             body: "Your take away order from ${vendorModel?.vendorName} has been picked up. Enjoy your meal!",
                                                      //                             payload: {
                                                      //                               "orderId": orderModel.id,
                                                      //                               "customerId": orderModel.customerId,
                                                      //                               "senderId": FireStoreUtils.getCurrentUid(),
                                                      //                               'type': 'order',
                                                      //                               'userType': Constant.user
                                                      //                             },
                                                      //                             isNewOrder: false,
                                                      //                           );
                                                      //                         }
                                                      //                         Get.back();
                                                      //                         ShowToastDialog.successToast("🍽️ Order is ready for pickup.".tr);
                                                      //                         controller.getOrders();
                                                      //                       } catch (e) {
                                                      //                         Get.back();
                                                      //                       }
                                                      //                     },
                                                      //                     child: Text("Yes".tr),
                                                      //                   ),
                                                      //                 ],
                                                      //               ),
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.driverPickup) {
                                                      //             showDialog(
                                                      //               context: context,
                                                      //               builder: (_) => AlertDialog(
                                                      //                 title: Text("Pickup Completed".tr),
                                                      //                 content: Text("Confirm that the driver has picked up the order.".tr),
                                                      //                 actions: [
                                                      //                   TextButton(onPressed: () => Get.back(), child: Text("No".tr)),
                                                      //                   TextButton(
                                                      //                     onPressed: () async {
                                                      //                       Get.back();
                                                      //                       Constant.waitingLoader();
                                                      //                       try {
                                                      //                         if (orderModel.foodIsReadyToPickup == true) {
                                                      //                           UserModel? userModel =
                                                      //                               await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                      //
                                                      //                           SendNotification.sendOneNotification(
                                                      //                             isSaveNotification: true,
                                                      //                             token: userModel?.fcmToken ?? "",
                                                      //                             title: 'Order pickup completed 🍽️'.tr,
                                                      //                             body: 'Order pickup completed 🍽️ order#${orderModel.id.toString().substring(0, 4)}',
                                                      //                             payload: {
                                                      //                               "orderId": orderModel.id,
                                                      //                               "senderId": FireStoreUtils.getCurrentUid(),
                                                      //                               "customerId": userModel!.id.toString(),
                                                      //                               'type': 'order',
                                                      //                               'userType': Constant.user
                                                      //                             },
                                                      //                             isNewOrder: false,
                                                      //                           );
                                                      //
                                                      //                           OwnerModel? ownerModel;
                                                      //                           await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString())
                                                      //                               .then((value) async {
                                                      //                             if (value != null) {
                                                      //                               await FireStoreUtils.getOwnerByOwnerId(value.ownerId.toString()).then((value) {
                                                      //                                 if (value != null) {
                                                      //                                   ownerModel = value;
                                                      //                                 }
                                                      //                               });
                                                      //                             }
                                                      //                           });
                                                      //
                                                      //                           DriverUserModel? driverUserModel =
                                                      //                               await FireStoreUtils.getDriverByDriverID(orderModel.driverId.toString());
                                                      //
                                                      //                           SendNotification.sendOneNotification(
                                                      //                             isSaveNotification: true,
                                                      //                             token: ownerModel!.fcmToken.toString(),
                                                      //                             title: 'Order pickup completed 🍽️'.tr,
                                                      //                             body: 'Order pickup completed 🍽️ order#${orderModel.id.toString().substring(0, 4)}',
                                                      //                             payload: {
                                                      //                               "orderId": orderModel.id,
                                                      //                               "senderId": FireStoreUtils.getCurrentUid(),
                                                      //                               "ownerId": ownerModel!.id.toString(),
                                                      //                               'type': 'order',
                                                      //                               'userType': Constant.restaurant
                                                      //                             },
                                                      //                             isNewOrder: false,
                                                      //                           );
                                                      //
                                                      //                           orderModel.orderStatus = OrderStatus.driverPickup;
                                                      //                           await FireStoreUtils.updateOrder(orderModel);
                                                      //
                                                      //                           if (driverUserModel!.location != null) {
                                                      //                             await Constant.updateEtaFromDriverLocation(
                                                      //                               driverId: driverUserModel.driverId.toString(),
                                                      //                               driverLat: driverUserModel.location!.latitude ?? 0.0,
                                                      //                               driverLng: driverUserModel.location!.longitude ?? 0.0,
                                                      //                             );
                                                      //                           } else {
                                                      //                             if (kDebugMode) {
                                                      //                               print('PickupComplete: driver location is null, cannot update ETA yet');
                                                      //                             }
                                                      //                           }
                                                      //                         }
                                                      //                         Get.back();
                                                      //                         ShowToastDialog.successToast("🚚 Driver pickup completed successfully.".tr);
                                                      //                         controller.getOrders();
                                                      //                       } catch (e) {
                                                      //                         Get.back();
                                                      //                       }
                                                      //                     },
                                                      //                     child: Text("Yes".tr),
                                                      //                   ),
                                                      //                 ],
                                                      //               ),
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.driverAssigned) {
                                                      //             if (orderModel.orderStatus == OrderStatus.driverAssigned) {
                                                      //               await controller.getNearestDrivers(
                                                      //                   orderModel.vendorAddress!.location!.latitude!, orderModel.vendorAddress!.location!.longitude!);
                                                      //               if (controller.availableDriverList.isEmpty) {
                                                      //                 ShowToastDialog.errorToast("No drivers available nearby".tr);
                                                      //
                                                      //                 return;
                                                      //               }
                                                      //
                                                      //               showDialog(
                                                      //                 context: context,
                                                      //                 builder: (_) => DriverAssignDialog(
                                                      //                   order: orderModel,
                                                      //                   controller: controller,
                                                      //                 ),
                                                      //               );
                                                      //               return;
                                                      //             }
                                                      //           }
                                                      //
                                                      //           if (value == OrderStatus.orderComplete) {
                                                      //             showDialog(
                                                      //               context: context,
                                                      //               builder: (_) => AlertDialog(
                                                      //                 title: Text("Complete Order".tr),
                                                      //                 content: Text("Are you sure you want to complete this order?".tr),
                                                      //                 actions: [
                                                      //                   TextButton(onPressed: () => Get.back(), child: Text("Cancel".tr)),
                                                      //                   TextButton(
                                                      //                     onPressed: () async {
                                                      //                       Get.back();
                                                      //                       Constant.waitingLoader();
                                                      //                       try {
                                                      //                         if (orderModel.deliveryType == "take_away") {
                                                      //                           orderModel.orderStatus = OrderStatus.orderComplete;
                                                      //                           orderModel.paymentStatus = true;
                                                      //                           await FireStoreUtils.updateOrder(orderModel);
                                                      //                           await controller.addPaymentInWalletForRestaurant(orderModel);
                                                      //
                                                      //                           UserModel? userModel =
                                                      //                               await FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString());
                                                      //                           VendorModel? vendorModel =
                                                      //                               await FireStoreUtils.getRestaurantByRestaurantId(orderModel.vendorId.toString());
                                                      //
                                                      //                           await SendNotification.sendOneNotification(
                                                      //                             isSaveNotification: true,
                                                      //                             token: userModel?.fcmToken ?? "",
                                                      //                             title: "Order Completed ✅",
                                                      //                             body: "Your take away order from ${vendorModel?.vendorName} has been picked up. Enjoy your meal!",
                                                      //                             payload: {
                                                      //                               "orderId": orderModel.id,
                                                      //                               "customerId": orderModel.customerId,
                                                      //                               "senderId": FireStoreUtils.getCurrentUid(),
                                                      //                               'type': 'order',
                                                      //                               'userType': Constant.user
                                                      //                             },
                                                      //                             isNewOrder: false,
                                                      //                           );
                                                      //                         } else {
                                                      //                           await controller.completeOrder(orderModel);
                                                      //                         }
                                                      //                         Get.back();
                                                      //                         controller.getOrders();
                                                      //                       } catch (e) {
                                                      //                         Get.back();
                                                      //                       }
                                                      //                     },
                                                      //                     child: Text("Complete".tr),
                                                      //                   ),
                                                      //                 ],
                                                      //               ),
                                                      //             );
                                                      //             return;
                                                      //           }
                                                      //         }),
                                                      //   ),
                                                      // ),
                                                      DataCell(TextCustom(title: orderModel.paymentType.toString())),
                                                      DataCell(Container(
                                                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                                        decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(12),
                                                          color: orderModel.paymentStatus == true
                                                              ? themeChange.isDarkTheme()
                                                                  ? AppThemeData.success600
                                                                  : AppThemeData.success50
                                                              : themeChange.isDarkTheme()
                                                                  ? AppThemeData.danger600
                                                                  : AppThemeData.danger50,
                                                        ),
                                                        child: TextCustom(
                                                          title: orderModel.paymentStatus == true ? "Paid".tr : "Unpaid".tr,
                                                          color: orderModel.paymentStatus == true ? AppThemeData.success300 : AppThemeData.danger300,
                                                        ),
                                                      )),
                                                      DataCell(TextCustom(title: Constant.amountShow(amount: orderModel.totalAmount))),
                                                      if (Constant.checkPermission("Orders", "isView") || Constant.checkPermission("Orders", "isDelete"))
                                                        DataCell(
                                                          Container(
                                                            alignment: Alignment.center,
                                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                            child: Row(
                                                              children: [
                                                                if (Constant.checkPermission("Orders", "isView"))
                                                                  InkWell(
                                                                    onTap: () async {
                                                                      Get.toNamed("${Routes.ORDER_DETAIL_SCREEN}/${orderModel.id}");
                                                                    },
                                                                    child: SvgPicture.asset(
                                                                      "assets/icons/ic_eye.svg",
                                                                      color: AppThemeData.lynch400,
                                                                      height: 16,
                                                                      width: 16,
                                                                    ),
                                                                  ).paddingOnly(right: 20),
                                                                if (Constant.checkPermission("Orders", "isDelete"))
                                                                  InkWell(
                                                                    onTap: () async {
                                                                      if (Constant.isDemo) {
                                                                        DialogBox.demoDialogBox();
                                                                      } else {
                                                                        if (orderModel.orderStatus == OrderStatus.orderPending ||
                                                                            orderModel.orderStatus == OrderStatus.orderComplete ||
                                                                            orderModel.orderStatus == OrderStatus.orderCancel ||
                                                                            orderModel.orderStatus == OrderStatus.orderRejected ||
                                                                            orderModel.orderStatus == OrderStatus.driverRejected) {
                                                                          bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                          if (confirmDelete) {
                                                                            await controller.removeOrder(orderModel);
                                                                          }
                                                                        } else {
                                                                          ShowToastDialog.errorToast("This order cannot be deleted.".tr);
                                                                        }
                                                                      }
                                                                    },
                                                                    child: SvgPicture.asset(
                                                                      "assets/icons/ic_delete.svg",
                                                                      height: 16,
                                                                      width: 16,
                                                                    ),
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                    ]);
                                                  },
                                                ).toList()),
                                  ),
                                ),
                              ),
                              spaceH(),
                              ResponsiveWidget.isMobile(context)
                                  ? SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Visibility(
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
                                          ),
                                        ],
                                      ),
                                    ),
                            ]),
                          )
                        ]),
                      )),
                ),
              ],
            ));
      },
    );
  }

  Widget _downloadButton(BuildContext context, OrdersController controller, DarkThemeProvider themeChange) {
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
                      title: "Orders Statement Download".tr,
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
                              onChanged: (String? statusType) async {
                                final now = DateTime.now();
                                controller.selectedDateOptionForPdf.value = statusType ?? "All";
                                switch (statusType) {
                                  case 'Last Month':
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: now.subtract(const Duration(days: 30)),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    await FireStoreUtils.countStatusWiseBooking(
                                      driverId: controller.driverId.value,
                                      status: controller.selectedBookingStatusForData.value,
                                      dateTimeRange: controller.selectedDateRange.value,
                                      restaurantId: controller.restaurantId.value,
                                    );
                                    await controller.setPagination(controller.totalItemPerPage.value);
                                    break;
                                  case 'Last 6 Months':
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: DateTime(now.year, now.month - 6, now.day),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    await FireStoreUtils.countStatusWiseBooking(
                                      driverId: controller.driverId.value,
                                      status: controller.selectedBookingStatusForData.value,
                                      dateTimeRange: controller.selectedDateRange.value,
                                      restaurantId: controller.restaurantId.value,
                                    );
                                    await controller.setPagination(controller.totalItemPerPage.value);
                                    break;
                                  case 'Last Year':
                                    controller.selectedDateRangeForPdf.value = DateTimeRange(
                                      start: DateTime(now.year - 1, now.month, now.day),
                                      end: DateTime(now.year, now.month, now.day, 23, 59, 0, 0),
                                    );
                                    await FireStoreUtils.countStatusWiseBooking(
                                      driverId: controller.driverId.value,
                                      status: controller.selectedBookingStatusForData.value,
                                      dateTimeRange: controller.selectedDateRange.value,
                                      restaurantId: controller.restaurantId.value,
                                    );
                                    await controller.setPagination(controller.totalItemPerPage.value);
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
                                controller.isCustomVisible.value = statusType == 'Custom';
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
                              validator: (value) => value != null && value.isNotEmpty ? null : 'Start & End Date Required'.tr,
                              hintText: "Select Start & End Date".tr,
                              controller: controller.dateRangeController.value,
                              title: "Start & End Date".tr,
                              onPress: () {
                                showDateRangePickerForPdf(context);
                              },
                              suffix: const Icon(
                                Icons.calendar_month_outlined,
                                color: AppThemeData.lynch500,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        spaceH(),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextCustom(
                                  title: "Select Driver".tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 16,
                                ),
                                spaceH(),
                                SizedBox(
                                  width: 250,
                                  child: DropdownSearch<DriverUserModel>(
                                    items: (filter, infiniteScrollProps) => controller.allDriverList,
                                    itemAsString: (DriverUserModel? driver) => driver?.firstName ?? "",
                                    compareFn: (item, selectedItem) => item.driverId == selectedItem.driverId,
                                    onSelected: (DriverUserModel? driver) {
                                      controller.selectedDriver.value = driver;
                                    },
                                    dropdownBuilder: (context, DriverUserModel? driver) {
                                      return TextCustom(
                                        title: driver?.firstName ?? "All Driver".tr,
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
                                            style: TextStyle(
                                              color: AppThemeData.lynch200,
                                              fontFamily: FontFamily.regular,
                                              fontSize: 16,
                                            ),
                                            decoration: InputDecoration(
                                              fillColor: themeChange.isDarkTheme() ? AppThemeData.background : AppThemeData.lynch500,
                                              contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                                              hintText: "Search Driver".tr,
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
                                            child: TextCustom(
                                              title: '${item.firstName}',
                                              fontFamily: FontFamily.regular,
                                              color: themeChange.isDarkTheme() ? AppThemeData.lynch100 : AppThemeData.lynch800,
                                            ),
                                          );
                                        }),
                                    decoratorProps: DropDownDecoratorProps(decoration: defaultInputDecorationForSearchDropDown(context)),
                                  ),
                                ),
                              ],
                            ),
                            spaceW(width: 30),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextCustom(
                                  title: "Order Status".tr,
                                  fontFamily: FontFamily.regular,
                                  fontSize: 16,
                                ),
                                spaceH(),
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
                                      onChanged: (String? statusType) {
                                        controller.selectedFilterBookingStatus.value = statusType ?? "All";
                                      },
                                      value: controller.selectedFilterBookingStatus.value,
                                      items: controller.orderStatus.map<DropdownMenuItem<String>>((String value) {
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
                          ],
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
                                      if (controller.selectedDriver.value == null ||
                                          controller.selectedDriver.value!.driverId == null ||
                                          controller.selectedDriver.value!.driverId!.isEmpty) {
                                        ShowToastDialog.errorToast("Select Driver".tr);
                                        return;
                                      }
                                      if (controller.selectedDateOptionForPdf.value == 'Custom' && controller.dateRangeController.value.text.isEmpty) {
                                        ShowToastDialog.errorToast("Please select both a start and end date.".tr);
                                        return;
                                      }
                                      controller.downloadCabBookingPdf(context);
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
              style: ButtonStyle(
                backgroundColor: const WidgetStatePropertyAll(AppThemeData.primary500),
              ),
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
              child: TextCustom(
                title: "OK".tr,
                color: AppThemeData.primaryWhite,
              ),
            ),
          ],
        );
      },
    );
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
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () {
                  controller.selectedDateRange.value = DateTimeRange(
                    start: DateTime(
                      DateTime.now().year,
                      DateTime.now().month - 5,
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
                  controller.selectedOrderStatus.value = "All";
                  controller.getOrderDataByOrderStatus();
                  Navigator.of(context).pop();
                },
                child: TextCustom(title: "clear".tr)),
            TextButton(
              onPressed: () async {
                if (controller.startDate != null && controller.endDate != null) {
                  controller.selectedDateRange.value =
                      DateTimeRange(start: controller.startDate!, end: DateTime(controller.endDate!.year, controller.endDate!.month, controller.endDate!.day, 23, 59, 0, 0));
                  await FireStoreUtils.countStatusWiseOrder(
                    controller.selectedOrderStatusForData.value,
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
}

class DriverAssignDialog extends StatelessWidget {
  final OrderModel order;
  final OrdersController controller;

  const DriverAssignDialog({super.key, required this.order, required this.controller});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return CustomDialog(
      title: "Assign Driver".tr,
      widgetList: [
        Obx(() {
          log("UI DRIVER COUNT => ${controller.availableDriverList.length}");
          if (controller.availableDriverList.isEmpty) {
            return Center(child: TextCustom(title: "No drivers available".tr));
          }
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: controller.availableDriverList.length,
              itemBuilder: (context, index) {
                final driver = controller.availableDriverList[index];
                return Obx(
                  () => RadioGroup<DriverUserModel>(
                    groupValue: controller.filteredSelectDriver.value,
                    onChanged: (value) {
                      if (driver.status == 'busy') {
                        ShowToastDialog.toast("Driver is Busy, Please Select Another Driver.".tr);
                      } else {
                        controller.filteredSelectDriver.value = value!;
                      }
                    },
                    child: RadioListTile<DriverUserModel>(
                      value: driver,
                      controlAffinity: ListTileControlAffinity.trailing,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppThemeData.primary500,
                      title: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextCustom(
                                      title: driver.fullNameString(),
                                      color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                      fontSize: 16,
                                    ),
                                    TextCustom(
                                      title: "${driver.countryCode} ${driver.phoneNumber.toString()}",
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6),
                                      child: Divider(
                                        thickness: 1,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
      bottomWidgetList: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CustomButtonWidget(
              title: "Cancel".tr,
              buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
              onPress: () => Navigator.pop(context),
            ),
            const SizedBox(width: 12),
            CustomButtonWidget(
              title: "Confirm".tr,
              onPress: () async {
                if (controller.filteredSelectDriver.value.driverId == null || controller.filteredSelectDriver.value.driverId!.isEmpty) {
                  ShowToastDialog.errorToast("Please select driver".tr);
                  return;
                }
                controller.assignDriverWithReplace(context, order);
              },
            ),
          ],
        ),
      ],
      controller: controller,
    );
  }
}

class SelfDeliveryDriverDialog extends StatelessWidget {
  final OrderModel order;
  final OrdersController controller;

  const SelfDeliveryDriverDialog({super.key, required this.order, required this.controller});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    return CustomDialog(
      title: "SelfDelivery Driver".tr,
      widgetList: [
        Obx(() {
          log("UI DRIVER COUNT => ${controller.selfDeliveryDriverList.length}");
          if (controller.selfDeliveryDriverList.isEmpty) {
            return Center(
                child: TextCustom(
              title: "No drivers available".tr,
              color: AppThemeData.lynch400,
            ));
          }
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: controller.selfDeliveryDriverList.length,
              itemBuilder: (context, index) {
                final driver = controller.selfDeliveryDriverList[index];
                return Obx(
                  () => RadioGroup<DriverUserModel>(
                    groupValue: controller.selectedSelfDeliveryDriver.value,
                    onChanged: (value) {
                      if (driver.status == 'busy') {
                        ShowToastDialog.toast("Driver is Busy, Please Select Another Driver.".tr);
                      } else {
                        controller.selectedSelfDeliveryDriver.value = value!;
                      }
                    },
                    child: RadioListTile<DriverUserModel>(
                      value: driver,
                      controlAffinity: ListTileControlAffinity.trailing,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppThemeData.primary500,
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextCustom(
                                  title: driver.fullNameString(),
                                  color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                  fontSize: 16,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: driver.status == 'busy'
                                      ? themeChange.isDarkTheme()
                                          ? AppThemeData.danger600
                                          : AppThemeData.danger50
                                      : themeChange.isDarkTheme()
                                          ? AppThemeData.success600
                                          : AppThemeData.success50,
                                  // borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextCustom(
                                  title: driver.status == 'busy' ? "Busy".tr : "Free".tr,
                                  color: driver.status == "busy" ? AppThemeData.red500 : AppThemeData.green500,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          TextCustom(
                            title: "${driver.countryCode} ${driver.phoneNumber}",
                            color: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
                          ),
                          const SizedBox(height: 6),
                          Divider(
                            thickness: 1,
                            color: themeChange.isDarkTheme() ? AppThemeData.lynch500 : AppThemeData.lynch500,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
      bottomWidgetList: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CustomButtonWidget(
              title: "Cancel".tr,
              buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
              onPress: () => Navigator.pop(context),
            ),
            const SizedBox(width: 12),
            CustomButtonWidget(
              title: "Confirm".tr,
              onPress: () async {
                if (controller.selectedSelfDeliveryDriver.value.driverId == null || controller.selectedSelfDeliveryDriver.value.driverId!.isEmpty) {
                  ShowToastDialog.errorToast("Please select driver".tr);
                  return;
                }
                try {
                  Constant.waitingLoader();
                  DriverUserModel driver = controller.selectedSelfDeliveryDriver.value;
                  order.driverId = driver.driverId;
                  order.orderStatus = OrderStatus.driverAssigned;
                  order.foodIsReadyToPickup = false;
                  order.assignedAt = Timestamp.now();
                  driver.status = "busy";
                  driver.activeOrderIds = [order.id];
                  await FireStoreUtils.updateDriver(driver);
                  await FireStoreUtils.updateOrder(order);
                  await controller.selfDeliveryEtaLocalFallback(order);

                  UserModel? customer = await FireStoreUtils.getCustomerByCustomerID(order.customerId.toString());
                  if (customer != null && customer.fcmToken?.isNotEmpty == true) {
                    Map<String, dynamic> payload = {
                      "orderId": order.id,
                      'customerId': customer.id,
                      'senderId': FireStoreUtils.getCurrentUid(),
                      'type': 'order',
                      'userType': Constant.user,
                    };

                    await SendNotification.sendOneNotification(
                      isSaveNotification: true,
                      token: customer.fcmToken!,
                      title: "Order Accepted by Restaurant",
                      body: 'Your Order #${order.id!.substring(0, 5)} has been accepted by the restaurant.',
                      payload: payload,
                      isNewOrder: false,
                    );
                  }

                  DriverUserModel? driverModel = await FireStoreUtils.getDriverByDriverID(driver.driverId!);
                  if (driverModel != null && driverModel.fcmToken?.isNotEmpty == true) {
                    Map<String, dynamic> payload = {
                      "orderId": order.id,
                      'driverId': driverModel.driverId,
                      'senderId': FireStoreUtils.getCurrentUid(),
                      'type': 'order',
                      'userType': Constant.driver,
                    };

                    await SendNotification.sendOneNotification(
                      isSaveNotification: true,
                      token: driverModel.fcmToken!,
                      title: "New Order Assigned",
                      body: "You have been assigned Order #${order.id!.substring(0, 5)}",
                      payload: payload,
                      isNewOrder: true,
                    );
                  }
                  Get.back();
                  Navigator.pop(context);
                  ShowToastDialog.successToast("Driver assigned successfully".tr);
                } catch (e, st) {
                  Get.back();
                  log("Error assigning driver: $e\n$st");
                  ShowToastDialog.errorToast("Something went wrong".tr);
                }
              },
            ),
          ],
        ),
      ],
      controller: controller,
    );
  }
}

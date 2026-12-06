// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/cart_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/modules/all_orders/controllers/all_orders_controller.dart';
import 'package:restaurant/app/modules/help_support/views/help_support_view.dart';
import 'package:restaurant/app/modules/order_detail_screen/views/order_detail_screen_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant_widgets/container_custom.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class AllOrdersView extends GetView<AllOrdersController> {
  const AllOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<AllOrdersController>(
      init: AllOrdersController(),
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
                  actions: [
                    ContainerCustom(
                      padding: paddingEdgeInsets(vertical: 0, horizontal: 0),
                      child: IconButton(
                          onPressed: () async {
                            if (controller.isDatePickerEnable.value) {
                              showDateRangePicker(context);
                            } else {
                              controller.clearOrderLists();
                              controller.getOrdersData(
                                  'All', controller.selectedDateRange.value);
                            }
                          },
                          icon: const Icon(
                            Icons.date_range_outlined,
                          )),
                    ),
                    spaceW(width: 8),
                  ]),
              body: Obx(
                () => controller.isLoading.value == true
                    ? Constant.loader()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: paddingEdgeInsets(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextCustom(
                                  title: "All Orders".tr,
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
                                      "View your current orders and completed order history in one place."
                                          .tr,
                                  fontSize: 16,
                                  maxLine: 2,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey400
                                      : AppThemeData.grey600,
                                  fontFamily: FontFamily.regular,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ),
                          spaceH(height: 20),
                          Padding(
                            padding: const EdgeInsets.only(left: 14),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.start,
                              alignment: WrapAlignment.start,
                              children: List.generate(
                                controller.tagsList.length,
                                (index) {
                                  return GestureDetector(
                                    onTap: () {
                                      controller.selectedTags.value =
                                          controller.tagsList[index];
                                      if (controller.selectedTags.value ==
                                          "Rejected") {
                                        controller.filterOrderList.value =
                                            controller.rejectedOrderList;
                                      } else if (controller
                                              .selectedTags.value ==
                                          "Completed") {
                                        controller.filterOrderList.value =
                                            controller.completedOrderList;
                                      } else {
                                        controller.filterOrderList.value =
                                            controller.cancelledOrderList;
                                      }
                                      controller.visibleItemCount.value = 10;
                                    },
                                    child: Obx(
                                      () => Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: 8, right: 8),
                                        child: Container(
                                          decoration: BoxDecoration(
                                              color: controller
                                                          .selectedTags.value ==
                                                      controller.tagsList[index]
                                                  ? AppThemeData.secondary300
                                                  : themeChange.isDarkTheme()
                                                      ? AppThemeData.grey800
                                                      : AppThemeData.grey200,
                                              borderRadius:
                                                  BorderRadius.circular(30)),
                                          padding: paddingEdgeInsets(
                                              horizontal: 22, vertical: 12),
                                          child: TextCustom(
                                            title:
                                                controller.tagsList[index].tr,
                                            color: controller
                                                        .selectedTags.value ==
                                                    controller.tagsList[index]
                                                ? AppThemeData.grey50
                                                : themeChange.isDarkTheme()
                                                    ? AppThemeData.grey400
                                                    : AppThemeData.grey600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          spaceH(height: 16),
                          controller.filterOrderList.isEmpty
                              ? Expanded(
                                  child: Center(
                                      child: TextCustom(
                                          title: "Selected_Tags".trParams({
                                  "selectedTags": controller.selectedTags.value
                                })
                                          // 'No Available  ${controller.selectedTags.value} Order History'
                                          )))
                              : Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: ListView.builder(
                                        // shrinkWrap: true,
                                        scrollDirection: Axis.vertical,
                                        controller: controller.scrollController,
                                        itemCount: controller
                                                    .filterOrderList.length >
                                                controller
                                                    .visibleItemCount.value
                                            ? controller.visibleItemCount.value
                                            : controller.filterOrderList.length,
                                        itemBuilder: (context, index) {
                                          OrderModel bookingModel =
                                              controller.filterOrderList[index];
                                          return Column(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  Get.to(
                                                      () =>
                                                          OrderDetailScreenView(),
                                                      arguments: {
                                                        'BookingModel':
                                                            bookingModel
                                                      });
                                                },
                                                child: ContainerCustom(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          TextCustom(
                                                            title: Constant
                                                                .timestampToDateWithTime(
                                                                    bookingModel
                                                                        .createdAt!),
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey400
                                                                : AppThemeData
                                                                    .grey600,
                                                          ),
                                                          controller.selectedTags
                                                                      .value ==
                                                                  "Completed"
                                                              ? Container(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          6),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(4),
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .success600
                                                                        : AppThemeData
                                                                            .success50,
                                                                  ),
                                                                  alignment:
                                                                      Alignment
                                                                          .center,
                                                                  child:
                                                                      TextCustom(
                                                                    title:
                                                                        "Completed"
                                                                            .tr,
                                                                    fontSize:
                                                                        12,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .bold,
                                                                    color: AppThemeData
                                                                        .success300,
                                                                  ),
                                                                )
                                                              : controller.selectedTags
                                                                          .value ==
                                                                      "Rejected"
                                                                  ? Container(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              10,
                                                                          vertical:
                                                                              6),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(4),
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.danger600
                                                                            : AppThemeData.danger50,
                                                                      ),
                                                                      alignment:
                                                                          Alignment
                                                                              .center,
                                                                      child:
                                                                          TextCustom(
                                                                        title: "Rejected"
                                                                            .tr,
                                                                        fontSize:
                                                                            12,
                                                                        fontFamily:
                                                                            FontFamily.bold,
                                                                        color: AppThemeData
                                                                            .danger300,
                                                                      ),
                                                                    )
                                                                  : Container(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              10,
                                                                          vertical:
                                                                              6),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(4),
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.secondary600
                                                                            : AppThemeData.secondary50,
                                                                      ),
                                                                      alignment:
                                                                          Alignment
                                                                              .center,
                                                                      child:
                                                                          TextCustom(
                                                                        title: "Cancelled"
                                                                            .tr,
                                                                        fontSize:
                                                                            12,
                                                                        fontFamily:
                                                                            FontFamily.bold,
                                                                        color: AppThemeData
                                                                            .secondary300,
                                                                      ),
                                                                    )
                                                        ],
                                                      ),
                                                      spaceH(height: 4),
                                                      Row(
                                                        children: [
                                                          TextCustom(
                                                            title:
                                                                "Customer has assigned..."
                                                                    .tr,
                                                            fontSize: 12,
                                                            color: AppThemeData
                                                                .info300,
                                                          ),
                                                          Spacer(),
                                                          GestureDetector(
                                                            onTap: () {
                                                              Get.to(
                                                                  const HelpSupportView(),
                                                                  arguments: {
                                                                    "orderId":
                                                                        bookingModel
                                                                            .id
                                                                  });
                                                            },
                                                            child: TextCustom(
                                                              title: "Help".tr,
                                                              fontSize: 14,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .bold,
                                                              color: AppThemeData
                                                                  .secondary300,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              isUnderLine: true,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      spaceH(height: 6),
                                                      FutureBuilder<UserModel?>(
                                                        future: FireStoreUtils
                                                            .getCustomerUserProfile(
                                                                bookingModel
                                                                    .customerId!),
                                                        builder: (context,
                                                            AsyncSnapshot<
                                                                    UserModel?>
                                                                snapshot) {
                                                          if (!snapshot
                                                              .hasData) {
                                                            return Container();
                                                          }
                                                          UserModel
                                                              customerUserModel =
                                                              snapshot.data!;
                                                          return Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(12),
                                                            decoration: BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12),
                                                                color: themeChange.isDarkTheme()
                                                                    ? AppThemeData
                                                                        .grey800
                                                                    : AppThemeData
                                                                        .grey200),
                                                            child: Row(
                                                              children: [
                                                                SizedBox(
                                                                    height: 46,
                                                                    width: 46,
                                                                    child:
                                                                        NetworkImageWidget(
                                                                      borderRadius:
                                                                          2000,
                                                                      imageUrl:
                                                                          customerUserModel
                                                                              .profilePic!,
                                                                      isProfile:
                                                                          true,
                                                                    )),
                                                                spaceW(
                                                                    width: 12),
                                                                TextCustom(
                                                                  title:
                                                                      "${customerUserModel.firstName!} ${customerUserModel.lastName}",
                                                                  fontSize: 16,
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .medium,
                                                                  color: themeChange.isDarkTheme()
                                                                      ? AppThemeData
                                                                          .grey100
                                                                      : AppThemeData
                                                                          .grey900,
                                                                ),
                                                                const Spacer(),
                                                              ],
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      spaceH(height: 12),
                                                      ListView.builder(
                                                        shrinkWrap: true,
                                                        physics:
                                                            const NeverScrollableScrollPhysics(),
                                                        itemCount: bookingModel
                                                            .items!.length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          CartModel cartModel =
                                                              bookingModel
                                                                      .items![
                                                                  index];

                                                          return Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              // Row: Veg Icon, Quantity x Name, Total Amount
                                                              Row(
                                                                children: [
                                                                  SvgPicture
                                                                      .asset(
                                                                    "assets/icons/ic_veg.svg",
                                                                    color: AppThemeData
                                                                        .success300,
                                                                  ),
                                                                  spaceW(
                                                                      width: 5),
                                                                  TextCustom(
                                                                    title:
                                                                        '${cartModel.quantity}x ',
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey50
                                                                        : AppThemeData
                                                                            .grey1000,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .bold,
                                                                    fontSize:
                                                                        16,
                                                                  ),
                                                                  spaceW(
                                                                      width: 5),
                                                                  Expanded(
                                                                    child:
                                                                        TextCustom(
                                                                      title:
                                                                          cartModel.productName ??
                                                                              '',
                                                                      fontSize:
                                                                          16,
                                                                      fontFamily:
                                                                          FontFamily
                                                                              .bold,
                                                                      textAlign:
                                                                          TextAlign
                                                                              .start,
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey50
                                                                          : AppThemeData
                                                                              .grey1000,
                                                                      maxLine:
                                                                          3,
                                                                    ),
                                                                  ),
                                                                  spaceW(
                                                                      width:
                                                                          12),
                                                                  TextCustom(
                                                                    title: Constant.amountShow(
                                                                        amount: cartModel
                                                                            .totalAmount
                                                                            .toString()),
                                                                    fontSize:
                                                                        16,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .medium,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey50
                                                                        : AppThemeData
                                                                            .grey1000,
                                                                  ),
                                                                ],
                                                              ),
                                                              if (cartModel
                                                                          .variation !=
                                                                      null &&
                                                                  cartModel
                                                                          .variation!
                                                                          .name
                                                                          ?.trim()
                                                                          .isNotEmpty ==
                                                                      true &&
                                                                  (cartModel
                                                                          .variation!
                                                                          .optionList
                                                                          ?.isNotEmpty ??
                                                                      false))
                                                                Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    TextCustom(
                                                                        title:
                                                                            "${cartModel.variation!.name} : ",
                                                                        fontSize:
                                                                            14,
                                                                        fontFamily:
                                                                            FontFamily
                                                                                .light,
                                                                        textAlign:
                                                                            TextAlign
                                                                                .start,
                                                                        maxLine:
                                                                            1,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey400
                                                                            : AppThemeData.grey600),
                                                                    Expanded(
                                                                      child:
                                                                          TextCustom(
                                                                        title: cartModel.variation!.optionList!.first.name ??
                                                                            '',
                                                                        fontSize:
                                                                            14,
                                                                        maxLine:
                                                                            2,
                                                                        fontFamily:
                                                                            FontFamily.regular,
                                                                        textAlign:
                                                                            TextAlign.start,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey50
                                                                            : AppThemeData.grey1000,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              if (cartModel
                                                                          .addOns !=
                                                                      null &&
                                                                  cartModel
                                                                      .addOns!
                                                                      .isNotEmpty)
                                                                Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    TextCustom(
                                                                        title:
                                                                            "Addons : ",
                                                                        fontSize:
                                                                            14,
                                                                        fontFamily:
                                                                            FontFamily
                                                                                .light,
                                                                        textAlign:
                                                                            TextAlign
                                                                                .start,
                                                                        maxLine:
                                                                            1,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey400
                                                                            : AppThemeData.grey600),
                                                                    Expanded(
                                                                      child:
                                                                          TextCustom(
                                                                        title: cartModel
                                                                            .addOns!
                                                                            .map((addon) =>
                                                                                addon['name'])
                                                                            .join(", "),
                                                                        fontSize:
                                                                            14,
                                                                        maxLine:
                                                                            4,
                                                                        fontFamily:
                                                                            FontFamily.regular,
                                                                        textAlign:
                                                                            TextAlign.start,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey50
                                                                            : AppThemeData.grey1000,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              if (index !=
                                                                  bookingModel
                                                                          .items!
                                                                          .length -
                                                                      1)
                                                                Padding(
                                                                  padding: paddingEdgeInsets(
                                                                      vertical:
                                                                          12,
                                                                      horizontal:
                                                                          12),
                                                                  child:
                                                                      LayoutBuilder(
                                                                    builder:
                                                                        (context,
                                                                            constraints) {
                                                                      return Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children:
                                                                            List.generate(
                                                                          (constraints.constrainWidth() / 6)
                                                                              .floor(),
                                                                          (index) =>
                                                                              SizedBox(
                                                                            width:
                                                                                3,
                                                                            height:
                                                                                1,
                                                                            child:
                                                                                DecoratedBox(
                                                                              decoration: BoxDecoration(
                                                                                color: themeChange.isDarkTheme() ? AppThemeData.grey700 : AppThemeData.grey300,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      );
                                                                    },
                                                                  ),
                                                                ),
                                                            ],
                                                          );
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              if (index ==
                                                      controller
                                                              .visibleItemCount
                                                              .value -
                                                          1 &&
                                                  controller.visibleItemCount
                                                          .value <
                                                      controller.filterOrderList
                                                          .length)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(10),
                                                  child: Center(
                                                      child: Constant.loader()),
                                                ),
                                            ],
                                          );
                                        }),
                                  ),
                                ),
                        ],
                      ),
              )),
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
              onSelectionChanged:
                  (DateRangePickerSelectionChangedArgs args) async {
                if (args.value is PickerDateRange) {
                  controller.startDate =
                      (args.value as PickerDateRange).startDate;
                  controller.endDate = (args.value as PickerDateRange).endDate;
                }
              },
            ),
          ),
          actions: <Widget>[
            ElevatedButton(
                onPressed: () {
                  controller.selectedDateRange.value = DateTimeRange(
                      start: DateTime(DateTime.now().year, DateTime.january, 1),
                      end: DateTime(DateTime.now().year, DateTime.now().month,
                          DateTime.now().day, 23, 59, 0, 0));
                  controller.clearOrderLists();
                  controller.getOrdersData(
                      'All', controller.selectedDateRange.value);

                  Navigator.of(context).pop();
                },
                child: TextCustom(title: "clear".tr)),
            TextButton(
              onPressed: () async {
                if (controller.startDate != null &&
                    controller.endDate != null) {
                  controller.selectedDateRange.value = DateTimeRange(
                      start: controller.startDate!,
                      end: DateTime(
                          controller.endDate!.year,
                          controller.endDate!.month,
                          controller.endDate!.day,
                          23,
                          59,
                          0,
                          0));
                  controller.clearOrderLists();
                  controller.getOrdersData(
                      'filter', controller.selectedDateRange.value);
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

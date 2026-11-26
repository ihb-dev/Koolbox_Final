// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/modules/customer_detail_screen/controllers/customer_detail_screen_controller.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../../widget/container_custom.dart';
import '../../../../components/custom_button.dart';
import '../../../../components/dialog_box.dart';
import '../../../../constant/constants.dart';
import '../../../../routes/app_pages.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/fire_store_utils.dart';

class CustomerOrdersWidget extends GetView<CustomerDetailScreenController> {
  const CustomerOrdersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: CustomerDetailScreenController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: WidgetStateColor.transparent,
            body: SingleChildScrollView(
              child: ContainerCustom(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    controller.isLoading.value
                        ? Padding(
                            padding: paddingEdgeInsets(),
                            child: Constant.loader(),
                          )
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                controller.currentPageBooking.isEmpty
                                    ? EmptyStateView(
                                        icon: Icons.receipt_long_rounded,
                                        title: "No Orders Yet".tr,
                                        subtitle:
                                            "This customer hasn't placed any orders yet — or none match the current filter. Try changing the date range or order status above.".tr,
                                        tone: const Color(0xff7338B3),
                                      )
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                minWidth: Constant.tableWidth(context),
                                              ),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(12),
                                                child: DataTable(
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
                                                    CommonUI.dataColumnWidget(context, columnTitle: "Id".tr, width: 100),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Items".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Date".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Price".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.07),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Delivery Type".tr,
                                                        width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.07),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Booking Status".tr,
                                                        width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Payment Type".tr, width: ResponsiveWidget.isMobile(context) ? 220 : Constant.tableWidth(context) * 0.08),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Payment Status".tr, width: ResponsiveWidget.isMobile(context) ? 120 : Constant.tableWidth(context) * 0.07),
                                                    CommonUI.dataColumnWidget(context,
                                                        columnTitle: "Action".tr, width: ResponsiveWidget.isMobile(context) ? 80 : MediaQuery.of(context).size.width * 0.04),
                                                  ],
                                                  rows: controller.currentPageBooking
                                                      .map((bookingModel) => DataRow(cells: [
                                                            DataCell(
                                                              TextCustom(
                                                                title: bookingModel.id!.isEmpty ? "N/A".tr : "#${bookingModel.id!.substring(0, 4)}",
                                                              ),
                                                            ),
                                                            DataCell(
                                                              SingleChildScrollView(
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: List.generate(
                                                                    bookingModel.items!.length,
                                                                    (index) {
                                                                      return FutureBuilder<ProductModel?>(
                                                                        future: FireStoreUtils.getProductByProductId(
                                                                          bookingModel.items![index].productId.toString(),
                                                                        ),
                                                                        builder: (context, snapshot) {
                                                                          if (!snapshot.hasData) {
                                                                            return Container();
                                                                          }
                                                                          ProductModel? product = snapshot.data ?? ProductModel();
                                                                          return Padding(
                                                                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                                                                            child: Row(
                                                                              children: [
                                                                                NetworkImageWidget(
                                                                                  imageUrl: product.productImage.toString(),
                                                                                  height: 24,
                                                                                  width: 24,
                                                                                ),
                                                                                spaceW(width: 12),
                                                                                TextCustom(
                                                                                  title: product.productName.toString(),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          );
                                                                        },
                                                                      );
                                                                    },
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            DataCell(
                                                                TextCustom(title: bookingModel.createdAt == null ? '' : Constant.timestampToDateTime(bookingModel.createdAt!))),
                                                            DataCell(
                                                              TextCustom(
                                                                title: Constant.amountShow(amount: bookingModel.totalAmount.toString()),
                                                              ),
                                                            ),
                                                            DataCell(TextCustom(title: bookingModel.deliveryType.toString() == "take_away" ? "Take Away" : "Home Delivery")),
                                                            DataCell(Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                              decoration: BoxDecoration(
                                                                  color: OrderStatus.getOrderStatusBackgroundColor(bookingModel.orderStatus.toString(), context),
                                                                  borderRadius: BorderRadius.circular(12)),
                                                              child: TextCustom(
                                                                title: OrderStatus.getOrderStatusTitle(bookingModel.orderStatus.toString()),
                                                                color: OrderStatus.getOrderStatusTitleColor(bookingModel.orderStatus.toString(), context),
                                                              ),
                                                            )),
                                                            DataCell(TextCustom(title: bookingModel.paymentType.toString())),
                                                            DataCell(Container(
                                                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                                              decoration: BoxDecoration(
                                                                borderRadius: BorderRadius.circular(12),
                                                                color: bookingModel.paymentStatus == true
                                                                    ? themeChange.isDarkTheme()
                                                                        ? AppThemeData.success600
                                                                        : AppThemeData.success50
                                                                    : themeChange.isDarkTheme()
                                                                        ? AppThemeData.danger600
                                                                        : AppThemeData.danger50,
                                                              ),
                                                              child: TextCustom(
                                                                title: bookingModel.paymentStatus == true ? "Paid".tr : "Unpaid".tr,
                                                                color: bookingModel.paymentStatus == true ? AppThemeData.success300 : AppThemeData.danger300,
                                                              ),
                                                            )),
                                                            DataCell(
                                                              Container(
                                                                alignment: Alignment.center,
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                                child: Row(
                                                                  children: [
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        Get.toNamed("${Routes.ORDER_DETAIL_SCREEN}/${bookingModel.id}");
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_eye.svg",
                                                                        color: AppThemeData.lynch400,
                                                                        height: 16,
                                                                        width: 16,
                                                                      ),
                                                                    ),
                                                                    spaceW(width: 20),
                                                                    InkWell(
                                                                      onTap: () async {
                                                                        if (Constant.isDemo) {
                                                                          DialogBox.demoDialogBox();
                                                                        } else {
                                                                          if (bookingModel.orderStatus == OrderStatus.orderPending ||
                                                                              bookingModel.orderStatus == OrderStatus.orderComplete ||
                                                                              bookingModel.orderStatus == OrderStatus.orderCancel ||
                                                                              bookingModel.orderStatus == OrderStatus.orderRejected ||
                                                                              bookingModel.orderStatus == OrderStatus.driverRejected) {
                                                                            bool confirmDelete = await DialogBox.showConfirmationDeleteDialog(context);
                                                                            if (confirmDelete) {
                                                                              await controller.removeOrder(bookingModel);
                                                                              controller.getOrders();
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
                                                          ]))
                                                      .toList(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ],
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
                                        displayItemCount: controller.pageValueForOrder("5"),
                                        onPageChanged: (page) {
                                          controller.currentPage.value = page;
                                          controller.setPaginationForOrder(controller.totalItemPerPage.value);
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
                                      displayItemCount: controller.pageValueForOrder("5"),
                                      onPageChanged: (page) {
                                        controller.currentPage.value = page;
                                        controller.setPaginationForOrder(controller.totalItemPerPage.value);
                                      }),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ),
            ),
          );
        });
  }

  Padding detailsWidget(String title, String data, themeChange) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextCustom(
            title: title.tr,
            fontSize: 14,
            fontFamily: FontFamily.regular,
            color: themeChange.isDarkTheme() ? AppThemeData.lynch400 : AppThemeData.lynch500,
          ),
          TextCustom(
            title: data.tr,
            fontSize: 14,
            fontFamily: FontFamily.medium,
            color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.lynch950,
          ),
        ],
      ),
    );
  }
}

class TopUpDialog extends StatelessWidget {
  const TopUpDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
      init: CustomerDetailScreenController(),
      builder: (controller) {
        return Dialog(
          backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8.0))),
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(8.0), topRight: Radius.circular(8.0)),
                        color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100,
                      ),
                      child: TextCustom(title: "Top Up".tr, fontSize: 18),
                    ).expand(),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                  child: Column(
                    children: [
                      CustomTextFormField(
                        hintText: "Enter Top up Amount".tr,
                        title: "Top up Amount".tr,
                        controller: controller.topUpAmountController.value,
                        textInputType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      spaceH(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CustomButtonWidget(
                            title: "Close".tr,
                            buttonColor: themeChange.isDarkTheme() ? AppThemeData.lynch700 : AppThemeData.lynch400,
                            onPress: () {
                              controller.topUpAmountController.value.clear();
                              Navigator.pop(context);
                            },
                          ),
                          spaceW(),
                          CustomButtonWidget(
                            title: "Top Up".tr,
                            onPress: () {
                              if (Constant.isDemo) {
                                DialogBox.demoDialogBox();
                              } else {
                                Navigator.pop(context);
                                Future.delayed(Duration(milliseconds: 100), () {
                                  controller.completeTopUp(DateTime.now().millisecondsSinceEpoch.toString());
                                });
                                // controller.completeTopUp(DateTime.now().millisecondsSinceEpoch.toString());
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/modules/restaurant_details/controllers/restaurant_details_controller.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../../widget/web_pagination.dart';
import '../../../../constant/constants.dart';
import '../../../../routes/app_pages.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/fire_store_utils.dart';
import '../../../../utils/responsive.dart';

/// Restaurant — Orders section.
///
/// Slim DataTable + pagination footer designed to live inside
/// `RestaurantDetailsView`'s IndexedStack at index 0. The filter
/// dropdowns + download button live on the parent view's section
/// header beside the title.
class RestaurantOrderScreen extends GetView<RestaurantDetailsController> {
  const RestaurantOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<RestaurantDetailsController>(
      init: RestaurantDetailsController(),
      builder: (controller) {
        if (controller.currentPageBooking.isEmpty) {
          return EmptyStateView(
            icon: Icons.receipt_long_rounded,
            title: "No Orders Yet".tr,
            subtitle:
                "This restaurant hasn't received any orders yet — or none match the current filter. Try clearing the date range or status above.".tr,
            tone: const Color(0xff7338B3),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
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
                        dataRowMaxHeight: 80,
                        headingRowHeight: 60,
                        border: TableBorder.all(
                          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        headingRowColor: WidgetStateColor.resolveWith(
                          (states) => isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                        ),
                        columns: [
                          CommonUI.dataColumnWidget(context, columnTitle: "Order Id".tr, width: 100),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Customer Name".tr,
                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Items".tr,
                            width: ResponsiveWidget.isMobile(context) ? 240 : MediaQuery.of(context).size.width * 0.16,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Date".tr,
                            width: ResponsiveWidget.isMobile(context) ? 170 : MediaQuery.of(context).size.width * 0.10,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Delivery Type".tr,
                            width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.07,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Booking Status".tr,
                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Payment Status".tr,
                            width: ResponsiveWidget.isMobile(context) ? 130 : MediaQuery.of(context).size.width * 0.07,
                          ),
                          CommonUI.dataColumnWidget(context, columnTitle: "Total".tr, width: 110),
                          CommonUI.dataColumnWidget(context, columnTitle: "Action".tr, width: 100),
                        ],
                        rows: controller.currentPageBooking
                            .map((orderModel) => _buildRow(context, isDark, orderModel, controller))
                            .toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: controller.totalPage.value > 1,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: WebPagination(
                      currentPage: controller.currentPage.value,
                      totalPage: controller.totalPage.value,
                      displayItemCount: controller.pageValue("5"),
                      onPageChanged: (page) {
                        controller.currentPage.value = page;
                        controller.setPagination(controller.totalItemPerPage.value);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  DataRow _buildRow(
    BuildContext context,
    bool isDark,
    dynamic orderModel,
    RestaurantDetailsController controller,
  ) {
    return DataRow(cells: [
      DataCell(
        TextCustom(
          title: (orderModel.id ?? "").isEmpty ? "N/A".tr : "#${orderModel.id!.substring(0, 4)}",
        ),
      ),
      DataCell(
        FutureBuilder<UserModel?>(
          future: FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString()),
          builder: (BuildContext context, AsyncSnapshot<UserModel?> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const TextShimmer();
            }
            if (snapshot.hasError || snapshot.data == null) {
              return TextCustom(title: "N/A".tr);
            }
            final user = snapshot.data!;
            final name = (user.firstName ?? "").isEmpty
                ? "N/A".tr
                : (user.firstName == "Unknown User" ? "User Deleted".tr : user.firstName!);
            return TextCustom(title: name, maxLine: 1);
          },
        ),
      ),
      DataCell(
        SizedBox(
          width: ResponsiveWidget.isMobile(context) ? 240 : MediaQuery.of(context).size.width * 0.16,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              shrinkWrap: true,
              primary: true,
              itemCount: orderModel.items!.length,
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    Row(
                      children: [
                        FutureBuilder(
                          future: FireStoreUtils.getProductByProductId(orderModel.items![index].productId.toString()),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const SizedBox();
                            final ProductModel product = snapshot.data ?? ProductModel();
                            return NetworkImageWidget(
                              imageUrl: product.productImage.toString(),
                              height: 24,
                              width: 24,
                              borderRadius: 0,
                            );
                          },
                        ),
                        8.width,
                        Flexible(
                          child: TextCustom(
                            title: orderModel.items![index].productName.toString(),
                            maxLine: 1,
                          ),
                        ),
                      ],
                    ),
                    if (index != orderModel.items!.length - 1) 10.height,
                  ],
                );
              },
            ),
          ),
        ),
      ),
      DataCell(
        TextCustom(
          title: orderModel.createdAt == null ? '' : Constant.timestampToDateTime(orderModel.createdAt!),
        ),
      ),
      DataCell(
        TextCustom(title: orderModel.deliveryType.toString() == "take_away" ? "Take Away" : "Home Delivery"),
      ),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: OrderStatus.getOrderStatusBackgroundColor(orderModel.orderStatus.toString(), context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextCustom(
            title: OrderStatus.getOrderStatusTitle(orderModel.orderStatus.toString()),
            color: OrderStatus.getOrderStatusTitleColor(orderModel.orderStatus.toString(), context),
          ),
        ),
      ),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: orderModel.paymentStatus == true
                ? (isDark ? AppThemeData.success600 : AppThemeData.success50)
                : (isDark ? AppThemeData.danger600 : AppThemeData.danger50),
          ),
          child: TextCustom(
            title: orderModel.paymentStatus == true ? "Paid".tr : "Unpaid".tr,
            color: orderModel.paymentStatus == true ? AppThemeData.success300 : AppThemeData.danger300,
          ),
        ),
      ),
      DataCell(TextCustom(title: Constant.amountShow(amount: orderModel.totalAmount))),
      DataCell(
        Row(
          children: [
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
            ),
            spaceW(width: 16),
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
                    final bool confirm = await DialogBox.showConfirmationDeleteDialog(context);
                    if (confirm) {
                      await controller.removeOrder(orderModel);
                      controller.getOrders();
                    }
                  } else {
                    ShowToastDialog.errorToast("This order cannot be deleted.".tr);
                  }
                }
              },
              child: SvgPicture.asset("assets/icons/ic_delete.svg", height: 16, width: 16),
            ),
          ],
        ),
      ),
    ]);
  }
}

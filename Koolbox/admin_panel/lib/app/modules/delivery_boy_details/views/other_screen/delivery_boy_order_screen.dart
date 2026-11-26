// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/modules/delivery_boy_details/controllers/delivery_boy_details_controller.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../widget/common_ui.dart';
import '../../../../../widget/web_pagination.dart';
import '../../../../constant/constants.dart';
import '../../../../routes/app_pages.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/fire_store_utils.dart';
import '../../../../utils/responsive.dart';

/// Delivery Boy — Orders section.
///
/// Slim table + pagination footer designed to live inside
/// `DeliveryBoyDetailsView`'s IndexedStack at index 0. The filter
/// dropdowns + download button live on the parent view's section
/// header, beside the title.
class DeliveryBoyOrderScreen extends GetView<DeliveryBoyDetailsController> {
  const DeliveryBoyOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<DeliveryBoyDetailsController>(
      init: DeliveryBoyDetailsController(),
      builder: (controller) {
        if (controller.currentPageOrder.isEmpty) {
          return EmptyStateView(
            icon: Icons.receipt_long_rounded,
            title: "No Orders Yet".tr,
            subtitle:
                "This driver hasn't delivered any orders yet — or none match the current filter. Try clearing the date range or order status above.".tr,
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
                        dataRowMaxHeight: 65,
                        headingRowHeight: 60,
                        border: TableBorder.all(
                          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        headingRowColor: WidgetStateColor.resolveWith(
                          (states) => isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                        ),
                        columns: [
                          CommonUI.dataColumnWidget(context, columnTitle: "Id".tr, width: 100),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Items".tr,
                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Date".tr,
                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Price".tr,
                            width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.07,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Booking Status".tr,
                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Payment Status".tr,
                            width: ResponsiveWidget.isMobile(context) ? 120 : MediaQuery.of(context).size.width * 0.07,
                          ),
                          CommonUI.dataColumnWidget(
                            context,
                            columnTitle: "Action".tr,
                            width: ResponsiveWidget.isMobile(context) ? 80 : MediaQuery.of(context).size.width * 0.04,
                          ),
                        ],
                        rows: controller.currentPageOrder
                            .map((bookingModel) => _buildRow(context, isDark, bookingModel, controller))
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

  // ---------------------------------------------------------------------
  //  Order row
  // ---------------------------------------------------------------------
  DataRow _buildRow(
    BuildContext context,
    bool isDark,
    dynamic bookingModel,
    DeliveryBoyDetailsController controller,
  ) {
    return DataRow(cells: [
      DataCell(
        TextCustom(
          title: (bookingModel.id ?? "").isEmpty ? "N/A".tr : "#${bookingModel.id!.substring(0, 4)}",
        ),
      ),
      DataCell(
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              bookingModel.items?.length ?? 0,
              (index) {
                return FutureBuilder<ProductModel?>(
                  future: FireStoreUtils.getProductByProductId(
                    bookingModel.items![index].productId.toString(),
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();
                    final ProductModel product = snapshot.data ?? ProductModel();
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
                          Flexible(
                            child: TextCustom(
                              title: product.productName.toString(),
                              maxLine: 1,
                            ),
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
        TextCustom(
          title: bookingModel.createdAt == null ? '' : Constant.timestampToDateTime(bookingModel.createdAt!),
        ),
      ),
      DataCell(
        TextCustom(title: Constant.amountShow(amount: bookingModel.totalAmount.toString())),
      ),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: OrderStatus.getOrderStatusBackgroundColor(bookingModel.orderStatus.toString(), context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextCustom(
            title: OrderStatus.getOrderStatusTitle(bookingModel.orderStatus.toString()),
            color: OrderStatus.getOrderStatusTitleColor(bookingModel.orderStatus.toString(), context),
          ),
        ),
      ),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: bookingModel.paymentStatus == true
                ? (isDark ? AppThemeData.success600 : AppThemeData.success50)
                : (isDark ? AppThemeData.danger600 : AppThemeData.danger50),
          ),
          child: TextCustom(
            title: bookingModel.paymentStatus == true ? "Paid".tr : "Unpaid".tr,
            color: bookingModel.paymentStatus == true ? AppThemeData.success300 : AppThemeData.danger300,
          ),
        ),
      ),
      DataCell(
        Row(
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
            spaceW(width: 16),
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
                    final bool confirm = await DialogBox.showConfirmationDeleteDialog(context);
                    if (confirm) {
                      await controller.removeOrder(bookingModel);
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

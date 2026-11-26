// ignore_for_file: deprecated_member_use

import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/order_status.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/inactive_handler.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/routes/app_pages.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/app/utils/screen_size.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:provider/provider.dart';
import '../../../../widget/global_widgets.dart';
import '../../../components/menu_widget.dart';
import '../../../utils/app_colors.dart';
import '../controllers/dashboard_screen_controller.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class DashboardScreenView extends GetView<DashboardScreenController> {
  const DashboardScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return InactivityHandler(
      child: GetBuilder<DashboardScreenController>(
        init: DashboardScreenController(),
        builder: (controller) {
          return ResponsiveWidget(
            mobile: Scaffold(
              key: controller.scaffoldKeyDrawer,
              backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
              appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
              drawer: Drawer(
                width: 270,
                backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                child: const MenuWidget(isDrawer: true),
              ),
              body: SingleChildScrollView(
                child: Obx(
                  () => Column(
                    children: [
                      const SizedBox(height: 16),
                      dashboardWelcomeHeader(context),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, top: 24),
                        child: Wrap(
                          runSpacing: 16,
                          spacing: 16,
                          children: [
                            commonView(
                              context: context,
                              title: "Total Revenue".tr,
                              value: Constant.amountShow(amount: controller.totalEarnings.toString()),
                              imageAssets: "assets/icons/ic_currency_dollar.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff032426) : const Color(0xffE7FCFD),
                              textColor: const Color(0xff0CB9C1),
                            ),
                            commonView(
                              context: context,
                              title: "Total Orders".tr,
                              value: controller.totalOrders.toString(),
                              imageAssets: "assets/icons/ic_order.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff200F2F) : const Color(0xffF2ECF9),
                              textColor: const Color(0xff7338B3),
                            ),
                            commonView(
                              context: context,
                              title: "Total Customers".tr,
                              value: controller.totalUser.toString(),
                              imageAssets: "assets/icons/ic_group.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff021827) : const Color(0xffE6F5FE),
                              textColor: const Color(0xff0479C7),
                            ),
                            commonView(
                              context: context,
                              title: "Total Drivers".tr,
                              value: controller.totalDriver.toString(),
                              imageAssets: "assets/icons/ic_user1.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff270602) : const Color(0xffFEEAE6),
                              textColor: const Color(0xffF85A40),
                            ),
                          ],
                        ),
                      ),
                      24.height,
                      // Row(children: [Expanded(child: LineChartCard()), Expanded(child: LineChartCard())]),
                      controller.isUserData.value
                          ? Padding(
                              padding: paddingEdgeInsets(),
                              child: Constant.loader(),
                            )
                          : Container(
                              padding: paddingEdgeInsets(horizontal: 16, vertical: 0),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: userChartStatistic(context, themeChange),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: orderChartStatistic(context, themeChange),
                                  ),
                                ],
                              ),
                            ),
                      24.height,
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Visibility(
                            visible: controller.recentOrderList.isNotEmpty,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                  width: 1,
                                ),
                                boxShadow: [
                                  if (!themeChange.isDarkTheme())
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextCustom(
                                        title: "Recent Orders".tr,
                                        fontSize: 16,
                                        fontFamily: FontFamily.bold,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.lynch950,
                                      ),
                                    ],
                                  ),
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
                                              : controller.recentOrderList.isEmpty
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
                                                          WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                      columns: [
                                                        CommonUI.dataColumnWidget(context, columnTitle: "Order Id".tr, width: 150),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Customer Name".tr,
                                                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Items".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.15),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Qty".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Price".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                      ],
                                                      rows: controller.recentOrderList
                                                          .map((orderModel) => DataRow(cells: [
                                                                DataCell(TextCustom(
                                                                  title: "#${orderModel.id.toString().substring(orderModel.id!.length - 10)}",
                                                                )),
                                                                DataCell(FutureBuilder(
                                                                  future: FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString()),
                                                                  builder: (context, snapshot) {
                                                                    if (!snapshot.hasData) {
                                                                      return Container();
                                                                    }
                                                                    UserModel user = snapshot.data ?? UserModel();
                                                                    return Row(
                                                                      mainAxisSize: MainAxisSize.min,
                                                                      children: [
                                                                        NetworkImageWidget(
                                                                          imageUrl: user.profilePic.toString(),
                                                                          height: 24,
                                                                          width: 24,
                                                                        ),
                                                                        spaceW(width: 8),
                                                                        TextCustom(
                                                                          title: user.firstName!.isEmpty
                                                                              ? "N/A".tr
                                                                              : user.firstName.toString() == "Unknown User".tr
                                                                                  ? "User Deleted".tr
                                                                                  : user.firstName.toString(),
                                                                        ),
                                                                      ],
                                                                    );
                                                                  },
                                                                )),
                                                                // DataCell(TextCustom(
                                                                //   title: bookingModel.subTotal.toString(),
                                                                // )),
                                                                DataCell(SizedBox(
                                                                  width: ResponsiveWidget.isMobile(context) ? 300 : MediaQuery.of(context).size.width * 0.15,
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                                                    child: ListView.builder(
                                                                        shrinkWrap: true,
                                                                        // physics: NeverScrollableScrollPhysics(),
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

                                                                DataCell(TextCustom(
                                                                  title: orderModel.items!.length.toString(),
                                                                )),
                                                                DataCell(TextCustom(
                                                                  title: Constant.amountShow(amount: orderModel.totalAmount.toString()),
                                                                )),
                                                                DataCell(
                                                                  Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                                    decoration: BoxDecoration(
                                                                        color: OrderStatus.getOrderStatusBackgroundColor(orderModel.orderStatus.toString(), context),
                                                                        borderRadius: BorderRadius.circular(12)),
                                                                    child: TextCustom(
                                                                      title: OrderStatus.getOrderStatusTitle(orderModel.orderStatus.toString()),
                                                                      color: OrderStatus.getOrderStatusTitleColor(orderModel.orderStatus.toString(), context),
                                                                    ),
                                                                  ),
                                                                ),
                                                                DataCell(Row(
                                                                  children: [
                                                                    InkWell(
                                                                      onTap: () {
                                                                        Get.toNamed("${Routes.ORDER_DETAIL_SCREEN}/${orderModel.id}");
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_eye.svg",
                                                                        height: 16,
                                                                        width: 16,
                                                                        color: AppThemeData.lynch400,
                                                                      ),
                                                                    ),
                                                                    spaceW(width: 20),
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
                                                                              controller.refreshRecentOrders();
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
                                                                    )
                                                                  ],
                                                                )),
                                                              ]))
                                                          .toList(),
                                                    ),
                                        ),
                                      ))
                                ],
                              ),
                            )),
                      ),
                      24.height,
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: restaurantsLeaderboardRow(context),
                      ),
                      24.height,
                      controller.top5FoodList.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      if (!themeChange.isDarkTheme())
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.03),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: "Daily Trending Menu".tr,
                                        fontSize: 16,
                                        fontFamily: FontFamily.medium,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                      ),
                                      spaceH(height: 15),
                                      ListView.builder(
                                        itemCount: controller.top5FoodList.length,
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          return Column(
                                            children: [
                                              FutureBuilder<ProductModel?>(
                                                future: FireStoreUtils.getProductByProductId(controller.top5FoodList[index].productId.toString()),
                                                builder: (context, snapshot) {
                                                  if (!snapshot.hasData) {
                                                    return Container();
                                                  }
                                                  ProductModel? product = snapshot.data ?? ProductModel();
                                                  return Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          NetworkImageWidget(
                                                            imageUrl: product.productImage.toString(),
                                                            height: 60,
                                                            width: 60,
                                                            borderRadius: 0,
                                                          ),
                                                          spaceW(width: 12),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Row(
                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                  children: [
                                                                    Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        TextCustom(
                                                                          title: product.productName.toString(),
                                                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                                                          fontSize: 14,
                                                                          fontFamily: FontFamily.medium,
                                                                        ),
                                                                        TextCustom(
                                                                          title: Constant.amountShow(amount: product.price.toString()),
                                                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                                                          fontFamily: FontFamily.regular,
                                                                          fontSize: 14,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      children: [
                                                                        const Icon(
                                                                          Icons.star_rate_rounded,
                                                                          color: AppThemeData.warning200,
                                                                        ),
                                                                        spaceW(width: 4),
                                                                        TextCustom(
                                                                          title: product.reviewCount.toString(),
                                                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                                                          fontSize: 14,
                                                                          fontFamily: FontFamily.regular,
                                                                        )
                                                                      ],
                                                                    )
                                                                  ],
                                                                ),
                                                                TextCustom(
                                                                  title: product.description.toString(),
                                                                  color: AppThemeData.lynch500,
                                                                  maxLine: 1,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      if (controller.top5FoodList.length - 1 != index)
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                                          child: Divider(color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                                        )
                                                    ],
                                                  );
                                                },
                                              ),
                                              // TextCustom(title: 'Resturant avalible'),
                                            ],
                                          );
                                        },
                                      )
                                    ],
                                  )),
                            )
                          : const SizedBox(),

                      24.height,
                    ],
                  ),
                ),
              ),
            ),
            desktop: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Scaffold(
                backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
                appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
                drawer: Drawer(
                  width: 270,
                  backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                  child: const MenuWidget(isDrawer: true),
                ),
                body: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MenuWidget(),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Obx(
                          () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 24),
                              dashboardWelcomeHeader(context),
                              Padding(
                                padding: const EdgeInsets.only(left: 24, top: 24, right: 24),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: commonView(
                                        context: context,
                                        title: "Total Revenue".tr,
                                        value: Constant.amountShow(amount: controller.totalEarnings.toString()),
                                        imageAssets: "assets/icons/ic_currency_dollar.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff032426) : const Color(0xffE7FCFD),
                                        textColor: const Color(0xff0CB9C1),
                                      ),
                                    ),
                                    spaceW(width: 24),
                                    Expanded(
                                      child: commonView(
                                        context: context,
                                        title: "Total Orders".tr,
                                        value: controller.totalOrders.toString(),
                                        imageAssets: "assets/icons/ic_order.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff200F2F) : const Color(0xffF2ECF9),
                                        textColor: const Color(0xff7338B3),
                                      ),
                                    ),
                                    spaceW(width: 24),
                                    Expanded(
                                      child: commonView(
                                        context: context,
                                        title: "Total Customers".tr,
                                        value: controller.totalUser.toString(),
                                        imageAssets: "assets/icons/ic_group.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff021827) : const Color(0xffE6F5FE),
                                        textColor: const Color(0xff0479C7),
                                      ),
                                    ),
                                    spaceW(width: 24),
                                    Expanded(
                                      child: commonView(
                                        context: context,
                                        title: "Total Drivers".tr,
                                        value: controller.totalDriver.toString(),
                                        imageAssets: "assets/icons/ic_user1.svg",
                                        bgColor: themeChange.isDarkTheme() ? const Color(0xff270602) : const Color(0xffFEEAE6),
                                        textColor: const Color(0xffF85A40),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              24.height,
                              Padding(
                                padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                                child: SingleChildScrollView(
                                  child: Row(children: [
                                    Expanded(
                                      flex: 7,
                                      child: userChartStatistic(context, themeChange),
                                    ),
                                    24.width,
                                    Expanded(
                                      flex: 3,
                                      child: orderChartStatistic(context, themeChange),
                                    ),
                                  ]),
                                ),
                              ),
                              24.height,
                              Padding(
                                padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        flex: 7,
                                        child: Visibility(
                                            visible: controller.recentOrderList.isNotEmpty,
                                            child: Container(
                                              padding: const EdgeInsets.all(20),
                                              decoration: BoxDecoration(
                                                color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                  width: 1,
                                                ),
                                                boxShadow: [
                                                  if (!themeChange.isDarkTheme())
                                                    BoxShadow(
                                                      color: Colors.black.withOpacity(0.03),
                                                      blurRadius: 16,
                                                      offset: const Offset(0, 6),
                                                    ),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      TextCustom(
                                                        title: "Recent Orders".tr,
                                                        fontSize: 16,
                                                        fontFamily: FontFamily.medium,
                                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.lynch950,
                                                      ),
                                                    ],
                                                  ),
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
                                                              : controller.recentOrderList.isEmpty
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
                                                                      headingRowColor: WidgetStateColor.resolveWith(
                                                                          (states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                                      columns: [
                                                                        CommonUI.dataColumnWidget(context, columnTitle: "Order Id".tr, width: 80),
                                                                        CommonUI.dataColumnWidget(context,
                                                                            columnTitle: "Customer Name".tr,
                                                                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                                        CommonUI.dataColumnWidget(context,
                                                                            columnTitle: "Items".tr,
                                                                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.12),
                                                                        CommonUI.dataColumnWidget(context, columnTitle: "Qty".tr, width: 60),
                                                                        CommonUI.dataColumnWidget(context,
                                                                            columnTitle: "Price".tr,
                                                                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.06),
                                                                        CommonUI.dataColumnWidget(context,
                                                                            columnTitle: "Status".tr,
                                                                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.07),
                                                                        CommonUI.dataColumnWidget(context, columnTitle: "Actions".tr, width: 40),
                                                                      ],
                                                                      rows: controller.recentOrderList
                                                                          .map((orderModel) => DataRow(cells: [
                                                                                DataCell(TextCustom(
                                                                                  title: "#${orderModel.id.toString().substring(orderModel.id!.length - 10)}",
                                                                                )),
                                                                                DataCell(FutureBuilder(
                                                                                  future: FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString()),
                                                                                  builder: (context, snapshot) {
                                                                                    if (!snapshot.hasData) {
                                                                                      return Container();
                                                                                    }
                                                                                    UserModel user = snapshot.data ?? UserModel();
                                                                                    return Row(
                                                                                      mainAxisSize: MainAxisSize.min,
                                                                                      children: [
                                                                                        NetworkImageWidget(
                                                                                          imageUrl: user.profilePic.toString(),
                                                                                          height: 24,
                                                                                          width: 24,
                                                                                        ),
                                                                                        spaceW(width: 8),
                                                                                        TextCustom(
                                                                                          title: user.firstName!.isEmpty
                                                                                              ? "N/A".tr
                                                                                              : user.firstName.toString() == "Unknown User".tr
                                                                                                  ? "User Deleted".tr
                                                                                                  : user.firstName.toString(),
                                                                                        ),
                                                                                      ],
                                                                                    );
                                                                                  },
                                                                                )),
                                                                                DataCell(SizedBox(
                                                                                  width: ResponsiveWidget.isMobile(context) ? 300 : MediaQuery.of(context).size.width * 0.15,
                                                                                  child: Padding(
                                                                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                                                                    child: ListView.builder(
                                                                                        shrinkWrap: true,
                                                                                        // physics: NeverScrollableScrollPhysics(),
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
                                                                                DataCell(TextCustom(
                                                                                  title: orderModel.items!.length.toString(),
                                                                                )),
                                                                                DataCell(TextCustom(
                                                                                  title: Constant.amountShow(amount: orderModel.totalAmount.toString()),
                                                                                )),
                                                                                DataCell(
                                                                                  Container(
                                                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                                                    decoration: BoxDecoration(
                                                                                        color:
                                                                                            OrderStatus.getOrderStatusBackgroundColor(orderModel.orderStatus.toString(), context),
                                                                                        borderRadius: BorderRadius.circular(12)),
                                                                                    child: TextCustom(
                                                                                      title: OrderStatus.getOrderStatusTitle(orderModel.orderStatus.toString()),
                                                                                      color: OrderStatus.getOrderStatusTitleColor(orderModel.orderStatus.toString(), context),
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                DataCell(Row(
                                                                                  children: [
                                                                                    InkWell(
                                                                                      onTap: () {
                                                                                        Get.toNamed("${Routes.ORDER_DETAIL_SCREEN}/${orderModel.id}");
                                                                                      },
                                                                                      child: SvgPicture.asset(
                                                                                        "assets/icons/ic_eye.svg",
                                                                                        height: 16,
                                                                                        width: 16,
                                                                                        color: AppThemeData.lynch400,
                                                                                      ),
                                                                                    ),
                                                                                    spaceW(width: 20),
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
                                                                                              controller.refreshRecentOrders();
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
                                                                                    )
                                                                                  ],
                                                                                )),
                                                                              ]))
                                                                          .toList(),
                                                                    ),
                                                        ),
                                                      ))
                                                ],
                                              ),
                                            ))),
                                    controller.top5FoodList.isNotEmpty
                                        ? Expanded(
                                            flex: 3,
                                            child: Container(
                                                padding: const EdgeInsets.all(20),
                                                decoration: BoxDecoration(
                                                  color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                                  borderRadius: BorderRadius.circular(14),
                                                  border: Border.all(
                                                    color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                                    width: 1,
                                                  ),
                                                  boxShadow: [
                                                    if (!themeChange.isDarkTheme())
                                                      BoxShadow(
                                                        color: Colors.black.withOpacity(0.03),
                                                        blurRadius: 16,
                                                        offset: const Offset(0, 6),
                                                      ),
                                                  ],
                                                ),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    TextCustom(
                                                      title: "Daily Trending Menu".tr,
                                                      fontSize: 16,
                                                    ),
                                                    spaceH(height: 15),
                                                    ListView.builder(
                                                      itemCount: controller.top5FoodList.length,
                                                      shrinkWrap: true,
                                                      itemBuilder: (context, index) {
                                                        return Column(
                                                          children: [
                                                            FutureBuilder<ProductModel?>(
                                                              future: FireStoreUtils.getProductByProductId(controller.top5FoodList[index].productId.toString()),
                                                              builder: (context, snapshot) {
                                                                if (!snapshot.hasData) {
                                                                  return Container();
                                                                }
                                                                ProductModel? product = snapshot.data ?? ProductModel();
                                                                return Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                                  children: [
                                                                    Row(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        NetworkImageWidget(
                                                                          imageUrl: product.productImage.toString(),
                                                                          height: 60,
                                                                          width: 60,
                                                                          borderRadius: 8,
                                                                        ),
                                                                        spaceW(width: 12),
                                                                        Expanded(
                                                                          child: Column(
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            children: [
                                                                              Row(
                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                children: [
                                                                                  Column(
                                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                                    children: [
                                                                                      TextCustom(
                                                                                        title: product.productName.toString(),
                                                                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                                                                        fontSize: 14,
                                                                                        fontFamily: FontFamily.medium,
                                                                                      ),
                                                                                      TextCustom(
                                                                                        title: Constant.amountShow(amount: product.price.toString()),
                                                                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                                                                        fontFamily: FontFamily.regular,
                                                                                        fontSize: 14,
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                  Row(
                                                                                    children: [
                                                                                      const Icon(
                                                                                        Icons.star_rate_rounded,
                                                                                        color: AppThemeData.warning200,
                                                                                      ),
                                                                                      spaceW(width: 4),
                                                                                      TextCustom(
                                                                                        title: Constant.calculateReview(
                                                                                            reviewCount: product.reviewCount, reviewSum: product.reviewSum),
                                                                                        color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                                                                        fontSize: 14,
                                                                                        fontFamily: FontFamily.regular,
                                                                                      )
                                                                                    ],
                                                                                  )
                                                                                ],
                                                                              ),
                                                                              TextCustom(
                                                                                title: product.description.toString(),
                                                                                color: AppThemeData.lynch500,
                                                                                maxLine: 1,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    if (controller.top5FoodList.length - 1 != index)
                                                                      Padding(
                                                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                                                        child: Divider(color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                                                      )
                                                                  ],
                                                                );
                                                              },
                                                            ),
                                                            // TextCustom(title: 'Resturant avalible'),
                                                          ],
                                                        );
                                                      },
                                                    )
                                                  ],
                                                )).paddingOnly(left: 24))
                                        : const SizedBox()
                                  ],
                                ),
                              ),
                              24.height,
                              Padding(
                                padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                                child: restaurantsLeaderboardRow(context),
                              ),
                              24.height,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            tablet: Scaffold(
              key: controller.scaffoldKeyDrawer,
              backgroundColor: themeChange.isDarkTheme() ? AppThemeData.lynch950 : AppThemeData.lynch50,
              appBar: CommonUI.appBarCustom(themeChange: themeChange, scaffoldKey: controller.scaffoldKeyDrawer, context: context),
              drawer: Drawer(
                // key: scaffoldKey,
                width: 270,
                backgroundColor: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                child: const MenuWidget(isDrawer: true),
              ),
              body: SingleChildScrollView(
                child: Obx(
                  () => Column(
                    children: [
                      const SizedBox(height: 16),
                      dashboardWelcomeHeader(context),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, top: 24),
                        child: Wrap(
                          runSpacing: 24,
                          spacing: 24,
                          children: [
                            commonView(
                              context: context,
                              title: "Total Revenue".tr,
                              value: Constant.amountShow(amount: controller.totalEarnings.toString()),
                              imageAssets: "assets/icons/ic_currency_dollar.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff032426) : const Color(0xffE7FCFD),
                              textColor: const Color(0xff0CB9C1),
                            ),
                            commonView(
                              context: context,
                              title: "Total Orders".tr,
                              value: controller.totalOrders.toString(),
                              imageAssets: "assets/icons/ic_order.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff200F2F) : const Color(0xffF2ECF9),
                              textColor: const Color(0xff7338B3),
                            ),
                            commonView(
                              context: context,
                              title: "Total Customers".tr,
                              value: controller.totalUser.toString(),
                              imageAssets: "assets/icons/ic_group.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff021827) : const Color(0xffE6F5FE),
                              textColor: const Color(0xff0479C7),
                            ),
                            commonView(
                              context: context,
                              title: "Total Drivers".tr,
                              value: controller.totalDriver.toString(),
                              imageAssets: "assets/icons/ic_user1.svg",
                              bgColor: themeChange.isDarkTheme() ? const Color(0xff270602) : const Color(0xffFEEAE6),
                              textColor: const Color(0xffF85A40),
                            ),
                          ],
                        ),
                      ),
                      24.height,
                      controller.isUserData.value
                          ? Padding(
                              padding: paddingEdgeInsets(),
                              child: Constant.loader(),
                            )
                          : Container(
                              padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 10,
                                        child: userChartStatistic(context, themeChange),
                                      ),
                                      24.width,
                                      Expanded(
                                        flex: 7,
                                        child: orderChartStatistic(context, themeChange),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                      24.height,
                      Padding(
                        padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                        child: Visibility(
                            visible: controller.recentOrderList.isNotEmpty,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                  width: 1,
                                ),
                                boxShadow: [
                                  if (!themeChange.isDarkTheme())
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextCustom(
                                        title: "Recent Orders".tr,
                                        fontSize: 16,
                                        fontFamily: FontFamily.medium,
                                        color: themeChange.isDarkTheme() ? AppThemeData.lynch25 : AppThemeData.lynch950,
                                      ),
                                    ],
                                  ),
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
                                              : controller.recentOrderList.isEmpty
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
                                                          WidgetStateColor.resolveWith((states) => themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100),
                                                      columns: [
                                                        CommonUI.dataColumnWidget(context, columnTitle: "Order Id".tr, width: 150),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Customer Name".tr,
                                                            width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Items".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.15),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Qty".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Price".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Status".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                        CommonUI.dataColumnWidget(context,
                                                            columnTitle: "Actions".tr, width: ResponsiveWidget.isMobile(context) ? 150 : MediaQuery.of(context).size.width * 0.08),
                                                      ],
                                                      rows: controller.recentOrderList
                                                          .map((orderModel) => DataRow(cells: [
                                                                DataCell(TextCustom(
                                                                  title: "#${orderModel.id.toString().substring(orderModel.id!.length - 10)}",
                                                                )),
                                                                DataCell(FutureBuilder(
                                                                  future: FireStoreUtils.getCustomerByCustomerID(orderModel.customerId.toString()),
                                                                  builder: (context, snapshot) {
                                                                    if (!snapshot.hasData) {
                                                                      return Container();
                                                                    }
                                                                    UserModel user = snapshot.data ?? UserModel();
                                                                    return Row(
                                                                      mainAxisSize: MainAxisSize.min,
                                                                      children: [
                                                                        NetworkImageWidget(
                                                                          imageUrl: user.profilePic.toString(),
                                                                          height: 24,
                                                                          width: 24,
                                                                        ),
                                                                        spaceW(width: 8),
                                                                        TextCustom(
                                                                          title: user.firstName!.isEmpty
                                                                              ? "N/A".tr
                                                                              : user.firstName.toString() == "Unknown User".tr
                                                                                  ? "User Deleted".tr
                                                                                  : user.firstName.toString(),
                                                                        ),
                                                                      ],
                                                                    );
                                                                  },
                                                                )),
                                                                DataCell(SizedBox(
                                                                  width: ResponsiveWidget.isMobile(context) ? 300 : MediaQuery.of(context).size.width * 0.15,
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                                                    child: ListView.builder(
                                                                        shrinkWrap: true,
                                                                        // physics: NeverScrollableScrollPhysics(),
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
                                                                DataCell(TextCustom(
                                                                  title: orderModel.items!.length.toString(),
                                                                )),
                                                                DataCell(TextCustom(
                                                                  title: Constant.amountShow(amount: orderModel.totalAmount.toString()),
                                                                )),
                                                                DataCell(
                                                                  Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                                    decoration: BoxDecoration(
                                                                        color: OrderStatus.getOrderStatusBackgroundColor(orderModel.orderStatus.toString(), context),
                                                                        borderRadius: BorderRadius.circular(12)),
                                                                    child: TextCustom(
                                                                      title: OrderStatus.getOrderStatusTitle(orderModel.orderStatus.toString()),
                                                                      color: OrderStatus.getOrderStatusTitleColor(orderModel.orderStatus.toString(), context),
                                                                    ),
                                                                  ),
                                                                ),
                                                                DataCell(Row(
                                                                  children: [
                                                                    InkWell(
                                                                      onTap: () {
                                                                        Get.toNamed("${Routes.ORDER_DETAIL_SCREEN}/${orderModel.id}");
                                                                      },
                                                                      child: SvgPicture.asset(
                                                                        "assets/icons/ic_eye.svg",
                                                                        height: 16,
                                                                        width: 16,
                                                                        color: AppThemeData.lynch400,
                                                                      ),
                                                                    ),
                                                                    spaceW(width: 20),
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
                                                                              controller.refreshRecentOrders();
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
                                                                    )
                                                                  ],
                                                                )),
                                                              ]))
                                                          .toList(),
                                                    ),
                                        ),
                                      ))
                                ],
                              ),
                            )),
                      ),
                      24.height,
                      Padding(
                        padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                        child: restaurantsLeaderboardRow(context),
                      ),
                      24.height,
                      controller.top5FoodList.isNotEmpty
                          ? Padding(
                              padding: paddingEdgeInsets(horizontal: 24, vertical: 0),
                              child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      if (!themeChange.isDarkTheme())
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.03),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: "Daily Trending Menu".tr,
                                        fontSize: 16,
                                        fontFamily: FontFamily.medium,
                                      ),
                                      spaceH(height: 15),
                                      ListView.builder(
                                        itemCount: controller.top5FoodList.length,
                                        shrinkWrap: true,
                                        itemBuilder: (context, index) {
                                          return Column(
                                            children: [
                                              FutureBuilder<ProductModel?>(
                                                future: FireStoreUtils.getProductByProductId(controller.top5FoodList[index].productId.toString()),
                                                builder: (context, snapshot) {
                                                  if (!snapshot.hasData) {
                                                    return Container();
                                                  }
                                                  ProductModel? product = snapshot.data ?? ProductModel();
                                                  return Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          NetworkImageWidget(
                                                            imageUrl: product.productImage.toString(),
                                                            height: 60,
                                                            width: 60,
                                                            borderRadius: 0,
                                                          ),
                                                          spaceW(width: 12),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Row(
                                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                  children: [
                                                                    Column(
                                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                                      children: [
                                                                        TextCustom(
                                                                          title: product.productName.toString(),
                                                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                                                          fontSize: 14,
                                                                          fontFamily: FontFamily.medium,
                                                                        ),
                                                                        TextCustom(
                                                                          title: Constant.amountShow(amount: product.price.toString()),
                                                                          color: themeChange.isDarkTheme() ? AppThemeData.lynch50 : AppThemeData.lynch950,
                                                                          fontFamily: FontFamily.regular,
                                                                          fontSize: 14,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      children: [
                                                                        const Icon(
                                                                          Icons.star_rate_rounded,
                                                                          color: AppThemeData.warning200,
                                                                        ),
                                                                        spaceW(width: 4),
                                                                        TextCustom(
                                                                          title: product.reviewCount.toString(),
                                                                          color: themeChange.isDarkTheme() ? AppThemeData.primaryWhite : AppThemeData.primaryBlack,
                                                                          fontSize: 14,
                                                                          fontFamily: FontFamily.regular,
                                                                        )
                                                                      ],
                                                                    )
                                                                  ],
                                                                ),
                                                                TextCustom(
                                                                  title: product.description.toString(),
                                                                  color: AppThemeData.lynch500,
                                                                  maxLine: 1,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      if (controller.top5FoodList.length - 1 != index)
                                                        Padding(
                                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                                          child: Divider(color: themeChange.isDarkTheme() ? AppThemeData.lynch900 : AppThemeData.lynch100),
                                                        )
                                                    ],
                                                  );
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      )
                                    ],
                                  )),
                            )
                          : const SizedBox(),
                      24.height,
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

GetX<DashboardScreenController> userChartStatistic(BuildContext context, themeChange) {
  return GetX<DashboardScreenController>(builder: (controller) {
    return SizedBox(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
            width: 1,
          ),
          boxShadow: [
            if (!themeChange.isDarkTheme())
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextCustom(
                    title: "Total User".tr,
                    fontSize: 20,
                    fontFamily: FontFamily.bold,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                      height: 200,
                      width: ResponsiveWidget.isDesktop(context)
                          ? (ScreenSize.width(100, context) - 270) * 0.65
                          : ResponsiveWidget.isTablet(context)
                              ? (ScreenSize.width(100, context) - 270) * 0.75
                              : ScreenSize.width(74, context),
                      child: controller.isLoadingBookingChart.value
                          ? Constant.loader()
                          : SfCartesianChart(
                              borderWidth: 0,
                              tooltipBehavior: TooltipBehavior(enable: true),
                              plotAreaBorderColor: Colors.transparent,
                              borderColor: Colors.transparent,
                              primaryXAxis: CategoryAxis(
                                axisLine: AxisLine(color: AppThemeData.textBlack.withOpacity(.5)),
                                majorGridLines: const MajorGridLines(color: Colors.transparent),
                                labelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                              primaryYAxis: const NumericAxis(
                                borderWidth: 0,
                                borderColor: Colors.transparent,
                                axisLine: AxisLine(color: AppThemeData.textBlack),
                                majorGridLines: MajorGridLines(color: Colors.transparent, width: 0),
                                minorTickLines: MinorTickLines(color: Colors.transparent, width: 0),
                                minimum: 0,
                                interval: 10,
                                labelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                              series: <CartesianSeries>[
                                ColumnSeries<ChartData, String>(
                                  dataSource: controller.usersChartData!,
                                  xValueMapper: (ChartData data, _) => data.x,
                                  yValueMapper: (ChartData data, _) => data.y,
                                  name: "Active Users".tr,
                                  color: AppThemeData.chartColor,
                                  width: 0.25,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(8),
                                    topRight: Radius.circular(8),
                                  ),
                                ),
                              ],
                            )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  });
}

GetX<DashboardScreenController> orderChartStatistic(BuildContext context, themeChange) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  return GetX<DashboardScreenController>(builder: (controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: themeChange.isDarkTheme() ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
          width: 1,
        ),
        boxShadow: [
          if (!themeChange.isDarkTheme())
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextCustom(
            title: "Total Orders".tr,
            fontSize: 20,
            fontFamily: FontFamily.bold,
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: (controller.isUserData.value)
                ? Constant.loader()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SfCircularChart(
                          annotations: <CircularChartAnnotation>[
                            CircularChartAnnotation(
                              widget: Center(
                                child: TextCustom(
                                  title: "${(controller.totalOrders.value == 0 ? 0 : ((controller.totalCompletedOrders.value / controller.totalOrders.value) * 100).round())}%",
                                  fontFamily: FontFamily.bold,
                                  fontSize: 20,
                                ),
                              ),
                            )
                          ],
                          borderWidth: 0,
                          tooltipBehavior: TooltipBehavior(enable: true),
                          borderColor: Colors.transparent,
                          series: <RadialBarSeries<ChartDataCircle, String>>[
                            RadialBarSeries<ChartDataCircle, String>(
                              cornerStyle: CornerStyle.bothCurve,
                              gap: "3",
                              radius: "70",
                              trackColor: themeChange.isDarkTheme() ? AppThemeData.lynch800 : AppThemeData.lynch100,
                              dataSource: [
                                ChartDataCircle('Completed'.tr, controller.totalCompletedOrders.value, const Color(0xffF87626)),
                                ChartDataCircle('Pending'.tr, controller.totalPendingOrders.value, const Color(0xff0479C7)),
                                ChartDataCircle('Rejected'.tr, controller.totalRejectedOrders.value, const Color(0xffF85A40)),
                              ],
                              xValueMapper: (ChartDataCircle data, _) => data.x,
                              yValueMapper: (ChartDataCircle data, _) => data.y,
                              pointColorMapper: (ChartDataCircle data, _) => data.color,
                              strokeWidth: 30,
                              dataLabelSettings: const DataLabelSettings(isVisible: false),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          buildLegendDot("Completed".tr, const Color(0xffF87626), controller.totalOrders.value, controller.totalCompletedOrders.value),
                          spaceW(width: 12),
                          buildLegendDot("Pending".tr, const Color(0xff0479C7), controller.totalOrders.value, controller.totalPendingOrders.value),
                          spaceW(width: 12),
                          buildLegendDot("Rejected".tr, const Color(0xffF85A40), controller.totalOrders.value, controller.totalRejectedOrders.value),
                        ],
                      ),
                    ],
                  ),
          )
        ],
      ),
    );
  });
}

Widget buildLegendDot(String title, Color color, int totalOrders, int value) {
  int percentage = totalOrders == 0 ? 0 : ((value / totalOrders) * 100).round();

  return Column(
    children: [
      Row(
        children: [
          Container(
            height: 12.0,
            width: 12.0,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          TextCustom(title: title),
        ],
      ),
      TextCustom(
        title: "$percentage%",
        fontFamily: FontFamily.bold,
      ),
    ],
  );
}

Container commonView({
  required BuildContext context,
  required String title,
  required String value,
  required String imageAssets,
  required Color bgColor,
  required Color textColor,
}) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  final bool isDark = themeChange.isDarkTheme();

  final Color surface = isDark ? Color.alphaBlend(textColor.withOpacity(0.18), Colors.black) : bgColor;

  // KPI tile width per breakpoint:
  //   Desktop ≥ 1100 → 4 per row  → screen / 4 (minus padding/gaps)
  //   Tablet  650-1099 → 2 per row → screen / 2 (minus padding/gaps)
  //   Mobile  < 650    → 1 per row → near-full width so the value
  //                                  doesn't truncate to "Total Re..."
  final double tileWidth = ResponsiveWidget.isDesktop(context)
      ? (ScreenSize.width(100, context) - 445) / 4
      : ResponsiveWidget.isTablet(context)
          ? (ScreenSize.width(100, context) - 80) / 2
          : ScreenSize.width(100, context) - 32;

  return Container(
    padding: const EdgeInsets.all(20),
    width: tileWidth,
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        if (!isDark)
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextCustom(
                title: value,
                fontFamily: FontFamily.bold,
                fontSize: 26,
                color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch950,
                maxLine: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              TextCustom(
                title: title,
                fontSize: 13,
                color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch700,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(isDark ? 0.10 : 0.65),
            borderRadius: BorderRadius.circular(14),
          ),
          child: SvgPicture.asset(
            imageAssets,
            color: textColor,
            height: 24,
            width: 24,
          ),
        ),
      ],
    ),
  );
}

/// Reusable section header used across the dashboard (Recent Orders,
/// Trending Menu, Top Restaurants, etc.) so every block has a consistent
/// "icon-tile + title + optional trailing" look instead of plain text.
Widget dashboardSectionHeader({
  required BuildContext context,
  required String title,
  required IconData icon,
  required Color tone,
  String? subtitle,
}) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  final isDark = themeChange.isDarkTheme();
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: tone.withOpacity(isDark ? 0.20 : 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: tone, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            TextCustom(
              title: title,
              fontSize: 16,
              fontFamily: FontFamily.bold,
              color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
            ),
            if (subtitle != null && subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              TextCustom(
                title: subtitle,
                fontSize: 12,
                color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

// ===================================================================
// Restaurants leaderboard
// ===================================================================
// Two cards driven by the same underlying data:
//   • Most Popular Restaurants → sorted by avg rating
//   • Top Restaurants          → sorted by order volume
// Side-by-side on desktop, stacked on tablet/mobile.
// All Firestore lookups are cached in the controller's `_vendorCache`,
// so render is free after first dashboard load.
// ===================================================================

/// Layout switcher: the dashboard injects only this single helper, which
/// chooses between a Row (desktop) or a Column (tablet/mobile) layout.
Widget restaurantsLeaderboardRow(BuildContext context) {
  final bool isDesktop = ResponsiveWidget.isDesktop(context);
  if (isDesktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: mostPopularRestaurantsCard(context)),
        const SizedBox(width: 24),
        Expanded(child: topRestaurantsCard(context)),
      ],
    );
  }
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      mostPopularRestaurantsCard(context),
      const SizedBox(height: 16),
      topRestaurantsCard(context),
    ],
  );
}

/// "Most Popular Restaurants" card — sorted by **average rating**.
Widget mostPopularRestaurantsCard(BuildContext context) {
  final controller = _findOrPutDashboardController();
  return Obx(() {
    return _restaurantsCardShell(
      context: context,
      title: "Most Popular Restaurants".tr,
      subtitle: "Highest customer ratings".tr,
      icon: Icons.star_rounded,
      tone: const Color(0xffF7B500),
      entries: controller.top5RestaurantsByRating,
      mode: _RestaurantTileMode.rating,
      emptyText: "No ratings yet — they'll appear here once you have reviews.".tr,
    );
  });
}

/// "Top Restaurants" card — sorted by **total order volume**.
Widget topRestaurantsCard(BuildContext context) {
  final controller = _findOrPutDashboardController();
  return Obx(() {
    return _restaurantsCardShell(
      context: context,
      title: "Top Restaurants".tr,
      subtitle: "Most orders this period".tr,
      icon: Icons.local_fire_department_rounded,
      tone: const Color(0xffF85A40),
      entries: controller.top5Restaurants,
      mode: _RestaurantTileMode.orders,
      emptyText: "No orders yet — this will fill in as orders come in.".tr,
    );
  });
}

enum _RestaurantTileMode { rating, orders }

Widget _restaurantsCardShell({
  required BuildContext context,
  required String title,
  required String subtitle,
  required IconData icon,
  required Color tone,
  required List<TopRestaurantEntry> entries,
  required _RestaurantTileMode mode,
  required String emptyText,
}) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  final isDark = themeChange.isDarkTheme();

  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
        width: 1,
      ),
      boxShadow: [
        if (!isDark)
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        dashboardSectionHeader(
          context: context,
          title: title,
          subtitle: subtitle,
          icon: icon,
          tone: tone,
        ),
        const SizedBox(height: 18),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: TextCustom(
                title: emptyText,
                fontSize: 13,
                color: AppThemeData.lynch500,
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, __) => Divider(
              color: isDark ? AppThemeData.lynch900 : AppThemeData.lynch100,
              height: 24,
            ),
            itemBuilder: (context, index) => _restaurantLeaderTile(context, entries[index], mode),
          ),
      ],
    ),
  );
}

Widget _restaurantLeaderTile(
  BuildContext context,
  TopRestaurantEntry entry,
  _RestaurantTileMode mode,
) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  final isDark = themeChange.isDarkTheme();
  final v = entry.vendor;

  // Project convention (see DashboardScreenController._ratingFor):
  //   `reviewCount` field stores the FINAL average rating — use directly.
  //   `reviewSum`   field stores the total number of reviews.
  final double rating = double.tryParse(v.reviewCount ?? "0") ?? 0;
  final String reviewVolume = v.reviewSum ?? "0";

  Widget trailingChip;
  if (mode == _RestaurantTileMode.rating) {
    trailingChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xffF7B500).withOpacity(isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextCustom(
            title: rating.toStringAsFixed(1),
            fontSize: 12,
            fontFamily: FontFamily.bold,
            color: const Color(0xff9A6B00),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star_rounded, size: 14, color: Color(0xffF7B500)),
        ],
      ),
    );
  } else {
    trailingChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppThemeData.primary500.withOpacity(isDark ? 0.20 : 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: TextCustom(
        title: "${entry.orderCount} ${'orders'.tr}",
        fontSize: 12,
        fontFamily: FontFamily.bold,
        color: AppThemeData.primary500,
      ),
    );
  }

  return InkWell(
    onTap: () => Get.toNamed("${Routes.RESTAURANT_DETAILS}/${v.id}"),
    borderRadius: BorderRadius.circular(12),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: NetworkImageWidget(
            imageUrl: v.coverImage ?? "",
            height: 44,
            width: 44,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextCustom(
                title: v.vendorName ?? "—",
                fontSize: 14,
                fontFamily: FontFamily.bold,
                color: isDark ? AppThemeData.lynch50 : AppThemeData.lynch900,
                maxLine: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              TextCustom(
                // Compose a "Cuisine · 12 reviews" subtitle (or just review
                // count if the vendor has no cuisine assigned). This makes
                // the rating tiebreak visible — a 5.0 from 30 reviews now
                // visibly outranks a 5.0 from 1 review.
                title: () {
                  final cuisine = (v.cuisineName ?? "").trim();
                  // Use `reviewVolume` (= reviewSum field) — that's the
                  // actual count of reviews. `reviewCount` here is the
                  // pre-calculated average rating and is shown in the
                  // chip on the right instead.
                  final count = reviewVolume;
                  if (mode == _RestaurantTileMode.rating) {
                    if (cuisine.isEmpty) return "$count ${'reviews'.tr}";
                    return "$cuisine · $count ${'reviews'.tr}";
                  }
                  return cuisine.isEmpty ? "" : cuisine;
                }(),
                fontSize: 12,
                color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                maxLine: 1,
                textOverflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailingChip,
      ],
    ),
  );
}

/// Welcome header strip shown at the top of the dashboard.
///
/// Greets the logged-in admin and gives a brief one-liner about what
/// they're looking at. Two-column on desktop (greeting left, today's
/// stat callout right), single-column on mobile.
Widget dashboardWelcomeHeader(BuildContext context) {
  final themeChange = Provider.of<DarkThemeProvider>(context);
  final isDark = themeChange.isDarkTheme();
  // Safe-find: in ResponsiveWidget transitions / hot-reload, the outer
  // GetBuilder's registration can be invalidated for one frame. Falling
  // back to Get.put ensures helpers never throw "controller not found".
  final controller = _findOrPutDashboardController();
  final bool isDesktop = ResponsiveWidget.isDesktop(context);

  String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return "Good morning";
    if (h < 17) return "Good afternoon";
    return "Good evening";
  }

  Widget greetingBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text("👋", style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Flexible(
              child: TextCustom(
                title: "${greeting().tr}, ${controller.employee.value.firstName ?? "Admin".tr}!",
                fontSize: 22,
                fontFamily: FontFamily.bold,
                color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextCustom(
          title: "Here's how your restaurants are doing today. Stay on top of orders, customers and earnings.".tr,
          fontSize: 13,
          color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch500,
          maxLine: 2,
        ),
      ],
    );
  }

  // Decorative emoji avatar on the right (desktop only). The previous
  // numeric pills were just duplicates of the KPI cards directly below,
  // so they've been replaced with a friendly food emoji that balances
  // the greeting visually without repeating any data.
  Widget decorRight() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(isDark ? 0.06 : 0.55),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppThemeData.primary500.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: AppThemeData.primary500.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      alignment: Alignment.center,
      child: const Text("🍔", style: TextStyle(fontSize: 30)),
    );
  }

  return Container(
    margin: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark ? [const Color(0xff241007), const Color(0xff1a1a1f)] : [const Color(0xffFFE4CC), const Color(0xffFFF8F1)],
      ),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppThemeData.primary500.withOpacity(0.20),
        width: 1,
      ),
    ),
    child: isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: greetingBlock()),
              decorRight(),
            ],
          )
        : greetingBlock(),
  );
}

/// Resolves the dashboard's GetX controller, putting one if it isn't
/// registered yet.
///
/// The dashboard's outer `GetBuilder<DashboardScreenController>(init: ...)`
/// normally takes care of registering the instance — but during a
/// `ResponsiveWidget` LayoutBuilder transition (window resize, breakpoint
/// switch, hot reload) the registration can briefly be invalidated. The
/// helper widgets (`dashboardWelcomeHeader`, `topRestaurantsCard`,
/// `mostPopularRestaurantsCard`) call this so they never throw
/// "DashboardScreenController not found" mid-build.
DashboardScreenController _findOrPutDashboardController() {
  if (Get.isRegistered<DashboardScreenController>()) {
    return Get.find<DashboardScreenController>();
  }
  return Get.put(DashboardScreenController());
}

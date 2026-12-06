// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:customer/app/modules/dashboard_screen/controllers/dashboard_screen_controller.dart';
import 'package:customer/app/modules/order_detail_screen/views/order_detail_screen_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/network_image_widget.dart';
import 'package:customer/app/widget/skeleton_loaders.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/app/widget/delivery_otp_widget.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant_widgets/login_dialog.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class DashboardScreenView extends GetView<DashboardScreenController> {
  const DashboardScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<DashboardScreenController>(
      init: DashboardScreenController(),
      builder: (controller) {
        return Scaffold(
            body: controller.isLoading.value
                ? const HomeSkeleton()
                : controller.pageList[controller.selectedIndex.value],
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  controller.bookingOrder.value.id != null &&
                          controller.bookingOrder.value.id!.isNotEmpty &&
                          controller.selectedIndex.value == 0
                      ? InkWell(
                          onTap: () {
                            Get.to(
                              const OrderDetailScreenView(),
                              arguments: {
                                "bookingModel": controller.bookingOrder.value
                              },
                            );
                          },
                          child: Container(
                            width: Responsive.width(100, context),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.orange500
                                  : AppThemeData.orange50,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    NetworkImageWidget(
                                      imageUrl: controller
                                          .vendorModel.value.logoImage
                                          .toString(),
                                      height: 50,
                                      width: 50,
                                      borderRadius: 50,
                                    ),
                                    spaceW(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              TextCustom(
                                                title: controller.vendorModel
                                                        .value.vendorName ??
                                                    '',
                                                fontFamily: FontFamily.bold,
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  Get.to(
                                                    OrderDetailScreenView(),
                                                    arguments: {
                                                      "bookingModel": controller
                                                          .bookingOrder.value
                                                    },
                                                  );
                                                },
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          right: 6),
                                                  child: TextCustom(
                                                    title: "View Order".tr,
                                                    color:
                                                        AppThemeData.primary300,
                                                    isUnderLine: true,
                                                  ),
                                                ),
                                              )
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Obx(
                                            () => controller
                                                    .estimatedDeliveryTiming
                                                    .value
                                                    .isNotEmpty
                                                ? TextCustom(
                                                    title: controller
                                                        .estimatedDeliveryTiming
                                                        .value
                                                        .tr,
                                                    fontSize: 14,
                                                    maxLine: 2,
                                                  )
                                                : const SizedBox(),
                                          ),
                                          const SizedBox(height: 4),
                                          if (controller.bookingOrder.value
                                                      .deliveryType !=
                                                  "take_away" &&
                                              (controller.bookingOrder.value
                                                          .orderStatus ==
                                                      OrderStatus
                                                          .driverAssigned ||
                                                  controller.bookingOrder.value
                                                          .orderStatus ==
                                                      OrderStatus
                                                          .driverAccepted ||
                                                  controller.bookingOrder.value
                                                          .orderStatus ==
                                                      OrderStatus
                                                          .driverPickup ||
                                                  controller.bookingOrder.value
                                                          .orderStatus ==
                                                      OrderStatus.orderOnReady))
                                            DeliveryOtpWidget(
                                                orderId: controller
                                                        .bookingOrder.value.id
                                                        ?.toString() ??
                                                    ''),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox(),
                  BottomNavigationBar(
                      elevation: 0,
                      type: BottomNavigationBarType.fixed,
                      currentIndex: controller.selectedIndex.value,
                      onTap: (int index) {
                        if ((index == 1 || index == 2) &&
                            FireStoreUtils.getCurrentUid() == null) {
                          showDialog(
                            context: context,
                            builder: (context) {
                              return Dialog(
                                child: LoginDialog(),
                              );
                            },
                          );
                        } else {
                          controller.selectedIndex.value = index;
                        }
                      },
                      backgroundColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey1000
                          : AppThemeData.grey50,
                      selectedItemColor: AppThemeData.accessibleBrandAccent(
                          isDarkTheme: themeChange.isDarkTheme()),
                      selectedIconTheme: IconThemeData(
                          color: AppThemeData.accessibleBrandAccent(
                              isDarkTheme: themeChange.isDarkTheme())),
                      selectedLabelStyle:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      showSelectedLabels: true,
                      showUnselectedLabels: true,
                      unselectedIconTheme:
                          IconThemeData(color: AppThemeData.grey500),
                      unselectedItemColor: AppThemeData.grey500,
                      unselectedLabelStyle: TextStyle(
                          fontSize: 12, fontFamily: FontFamily.regular),
                      items: [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.home_rounded, size: 26),
                          label: "Home".tr,
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.receipt_long_rounded, size: 26),
                          label: "Orders".tr,
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.account_balance_wallet_rounded,
                              size: 26),
                          label: "Wallet".tr,
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.person_rounded, size: 26),
                          label: "Profile".tr,
                        )
                      ]),
                ],
              ),
            ));
      },
    );
  }
}

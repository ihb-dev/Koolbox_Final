import 'package:driver/app/modules/home_screen/controllers/home_screen_controller.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/order_status.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/container_custom.dart';
import 'package:driver/constant_widget/pick_drop_point_view.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../../../../themes/screen_size.dart';

class NewOrderWidget extends StatelessWidget {
  const NewOrderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: HomeScreenController(),
      builder: (controller) {
        final order = controller.orderModel.value;

        if (order.id == null || order.id!.isEmpty) {
          return const SizedBox.shrink();
        }

        final vendorLoc = order.vendorAddress?.location;
        final driverLoc = Constant.driverUserModel?.location;
        final hasLocations = vendorLoc?.latitude != null &&
            vendorLoc?.longitude != null &&
            driverLoc?.latitude != null &&
            driverLoc?.longitude != null;

        return ContainerCustom(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextCustom(
                    title: "New Order".tr,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  TextCustom(
                    title: Constant.showId(order.id.toString()),
                    isUnderLine: true,
                    color: AppThemeData.grey600,
                  )
                ],
              ),
              spaceH(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextCustom(
                    title: "Total Earning".tr,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppThemeData.secondary300,
                  ),
                  TextCustom(
                    title: Constant.amountShow(
                        amount: order.paymentType == "Cash on Delivery"
                            ? order.totalAmount.toString()
                            : order.deliveryCharge.toString()),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  )
                ],
              ),
              Visibility(
                visible: order.paymentType == 'Cash on Delivery',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextCustom(
                      title: "Payment Type".tr,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppThemeData.secondary300,
                    ),
                    TextCustom(
                      title: order.paymentType.toString(),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    )
                  ],
                ).paddingOnly(top: 8),
              ),
              spaceH(height: 10),
              if (hasLocations)
                Row(
                  children: [
                    TextCustom(
                      title: "Your Location To Pickup Point: ".tr,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    TextCustom(
                      title:
                          "${Constant.calculateDistance(driverLoc!.latitude!, driverLoc.longitude!, vendorLoc!.latitude!, vendorLoc.longitude!)} ${Constant.distanceType.toLowerCase() == 'miles' ? 'Miles' : 'Km'}",
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppThemeData.info300,
                    )
                  ],
                ),
              spaceH(height: 8),
              if (order.vendorAddress?.address != null &&
                  order.customerAddress?.address != null)
                PickDropPointView(
                    pickUpAddress: order.vendorAddress!.address!,
                    dropOutAddress: order.customerAddress!.address!),
              spaceH(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  controller.driverUserModel.value.vendorId != null &&
                          controller.driverUserModel.value.vendorId!.isNotEmpty
                      ? const SizedBox()
                      : Expanded(
                          child: RoundShapeButton(
                              size: Size(0, ScreenSize.height(6, context)),
                              title: "Reject".tr,
                              textSize: 14,
                              buttonColor: themeChange.isDarkTheme()
                                  ? AppThemeData.danger300
                                  : AppThemeData.danger300,
                              buttonTextColor: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey50,
                              onTap: () {
                                showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: themeChange.isDarkTheme()
                                        ? AppThemeData.darkBackGroundColor
                                        : AppThemeData.primaryWhite,
                                    builder: (context) {
                                      return controller.rejectOrderBottomSheet(
                                          context,
                                          controller,
                                          themeChange,
                                          controller.orderModel.value);
                                    });
                              }).paddingOnly(right: 10),
                        ),
                  Obx(
                    () => Expanded(
                      child: RoundShapeButton(
                          size: Size(0, ScreenSize.height(6, context)),
                          buttonColor: AppThemeData.success300,
                          title:
                              "${"Accept in".tr} ${controller.formatSeconds(controller.remainingSeconds.value)}",
                          textSize: 14,
                          buttonTextColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey1000
                              : AppThemeData.grey1000,
                          onTap: () async {
                            if (controller.orderModel.value.paymentStatus !=
                                    true &&
                                controller.orderModel.value.paymentType ==
                                    'Cash on Delivery') {
                              double orderAmount = double.tryParse(controller
                                      .orderModel.value.totalAmount!) ??
                                  0;
                              double walletAmount = double.tryParse(Constant
                                      .driverUserModel!.walletAmount!) ??
                                  0;
                              if (walletAmount < orderAmount) {
                                return ShowToastDialog.showToast(
                                    "${"Not enough balance in your wallet. Minimum amount required is not met.".tr} ${Constant.amountShow(amount: orderAmount.toStringAsFixed(2))}.");
                              }
                            }

                            if (controller.orderModel.value.paymentStatus ==
                                    true &&
                                controller.orderModel.value.paymentType !=
                                    'Cash on Delivery') {
                              double walletAmount = double.tryParse(Constant
                                      .driverUserModel!.walletAmount!) ??
                                  0;
                              double minimumAmount = double.tryParse(
                                      Constant.minimumAmountToOrderAccept) ??
                                  0;
                              if (walletAmount < minimumAmount &&
                                  minimumAmount > 0) {
                                return ShowToastDialog.showToast(
                                    "${"Not enough balance in your wallet to Accept this Order.".tr} ${Constant.amountShow(amount: minimumAmount.toStringAsFixed(2))}.");
                              }
                            }

                            controller.orderModel.value.orderStatus =
                                OrderStatus.driverAccepted;
                            await FireStoreUtils.updateOrder(
                                controller.orderModel.value);
                            if (controller
                                        .driverUserModel.value.activeOrderIds !=
                                    null &&
                                controller.driverUserModel.value.activeOrderIds!
                                    .isNotEmpty) {
                              await Constant.updateEtaFromDriverLocation(
                                driverId: FireStoreUtils.getCurrentUid(),
                                driverLat: controller.driverUserModel.value
                                        .location!.latitude ??
                                    0.0,
                                driverLng: controller.driverUserModel.value
                                        .location!.longitude ??
                                    0.0,
                              );
                            }

                            SendNotification.sendOneNotification(
                                isPayment:
                                    controller.orderModel.value.paymentStatus ??
                                        false,
                                isSaveNotification: true,
                                token: controller.customerModel.value.fcmToken
                                    .toString(),
                                title: 'Driver Accept the Order 🏍️📦️'.tr,
                                body:
                                    'Order #${controller.orderModel.value.id.toString().substring(0, 4)} Accepted by Driver.',
                                payload: {
                                  "orderId": controller.orderModel.value.id,
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "customerId": controller
                                      .customerModel.value.id
                                      .toString(),
                                  'type': 'order',
                                  'userType': Constant.user
                                },
                                isNewOrder: false);

                            SendNotification.sendOneNotification(
                                isPayment:
                                    controller.orderModel.value.paymentStatus ??
                                        false,
                                isSaveNotification: true,
                                token: controller.ownerModel.value.fcmToken
                                    .toString(),
                                title: 'Driver Accept the Order 🏍️📦️'.tr,
                                body:
                                    'Order #${controller.orderModel.value.id.toString().substring(0, 4)} Accepted by Driver.',
                                payload: {
                                  "orderId": controller.orderModel.value.id,
                                  "senderId": FireStoreUtils.getCurrentUid(),
                                  "ownerId": controller.ownerModel.value.id,
                                  'type': 'order',
                                  'userType': Constant.restaurant
                                },
                                isNewOrder: false);
                          }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

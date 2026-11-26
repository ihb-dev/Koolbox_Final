// ignore_for_file: deprecated_member_use, depend_on_referenced_packages, use_build_context_synchronously

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/cart_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/models/wallet_transaction_model.dart';
import 'package:restaurant/app/modules/driver_order_assign/views/driver_order_assign_view.dart';
import 'package:restaurant/app/modules/help_support/views/help_support_view.dart';
import 'package:restaurant/app/modules/home/controllers/home_controller.dart';
import 'package:restaurant/app/modules/order_detail_screen/views/order_detail_screen_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';
import 'package:restaurant/constant/send_notification.dart';
import 'package:restaurant/constant_widgets/container_custom.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/screen_size.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;

class NewOrderWidget extends StatelessWidget {
  const NewOrderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: HomeController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: controller.isLoading.value
                ? Constant.loader()
                : controller.newOrderList.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            spaceH(height: 40),
                            Image.asset(
                              "assets/animation/no_new_orders.gif",
                              height: 98,
                              width: 98,
                            ),
                            spaceH(height: 12),
                            Padding(
                                padding: paddingEdgeInsets(horizontal: 48, vertical: 0),
                                child: TextCustom(
                                  title: "No New Orders".tr,
                                  fontSize: 20,
                                  fontFamily: FontFamily.bold,
                                )),
                            spaceH(height: 4),
                            Padding(
                              padding: paddingEdgeInsets(horizontal: 48, vertical: 0),
                              child: TextCustom(
                                title: "There are currently no new orders to display.".tr,
                                fontSize: 14,
                                maxLine: 2,
                              ),
                            ),
                            spaceH(height: 50),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: controller.newOrderList.length,
                        physics: AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          OrderModel pendingOrder = controller.newOrderList[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(() => OrderDetailScreenView(), arguments: {'BookingModel': pendingOrder});
                            },
                            child: ContainerCustom(
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextCustom(
                                        title: Constant.timestampToDateWithTime(pendingOrder.createdAt!),
                                        color: themeChange.isDarkTheme() ? AppThemeData.grey400 : AppThemeData.grey600,
                                      ),
                                      TextCustom(
                                        title: Constant.showId(pendingOrder.id.toString()),
                                        color: themeChange.isDarkTheme() ? AppThemeData.grey400 : AppThemeData.grey600,
                                        isUnderLine: true,
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 12),
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: pendingOrder.items!.length,
                                    itemBuilder: (context, index) {
                                      CartModel cartModel = pendingOrder.items![index];
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Row(
                                            children: [
                                              SvgPicture.asset(
                                                "assets/icons/ic_veg.svg",
                                                color: AppThemeData.success300,
                                              ),
                                              spaceW(width: 5),
                                              TextCustom(
                                                title: '${cartModel.quantity}x ',
                                                color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                fontFamily: FontFamily.bold,
                                                fontSize: 16,
                                              ),
                                              spaceW(width: 5),
                                              Expanded(
                                                child: TextCustom(
                                                  title: cartModel.productName!,
                                                  fontSize: 16,
                                                  fontFamily: FontFamily.bold,
                                                  textAlign: TextAlign.start,
                                                  color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                ),
                                              ),
                                              spaceW(width: 12),
                                              // Total amount
                                              TextCustom(
                                                title: Constant.amountShow(amount: cartModel.totalAmount.toString()),
                                                fontSize: 16,
                                                fontFamily: FontFamily.medium,
                                                color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                              ),
                                            ],
                                          ),

                                          // Variation
                                          if (cartModel.variation != null && cartModel.variation!.name?.trim().isNotEmpty == true && (cartModel.variation!.optionList?.isNotEmpty ?? false))
                                            Padding(
                                              padding: const EdgeInsets.only(top: 6),
                                              child: RichText(
                                                text: TextSpan(
                                                  children: [
                                                    TextSpan(
                                                        text: "${cartModel.variation?.name ?? ''}: ",
                                                        style: TextStyle(
                                                            fontSize: 14,
                                                            fontFamily: FontFamily.light,
                                                            color: themeChange.isDarkTheme() ? AppThemeData.grey400 : AppThemeData.grey600)),
                                                    TextSpan(
                                                      text: cartModel.variation?.optionList?.map((e) => e.name ?? '').join(", ") ?? '',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontFamily: FontFamily.regular,
                                                        color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),

                                          // Addons
                                          if (cartModel.addOns != null && cartModel.addOns!.isNotEmpty)
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                TextCustom(
                                                    title: "Addons : ",
                                                    fontSize: 14,
                                                    fontFamily: FontFamily.light,
                                                    textAlign: TextAlign.start,
                                                    maxLine: 1,
                                                    color: themeChange.isDarkTheme() ? AppThemeData.grey400 : AppThemeData.grey600),
                                                Expanded(
                                                  child: TextCustom(
                                                    title: cartModel.addOns!.map((addon) => addon['name']).join(", "),
                                                    fontSize: 14,
                                                    maxLine: 4,
                                                    fontFamily: FontFamily.regular,
                                                    textAlign: TextAlign.start,
                                                    color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          if (index != pendingOrder.items!.length - 1)
                                            Padding(
                                              padding: paddingEdgeInsets(vertical: 12, horizontal: 12),
                                              child: LayoutBuilder(
                                                builder: (context, constraints) {
                                                  return Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: List.generate(
                                                      (constraints.constrainWidth() / 6).floor(),
                                                      (index) => SizedBox(
                                                        width: 3,
                                                        height: 1,
                                                        child: DecoratedBox(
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
                                  spaceH(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: TextCustom(
                                          title: "Estimated food preparation time".tr,
                                          color: AppThemeData.secondary300,
                                          textAlign: TextAlign.start,
                                        ),
                                      ),
                                      Container(
                                        padding: paddingEdgeInsets(horizontal: 6, vertical: 6),
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(
                                              color: themeChange.isDarkTheme() ? AppThemeData.grey700 : AppThemeData.grey300,
                                            )),
                                        child: TextCustom(
                                          title: "${controller.getOrderPrepMinutes(pendingOrder)} ${"mins".tr}",
                                          color: themeChange.isDarkTheme() ? AppThemeData.grey200 : AppThemeData.grey900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Get.to(const HelpSupportView(), arguments: {"orderId": controller.orderModel.value.id});
                                        },
                                        child: TextCustom(
                                          title: "Help".tr,
                                          fontSize: 14,
                                          fontFamily: FontFamily.bold,
                                          color: AppThemeData.secondary300,
                                          textAlign: TextAlign.center,
                                          isUnderLine: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                      padding: paddingEdgeInsets(vertical: 12, horizontal: 12),
                                      child: Divider(color: themeChange.isDarkTheme() ? AppThemeData.grey700 : AppThemeData.grey300)),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: RoundShapeButton(
                                          title: "Reject".tr,
                                          buttonColor: AppThemeData.danger300,
                                          buttonTextColor: AppThemeData.primaryWhite,
                                          onTap: () async {
                                            pendingOrder.orderStatus = OrderStatus.orderRejected;
                                            controller.updateOrder(pendingOrder);
                                            UserModel? userModel = await FireStoreUtils.getCustomerUserProfile(pendingOrder.customerId.toString());
                                            Map<String, dynamic> payLoad = <String, dynamic>{
                                              "orderId": pendingOrder.id,
                                              'customerId': userModel!.id.toString(),
                                              'senderId': FireStoreUtils.getCurrentUid(),
                                              'type': 'order',
                                              'userType': Constant.user
                                            };
                                            await SendNotification.sendOneNotification(
                                                isSaveNotification: true,
                                                token: userModel.fcmToken.toString(),
                                                title: "Order Rejected by Restaurant",
                                                body: 'Your Order #${pendingOrder.id.toString().substring(0, 5)} has been Rejected by Restaurant.',
                                                payload: payLoad,
                                                isNewOrder: false);
                                            if (pendingOrder.paymentStatus == true) {
                                              WalletTransactionModel userTransactionModel = WalletTransactionModel(
                                                  id: Constant.getUuid(),
                                                  amount: pendingOrder.totalAmount.toString(),
                                                  createdDate: Timestamp.now(),
                                                  paymentType: 'Wallet',
                                                  transactionId: pendingOrder.id,
                                                  isCredit: true,
                                                  type: "user",
                                                  userId: pendingOrder.customerId!.toString(),
                                                  note: "Order Cancelled");
                                              final value = await FireStoreUtils.setWalletTransaction(userTransactionModel);
                                              if (value == true) {
                                                await FireStoreUtils.updateUserWallet(
                                                  amount: "+${pendingOrder.totalAmount.toString()}",
                                                  customerId: pendingOrder.customerId!.toString(),
                                                );
                                              }
                                            }
                                            controller.newOrderList.remove(pendingOrder);
                                          },
                                          size: Size(157, ScreenSize.height(6, context)),
                                        ),
                                      ),
                                      spaceW(width: 12),
                                      Expanded(
                                        child: RoundShapeButton(
                                          title: "Accept".tr,
                                          buttonColor: AppThemeData.success300,
                                          buttonTextColor: AppThemeData.grey1000,
                                          onTap: () async {
                                            if (pendingOrder.deliveryType == "take_away") {
                                              pendingOrder.orderStatus = OrderStatus.orderAccepted;
                                              pendingOrder.foodIsReadyToPickup = false;
                                              controller.computeAndSaveEtaLocalFallback(pendingOrder);
                                              controller.updateOrder(pendingOrder);
                                              UserModel? userModel = await FireStoreUtils.getCustomerUserProfile(pendingOrder.customerId.toString());
                                              if (userModel != null) {
                                                Map<String, dynamic> payLoad = {
                                                  "orderId": pendingOrder.id,
                                                  'type': 'order',
                                                  'customerId': userModel.id,
                                                  'senderId': FireStoreUtils.getCurrentUid(),
                                                  'userType': Constant.user
                                                };
                                                await SendNotification.sendOneNotification(
                                                  isSaveNotification: true,
                                                  token: userModel.fcmToken.toString(),
                                                  title: "Order Accepted by Restaurant",
                                                  body: 'Your Order #${pendingOrder.id.toString().substring(0, 5)} has been accepted by the restaurant.',
                                                  payload: payLoad,
                                                  isNewOrder: false,
                                                );
                                              }
                                              controller.newOrderList.remove(pendingOrder);
                                              await controller.decreaseOrderForSubscription();
                                              return;
                                            }

                                            if (Constant.isSelfDelivery == true && Constant.vendorModel!.isSelfDelivery == true) {
                                              Get.to(DriverOrderAssignView(), arguments: {'OrderModel': pendingOrder, 'preparationTime': controller.minutes.value});
                                            } else {
                                              bool isDriverAvailable = await controller.checkNearestDriverAvailable(
                                                Constant.vendorModel!.address!.location?.latitude ?? 0.0,
                                                Constant.vendorModel!.address!.location?.longitude ?? 0.0,
                                                order: pendingOrder,
                                              );

                                              if (!isDriverAvailable) {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) {
                                                    return Dialog(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                      ),
                                                      elevation: 0,
                                                      backgroundColor: Colors.transparent,
                                                      child: Container(
                                                        padding: const EdgeInsets.only(left: 20, top: 20, right: 20, bottom: 20),
                                                        decoration: BoxDecoration(
                                                            shape: BoxShape.rectangle,
                                                            color: themeChange.isDarkTheme() ? Colors.black : Colors.white,
                                                            borderRadius: BorderRadius.circular(20)),
                                                        child: Column(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: <Widget>[
                                                            Icon(
                                                              Icons.delivery_dining,
                                                              size: 50,
                                                              color: AppThemeData.primary300,
                                                            ),
                                                            SizedBox(height: 6),
                                                            TextCustom(
                                                              title: "No Nearest Driver Available".tr,
                                                              fontSize: 20,
                                                              fontFamily: FontFamily.bold,
                                                              maxLine: 2,
                                                              color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                            ),
                                                            const SizedBox(
                                                              height: 5,
                                                            ),
                                                            TextCustom(
                                                              title:
                                                                  "Currently, no delivery drivers are available within your delivery radius. Please try again in a few minutes.".tr,
                                                              fontSize: 14,
                                                              color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                              textAlign: TextAlign.center,
                                                              maxLine: 5,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                                return;
                                              }

                                              pendingOrder.orderStatus = OrderStatus.orderAccepted;
                                              pendingOrder.foodIsReadyToPickup = false;
                                              controller.computeAndSaveEtaLocalFallback(pendingOrder);
                                              controller.updateOrder(pendingOrder);
                                              UserModel? userModel = await FireStoreUtils.getCustomerUserProfile(pendingOrder.customerId.toString());
                                              if (userModel != null) {
                                                Map<String, dynamic> payLoad = {
                                                  "orderId": pendingOrder.id,
                                                  'type': 'order',
                                                  'customerId': userModel.id,
                                                  'senderId': FireStoreUtils.getCurrentUid(),
                                                  'userType': Constant.user
                                                };
                                                await SendNotification.sendOneNotification(
                                                  isSaveNotification: true,
                                                  token: userModel.fcmToken.toString(),
                                                  title: "Order Accepted by Restaurant",
                                                  body: 'Your Order #${pendingOrder.id.toString().substring(0, 5)} has been accepted by the restaurant.',
                                                  payload: payLoad,
                                                  isNewOrder: false,
                                                );
                                              }
                                              controller.newOrderList.remove(pendingOrder);
                                              await controller.decreaseOrderForSubscription();
                                            }
                                          },
                                          size: Size(157, ScreenSize.height(6, context)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
          );
        });
  }
}

// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/cart_model.dart';
import 'package:restaurant/app/models/order_model.dart';
import 'package:restaurant/app/models/user_model.dart';
import 'package:restaurant/app/modules/help_support/views/help_support_view.dart';
import 'package:restaurant/app/modules/home/controllers/home_controller.dart';
import 'package:restaurant/app/modules/order_detail_screen/views/order_detail_screen_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';
import 'package:restaurant/constant_widgets/container_custom.dart';
import 'package:restaurant/constant_widgets/round_shape_button.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/themes/screen_size.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:flutter_svg/flutter_svg.dart';

class InPrepareOrderWidget extends StatelessWidget {
  const InPrepareOrderWidget({super.key});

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
                : controller.preparingOrderList.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            spaceH(height: 24),
                            Image.asset(
                              "assets/animation/no_order_in_preparation_animation.gif",
                              height: 98,
                              width: 98,
                            ),
                            spaceH(height: 12),
                            Padding(
                                padding: paddingEdgeInsets(
                                    horizontal: 48, vertical: 0),
                                child: TextCustom(
                                  title: "No Orders for Pickup".tr,
                                  fontSize: 20,
                                  fontFamily: FontFamily.bold,
                                )),
                            spaceH(height: 4),
                            Padding(
                              padding: paddingEdgeInsets(
                                  horizontal: 48, vertical: 0),
                              child: TextCustom(
                                title:
                                    "There are no orders available for pickup right now."
                                        .tr,
                                fontSize: 14,
                                maxLine: 2,
                              ),
                            ),
                            spaceH(height: 50),
                          ],
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.vertical,
                        physics: AlwaysScrollableScrollPhysics(),
                        itemCount: controller.preparingOrderList.length,
                        itemBuilder: (context, index) {
                          OrderModel bookingModel =
                              controller.preparingOrderList[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(() => OrderDetailScreenView(),
                                  arguments: {'BookingModel': bookingModel});
                            },
                            child: ContainerCustom(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Align(
                                      alignment: Alignment.centerRight,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 6),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            color: OrderStatus
                                                .getOrderStatusBackgroundColor(
                                                    bookingModel.orderStatus
                                                        .toString(),
                                                    context)),
                                        child: TextCustom(
                                          title:
                                              OrderStatus.getOrderStatusTitle(
                                                  bookingModel.orderStatus
                                                      .toString()),
                                          color: OrderStatus
                                              .getOrderStatusTitleColor(
                                                  bookingModel.orderStatus
                                                      .toString(),
                                                  context),
                                        ),
                                      )),
                                  spaceH(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextCustom(
                                        title: Constant.timestampToDateWithTime(
                                            bookingModel.createdAt!),
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey400
                                            : AppThemeData.grey600,
                                      ),
                                      TextCustom(
                                        title: Constant.showId(
                                            bookingModel.id.toString()),
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey400
                                            : AppThemeData.grey600,
                                        isUnderLine: true,
                                      ),
                                    ],
                                  ),
                                  spaceH(height: 12),
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: bookingModel.items!.length,
                                    itemBuilder: (context, index) {
                                      CartModel cartModel =
                                          bookingModel.items![index];
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                                title:
                                                    '${cartModel.quantity}x ',
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey50
                                                    : AppThemeData.grey1000,
                                                fontFamily: FontFamily.bold,
                                                fontSize: 16,
                                              ),
                                              spaceW(width: 5),
                                              Expanded(
                                                child: TextCustom(
                                                  title:
                                                      cartModel.productName ??
                                                          '',
                                                  fontSize: 16,
                                                  fontFamily: FontFamily.bold,
                                                  textAlign: TextAlign.start,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                  maxLine: 3,
                                                ),
                                              ),
                                              spaceW(width: 12),
                                              TextCustom(
                                                title: Constant.amountShow(
                                                    amount: cartModel
                                                        .totalAmount
                                                        .toString()),
                                                fontSize: 16,
                                                fontFamily: FontFamily.medium,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey50
                                                    : AppThemeData.grey1000,
                                              ),
                                            ],
                                          ),
                                          if (cartModel.variation != null &&
                                              cartModel.variation!.name
                                                      ?.trim()
                                                      .isNotEmpty ==
                                                  true &&
                                              (cartModel.variation!.optionList
                                                      ?.isNotEmpty ??
                                                  false))
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 28, top: 3),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                      title:
                                                          "${cartModel.variation!.name} : ",
                                                      fontSize: 14,
                                                      fontFamily:
                                                          FontFamily.light,
                                                      textAlign:
                                                          TextAlign.start,
                                                      maxLine: 1,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey400
                                                          : AppThemeData
                                                              .grey600),
                                                  Expanded(
                                                    child: TextCustom(
                                                      title: cartModel
                                                              .variation!
                                                              .optionList!
                                                              .first
                                                              .name ??
                                                          '',
                                                      fontSize: 14,
                                                      maxLine: 2,
                                                      fontFamily:
                                                          FontFamily.regular,
                                                      textAlign:
                                                          TextAlign.start,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          if (cartModel.addOns != null &&
                                              cartModel.addOns!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 28, top: 3),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                      title: "Addons : ",
                                                      fontSize: 14,
                                                      fontFamily:
                                                          FontFamily.light,
                                                      textAlign:
                                                          TextAlign.start,
                                                      maxLine: 1,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey400
                                                          : AppThemeData
                                                              .grey600),
                                                  Expanded(
                                                    child: TextCustom(
                                                      title: cartModel.addOns!
                                                          .map((addon) =>
                                                              addon['name'])
                                                          .join(", "),
                                                      fontSize: 14,
                                                      maxLine: 4,
                                                      fontFamily:
                                                          FontFamily.regular,
                                                      textAlign:
                                                          TextAlign.start,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          if (index !=
                                              bookingModel.items!.length - 1)
                                            Padding(
                                              padding: paddingEdgeInsets(
                                                  vertical: 12, horizontal: 12),
                                              child: LayoutBuilder(
                                                builder:
                                                    (context, constraints) {
                                                  return Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: List.generate(
                                                      (constraints.constrainWidth() /
                                                              6)
                                                          .floor(),
                                                      (index) => SizedBox(
                                                        width: 3,
                                                        height: 1,
                                                        child: DecoratedBox(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey700
                                                                : AppThemeData
                                                                    .grey300,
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      bookingModel.driverId != null &&
                                              bookingModel.driverId != ''
                                          ? TextCustom(
                                              title:
                                                  "Driver has assigned...".tr,
                                              fontSize: 12,
                                              color: AppThemeData.info300,
                                            )
                                          : const SizedBox(),
                                      GestureDetector(
                                        onTap: () {
                                          Get.to(
                                            const HelpSupportView(),
                                            arguments: {
                                              "orderId": controller
                                                  .orderModel.value.id,
                                            },
                                          );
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
                                  spaceH(height: 4),
                                  FutureBuilder<UserModel?>(
                                    future:
                                        FireStoreUtils.getCustomerUserProfile(
                                            bookingModel.customerId!),
                                    builder: (context,
                                        AsyncSnapshot<UserModel?> snapshot) {
                                      if (!snapshot.hasData) {
                                        return Container();
                                      }
                                      UserModel customerUserModel =
                                          snapshot.data!;
                                      return Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey800
                                                : AppThemeData.grey200),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                                height: 46,
                                                width: 46,
                                                child: NetworkImageWidget(
                                                  borderRadius: 2000,
                                                  imageUrl: customerUserModel
                                                      .profilePic!,
                                                  isProfile: true,
                                                )),
                                            spaceW(width: 12),
                                            TextCustom(
                                              title:
                                                  "${customerUserModel.firstName!} ${customerUserModel.lastName}",
                                              fontSize: 16,
                                              fontFamily: FontFamily.medium,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey100
                                                  : AppThemeData.grey900,
                                            ),
                                            const Spacer(),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  spaceH(height: 12),
                                  buildOrderActionButton(
                                      context: context,
                                      bookingModel: bookingModel,
                                      controller: controller,
                                      themeChange: themeChange)
                                ],
                              ),
                            ),
                          );
                        }),
          );
        });
  }

  Widget buildOrderActionButton({
    required BuildContext context,
    required OrderModel bookingModel,
    required HomeController controller,
    required themeChange,
  }) {
    bool showButton = false;
    String buttonTitle = "";
    String statusText = "";

    if (bookingModel.orderStatus == OrderStatus.driverPickup) {
      showButton = false;
      statusText = "Driver picked up the order";
    } else if (bookingModel.foodIsReadyToPickup == true &&
        bookingModel.orderStatus == OrderStatus.driverAccepted) {
      showButton = false;
      statusText = "Driver accepted the order";
    } else if (bookingModel.foodIsReadyToPickup == false &&
        bookingModel.orderStatus == OrderStatus.orderAccepted &&
        bookingModel.deliveryType == "take_away") {
      showButton = true;
      buttonTitle = "Order Ready".tr;
    } else if (bookingModel.foodIsReadyToPickup == false &&
        (bookingModel.orderStatus == OrderStatus.driverAssigned ||
            bookingModel.orderStatus == OrderStatus.orderAccepted)) {
      showButton = false;
      statusText = "Wait until Driver accept the Order";
    } else if (!(bookingModel.foodIsReadyToPickup ?? false) &&
        (bookingModel.orderStatus == OrderStatus.driverAccepted)) {
      showButton = true;
      buttonTitle = "Order Ready".tr;
    } else if (bookingModel.orderStatus == OrderStatus.driverRejected) {
      showButton = false;
      statusText = "Driver rejected. Waiting for new driver assignment.".tr;
    } else if (bookingModel.orderStatus == OrderStatus.orderOnReady) {
      if (bookingModel.deliveryType == "take_away") {
        showButton = true;
        buttonTitle = "Complete Order".tr;
      } else {
        showButton = false;
        statusText = "Waiting for driver pickup";
      }
    } else if (bookingModel.orderStatus == OrderStatus.orderComplete) {
      showButton = false;
      statusText = "Order Completed".tr;
    }

    return showButton
        ? RoundShapeButton(
            title: buttonTitle.tr,
            buttonColor: AppThemeData.primary300,
            buttonTextColor: AppThemeData.primaryWhite,
            size: Size(326, ScreenSize.height(6, context)),
            onTap: () async {
              if (!(bookingModel.foodIsReadyToPickup ?? false) &&
                  (bookingModel.orderStatus == OrderStatus.orderAccepted ||
                      bookingModel.orderStatus == OrderStatus.driverAssigned ||
                      bookingModel.orderStatus == OrderStatus.driverAccepted ||
                      bookingModel.orderStatus == OrderStatus.driverRejected)) {
                bookingModel.orderStatus = OrderStatus.orderOnReady;
                bookingModel.foodIsReadyToPickup = true;

                if (!await controller.updateOrder(bookingModel)) return;
                controller.update();
              }

              // -------------------------------
              // COMPLETE ORDER (TAKE AWAY)
              // -------------------------------
              else if (bookingModel.orderStatus == OrderStatus.orderOnReady &&
                  bookingModel.deliveryType == "take_away") {
                bookingModel.orderStatus = OrderStatus.orderComplete;
                controller.orderModel.value.paymentStatus = true;

                // The callable validates the transition and sends the
                // customer notification; wallet settlement remains server-side.
                if (!await controller.updateOrder(bookingModel)) return;
                controller.update();
              }
            },
          )
        : Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: bookingModel.orderStatus ==
                              OrderStatus.driverPickup
                          ? themeChange.isDarkTheme()
                              ? AppThemeData.info400
                              : AppThemeData.info100
                          : (bookingModel.foodIsReadyToPickup == true &&
                                  bookingModel.orderStatus ==
                                      OrderStatus.driverAccepted)
                              ? themeChange.isDarkTheme()
                                  ? AppThemeData.pending400
                                  : AppThemeData.pending100
                              : (bookingModel.orderStatus ==
                                          OrderStatus.orderOnReady &&
                                      bookingModel.deliveryType != "take_away")
                                  ? themeChange.isDarkTheme()
                                      ? AppThemeData.accent400
                                      : AppThemeData.accent100
                                  : bookingModel.orderStatus ==
                                          OrderStatus.orderComplete
                                      ? themeChange.isDarkTheme()
                                          ? AppThemeData.success100
                                          : AppThemeData.success100
                                      : AppThemeData.grey500)),
              child: TextCustom(
                title: statusText.tr,
                textAlign: TextAlign.center,
                fontSize: 16,
                fontFamily: FontFamily.bold,
                color: bookingModel.orderStatus == OrderStatus.driverPickup
                    ? AppThemeData.info300
                    : (bookingModel.foodIsReadyToPickup == true &&
                            bookingModel.orderStatus ==
                                OrderStatus.driverAccepted)
                        ? AppThemeData.pending300
                        : (bookingModel.orderStatus ==
                                    OrderStatus.orderOnReady &&
                                bookingModel.deliveryType != "take_away")
                            ? AppThemeData.accent300
                            : bookingModel.orderStatus ==
                                    OrderStatus.orderComplete
                                ? AppThemeData.success300
                                : AppThemeData.grey600,
              ),
            ),
          );
  }
}

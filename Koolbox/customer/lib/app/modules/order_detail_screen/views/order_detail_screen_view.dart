// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:customer/app/models/driver_user_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/models/tax_model.dart';
import 'package:customer/app/modules/driver_rating_screen/views/driver_rating_screen_view.dart';
import 'package:customer/app/modules/help_support/views/help_support_view.dart';
import 'package:customer/app/modules/order_detail_screen/controllers/order_detail_screen_controller.dart';
import 'package:customer/app/modules/order_detail_screen/views/widgets/price_row_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/network_image_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/container_custom.dart';
import 'package:customer/constant_widgets/dashed_line.dart';
import 'package:customer/constant_widgets/pick_drop_point_view.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/dependency/flutter_rating_bar/src/rating_bar.dart';
import 'package:customer/extension/string_extensions.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/cart_model.dart';

class OrderDetailScreenView extends GetView<OrderDetailScreenController> {
  const OrderDetailScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<OrderDetailScreenController>(
        init: OrderDetailScreenController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.2, 0.4],
                    colors: themeChange.isDarkTheme()
                        ? [
                            AppThemeData.darkBackground,
                            AppThemeData.darkSurface
                          ]
                        : [
                            AppThemeData.lightBackground,
                            AppThemeData.lightSurface
                          ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: UiInterface.customAppBar(context, themeChange, "",
                  backgroundColor: Colors.transparent,
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: GestureDetector(
                        onTap: () {
                          Get.to(const HelpSupportView(), arguments: {
                            "orderId": controller.bookingModel.value.id
                          });
                        },
                        child: TextCustom(
                          title: "Help".tr,
                          fontSize: 16,
                          fontFamily: FontFamily.bold,
                          color: AppThemeData.accessibleBrandAccent(
                              isDarkTheme: themeChange.isDarkTheme()),
                          textAlign: TextAlign.center,
                          isUnderLine: true,
                        ),
                      ),
                    ),
                  ]),
              body: SingleChildScrollView(
                child: Obx(
                  () => Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    child: controller.isLoading.value
                        ? Constant.loader()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildTopWidget(
                                  context,
                                  "Order Details".tr,
                                  "View the full details of the customer’s order below."
                                      .tr),
                              spaceH(height: 16),
                              if (controller
                                          .bookingModel.value.customerStatus ==
                                      'on_the_way' &&
                                  controller.bookingModel.value
                                          .driverDeliveryReported ==
                                      true)
                                ContainerCustom(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title: controller.bookingModel.value
                                                    .customerReceiptConfirmed ==
                                                true
                                            ? (controller.bookingModel.value
                                                        .paymentState ==
                                                    'unpaid'
                                                ? "Cash collection is being verified."
                                                    .tr
                                                : "Delivery confirmed. Thank you!"
                                                    .tr)
                                            : "Your order was delivered".tr,
                                        fontSize: 16,
                                        fontFamily: FontFamily.bold,
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey50
                                            : AppThemeData.grey1000,
                                      ),
                                      if (controller.bookingModel.value
                                              .paymentState ==
                                          'unpaid') ...[
                                        spaceH(height: 6),
                                        TextCustom(
                                          title:
                                              "${"Cash due".tr}: ${Constant.amountShow(amount: controller.bookingModel.value.totalAmount ?? '0')}",
                                          fontSize: 14,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey300
                                              : AppThemeData.grey700,
                                        ),
                                      ],
                                      if (controller.bookingModel.value
                                              .customerReceiptConfirmed !=
                                          true) ...[
                                        spaceH(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: RoundShapeButton(
                                            title: "Confirm receipt".tr,
                                            buttonColor: AppThemeData.orange300,
                                            buttonTextColor:
                                                AppThemeData.primaryWhite,
                                            onTap: controller.confirmReceipt,
                                            size: const Size(0, 48),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              if (controller
                                          .bookingModel.value.internalStatus ==
                                      'delivery_disputed' ||
                                  controller
                                          .bookingModel.value.internalStatus ==
                                      'cash_disputed')
                                ContainerCustom(
                                  child: TextCustom(
                                    title:
                                        "There is an issue with delivery or cash collection. Our team is reviewing it."
                                            .tr,
                                    fontSize: 14,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                  ),
                                ),
                              if (controller.bookingModel.value.otp != null &&
                                  controller
                                      .bookingModel.value.otp!.isNotEmpty &&
                                  (controller.bookingModel.value.orderStatus ==
                                          OrderStatus.driverAccepted ||
                                      controller
                                              .bookingModel.value.orderStatus ==
                                          OrderStatus.driverPickup ||
                                      controller
                                              .bookingModel.value.orderStatus ==
                                          OrderStatus.orderOnReady) &&
                                  controller.bookingModel.value.deliveryType !=
                                      "take_away")
                                Row(
                                  children: [
                                    TextCustom(
                                      title: "OTP : ".tr,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey100
                                          : AppThemeData.grey1000,
                                      fontSize: 14,
                                    ),
                                    Spacer(),
                                    ...controller.bookingModel.value.otp!
                                        .split('')
                                        .map((digit) => Container(
                                              height: 24,
                                              width: 20,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 2),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                                border: Border.all(
                                                    color:
                                                        AppThemeData.grey500),
                                                //  color: themeChange.isDarkTheme() ? AppThemeData.primary600 : AppThemeData.primary100,
                                              ),
                                              child: TextCustom(
                                                title: digit,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey100
                                                    : AppThemeData.grey1000,
                                                fontSize: 14,
                                              ),
                                            )),
                                  ],
                                ).paddingOnly(bottom: 12),
                              TextCustom(
                                title: "Item Details".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 8),
                              ContainerCustom(
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: controller
                                      .bookingModel.value.items!.length,
                                  itemBuilder: (context, index) {
                                    CartModel items = controller
                                        .bookingModel.value.items![index];

                                    return FutureBuilder<ProductModel?>(
                                      future:
                                          FireStoreUtils.getProductByProductId(
                                              items.productId.toString()),
                                      builder: (context, snapshot) {
                                        ProductModel? product = snapshot.data;

                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Row(
                                              children: [
                                                SvgPicture.asset(
                                                  "assets/icons/ic_food_type.svg",
                                                  height: 16,
                                                  width: 16,
                                                  color: product != null &&
                                                          product.foodType ==
                                                              "Veg"
                                                      ? (themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .success200
                                                          : AppThemeData
                                                              .success400)
                                                      : (themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData
                                                              .danger200
                                                          : AppThemeData
                                                              .danger400),
                                                ),
                                                spaceW(width: 5),
                                                TextCustom(
                                                  title: '${items.quantity}x ',
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                  fontFamily: FontFamily.bold,
                                                  fontSize: 16,
                                                ),
                                                spaceW(width: 5),
                                                Expanded(
                                                  child: TextCustom(
                                                    title:
                                                        items.productName ?? '',
                                                    fontSize: 16,
                                                    fontFamily: FontFamily.bold,
                                                    textAlign: TextAlign.start,
                                                    maxLine: 1,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey50
                                                        : AppThemeData.grey1000,
                                                  ),
                                                ),
                                                spaceW(width: 12),
                                                TextCustom(
                                                  title: Constant.amountShow(
                                                      amount: items.totalAmount
                                                          .toString()),
                                                  fontSize: 16,
                                                  fontFamily: FontFamily.medium,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                ),
                                              ],
                                            ),

                                            // Variation
                                            if (items.variation != null &&
                                                items.variation!.name
                                                        ?.trim()
                                                        .isNotEmpty ==
                                                    true &&
                                                (items.variation!.optionList
                                                        ?.isNotEmpty ??
                                                    false))
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 6),
                                                child: RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                          text:
                                                              "${items.variation?.name ?? ''}: ",
                                                          style: TextStyle(
                                                              fontSize: 14,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .light,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey400
                                                                  : AppThemeData
                                                                      .grey600)),
                                                      TextSpan(
                                                        text: items.variation
                                                                ?.optionList
                                                                ?.map((e) =>
                                                                    e.name ??
                                                                    '')
                                                                .join(", ") ??
                                                            '',
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontFamily: FontFamily
                                                              .regular,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey50
                                                              : AppThemeData
                                                                  .grey1000,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),

                                            // Addons
                                            if (items.addOns != null &&
                                                items.addOns!.isNotEmpty)
                                              Row(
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
                                                      title: items.addOns!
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

                                            // Per-item tax breakdown (product_wise orders only)
                                            if (controller.bookingModel.value
                                                        .taxMode ==
                                                    'product_wise' &&
                                                items.taxes != null &&
                                                items.taxes!.isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 4),
                                                child: RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                          text: "Taxes : ".tr,
                                                          style: TextStyle(
                                                              fontSize: 14,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .light,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey400
                                                                  : AppThemeData
                                                                      .grey600)),
                                                      TextSpan(
                                                        text: items.taxes!
                                                            .map((t) => t
                                                                        .isFix ==
                                                                    true
                                                                ? "${t.name ?? ''} (${t.value ?? '0'})"
                                                                : "${t.name ?? ''} (${t.value ?? '0'}%)")
                                                            .join(", "),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontFamily: FontFamily
                                                              .regular,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey50
                                                              : AppThemeData
                                                                  .grey1000,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),

                                            if (index !=
                                                controller.bookingModel.value
                                                        .items!.length -
                                                    1)
                                              Padding(
                                                padding: paddingEdgeInsets(
                                                    vertical: 12,
                                                    horizontal: 12),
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
                                    );
                                  },
                                ),
                              ),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Order Details".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 8),
                              ContainerCustom(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        TextCustom(
                                          title: "Order ID".tr,
                                          fontSize: 16,
                                          textAlign: TextAlign.start,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey400
                                              : AppThemeData.grey600,
                                        ),
                                        const Spacer(),
                                        TextCustom(
                                          title: Constant.showId(controller
                                              .bookingModel.value.id
                                              .toString()),
                                          fontSize: 16,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey100
                                              : AppThemeData.grey900,
                                        ),
                                      ],
                                    ),
                                    spaceH(height: 4),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TextCustom(
                                          title: "Date".tr,
                                          fontSize: 16,
                                          textAlign: TextAlign.start,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey400
                                              : AppThemeData.grey600,
                                        ),
                                        spaceW(width: 10),
                                        Expanded(
                                          child: TextCustom(
                                            title:
                                                "${Constant.timestampToDate(controller.bookingModel.value.createdAt!)} at ${Constant.timestampToTime12Hour(controller.bookingModel.value.createdAt!)}",
                                            fontSize: 16,
                                            maxLine: 2,
                                            textAlign: TextAlign.end,
                                            fontFamily: FontFamily.medium,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey100
                                                : AppThemeData.grey900,
                                          ),
                                        ),
                                      ],
                                    ),
                                    spaceH(height: 4),
                                    Row(
                                      children: [
                                        TextCustom(
                                          title: "Payment".tr,
                                          fontSize: 16,
                                          textAlign: TextAlign.start,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey400
                                              : AppThemeData.grey600,
                                        ),
                                        const Spacer(),
                                        TextCustom(
                                          title: controller
                                              .bookingModel.value.paymentType
                                              .toString(),
                                          fontSize: 16,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey100
                                              : AppThemeData.grey900,
                                        ),
                                      ],
                                    ),
                                    spaceH(height: 4),
                                    Row(
                                      children: [
                                        TextCustom(
                                          title: "Delivery Type".tr,
                                          fontSize: 16,
                                          textAlign: TextAlign.start,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey400
                                              : AppThemeData.grey600,
                                        ),
                                        const Spacer(),
                                        TextCustom(
                                          title: controller.bookingModel.value
                                                      .deliveryType ==
                                                  'take_away'
                                              ? "Take Away".tr
                                              : "Home Delivery".tr,
                                          fontSize: 16,
                                          fontFamily: FontFamily.medium,
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey100
                                              : AppThemeData.grey900,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Delivery Address".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 8),
                              PickDropPointView(
                                  pickUpAddress: controller
                                      .bookingModel.value.vendorAddress!.address
                                      .toString(),
                                  dropOutAddress: controller.bookingModel.value
                                      .customerAddress!.address
                                      .toString()),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Restaurant Details".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 6),
                              ContainerCustom(
                                child: FutureBuilder(
                                    future: FireStoreUtils.getRestaurant(
                                        controller.bookingModel.value.vendorId
                                            .toString()),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) {
                                        return Container();
                                      }
                                      VendorModel restaurant =
                                          snapshot.data ?? VendorModel();
                                      return Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                    height: 45,
                                                    width: 45,
                                                    child: NetworkImageWidget(
                                                      imageUrl: restaurant
                                                          .coverImage
                                                          .toString(),
                                                      borderRadius: 50,
                                                    )),
                                                spaceW(width: 8),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      TextCustom(
                                                        title: restaurant
                                                            .vendorName
                                                            .toString(),
                                                        fontSize: 16,
                                                        fontFamily:
                                                            FontFamily.bold,
                                                        textAlign:
                                                            TextAlign.start,
                                                        maxLine: 1,
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey100
                                                            : AppThemeData
                                                                .grey900,
                                                      ),
                                                      TextCustom(
                                                        title: restaurant
                                                            .address!.address
                                                            .toString(),
                                                        fontSize: 14,
                                                        maxLine: 3,
                                                        textOverflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                        textAlign:
                                                            TextAlign.start,
                                                        fontFamily:
                                                            FontFamily.regular,
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey100
                                                            : AppThemeData
                                                                .grey900,
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          spaceW(width: 8),
                                          GestureDetector(
                                            onTap: () async {
                                              ShowToastDialog.showLoader(
                                                  "Please Wait..".tr);
                                              final owner = await FireStoreUtils
                                                  .getOwnerProfile(restaurant
                                                      .ownerId
                                                      .toString());
                                              if (owner != null) {
                                                final fullPhoneNumber =
                                                    '${owner.countryCode}${owner.phoneNumber}';
                                                final url =
                                                    'tel:$fullPhoneNumber';
                                                if (await canLaunch(url)) {
                                                  await launch(url);
                                                  ShowToastDialog.closeLoader();
                                                } else {
                                                  ShowToastDialog.closeLoader();
                                                }
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: AppThemeData
                                                    .accessibleBrandAccent(
                                                        isDarkTheme: themeChange
                                                            .isDarkTheme()),
                                                shape: BoxShape.circle,
                                              ),
                                              child: SvgPicture.asset(
                                                  "assets/icons/ic_phone_call.svg"),
                                            ),
                                          )
                                        ],
                                      );
                                    }),
                              ),
                              if (controller.bookingModel.value.driverId !=
                                      null &&
                                  controller.bookingModel.value.driverId!
                                      .isNotEmpty &&
                                  (controller.bookingModel.value.orderStatus ==
                                          OrderStatus.orderOnReady ||
                                      controller
                                              .bookingModel.value.orderStatus ==
                                          OrderStatus.driverAccepted ||
                                      controller
                                              .bookingModel.value.orderStatus ==
                                          OrderStatus.driverPickup ||
                                      controller
                                              .bookingModel.value.orderStatus ==
                                          OrderStatus.orderComplete))
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    spaceH(height: 24),
                                    TextCustom(
                                      title: "Driver Details".tr,
                                      fontSize: 16,
                                      fontFamily: FontFamily.medium,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey50
                                          : AppThemeData.grey1000,
                                    ),
                                    spaceH(height: 8),
                                    ContainerCustom(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          FutureBuilder<DriverUserModel?>(
                                            future: FireStoreUtils
                                                .getDriverUserProfile(controller
                                                        .bookingModel
                                                        .value
                                                        .driverId ??
                                                    ''),
                                            builder: (context, snapshot) {
                                              if (!snapshot.hasData) {
                                                return Container();
                                              }
                                              DriverUserModel driverUserModel =
                                                  snapshot.data ??
                                                      DriverUserModel();
                                              return Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            SizedBox(
                                                                height: 45,
                                                                width: 45,
                                                                child:
                                                                    NetworkImageWidget(
                                                                  imageUrl: driverUserModel
                                                                      .profileImage
                                                                      .toString(),
                                                                  borderRadius:
                                                                      50,
                                                                  isProfile:
                                                                      true,
                                                                )),
                                                            spaceW(width: 8),
                                                            Expanded(
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  TextCustom(
                                                                    title: driverUserModel
                                                                        .fullNameString()
                                                                        .toString(),
                                                                    fontSize:
                                                                        16,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .bold,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .start,
                                                                    maxLine: 1,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey100
                                                                        : AppThemeData
                                                                            .grey900,
                                                                  ),
                                                                  TextCustom(
                                                                    title:
                                                                        "${driverUserModel.countryCode!.toString()} ${driverUserModel.phoneNumber}",
                                                                    fontSize:
                                                                        14,
                                                                    maxLine: 1,
                                                                    textOverflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .start,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .regular,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey100
                                                                        : AppThemeData
                                                                            .grey900,
                                                                  )
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      spaceW(width: 8),
                                                      GestureDetector(
                                                        onTap: () async {
                                                          final fullPhoneNumber =
                                                              '${driverUserModel.countryCode}${driverUserModel.phoneNumber}';
                                                          final url =
                                                              'tel:$fullPhoneNumber';
                                                          if (await canLaunch(
                                                              url)) {
                                                            await launch(url);
                                                          } else {}
                                                        },
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(6),
                                                          decoration:
                                                              const BoxDecoration(
                                                            color: AppThemeData
                                                                .secondary300,
                                                            shape:
                                                                BoxShape.circle,
                                                          ),
                                                          child: SvgPicture.asset(
                                                              "assets/icons/ic_phone_call.svg"),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 50),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    SvgPicture.asset(
                                                        "assets/icons/ic_star.svg"),
                                                    spaceW(width: 4),
                                                    TextCustom(
                                                      title: Constant
                                                          .calculateReview(
                                                        Constant.safeParse(
                                                            controller
                                                                .driverModel
                                                                .value
                                                                .reviewSum),
                                                        Constant.safeParse(
                                                            controller
                                                                .driverModel
                                                                .value
                                                                .reviewCount),
                                                      ).toStringAsFixed(1),
                                                      fontSize: 14,
                                                      maxLine: 1,
                                                      fontFamily:
                                                          FontFamily.regular,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
                                                    ),
                                                  ],
                                                ),
                                                if (controller.bookingModel
                                                        .value.orderStatus ==
                                                    OrderStatus.orderComplete)
                                                  InkWell(
                                                      onTap: () {
                                                        Get.to(
                                                            const DriverRatingScreenView(),
                                                            arguments: {
                                                              "bookingModel":
                                                                  controller
                                                                      .bookingModel
                                                                      .value
                                                            });
                                                      },
                                                      child: TextCustom(
                                                        title: "Rate the Driver"
                                                            .tr,
                                                        fontFamily:
                                                            FontFamily.medium,
                                                        isUnderLine: true,
                                                        color: AppThemeData
                                                            .orange300,
                                                      )),
                                              ],
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              spaceH(height: 16),
                              if (controller.bookingModel.value
                                          .cookingInstruction !=
                                      null &&
                                  controller.bookingModel.value
                                      .cookingInstruction!.isNotEmpty) ...[
                                TextCustom(
                                  title: "Cooking Instruction".tr,
                                  fontSize: 16,
                                  fontFamily: FontFamily.medium,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey50
                                      : AppThemeData.grey1000,
                                ),
                                spaceH(height: 8),
                                ContainerCustom(
                                  alignment: AlignmentGeometry.centerStart,
                                  child: TextCustom(
                                    title: controller
                                        .bookingModel.value.cookingInstruction
                                        .toString(),
                                    fontSize: 16,
                                    maxLine: 3,
                                    fontFamily: FontFamily.bold,
                                    textAlign: TextAlign.start,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                  ),
                                ),
                                spaceH(height: 16),
                              ],
                              if (controller.bookingModel.value
                                          .deliveryInstruction !=
                                      null &&
                                  controller.bookingModel.value
                                      .deliveryInstruction!.isNotEmpty) ...[
                                TextCustom(
                                  title: "Delivery Instruction".tr,
                                  fontSize: 16,
                                  fontFamily: FontFamily.medium,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.grey50
                                      : AppThemeData.grey1000,
                                ),
                                spaceH(height: 8),
                                ContainerCustom(
                                  alignment: AlignmentGeometry.centerStart,
                                  child: TextCustom(
                                    title: controller
                                        .bookingModel.value.deliveryInstruction
                                        .toString(),
                                    fontSize: 16,
                                    maxLine: 3,
                                    fontFamily: FontFamily.bold,
                                    textAlign: TextAlign.start,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey900,
                                  ),
                                ),
                                spaceH(height: 16),
                              ],
                              TextCustom(
                                title: "Bill Details".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ContainerCustom(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        PriceRowView(
                                            title: "Item Total".tr,
                                            price: Constant.amountShow(
                                                amount: controller
                                                    .bookingModel.value.subTotal
                                                    .toString()),
                                            priceColor:
                                                themeChange.isDarkTheme()
                                                    ? AppThemeData.grey100
                                                    : AppThemeData.grey900,
                                            titleColor: themeChange
                                                    .isDarkTheme()
                                                ? AppThemeData.darkSecondaryText
                                                : AppThemeData
                                                    .lightSecondaryText),
                                        spaceH(height: 12),
                                        PriceRowView(
                                            title: "Discount".tr,
                                            price:
                                                "-${Constant.amountShow(amount: controller.bookingModel.value.discount ?? '0.0')}",
                                            priceColor:
                                                themeChange.isDarkTheme()
                                                    ? AppThemeData.success200
                                                    : AppThemeData.success400,
                                            titleColor: themeChange
                                                    .isDarkTheme()
                                                ? AppThemeData.darkSecondaryText
                                                : AppThemeData
                                                    .lightSecondaryText),
                                        spaceH(height: 12),
                                        PriceRowView(
                                            title: "Delivery Fee".tr,
                                            price: controller.bookingModel.value.deliveryCharge == null ||
                                                    controller.bookingModel.value.deliveryCharge ==
                                                        "0.0" ||
                                                    controller
                                                            .bookingModel
                                                            .value
                                                            .deliveryCharge ==
                                                        "0"
                                                ? "Free".tr
                                                : Constant.amountShow(
                                                    amount: controller
                                                        .bookingModel
                                                        .value
                                                        .deliveryCharge
                                                        .toString()),
                                            priceColor: AppThemeData.accessibleBrandAccent(
                                                isDarkTheme:
                                                    themeChange.isDarkTheme()),
                                            titleColor: themeChange.isDarkTheme()
                                                ? AppThemeData.darkSecondaryText
                                                : AppThemeData.lightSecondaryText),
                                        Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            child: DashedLine(
                                              width: 320,
                                              dashWidth: 6,
                                              dashSpacing: 4,
                                              thickness: 1.5,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey700
                                                  : AppThemeData.grey300,
                                            )),
                                        if (controller.bookingModel.value
                                                .deliveryType !=
                                            "take_away") ...[
                                          PriceRowView(
                                            title: "Delivery Tip".tr,
                                            price: Constant.amountShow(
                                                amount: controller.bookingModel
                                                    .value.deliveryTip
                                                    .toString()),
                                            priceColor:
                                                AppThemeData.secondary300,
                                            titleColor: themeChange
                                                    .isDarkTheme()
                                                ? AppThemeData.darkSecondaryText
                                                : AppThemeData
                                                    .lightSecondaryText,
                                          ),
                                          spaceH(height: 12),
                                        ],
                                        GestureDetector(
                                          onTap: () {
                                            showDialog(
                                              context: context,
                                              builder: (_) => GSTDetailsPopup(
                                                controller: controller,
                                                coupon: controller
                                                                .bookingModel
                                                                .value
                                                                .discount ==
                                                            null ||
                                                        controller.bookingModel
                                                            .value.discount
                                                            .toString()
                                                            .isEmpty
                                                    ? "0"
                                                    : controller.bookingModel
                                                        .value.discount
                                                        .toString(),
                                                themeChange: themeChange,
                                              ),
                                            );
                                          },
                                          child: Obx(() {
                                            double totalTax = controller
                                                    .restaurantTaxAmount.value +
                                                controller
                                                    .deliveryTaxAmount.value +
                                                controller
                                                    .packagingTaxAmount.value +
                                                (double.tryParse(controller
                                                            .bookingModel
                                                            .value
                                                            .packagingFee ??
                                                        "0") ??
                                                    0) +
                                                (double.tryParse(controller
                                                        .bookingModel
                                                        .value
                                                        .platFormFee
                                                        .toString()) ??
                                                    0);

                                            return PriceRowView(
                                              title: "".tr,
                                              price: Constant.amountShow(
                                                amount: totalTax.toString(),
                                              ),
                                              priceColor:
                                                  themeChange.isDarkTheme()
                                                      ? AppThemeData.grey100
                                                      : AppThemeData.grey900,
                                              titleColor:
                                                  themeChange.isDarkTheme()
                                                      ? AppThemeData
                                                          .darkSecondaryText
                                                      : AppThemeData
                                                          .lightSecondaryText,
                                              titleWidget: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  TextCustom(
                                                    title: "Tax & Other".tr,
                                                    fontSize: 14,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData
                                                            .darkSecondaryText
                                                        : AppThemeData
                                                            .lightSecondaryText,
                                                    isUnderLine: true,
                                                  ),
                                                  SizedBox(width: 4),
                                                  Icon(
                                                    Icons.error_outline,
                                                    size: 16,
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData
                                                            .darkSecondaryText
                                                        : AppThemeData
                                                            .lightSecondaryText,
                                                  ),
                                                ],
                                              ),
                                            );
                                          }),
                                        ),
                                        Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            child: DashedLine(
                                              width: 320,
                                              dashWidth: 6,
                                              dashSpacing: 4,
                                              thickness: 1.5,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey700
                                                  : AppThemeData.grey300,
                                            )),
                                        Row(
                                          children: [
                                            TextCustom(
                                                title: "Total".tr,
                                                fontSize: 16,
                                                textAlign: TextAlign.start,
                                                fontFamily: FontFamily.regular,
                                                color: AppThemeData
                                                    .accessibleBrandAccent(
                                                        isDarkTheme: themeChange
                                                            .isDarkTheme())),
                                            const Spacer(),
                                            Obx(
                                              () => TextCustom(
                                                title: Constant.amountShow(
                                                    amount: Constant
                                                            .calculateFinalAmount(
                                                                controller
                                                                    .bookingModel
                                                                    .value)
                                                        .toString()),
                                                fontSize: 16,
                                                fontFamily: FontFamily.bold,
                                                color: AppThemeData
                                                    .accessibleBrandAccent(
                                                        isDarkTheme: themeChange
                                                            .isDarkTheme()),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  spaceH(height: 4),
                                ],
                              ),
                              if (controller.bookingModel.value.orderStatus ==
                                      OrderStatus.orderComplete &&
                                  controller.reviewModel.value.comment !=
                                      null &&
                                  controller
                                      .reviewModel.value.comment!.isNotEmpty)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    spaceH(height: 24),
                                    TextCustom(
                                      title: "Food Rating".tr,
                                      fontSize: 16,
                                      fontFamily: FontFamily.medium,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey50
                                          : AppThemeData.grey1000,
                                    ),
                                    spaceH(height: 8),
                                    ContainerCustom(
                                      alignment: Alignment.topLeft,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          RatingBar.builder(
                                              glow: false,
                                              initialRating: double.parse(
                                                  controller
                                                      .reviewModel.value.rating
                                                      .toString()),
                                              minRating: 0,
                                              direction: Axis.horizontal,
                                              allowHalfRating: false,
                                              itemCount: 5,
                                              tapOnlyMode: false,
                                              itemSize: 18,
                                              ignoreGestures: true,
                                              itemPadding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 2.0),
                                              itemBuilder: (context, _) =>
                                                  const Icon(Icons.star,
                                                      color: AppThemeData
                                                          .pending300),
                                              onRatingUpdate: (rating) {
                                                // controller.rating(rating);
                                              }),
                                          spaceH(height: 4),
                                          TextCustom(
                                            title: controller
                                                .reviewModel.value.comment
                                                .toString(),
                                            fontSize: 14,
                                            maxLine: 3,
                                            textAlign: TextAlign.start,
                                            fontFamily: FontFamily.light,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey50
                                                : AppThemeData.grey1000,
                                          ),
                                        ],
                                      ),
                                    ),
                                    spaceH(height: 24),
                                  ],
                                ),
                              // when order cancelled -- cancelled reason
                              if (controller.bookingModel.value.orderStatus ==
                                      OrderStatus.orderCancel &&
                                  controller
                                          .bookingModel.value.cancelledReason !=
                                      null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    spaceH(height: 24),
                                    TextCustom(
                                      title: "Cancel Order Reason".tr,
                                      fontSize: 16,
                                      fontFamily: FontFamily.medium,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey50
                                          : AppThemeData.grey1000,
                                    ),
                                    spaceH(height: 8),
                                    ContainerCustom(
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: TextCustom(
                                          title: controller.bookingModel.value
                                              .cancelledReason
                                              .toString(),
                                          fontSize: 16,
                                          fontFamily: FontFamily.regular,
                                          color: AppThemeData.danger300,
                                          textAlign: TextAlign.start,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          );
        });
  }
}

class GSTDetailsPopup extends StatelessWidget {
  final OrderDetailScreenController controller;
  final String coupon;
  final dynamic themeChange;

  const GSTDetailsPopup({
    super.key,
    required this.controller,
    required this.coupon,
    required this.themeChange,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: themeChange.isDarkTheme()
          ? AppThemeData.primaryBlack
          : AppThemeData.primaryWhite,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey900
                    : AppThemeData.grey200,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextCustom(
                    title: "Tax & Other Details".tr,
                    fontSize: 18,
                  ),
                  InkWell(
                    onTap: () => Get.back(),
                    child: Icon(
                      Icons.close,
                      size: 22,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.primaryWhite
                          : AppThemeData.primaryBlack,
                    ),
                  )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Constant.isDeliveryCharge == true &&
                      controller.deliveryTaxAmount.value > 0)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount:
                          controller.bookingModel.value.deliveryTaxList!.length,
                      itemBuilder: (context, index) {
                        TaxModel tax = controller
                            .bookingModel.value.deliveryTaxList![index];
                        double amount = Constant.calculateTax(
                          amount: controller.bookingModel.value.deliveryCharge
                              .toString(),
                          taxModel: tax,
                        );
                        return PriceRowView(
                          title:
                              "${tax.name} (${tax.isFix == true ? Constant.amountShow(amount: tax.value) : "${tax.value}%"} )",
                          price: Constant.amountShow(amount: amount.toString()),
                          priceColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey900,
                          titleColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey400
                              : AppThemeData.grey600,
                        );
                      },
                    ),
                  if (controller.deliveryTaxAmount.value > 0)
                    Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: DashedLine(
                          width: 320,
                          dashWidth: 6,
                          dashSpacing: 4,
                          thickness: 1.5,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey700
                              : AppThemeData.grey300,
                        )),
                  // Restaurant tax breakdown:
                  // • order_wise — one row per tax in order.taxList.
                  // • product_wise — a single "Product Tax" row with the sum
                  //   of every per-item tax (items[].taxes). Per-item detail
                  //   is shown alongside each item card elsewhere.
                  if (controller.bookingModel.value.taxMode == 'product_wise')
                    (() {
                      double productTaxTotal = 0.0;
                      for (final item
                          in (controller.bookingModel.value.items ?? [])) {
                        final taxes = item.taxes;
                        if (taxes == null || taxes.isEmpty) continue;
                        final base = item.totalAmount ?? 0.0;
                        for (final t in taxes) {
                          final rate = double.tryParse(t.value ?? '0') ?? 0.0;
                          productTaxTotal +=
                              t.isFix == true ? rate : (base * rate / 100);
                        }
                      }
                      if (productTaxTotal <= 0) return const SizedBox.shrink();
                      return PriceRowView(
                        title: "Product Tax".tr,
                        price: Constant.amountShow(
                            amount: productTaxTotal.toString()),
                        priceColor: themeChange.isDarkTheme()
                            ? AppThemeData.grey100
                            : AppThemeData.grey900,
                        titleColor: themeChange.isDarkTheme()
                            ? AppThemeData.grey400
                            : AppThemeData.grey600,
                      );
                    })()
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount:
                          (controller.bookingModel.value.taxList ?? []).length,
                      itemBuilder: (context, index) {
                        TaxModel tax =
                            controller.bookingModel.value.taxList![index];
                        double discountValue =
                            double.tryParse(coupon.toString()) ?? 0.0;
                        double taxableAmount =
                            controller.bookingModel.value.subTotal.toDouble() -
                                discountValue;
                        double amount = Constant.calculateTax(
                          amount: taxableAmount.toString(),
                          taxModel: tax,
                        );
                        return PriceRowView(
                          title:
                              "${tax.name} (${tax.isFix == true ? Constant.amountShow(amount: tax.value) : "${tax.value}%"} )",
                          price: Constant.amountShow(amount: amount.toString()),
                          priceColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey900,
                          titleColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey400
                              : AppThemeData.grey600,
                        );
                      },
                    ),
                  if (controller.bookingModel.value.platFormFee != null &&
                      controller.bookingModel.value.platFormFee != '0.0' &&
                      controller.bookingModel.value.platFormFee != '0')
                    PriceRowView(
                      title: "Platform Fee".tr,
                      price: Constant.amountShow(
                          amount: controller.bookingModel.value.platFormFee
                              .toString()),
                      priceColor: AppThemeData.accessibleBrandAccent(
                          isDarkTheme: themeChange.isDarkTheme()),
                      titleColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                    ).paddingOnly(top: 10),
                  if (controller.bookingModel.value.packagingFee != null &&
                      controller.bookingModel.value.packagingFee != '0.0' &&
                      controller.bookingModel.value.packagingFee != '0')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PriceRowView(
                          title: "Restaurant Packaging Fee".tr,
                          price: Constant.amountShow(
                            amount: controller.bookingModel.value.packagingFee
                                .toString(),
                          ),
                          priceColor: AppThemeData.accessibleBrandAccent(
                              isDarkTheme: themeChange.isDarkTheme()),
                          titleColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey400
                              : AppThemeData.grey600,
                        ),
                        SizedBox(height: 4),
                        TextCustom(
                          title:
                              "(Packaging may vary depending on the restaurant.)"
                                  .tr,
                          fontSize: 12,
                          maxLine: 2,
                          textAlign: TextAlign.start,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey600
                              : AppThemeData.grey400,
                        ),
                      ],
                    ).paddingOnly(top: 10),
                  if (controller.bookingModel.value.packagingFee != null &&
                      controller.bookingModel.value.packagingFee != '0.0' &&
                      controller.bookingModel.value.packagingFee != '0')
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: controller
                          .bookingModel.value.packagingTaxList!.length,
                      itemBuilder: (context, index) {
                        TaxModel tax = controller
                            .bookingModel.value.packagingTaxList![index];
                        double amount = Constant.calculateTax(
                          amount: controller.bookingModel.value.packagingFee
                              .toString(),
                          taxModel: tax,
                        );
                        return PriceRowView(
                          title:
                              "${tax.name} (${tax.isFix == true ? Constant.amountShow(amount: tax.value) : "${tax.value}%"} )",
                          price: Constant.amountShow(amount: amount.toString()),
                          priceColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey100
                              : AppThemeData.grey900,
                          titleColor: themeChange.isDarkTheme()
                              ? AppThemeData.grey400
                              : AppThemeData.grey600,
                        );
                      },
                    ).paddingOnly(bottom: 10),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

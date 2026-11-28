// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:customer/app/models/order_model.dart';
import 'package:customer/app/models/cart_model.dart';
import 'package:customer/app/models/product_model.dart';
import 'package:customer/app/models/vendor_model.dart';
import 'package:customer/app/modules/add_review_screen/views/add_review_screen_view.dart';
import 'package:customer/app/modules/help_support/views/help_support_view.dart';
import 'package:customer/app/modules/my_cart/views/my_cart_view.dart';
import 'package:customer/app/modules/order_detail_screen/views/order_detail_screen_view.dart';
import 'package:customer/app/modules/order_screen/controllers/order_screen_controller.dart';
import 'package:customer/app/modules/osm_track_order/views/osm_track_order_view.dart';
import 'package:customer/app/modules/track_order/views/track_order_view.dart';
import 'package:customer/app/modules/track_order/views/widget/cancel_reason_bottom_sheet.dart';
import 'package:customer/app/modules/track_order/views/widget/order_cancelled_view.dart';
import 'package:customer/app/widget/global_widgets.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/order_status.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/constant_widgets/container_custom.dart';
import 'package:customer/constant_widgets/no_data_view.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/constant_widgets/top_widget.dart';
import 'package:customer/themes/app_fonts.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:customer/services/wallet_service.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:get/get.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class OrderScreenView extends GetView<OrderScreenController> {
  const OrderScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<OrderScreenController>(
        init: OrderScreenController(),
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
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                forceMaterialTransparency: true,
                title: Row(
                  children: [
                    Image.asset(
                      "assets/images/koolbox_symbol.png",
                      width: 32,
                      height: 32,
                    ),
                    spaceW(),
                    TextCustom(
                      title: Constant.displayName.tr,
                      fontSize: 20,
                      color: AppThemeData.accessibleBrandAccent(isDarkTheme: themeChange.isDarkTheme()),
                      fontFamily: FontFamily.bold,
                    ),
                  ],
                ),
              ),
              body: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildTopWidget(
                        context,
                        "Orders".tr,
                        "Track your order history and stay updated on your current deliveries."
                            .tr),
                    spaceH(height: 24),
                    SizedBox(
                      height: 45,
                      child: ListView(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        children: [
                          RoundShapeButton(
                            title: "Pending".tr,
                            borderRadius: 50,
                            buttonColor: controller.selectedOrderType.value == 0
                                ? AppThemeData.secondary300
                                : themeChange.isDarkTheme()
                                    ? AppThemeData.grey800
                                    : AppThemeData.grey200,
                            buttonTextColor:
                                controller.selectedOrderType.value == 0
                                    ? AppThemeData.primaryWhite
                                    : themeChange.isDarkTheme()
                                        ? AppThemeData.grey400
                                        : AppThemeData.grey600,
                            onTap: () {
                              controller.selectedOrderType.value = 0;
                              controller.visibleItemCount.value = 3;
                            },
                            size: const Size(110, 38),
                            textSize: 14,
                          ),
                          spaceW(width: 8),
                          RoundShapeButton(
                            title: "Completed".tr,
                            borderRadius: 50,
                            buttonColor: controller.selectedOrderType.value == 1
                                ? AppThemeData.secondary300
                                : themeChange.isDarkTheme()
                                    ? AppThemeData.grey800
                                    : AppThemeData.grey200,
                            buttonTextColor:
                                controller.selectedOrderType.value == 1
                                    ? AppThemeData.primaryWhite
                                    : themeChange.isDarkTheme()
                                        ? AppThemeData.grey400
                                        : AppThemeData.grey600,
                            onTap: () {
                              controller.selectedOrderType.value = 1;
                              controller.visibleItemCount.value = 3;
                            },
                            size: const Size(128, 38),
                            textSize: 14,
                          ),
                          spaceW(width: 8),
                          RoundShapeButton(
                            title: "Cancelled".tr,
                            borderRadius: 50,
                            buttonColor: controller.selectedOrderType.value == 2
                                ? AppThemeData.secondary300
                                : themeChange.isDarkTheme()
                                    ? AppThemeData.grey800
                                    : AppThemeData.grey200,
                            buttonTextColor:
                                controller.selectedOrderType.value == 2
                                    ? AppThemeData.primaryWhite
                                    : themeChange.isDarkTheme()
                                        ? AppThemeData.grey400
                                        : AppThemeData.grey600,
                            onTap: () {
                              controller.selectedOrderType.value = 2;
                              controller.visibleItemCount.value = 3;
                            },
                            size: const Size(128, 38),
                            textSize: 14,
                          ),
                        ],
                      ),
                    ),
                    spaceH(height: 20),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: controller.scrollController,
                        child: controller.isLoading.value
                            ? Constant.loader()
                            : (controller.selectedOrderType.value == 0
                                    ? controller.pendingOrderList.isEmpty
                                    : controller.selectedOrderType.value == 1
                                        ? controller.completedOrderList.isEmpty
                                        : controller.cancelledOrderList.isEmpty)
                                ? NoDataView(
                                    themeChange: themeChange,
                                    title: "No Orders..".tr)
                                : Column(
                                    children: [
                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: () {
                                          int total = controller
                                                      .selectedOrderType
                                                      .value ==
                                                  0
                                              ? controller
                                                  .pendingOrderList.length
                                              : controller.selectedOrderType
                                                          .value ==
                                                      1
                                                  ? controller
                                                      .completedOrderList.length
                                                  : controller
                                                      .cancelledOrderList
                                                      .length;
                                          return total >
                                                  controller
                                                      .visibleItemCount.value
                                              ? controller
                                                  .visibleItemCount.value
                                              : total;
                                        }(),
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                          OrderModel bookingModel = controller
                                                      .selectedOrderType
                                                      .value ==
                                                  0
                                              ? controller
                                                  .pendingOrderList[index]
                                              : controller.selectedOrderType
                                                          .value ==
                                                      1
                                                  ? controller
                                                      .completedOrderList[index]
                                                  : controller
                                                          .cancelledOrderList[
                                                      index];
                                          bool showOtp = bookingModel.otp !=
                                                  null &&
                                              bookingModel.otp!.isNotEmpty &&
                                              (bookingModel.orderStatus ==
                                                      OrderStatus
                                                          .driverAccepted ||
                                                  bookingModel.orderStatus ==
                                                      OrderStatus
                                                          .driverPickup ||
                                                  bookingModel.orderStatus ==
                                                      OrderStatus
                                                          .orderOnReady) &&
                                              bookingModel.deliveryType !=
                                                  "take_away";
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 16),
                                            child: InkWell(
                                              onTap: () {
                                                Get.to(
                                                    const OrderDetailScreenView(),
                                                    arguments: {
                                                      "bookingModel":
                                                          bookingModel
                                                    });
                                              },
                                              child: ContainerCustom(
                                                child: Column(
                                                  children: [
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Expanded(
                                                          child: TextCustom(
                                                            title:
                                                                "${Constant.timestampToDate(bookingModel.createdAt!)} at ${Constant.timestampToTime12Hour(bookingModel.createdAt!)}",
                                                            fontSize: 14,
                                                            fontFamily:
                                                                FontFamily
                                                                    .regular,
                                                            textAlign:
                                                                TextAlign.start,
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey400
                                                                : AppThemeData
                                                                    .grey600,
                                                          ),
                                                        ),
                                                        spaceW(width: 10),
                                                        TextCustom(
                                                          title:
                                                              "#${bookingModel.id!.substring(0, 5)}",
                                                          fontSize: 14,
                                                          fontFamily: FontFamily
                                                              .regular,
                                                          isUnderLine: true,
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey400
                                                              : AppThemeData
                                                                  .grey600,
                                                        )
                                                      ],
                                                    ),
                                                    spaceH(height: 12),
                                                    Row(
                                                      children: [
                                                        FutureBuilder(
                                                            future: FireStoreUtils
                                                                .getRestaurant(
                                                                    bookingModel
                                                                        .vendorId
                                                                        .toString()),
                                                            builder: (context,
                                                                snapshot) {
                                                              if (!snapshot
                                                                  .hasData) {
                                                                return Container();
                                                              }
                                                              VendorModel
                                                                  restaurantModel =
                                                                  snapshot.data ??
                                                                      VendorModel();
                                                              return Expanded(
                                                                child:
                                                                    TextCustom(
                                                                  title: restaurantModel
                                                                      .vendorName
                                                                      .toString(),
                                                                  fontSize: 16,
                                                                  fontFamily:
                                                                      FontFamily
                                                                          .bold,
                                                                  maxLine: 1,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .start,
                                                                  color: themeChange.isDarkTheme()
                                                                      ? AppThemeData
                                                                          .grey100
                                                                      : AppThemeData
                                                                          .grey900,
                                                                ),
                                                              );
                                                            }),
                                                        spaceW(width: 8),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal: 8,
                                                                  vertical: 4),
                                                          decoration:
                                                              BoxDecoration(
                                                                  color: OrderStatus
                                                                      .getOrderStatusBackgroundColor(
                                                                    bookingModel
                                                                            .customerStatus ??
                                                                        bookingModel
                                                                            .orderStatus
                                                                            .toString(),
                                                                    context,
                                                                  ),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              4)),
                                                          child: TextCustom(
                                                            title: OrderStatus
                                                                .getOrderStatusTitle(
                                                              bookingModel
                                                                      .customerStatus ??
                                                                  bookingModel
                                                                      .orderStatus
                                                                      .toString(),
                                                            ),
                                                            fontSize: 12,
                                                            fontFamily:
                                                                FontFamily
                                                                    .medium,
                                                            color: OrderStatus
                                                                .getOrderStatusTitleColor(
                                                              bookingModel
                                                                      .customerStatus ??
                                                                  bookingModel
                                                                      .orderStatus
                                                                      .toString(),
                                                              context,
                                                            ),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                    spaceH(height: 2),
                                                    Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        SvgPicture.asset(
                                                          "assets/icons/ic_map_pin.svg",
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey400
                                                              : AppThemeData
                                                                  .grey600,
                                                        ),
                                                        spaceW(width: 4),
                                                        Expanded(
                                                          child: TextCustom(
                                                            title: bookingModel
                                                                .vendorAddress!
                                                                .address
                                                                .toString(),
                                                            fontSize: 14,
                                                            fontFamily:
                                                                FontFamily
                                                                    .regular,
                                                            maxLine: 1,
                                                            textAlign:
                                                                TextAlign.start,
                                                            color: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey400
                                                                : AppThemeData
                                                                    .grey600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (!showOtp)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 10),
                                                        child: Column(
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .end,
                                                              children: [
                                                                GestureDetector(
                                                                  onTap: () {
                                                                    Get.to(
                                                                        const HelpSupportView(),
                                                                        arguments: {
                                                                          "orderId":
                                                                              bookingModel.id
                                                                        });
                                                                  },
                                                                  child:
                                                                      TextCustom(
                                                                    title:
                                                                        "Help"
                                                                            .tr,
                                                                    fontSize:
                                                                        14,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .bold,
                                                                    color: AppThemeData
                                                                        .secondary300,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    isUnderLine:
                                                                        true,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            Divider(
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey700
                                                                  : AppThemeData
                                                                      .grey300,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    if (showOtp)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 10),
                                                        child: Column(
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    TextCustom(
                                                                      title:
                                                                          "OTP : "
                                                                              .tr,
                                                                      color: themeChange.isDarkTheme()
                                                                          ? AppThemeData
                                                                              .grey100
                                                                          : AppThemeData
                                                                              .grey1000,
                                                                      fontSize:
                                                                          14,
                                                                    ),
                                                                    ...bookingModel
                                                                        .otp!
                                                                        .split(
                                                                            '')
                                                                        .map((digit) =>
                                                                            Container(
                                                                              height: 24,
                                                                              width: 20,
                                                                              margin: const EdgeInsets.symmetric(horizontal: 2),
                                                                              alignment: Alignment.center,
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(4),
                                                                                // border: Border.all(color: AppThemeData.grey500),
                                                                                color: themeChange.isDarkTheme() ? AppThemeData.orange600 : AppThemeData.orange100,
                                                                              ),
                                                                              child: TextCustom(
                                                                                title: digit,
                                                                                color: themeChange.isDarkTheme() ? AppThemeData.grey100 : AppThemeData.grey1000,
                                                                                fontSize: 14,
                                                                              ),
                                                                            )),
                                                                  ],
                                                                ),
                                                                GestureDetector(
                                                                  onTap: () {
                                                                    Get.to(
                                                                        const HelpSupportView(),
                                                                        arguments: {
                                                                          "orderId":
                                                                              bookingModel.id
                                                                        });
                                                                  },
                                                                  child:
                                                                      TextCustom(
                                                                    title:
                                                                        "Help"
                                                                            .tr,
                                                                    fontSize:
                                                                        14,
                                                                    fontFamily:
                                                                        FontFamily
                                                                            .bold,
                                                                    color: AppThemeData
                                                                        .secondary300,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    isUnderLine:
                                                                        true,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            Divider(
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey700
                                                                  : AppThemeData
                                                                      .grey300,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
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
                                                                .items![index];

                                                        return FutureBuilder<
                                                            ProductModel?>(
                                                          future: FireStoreUtils
                                                              .getProductByProductId(
                                                                  cartModel
                                                                      .productId
                                                                      .toString()),
                                                          builder: (context,
                                                              snapshot) {
                                                            ProductModel?
                                                                product =
                                                                snapshot.data ??
                                                                    ProductModel();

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
                                                                      "assets/icons/ic_food_type.svg",
                                                                      height:
                                                                          16,
                                                                      width: 16,
                                                                      color: product.foodType ==
                                                                              "Veg"
                                                                          ? (themeChange.isDarkTheme()
                                                                              ? AppThemeData
                                                                                  .success200
                                                                              : AppThemeData
                                                                                  .success400)
                                                                          : (themeChange.isDarkTheme()
                                                                              ? AppThemeData.danger200
                                                                              : AppThemeData.danger400),
                                                                    ),
                                                                    spaceW(
                                                                        width:
                                                                            5),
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
                                                                        width:
                                                                            5),
                                                                    Expanded(
                                                                      child:
                                                                          TextCustom(
                                                                        title: cartModel.productName ??
                                                                            '',
                                                                        fontSize:
                                                                            16,
                                                                        fontFamily:
                                                                            FontFamily.bold,
                                                                        textAlign:
                                                                            TextAlign.start,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.grey50
                                                                            : AppThemeData.grey1000,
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

                                                                // Variation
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
                                                                          fontFamily: FontFamily
                                                                              .light,
                                                                          textAlign: TextAlign
                                                                              .start,
                                                                          maxLine:
                                                                              1,
                                                                          color: themeChange.isDarkTheme()
                                                                              ? AppThemeData.grey400
                                                                              : AppThemeData.grey600),
                                                                      Expanded(
                                                                        child:
                                                                            TextCustom(
                                                                          title:
                                                                              cartModel.variation!.optionList!.first.name ?? '',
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

                                                                // Addons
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
                                                                          title: "Addons : "
                                                                              .tr,
                                                                          fontSize:
                                                                              14,
                                                                          fontFamily: FontFamily
                                                                              .light,
                                                                          textAlign: TextAlign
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
                                                                              .map((addon) => addon['name'])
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

                                                                // Divider between items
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
                                                                            (constraints.constrainWidth() / 6).floor(),
                                                                            (index) =>
                                                                                SizedBox(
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
                                                        );
                                                      },
                                                    ),
                                                    if (bookingModel
                                                            .orderStatus ==
                                                        OrderStatus
                                                            .orderComplete) ...[
                                                      Column(
                                                        children: [
                                                          spaceH(height: 20),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Expanded(
                                                                  child: RoundShapeButton(
                                                                      title: "Add Review".tr,
                                                                      buttonColor: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                                      buttonTextColor: themeChange.isDarkTheme() ? AppThemeData.grey1000 : AppThemeData.grey50,
                                                                      onTap: () {
                                                                        Get.to(
                                                                            const AddReviewScreenView(),
                                                                            arguments: {
                                                                              "bookingModel": bookingModel
                                                                            });
                                                                      },
                                                                      size: const Size(0, 52))),
                                                              spaceW(width: 12),
                                                              const SizedBox(
                                                                  width: 12),
                                                              Expanded(
                                                                child:
                                                                    RoundShapeButton(
                                                                  title:
                                                                      "Re - Order"
                                                                          .tr,
                                                                  buttonColor:
                                                                      AppThemeData
                                                                          .orange300,
                                                                  buttonTextColor:
                                                                      AppThemeData
                                                                          .primaryWhite,
                                                                  onTap:
                                                                      () async {
                                                                    VendorModel?
                                                                        vendor =
                                                                        await FireStoreUtils.getRestaurant(bookingModel
                                                                            .vendorId
                                                                            .toString());
                                                                    if (vendor == null ||
                                                                        vendor.active !=
                                                                            true ||
                                                                        vendor.isOnline !=
                                                                            true) {
                                                                      ShowToastDialog.showToast(
                                                                          "Restaurant is currently offline or unavailable."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    if (Constant
                                                                            .selectedZone ==
                                                                        null) {
                                                                      ShowToastDialog.showToast(
                                                                          "Service is not available in your area."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    bool
                                                                        insideZone =
                                                                        Constant
                                                                            .isPointInPolygon(
                                                                      LatLng(
                                                                        vendor
                                                                            .address!
                                                                            .location!
                                                                            .latitude!,
                                                                        vendor
                                                                            .address!
                                                                            .location!
                                                                            .longitude!,
                                                                      ),
                                                                      Constant
                                                                          .selectedZone!
                                                                          .area!,
                                                                    );

                                                                    if (!insideZone) {
                                                                      ShowToastDialog.showToast(
                                                                          "This restaurant is not available in your current zone."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    /// Restaurant open check
                                                                    if (!Constant
                                                                        .isRestaurantOpen(
                                                                            vendor)) {
                                                                      final nextTime =
                                                                          Constant.getNextOpeningTime(
                                                                              vendor);
                                                                      ShowToastDialog.showToast(
                                                                          "R_currently"
                                                                              .trParams({
                                                                        "nextTime":
                                                                            nextTime
                                                                      }));
                                                                      // "Restaurant is currently closed.\nNext opening: $nextTime".tr);
                                                                      return;
                                                                    }

                                                                    if (bookingModel.items ==
                                                                            null ||
                                                                        bookingModel
                                                                            .items!
                                                                            .isEmpty) {
                                                                      ShowToastDialog.showToast(
                                                                          "No past items available for reorder."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    for (var item
                                                                        in bookingModel
                                                                            .items!) {
                                                                      final String?
                                                                          productId =
                                                                          item.productId;
                                                                      if (productId ==
                                                                          null) {
                                                                        ShowToastDialog.showToast(
                                                                            "Some items are no longer available.".tr);
                                                                        return;
                                                                      }
                                                                      ProductModel?
                                                                          product =
                                                                          await FireStoreUtils.getProductByID(
                                                                              productId);
                                                                      if (product ==
                                                                              null ||
                                                                          product.inStock !=
                                                                              true) {
                                                                        ShowToastDialog.showToast("item_currently"
                                                                            .trParams({
                                                                          "itemName":
                                                                              product?.productName ?? "Item"
                                                                        }));
                                                                        // "${product?.productName ?? "Item"} is currently out of stock.".tr);
                                                                        return;
                                                                      }
                                                                    }
                                                                    // await controller.cartDatabaseHelper.clearCart();

                                                                    for (var item
                                                                        in bookingModel
                                                                            .items!) {
                                                                      CartModel
                                                                          cartModel =
                                                                          CartModel.fromJson(
                                                                              item.toJson());
                                                                      await controller
                                                                          .cartDatabaseHelper
                                                                          .insertCartItem(
                                                                              cartModel);
                                                                    }
                                                                    ShowToastDialog.showToast(
                                                                        "Reorder placed successfully."
                                                                            .tr);
                                                                    Get.to(
                                                                        const MyCartView());
                                                                  },
                                                                  size:
                                                                      const Size(
                                                                          0,
                                                                          52),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ] else if (bookingModel
                                                            .orderStatus ==
                                                        OrderStatus
                                                            .orderPending) ...[
                                                      Column(
                                                        children: [
                                                          spaceH(height: 20),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Expanded(
                                                                  child: RoundShapeButton(
                                                                      title: "Cancel Order".tr,
                                                                      buttonColor: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                                      buttonTextColor: themeChange.isDarkTheme() ? AppThemeData.grey1000 : AppThemeData.grey50,
                                                                      onTap: () {
                                                                        showModalBottomSheet(
                                                                            context:
                                                                                context,
                                                                            isScrollControlled:
                                                                                true,
                                                                            backgroundColor: themeChange.isDarkTheme()
                                                                                ? AppThemeData.grey1000
                                                                                : AppThemeData.grey100,
                                                                            builder: (context) {
                                                                              return CancelReasonBottomSheet(
                                                                                onConfirm: () async {
                                                                                  ShowToastDialog.showLoader("Please Wait..".tr);
                                                                                  final reason = controller.cancelReason[controller.selectedIndex.value] != "Other" ? controller.cancelReason[controller.selectedIndex.value].toString() : "${controller.cancelReason[controller.selectedIndex.value].toString()} : ${controller.otherReasonController.value.text}";

                                                                                  try {
                                                                                    await WalletService().transitionOrder(
                                                                                      orderId: bookingModel.id!,
                                                                                      action: 'customer_cancel',
                                                                                      idempotencyKey: 'customer_cancel_${bookingModel.id}',
                                                                                      reason: reason,
                                                                                    );
                                                                                  } catch (error) {
                                                                                    ShowToastDialog.closeLoader();
                                                                                    ShowToastDialog.showToast("Failed to cancel order".tr);
                                                                                    return;
                                                                                  }
                                                                                  bookingModel
                                                                                    ..orderStatus = OrderStatus.orderCancel
                                                                                    ..customerStatus = 'cancelled'
                                                                                    ..cancelledBy = FireStoreUtils.getCurrentUid()
                                                                                    ..cancelledReason = reason;
                                                                                  if (bookingModel.paymentStatus == true) {
                                                                                    ShowToastDialog.showToast(
                                                                                      "Paid order refunds require authorized operator processing.".tr,
                                                                                    );
                                                                                  }
                                                                                  ShowToastDialog.closeLoader();
                                                                                  ShowToastDialog.showToast("Order cancelled successfully.".tr);
                                                                                  Get.offAll(const OrderCancelledView());
                                                                                },
                                                                              );
                                                                            });
                                                                      },
                                                                      size: const Size(0, 52))),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ] else if (bookingModel
                                                                .orderStatus ==
                                                            OrderStatus
                                                                .orderCancel ||
                                                        bookingModel
                                                                .orderStatus ==
                                                            OrderStatus
                                                                .orderRejected) ...[
                                                      Column(
                                                        children: [
                                                          spaceH(height: 20),
                                                          Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    RoundShapeButton(
                                                                  title:
                                                                      "Re - Order"
                                                                          .tr,
                                                                  buttonColor:
                                                                      AppThemeData
                                                                          .orange300,
                                                                  buttonTextColor:
                                                                      AppThemeData
                                                                          .primaryWhite,
                                                                  onTap:
                                                                      () async {
                                                                    VendorModel?
                                                                        vendor =
                                                                        await FireStoreUtils.getRestaurant(bookingModel
                                                                            .vendorId
                                                                            .toString());
                                                                    if (vendor == null ||
                                                                        vendor.active !=
                                                                            true ||
                                                                        vendor.isOnline !=
                                                                            true) {
                                                                      ShowToastDialog.showToast(
                                                                          "Restaurant is currently offline or unavailable."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    if (Constant
                                                                            .selectedZone ==
                                                                        null) {
                                                                      ShowToastDialog.showToast(
                                                                          "Service is not available in your area."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    bool
                                                                        insideZone =
                                                                        Constant
                                                                            .isPointInPolygon(
                                                                      LatLng(
                                                                        vendor
                                                                            .address!
                                                                            .location!
                                                                            .latitude!,
                                                                        vendor
                                                                            .address!
                                                                            .location!
                                                                            .longitude!,
                                                                      ),
                                                                      Constant
                                                                          .selectedZone!
                                                                          .area!,
                                                                    );

                                                                    if (!insideZone) {
                                                                      ShowToastDialog.showToast(
                                                                          "This restaurant is not available in your current zone."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    if (!Constant
                                                                        .isRestaurantOpen(
                                                                            vendor)) {
                                                                      final nextTime =
                                                                          Constant.getNextOpeningTime(
                                                                              vendor);
                                                                      ShowToastDialog.showToast(
                                                                          "R_currently"
                                                                              .trParams({
                                                                        "nextTime":
                                                                            nextTime
                                                                      }));
                                                                      // "Restaurant is currently closed.\nNext opening: $nextTime".tr);
                                                                      return;
                                                                    }

                                                                    if (bookingModel.items ==
                                                                            null ||
                                                                        bookingModel
                                                                            .items!
                                                                            .isEmpty) {
                                                                      ShowToastDialog.showToast(
                                                                          "No past items available for reorder."
                                                                              .tr);
                                                                      return;
                                                                    }

                                                                    for (var item
                                                                        in bookingModel
                                                                            .items!) {
                                                                      final String?
                                                                          productId =
                                                                          item.productId;
                                                                      if (productId ==
                                                                          null) {
                                                                        ShowToastDialog.showToast(
                                                                            "Some items are no longer available.".tr);
                                                                        return;
                                                                      }
                                                                      ProductModel?
                                                                          product =
                                                                          await FireStoreUtils.getProductByID(
                                                                              productId);
                                                                      if (product ==
                                                                              null ||
                                                                          product.inStock !=
                                                                              true) {
                                                                        ShowToastDialog.showToast("item_currently"
                                                                            .trParams({
                                                                          "itemName":
                                                                              product?.productName ?? "Item"
                                                                        }));
                                                                        // "${product?.productName ?? "Item"} is currently out of stock.".tr);
                                                                        return;
                                                                      }
                                                                    }
                                                                    // await controller.cartDatabaseHelper.clearCart();

                                                                    for (var item
                                                                        in bookingModel
                                                                            .items!) {
                                                                      CartModel
                                                                          cartModel =
                                                                          CartModel.fromJson(
                                                                              item.toJson());
                                                                      await controller
                                                                          .cartDatabaseHelper
                                                                          .insertCartItem(
                                                                              cartModel);
                                                                    }
                                                                    ShowToastDialog.showToast(
                                                                        "Reorder placed successfully."
                                                                            .tr);
                                                                    Get.to(
                                                                        const MyCartView());
                                                                  },
                                                                  size:
                                                                      const Size(
                                                                          0,
                                                                          52),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ] else if ((bookingModel
                                                                    .orderStatus ==
                                                                OrderStatus
                                                                    .driverAccepted ||
                                                            bookingModel
                                                                    .orderStatus ==
                                                                OrderStatus
                                                                    .orderOnReady ||
                                                            bookingModel
                                                                    .orderStatus ==
                                                                OrderStatus
                                                                    .driverPickup) &&
                                                        bookingModel
                                                                .deliveryType !=
                                                            "take_away") ...[
                                                      Column(
                                                        children: [
                                                          spaceH(height: 20),
                                                          RoundShapeButton(
                                                              title:
                                                                  "Track Order"
                                                                      .tr,
                                                              buttonColor:
                                                                  AppThemeData
                                                                      .orange300,
                                                              buttonTextColor:
                                                                  AppThemeData
                                                                      .primaryWhite,
                                                              onTap: () {
                                                                if (Constant
                                                                        .selectedMap ==
                                                                    "Google Map") {
                                                                  Get.to(
                                                                      const TrackOrderView(),
                                                                      arguments: {
                                                                        "bookingModel":
                                                                            bookingModel
                                                                      });
                                                                } else {
                                                                  Get.to(
                                                                      const OsmTrackOrderView(),
                                                                      arguments: {
                                                                        "bookingModel":
                                                                            bookingModel
                                                                      });
                                                                }
                                                              },
                                                              size: const Size(
                                                                  328, 52)),
                                                        ],
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      if (controller.visibleItemCount.value <
                                          (controller.selectedOrderType.value ==
                                                  0
                                              ? controller
                                                  .pendingOrderList.length
                                              : controller.selectedOrderType
                                                          .value ==
                                                      1
                                                  ? controller
                                                      .completedOrderList.length
                                                  : controller
                                                      .cancelledOrderList
                                                      .length))
                                        Padding(
                                          padding: EdgeInsets.all(10),
                                          child:
                                              Center(child: Constant.loader()),
                                        ),
                                    ],
                                  ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}

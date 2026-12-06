// ignore_for_file: depend_on_referenced_packages, deprecated_member_use

import 'package:driver/app/models/cart_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:driver/app/models/tax_model.dart';
import 'package:driver/app/models/vendor_model.dart';
import 'package:driver/app/modules/help_support/views/help_support_view.dart';
import 'package:driver/app/modules/home_screen/views/widget/price_row_view.dart';
import 'package:driver/app/modules/order_details_screen/controllers/orders_details_controller.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/network_image_widget.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/container_custom.dart';
import 'package:driver/constant_widget/dashed_line.dart';
import 'package:driver/constant_widget/pick_drop_point_view.dart';
import 'package:driver/dependancy/flutter_rating_bar/src/rating_bar.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/common_ui.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../extension/string_extensions.dart';

class OrdersDetailsScreen extends StatelessWidget {
  const OrdersDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder(
        init: OrderDetailsScreenController(),
        builder: (controller) {
          return Container(
            width: Responsive.width(100, context),
            height: Responsive.height(100, context),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    stops: const [0.1, 0.3],
                    colors: themeChange.isDarkTheme()
                        ? [const Color(0xff01190B), const Color(0xff1C1C22)]
                        : [const Color(0xffE6FEF1), const Color(0xffFFFFFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: UiInterface.customAppBar(context, themeChange, () {
                Get.back();
              }, actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: GestureDetector(
                    onTap: () {
                      Get.to(const HelpSupportView(), arguments: {
                        "orderId": controller.orderModel.value.id
                      });
                    },
                    child: TextCustom(
                      title: "Help".tr,
                      fontSize: 16,
                      fontFamily: FontFamily.bold,
                      color: AppThemeData.secondary300,
                      textAlign: TextAlign.center,
                      isUnderLine: true,
                    ),
                  ),
                ),
              ]),
              body: Obx(
                () => Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: controller.isLoading.value
                        ? Constant.loader()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextCustom(
                                title: "Order Details".tr,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                fontFamily: FontFamily.bold,
                              ),
                              spaceH(height: 4),
                              TextCustom(
                                title:
                                    "View the full details of the customer’s order below."
                                        .tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                maxLine: 2,
                                textAlign: TextAlign.start,
                              ),
                              spaceH(height: 32),
                              TextCustom(
                                title: "Order Details".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              spaceH(height: 8),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  // color: AppThemeData.backGroundColor,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryBlack
                                      : AppThemeData.backGroundColor,
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Order ID".tr,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                          color: AppThemeData.grey600,
                                        ),
                                        TextCustom(
                                          title: Constant.showId(
                                              controller.orderModel.value.id!),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                        ),
                                      ],
                                    ),
                                    spaceH(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Date".tr,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                          color: AppThemeData.grey600,
                                        ),
                                        TextCustom(
                                          title: Constant.timestampToDateTime(
                                              controller
                                                  .orderModel.value.createdAt!),
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                        ),
                                      ],
                                    ),
                                    spaceH(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextCustom(
                                          title: "Payment".tr,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                          color: AppThemeData.grey600,
                                        ),
                                        TextCustom(
                                          title: controller
                                              .orderModel.value.paymentType!,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Delivery Location".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                fontFamily: FontFamily.medium,
                              ),
                              spaceH(height: 8),
                              PickDropPointView(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 16),
                                  pickUpAddress: controller
                                      .orderModel.value.vendorAddress!.address!,
                                  dropOutAddress: controller.orderModel.value
                                      .customerAddress!.address!),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Restaurant Details".tr,
                                fontSize: 16,
                                fontFamily: FontFamily.medium,
                                color: themeChange.isDarkTheme()
                                    ? AppThemeData.grey50
                                    : AppThemeData.grey1000,
                              ),
                              spaceH(height: 8),
                              ContainerCustomSub(
                                child: FutureBuilder(
                                    future: FireStoreUtils.getRestaurant(
                                        controller.orderModel.value.vendorId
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
                                                        maxLine: 2,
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
                                                  'Please Wait..'.tr);
                                              await FireStoreUtils
                                                      .getOwnerProfile(
                                                          restaurant.ownerId
                                                              .toString())
                                                  .then((value) async {
                                                if (value != null) {
                                                  OwnerModel ownerModel = value;
                                                  final fullPhoneNumber =
                                                      '${ownerModel.countryCode}${ownerModel.phoneNumber}';
                                                  final url =
                                                      'tel:$fullPhoneNumber';
                                                  if (await canLaunch(url)) {
                                                    await launch(url);
                                                    ShowToastDialog
                                                        .closeLoader();
                                                  } else {
                                                    ShowToastDialog
                                                        .closeLoader();
                                                  }
                                                }
                                              });
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: const BoxDecoration(
                                                color:
                                                    AppThemeData.secondary300,
                                                shape: BoxShape.circle,
                                              ),
                                              child: SvgPicture.asset(
                                                  "assets/icons/ic_call.svg"),
                                            ),
                                          )
                                        ],
                                      );
                                    }),
                              ),
                              spaceH(height: 16),
                              TextCustom(
                                title: "Customer Details".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                fontFamily: FontFamily.medium,
                              ),
                              spaceH(height: 8),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  // color: AppThemeData.backGroundColor,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryBlack
                                      : AppThemeData.backGroundColor,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    NetworkImageWidget(
                                      imageUrl: controller
                                          .customerUSerModel.value.profilePic!,
                                      height: 40,
                                      width: 40,
                                      borderRadius: 200,
                                      fit: BoxFit.cover,
                                    ),
                                    spaceW(width: 8),
                                    SizedBox(
                                      width: 200,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextCustom(
                                            title: controller.customerUSerModel
                                                .value.firstName!,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            textAlign: TextAlign.start,
                                            maxLine: 1,
                                          ),
                                          TextCustom(
                                            textAlign: TextAlign.start,
                                            title:
                                                "${controller.customerUSerModel.value.countryCode!} ${controller.customerUSerModel.value.phoneNumber!}",
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            maxLine: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Spacer(),
                                    GestureDetector(
                                      onTap: () async {
                                        final fullPhoneNumber =
                                            '${controller.customerUSerModel.value.countryCode!}${controller.customerUSerModel.value.phoneNumber!}';
                                        final url = 'tel:$fullPhoneNumber';
                                        if (await canLaunch(url)) {
                                          await launch(url);
                                        } else {}
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: AppThemeData.secondary300,
                                          shape: BoxShape.circle,
                                        ),
                                        child: SvgPicture.asset(
                                            "assets/icons/ic_call.svg"),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              controller.isRejected.value
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        spaceH(height: 24),
                                        const TextCustom(
                                          title: "Reject Order Reason",
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                        ),
                                        spaceH(height: 8),
                                        ContainerCustomSub(
                                          child: TextCustom(
                                            title: controller
                                                .userRejectedReasons.value,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w400,
                                            maxLine: 3,
                                            color: AppThemeData.danger300,
                                            textAlign: TextAlign.start,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        spaceH(height: 16),
                                        TextCustom(
                                          title: "Item Details".tr,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                        ),
                                        spaceH(height: 8),
                                        Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.primaryBlack
                                                : AppThemeData.backGroundColor,
                                          ),
                                          child: ListView.builder(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: controller
                                                .orderModel.value.items!.length,
                                            itemBuilder: (context, index) {
                                              CartModel cartModel = controller
                                                  .orderModel
                                                  .value
                                                  .items![index];
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      SvgPicture.asset(
                                                        "assets/icons/ic_veg.svg",
                                                        color: AppThemeData
                                                            .success300,
                                                      ),
                                                      spaceW(width: 5),
                                                      Expanded(
                                                        child: TextCustom(
                                                          title:
                                                              "${cartModel.quantity}x ${cartModel.productName}",
                                                          color: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey50
                                                              : AppThemeData
                                                                  .grey1000,
                                                          fontFamily:
                                                              FontFamily.bold,
                                                          textAlign:
                                                              TextAlign.start,
                                                          fontSize: 16,
                                                          maxLine: 2,
                                                        ),
                                                      ),
                                                      spaceW(width: 12),
                                                      TextCustom(
                                                        title:
                                                            Constant.amountShow(
                                                                amount: cartModel
                                                                    .itemPrice
                                                                    .toString()),
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .grey50
                                                            : AppThemeData
                                                                .grey1000,
                                                        fontFamily:
                                                            FontFamily.medium,
                                                        fontSize: 16,
                                                      ),
                                                    ],
                                                  ),
                                                  if (cartModel.variation !=
                                                          null &&
                                                      cartModel.variation!.name
                                                              ?.trim()
                                                              .isNotEmpty ==
                                                          true &&
                                                      (cartModel
                                                              .variation!
                                                              .optionList
                                                              ?.isNotEmpty ??
                                                          false))
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 28, top: 3),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          TextCustom(
                                                              title:
                                                                  "${cartModel.variation!.name} : ",
                                                              fontSize: 14,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .light,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
                                                              maxLine: 1,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey400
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
                                                                  FontFamily
                                                                      .regular,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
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
                                                    ),
                                                  if (cartModel.addOns !=
                                                          null &&
                                                      cartModel
                                                          .addOns!.isNotEmpty)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 28, top: 3),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          TextCustom(
                                                              title:
                                                                  "Addons : ",
                                                              fontSize: 14,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .light,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
                                                              maxLine: 1,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey400
                                                                  : AppThemeData
                                                                      .grey600),
                                                          Expanded(
                                                            child: TextCustom(
                                                              title: cartModel
                                                                  .addOns!
                                                                  .map((addon) =>
                                                                      addon[
                                                                          'name'])
                                                                  .join(", "),
                                                              fontSize: 14,
                                                              maxLine: 4,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .regular,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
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
                                                    ),
                                                  if (index !=
                                                      controller
                                                              .orderModel
                                                              .value
                                                              .items!
                                                              .length -
                                                          1)
                                                    Padding(
                                                      padding:
                                                          paddingEdgeInsets(
                                                              vertical: 12,
                                                              horizontal: 12),
                                                      child: LayoutBuilder(
                                                        builder: (context,
                                                            constraints) {
                                                          return Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children:
                                                                List.generate(
                                                              (constraints.constrainWidth() /
                                                                      6)
                                                                  .floor(),
                                                              (index) =>
                                                                  SizedBox(
                                                                width: 3,
                                                                height: 1,
                                                                child:
                                                                    DecoratedBox(
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: themeChange.isDarkTheme()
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
                                        ),
                                        if (controller.orderModel.value
                                                    .deliveryInstruction !=
                                                null &&
                                            controller
                                                .orderModel
                                                .value
                                                .deliveryInstruction!
                                                .isNotEmpty) ...[
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              spaceH(height: 16),
                                              TextCustom(
                                                title:
                                                    "Delivery Instruction".tr,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                // color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                              ),
                                              spaceH(height: 8),
                                              Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  color:
                                                      themeChange.isDarkTheme()
                                                          ? AppThemeData
                                                              .primaryBlack
                                                          : AppThemeData
                                                              .backGroundColor,
                                                ),
                                                child: TextCustom(
                                                  title: controller.orderModel
                                                      .value.deliveryInstruction
                                                      .toString(),
                                                  fontSize: 14,
                                                  maxLine: 3,
                                                  textAlign: TextAlign.start,
                                                  fontWeight: FontWeight.w400,
                                                  // color: themeChange.isDarkTheme() ? AppThemeData.grey100 : AppThemeData.grey900,
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                        controller.orderModel.value.paymentType ==
                                                "Cash on Delivery"
                                            ? Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  spaceH(height: 16),
                                                  TextCustom(
                                                    title: "Bill Details".tr,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w500,
                                                    fontFamily:
                                                        FontFamily.medium,
                                                  ),
                                                  spaceH(height: 8),
                                                  ContainerCustomSub(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        PriceRowView(
                                                            title:
                                                                "Item Total".tr,
                                                            price: Constant.amountShow(
                                                                amount: controller
                                                                    .orderModel
                                                                    .value
                                                                    .subTotal
                                                                    .toString()),
                                                            priceColor: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .grey100
                                                                : AppThemeData
                                                                    .grey900,
                                                            titleColor:
                                                                const Color(
                                                                    0xff656565)),
                                                        spaceH(height: 12),
                                                        PriceRowView(
                                                            title:
                                                                "Discount".tr,
                                                            price:
                                                                "-${Constant.amountShow(amount: controller.orderModel.value.discount ?? '0.0')}",
                                                            priceColor: themeChange
                                                                    .isDarkTheme()
                                                                ? AppThemeData
                                                                    .success200
                                                                : AppThemeData
                                                                    .success400,
                                                            titleColor:
                                                                const Color(
                                                                    0xff656565)),
                                                        spaceH(height: 12),
                                                        PriceRowView(
                                                            title: "Delivery Fee"
                                                                .tr,
                                                            price: controller.orderModel.value
                                                                            .deliveryCharge ==
                                                                        null ||
                                                                    controller
                                                                            .orderModel
                                                                            .value
                                                                            .deliveryCharge ==
                                                                        "0.0" ||
                                                                    controller
                                                                            .orderModel
                                                                            .value
                                                                            .deliveryCharge ==
                                                                        "0"
                                                                ? "Free".tr
                                                                : Constant.amountShow(
                                                                    amount: controller
                                                                        .orderModel
                                                                        .value
                                                                        .deliveryCharge
                                                                        .toString()),
                                                            priceColor:
                                                                AppThemeData
                                                                    .secondary300,
                                                            titleColor:
                                                                const Color(
                                                                    0xff656565)),
                                                        Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        8),
                                                            child: DashedLine(
                                                              width: 320,
                                                              dashWidth: 6,
                                                              dashSpacing: 4,
                                                              thickness: 1.5,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey700
                                                                  : AppThemeData
                                                                      .grey300,
                                                            )),
                                                        PriceRowView(
                                                            title:
                                                                "Delivery Tip"
                                                                    .tr,
                                                            price: Constant.amountShow(
                                                                amount: controller
                                                                    .orderModel
                                                                    .value
                                                                    .deliveryTip
                                                                    .toString()),
                                                            priceColor:
                                                                AppThemeData
                                                                    .secondary300,
                                                            titleColor:
                                                                const Color(
                                                                    0xff656565)),
                                                        spaceH(height: 12),
                                                        GestureDetector(
                                                          onTap: () {
                                                            showDialog(
                                                              context: context,
                                                              builder: (_) =>
                                                                  GSTDetailsPopup(
                                                                controller:
                                                                    controller,
                                                                coupon: controller.orderModel.value.discount ==
                                                                            null ||
                                                                        controller
                                                                            .orderModel
                                                                            .value
                                                                            .discount
                                                                            .toString()
                                                                            .isEmpty
                                                                    ? "0"
                                                                    : controller
                                                                        .orderModel
                                                                        .value
                                                                        .discount
                                                                        .toString(),
                                                                themeChange:
                                                                    themeChange,
                                                              ),
                                                            );
                                                          },
                                                          child: Obx(() {
                                                            double totalTax = controller
                                                                    .restaurantTaxAmount
                                                                    .value +
                                                                controller
                                                                    .deliveryTaxAmount
                                                                    .value +
                                                                controller
                                                                    .packagingTaxAmount
                                                                    .value +
                                                                double.parse(controller
                                                                    .orderModel
                                                                    .value
                                                                    .packagingFee!) +
                                                                double.parse(controller
                                                                    .orderModel
                                                                    .value
                                                                    .platFormFee
                                                                    .toString());

                                                            return PriceRowView(
                                                              title: "".tr,
                                                              price: Constant
                                                                  .amountShow(
                                                                amount: totalTax
                                                                    .toString(),
                                                              ),
                                                              priceColor: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey100
                                                                  : AppThemeData
                                                                      .grey900,
                                                              titleColor:
                                                                  const Color(
                                                                      0xff656565),
                                                              titleWidget: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  TextCustom(
                                                                    title:
                                                                        "Tax & Other"
                                                                            .tr,
                                                                    fontSize:
                                                                        14,
                                                                    color: Color(
                                                                        0xff656565),
                                                                    isUnderLine:
                                                                        true,
                                                                  ),
                                                                  SizedBox(
                                                                      width: 4),
                                                                  Icon(
                                                                    Icons
                                                                        .error_outline,
                                                                    size: 16,
                                                                    color: Color(
                                                                        0xff656565),
                                                                  ),
                                                                ],
                                                              ),
                                                            );
                                                          }),
                                                        ),
                                                        Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    vertical:
                                                                        8),
                                                            child: DashedLine(
                                                              width: 320,
                                                              dashWidth: 6,
                                                              dashSpacing: 4,
                                                              thickness: 1.5,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey700
                                                                  : AppThemeData
                                                                      .grey300,
                                                            )),
                                                        Row(
                                                          children: [
                                                            TextCustom(
                                                                title:
                                                                    "Total".tr,
                                                                fontSize: 16,
                                                                textAlign:
                                                                    TextAlign
                                                                        .start,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .regular,
                                                                color: AppThemeData
                                                                    .primary300),
                                                            const Spacer(),
                                                            Obx(
                                                              () => TextCustom(
                                                                title: Constant.amountShow(
                                                                    amount: Constant.calculateFinalAmount(controller
                                                                            .orderModel
                                                                            .value)
                                                                        .toString()),
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .bold,
                                                                color: AppThemeData
                                                                    .primary300,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  spaceH(height: 4),
                                                ],
                                              )
                                            : (controller.orderModel.value
                                                                .deliveryCharge !=
                                                            null &&
                                                        double.tryParse(controller
                                                                .orderModel
                                                                .value
                                                                .deliveryCharge!) !=
                                                            null &&
                                                        double.parse(controller.orderModel.value.deliveryCharge!) >
                                                            0) ||
                                                    (controller.orderModel.value
                                                                .deliveryTip !=
                                                            null &&
                                                        double.tryParse(controller
                                                                .orderModel
                                                                .value
                                                                .deliveryTip!) !=
                                                            null &&
                                                        double.parse(controller.orderModel.value.deliveryTip!) >
                                                            0)
                                                ? Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      spaceH(height: 16),
                                                      TextCustom(
                                                        title:
                                                            "Bill Details".tr,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontFamily:
                                                            FontFamily.medium,
                                                      ),
                                                      spaceH(height: 8),
                                                      ContainerCustomSub(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            if (controller
                                                                        .orderModel
                                                                        .value
                                                                        .deliveryCharge !=
                                                                    null &&
                                                                controller
                                                                    .orderModel
                                                                    .value
                                                                    .deliveryCharge!
                                                                    .isNotEmpty &&
                                                                double.parse(controller.orderModel.value.deliveryCharge!) >
                                                                    0)
                                                              PriceRowView(
                                                                  title:
                                                                      "Delivery Charge"
                                                                          .tr,
                                                                  price: Constant.amountShow(
                                                                      amount: controller
                                                                          .orderModel
                                                                          .value
                                                                          .deliveryCharge),
                                                                  priceColor: themeChange.isDarkTheme()
                                                                      ? AppThemeData
                                                                          .grey100
                                                                      : AppThemeData
                                                                          .grey900,
                                                                  titleColor:
                                                                      const Color(
                                                                          0xff656565)),
                                                            if ((controller
                                                                            .orderModel
                                                                            .value
                                                                            .deliveryCharge !=
                                                                        null &&
                                                                    double.parse(controller
                                                                            .orderModel
                                                                            .value
                                                                            .deliveryCharge!) >
                                                                        0) &&
                                                                (controller
                                                                            .orderModel
                                                                            .value
                                                                            .deliveryTip !=
                                                                        null &&
                                                                    double.parse(controller
                                                                            .orderModel
                                                                            .value
                                                                            .deliveryTip!) >
                                                                        0))
                                                              Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          8),
                                                                  child:
                                                                      DashedLine(
                                                                    width: 320,
                                                                    dashWidth:
                                                                        6,
                                                                    dashSpacing:
                                                                        4,
                                                                    thickness:
                                                                        1.5,
                                                                    color: themeChange.isDarkTheme()
                                                                        ? AppThemeData
                                                                            .grey700
                                                                        : AppThemeData
                                                                            .grey300,
                                                                  )),
                                                            if (controller
                                                                        .orderModel
                                                                        .value
                                                                        .deliveryTip !=
                                                                    null &&
                                                                controller
                                                                    .orderModel
                                                                    .value
                                                                    .deliveryTip!
                                                                    .isNotEmpty &&
                                                                double.parse(controller.orderModel.value.deliveryTip!) >
                                                                    0)
                                                              PriceRowView(
                                                                  title:
                                                                      "Delivery Tip"
                                                                          .tr,
                                                                  price: Constant.amountShow(
                                                                      amount: controller
                                                                          .orderModel
                                                                          .value
                                                                          .deliveryTip),
                                                                  priceColor: themeChange.isDarkTheme()
                                                                      ? AppThemeData
                                                                          .grey100
                                                                      : AppThemeData
                                                                          .grey900,
                                                                  titleColor:
                                                                      const Color(
                                                                          0xff656565)),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : SizedBox(),
                                        spaceH(height: 16),
                                        TextCustom(
                                          title: "Customer Review".tr,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: FontFamily.medium,
                                        ),
                                        spaceH(height: 8),
                                        ContainerCustomSub(
                                            alignment: Alignment.topLeft,
                                            child: controller.reviewModel.value
                                                            .comment !=
                                                        null &&
                                                    controller.reviewModel.value
                                                        .comment!.isNotEmpty
                                                ? Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      RatingBar.builder(
                                                          glow: false,
                                                          initialRating: double
                                                              .parse(
                                                                  controller
                                                                      .reviewModel
                                                                      .value
                                                                      .rating
                                                                      .toString()),
                                                          minRating: 0,
                                                          direction: Axis
                                                              .horizontal,
                                                          allowHalfRating:
                                                              false,
                                                          itemCount: 5,
                                                          tapOnlyMode: false,
                                                          itemSize: 18,
                                                          ignoreGestures: true,
                                                          itemPadding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      2.0),
                                                          itemBuilder: (context,
                                                                  _) =>
                                                              Icon(Icons.star,
                                                                  color: AppThemeData
                                                                      .flamenco400),
                                                          onRatingUpdate:
                                                              (rating) {
                                                            // controller.rating(rating);
                                                          }),
                                                      spaceH(height: 4),
                                                      TextCustom(
                                                        title: controller
                                                            .reviewModel
                                                            .value
                                                            .comment
                                                            .toString(),
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        maxLine: 3,
                                                        textAlign:
                                                            TextAlign.start,
                                                      )
                                                    ],
                                                  )
                                                : const TextCustom(
                                                    title:
                                                        "Customer Not add review",
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                    maxLine: 3,
                                                    textAlign: TextAlign.start,
                                                  )),
                                      ],
                                    )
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
  final OrderDetailsScreenController controller;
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
                      controller.deliveryTaxAmount.value > 0 &&
                      (controller.orderModel.value.deliveryTaxList ?? [])
                          .isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount:
                          controller.orderModel.value.deliveryTaxList!.length,
                      itemBuilder: (context, index) {
                        TaxModel tax =
                            controller.orderModel.value.deliveryTaxList![index];
                        double amount = Constant.calculateTax(
                          amount: controller.orderModel.value.deliveryCharge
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
                  // Product tax — same three-case handling as home_screen so
                  // both new and legacy product_wise orders render correctly.
                  Builder(builder: (_) {
                    final taxList = controller.orderModel.value.taxList;
                    if (taxList != null && taxList.isNotEmpty) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: taxList.length,
                        itemBuilder: (context, index) {
                          TaxModel tax = taxList[index];
                          double discountValue =
                              double.tryParse(coupon.toString()) ?? 0.0;
                          double taxableAmount =
                              controller.orderModel.value.subTotal.toDouble() -
                                  discountValue;
                          double amount = Constant.calculateTax(
                              amount: taxableAmount.toString(), taxModel: tax);
                          final bool isProductTaxTotal = tax.id ==
                                  'product_tax_total' ||
                              (tax.name ?? '').toLowerCase() == 'product tax';
                          final String title = isProductTaxTotal
                              ? (tax.name ?? 'Product Tax'.tr)
                              : "${tax.name} (${tax.isFix == true ? Constant.amountShow(amount: tax.value) : "${tax.value}%"} )";
                          return PriceRowView(
                            title: title,
                            price:
                                Constant.amountShow(amount: amount.toString()),
                            priceColor: themeChange.isDarkTheme()
                                ? AppThemeData.grey100
                                : AppThemeData.grey900,
                            titleColor: themeChange.isDarkTheme()
                                ? AppThemeData.grey400
                                : AppThemeData.grey600,
                          );
                        },
                      );
                    }
                    final items = controller.orderModel.value.items ?? [];
                    double productTaxTotal = 0.0;
                    for (final item in items) {
                      final itemTaxes = item.taxes;
                      if (itemTaxes == null || itemTaxes.isEmpty) continue;
                      final base = item.totalAmount ?? 0.0;
                      for (final t in itemTaxes) {
                        if (t.active != true) continue;
                        final rate =
                            double.tryParse(t.value?.toString() ?? '0') ?? 0.0;
                        productTaxTotal +=
                            t.isFix == true ? rate : (base * rate / 100);
                      }
                    }
                    if (productTaxTotal <= 0) return const SizedBox.shrink();
                    return PriceRowView(
                      title: "Product Tax".tr,
                      price: Constant.amountShow(
                          amount: productTaxTotal.toStringAsFixed(2)),
                      priceColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey900,
                      titleColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                    );
                  }),
                  if (controller.orderModel.value.platFormFee != null &&
                      controller.orderModel.value.platFormFee != '0.0' &&
                      controller.orderModel.value.platFormFee != '0')
                    PriceRowView(
                      title: "Platform Fee".tr,
                      price: Constant.amountShow(
                          amount: controller.orderModel.value.platFormFee
                              .toString()),
                      priceColor: AppThemeData.secondary300,
                      titleColor: themeChange.isDarkTheme()
                          ? AppThemeData.grey400
                          : AppThemeData.grey600,
                    ).paddingOnly(top: 10),
                  if (controller.orderModel.value.packagingFee != null &&
                      controller.orderModel.value.packagingFee != '0.0' &&
                      controller.orderModel.value.packagingFee != '0')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PriceRowView(
                          title: "Restaurant Packaging Fee".tr,
                          price: Constant.amountShow(
                            amount: controller.orderModel.value.packagingFee
                                .toString(),
                          ),
                          priceColor: AppThemeData.secondary300,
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
                          color: AppThemeData.grey500,
                        ),
                      ],
                    ).paddingOnly(top: 10),
                  if (controller.orderModel.value.packagingFee != null &&
                      controller.orderModel.value.packagingFee != '0.0' &&
                      controller.orderModel.value.packagingFee != '0' &&
                      (controller.orderModel.value.packagingTaxList ?? [])
                          .isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount:
                          controller.orderModel.value.packagingTaxList!.length,
                      itemBuilder: (context, index) {
                        TaxModel tax = controller
                            .orderModel.value.packagingTaxList![index];
                        double amount = Constant.calculateTax(
                          amount: controller.orderModel.value.packagingFee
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

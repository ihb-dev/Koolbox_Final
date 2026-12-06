// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/app/models/cart_model.dart';
import 'package:restaurant/app/models/driver_user_model.dart';
import 'package:restaurant/app/models/tax_model.dart';
import 'package:restaurant/app/modules/help_support/views/help_support_view.dart';
import 'package:restaurant/app/widget/global_widgets.dart';
import 'package:restaurant/app/widget/network_image_widget.dart';
import 'package:restaurant/app/widget/text_widget.dart';
import 'package:restaurant/constant/constant.dart';
import 'package:restaurant/constant/order_status.dart';
import 'package:restaurant/constant_widgets/container_custom.dart';
import 'package:restaurant/constant_widgets/dashed_line.dart';
import 'package:restaurant/constant_widgets/pick_drop_point_view.dart';
import 'package:restaurant/extension/string_extensions.dart';
import 'package:restaurant/themes/app_fonts.dart';
import 'package:restaurant/themes/app_theme_data.dart';
import 'package:restaurant/utils/dark_theme_provider.dart';
import 'package:restaurant/utils/fire_store_utils.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/order_detail_screen_controller.dart';
import 'widget/price_row_view.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;

class OrderDetailScreenView extends GetView<OrderDetailScreenController> {
  const OrderDetailScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetBuilder<OrderDetailScreenController>(
      init: OrderDetailScreenController(),
      builder: (controller) {
        return Container(
          width: responsive_ui.Responsive.width(100, context),
          height: responsive_ui.Responsive.height(100, context),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  stops: const [0.1, 0.3],
                  colors: themeChange.isDarkTheme()
                      ? [const Color(0xff1C1C22), const Color(0xff1C1C22)]
                      : [const Color(0xffFDE7E7), const Color(0xffFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter)),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              systemOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark, // Android → black
                statusBarBrightness: Brightness.light, // iOS → black
              ),
              backgroundColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: false,
              leading: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey900
                          : AppThemeData.grey100,
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_sharp,
                      size: 20,
                      color: themeChange.isDarkTheme()
                          ? AppThemeData.grey100
                          : AppThemeData.grey900,
                    ),
                  ),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextButton.icon(
                    onPressed: () {
                      controller.printTicket();
                    },
                    icon: const Icon(Icons.print),
                    label: TextCustom(title: "Print".tr),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Obx(
                () => Padding(
                  padding: paddingEdgeInsets(),
                  child: controller.isLoading.value
                      ? Center(child: Constant.loader())
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextCustom(
                                    title: "Order Details".tr,
                                    fontSize: 28,
                                    maxLine: 2,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey100
                                        : AppThemeData.grey1000,
                                    fontFamily: FontFamily.bold,
                                    textAlign: TextAlign.start,
                                  ),
                                ),
                                spaceW(width: 12),
                                GestureDetector(
                                  onTap: () {
                                    Get.to(const HelpSupportView(), arguments: {
                                      "orderId":
                                          controller.bookingModel.value.id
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
                              ],
                            ),
                            spaceH(height: 2),
                            TextCustom(
                              title:
                                  "View the full details of the customer’s order below."
                                      .tr,
                              fontSize: 16,
                              maxLine: 2,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey400
                                  : AppThemeData.grey600,
                              fontFamily: FontFamily.regular,
                              textAlign: TextAlign.start,
                            ),
                            spaceH(height: 32),
                            TextCustom(
                              title: "Item Details".tr,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                              fontFamily: FontFamily.medium,
                              fontSize: 16,
                            ),
                            ContainerCustom(
                                child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  controller.bookingModel.value.items!.length,
                              itemBuilder: (context, index) {
                                CartModel cartModel =
                                    controller.bookingModel.value.items![index];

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
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.grey50
                                              : AppThemeData.grey1000,
                                          fontFamily: FontFamily.bold,
                                          fontSize: 16,
                                        ),
                                        spaceW(width: 5),
                                        Expanded(
                                          child: TextCustom(
                                            title: cartModel.productName ?? '',
                                            fontSize: 16,
                                            fontFamily: FontFamily.bold,
                                            textAlign: TextAlign.start,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.grey50
                                                : AppThemeData.grey1000,
                                            maxLine: 3,
                                          ),
                                        ),
                                        spaceW(width: 12),
                                        TextCustom(
                                          title: Constant.amountShow(
                                              amount: cartModel.totalAmount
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
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextCustom(
                                              title:
                                                  "${cartModel.variation!.name} : ",
                                              fontSize: 14,
                                              fontFamily: FontFamily.light,
                                              textAlign: TextAlign.start,
                                              maxLine: 1,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey400
                                                  : AppThemeData.grey600),
                                          Expanded(
                                            child: TextCustom(
                                              title: cartModel.variation!
                                                      .optionList!.first.name ??
                                                  '',
                                              fontSize: 14,
                                              maxLine: 2,
                                              fontFamily: FontFamily.regular,
                                              textAlign: TextAlign.start,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (cartModel.addOns != null &&
                                        cartModel.addOns!.isNotEmpty)
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextCustom(
                                              title: "Addons : ",
                                              fontSize: 14,
                                              fontFamily: FontFamily.light,
                                              textAlign: TextAlign.start,
                                              maxLine: 1,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey400
                                                  : AppThemeData.grey600),
                                          Expanded(
                                            child: TextCustom(
                                              title: cartModel.addOns!
                                                  .map((addon) => addon['name'])
                                                  .join(", "),
                                              fontSize: 14,
                                              maxLine: 4,
                                              fontFamily: FontFamily.regular,
                                              textAlign: TextAlign.start,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey50
                                                  : AppThemeData.grey1000,
                                            ),
                                          ),
                                        ],
                                      ),
                                    // Per-item tax breakdown (product_wise orders only)
                                    if (controller.bookingModel.value.taxMode ==
                                            'product_wise' &&
                                        cartModel.taxes != null &&
                                        cartModel.taxes!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                  text: "Taxes : ".tr,
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      fontFamily:
                                                          FontFamily.light,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey400
                                                          : AppThemeData
                                                              .grey600)),
                                              TextSpan(
                                                text: cartModel.taxes!
                                                    .map((t) => t.isFix == true
                                                        ? "${t.name ?? ''} (${t.value ?? '0'})"
                                                        : "${t.name ?? ''} (${t.value ?? '0'}%)")
                                                    .join(", "),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontFamily:
                                                      FontFamily.regular,
                                                  color: themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey50
                                                      : AppThemeData.grey1000,
                                                ),
                                              ),
                                            ],
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    if (index !=
                                        controller.bookingModel.value.items!
                                                .length -
                                            1)
                                      Padding(
                                        padding: paddingEdgeInsets(
                                            vertical: 12, horizontal: 12),
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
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
                                                    decoration: BoxDecoration(
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey700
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
                            )),
                            spaceH(height: 10),
                            TextCustom(
                              title: "Order Details".tr,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                              fontFamily: FontFamily.medium,
                              fontSize: 16,
                            ),
                            ContainerCustom(
                                child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    TextCustom(
                                      title: "Order ID".tr,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                                      fontSize: 16,
                                      fontFamily: FontFamily.medium,
                                    ),
                                    TextCustom(
                                      title: Constant.showId(controller
                                          .bookingModel.value.id
                                          .toString()),
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey100
                                          : AppThemeData.grey900,
                                      fontSize: 16,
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
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                                      fontSize: 16,
                                      fontFamily: FontFamily.medium,
                                    ),
                                    TextCustom(
                                      title: Constant.timestampToDateWithTime(
                                          controller
                                              .bookingModel.value.createdAt!),
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey100
                                          : AppThemeData.grey900,
                                      fontSize: 16,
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
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey400
                                          : AppThemeData.grey600,
                                      fontSize: 16,
                                      fontFamily: FontFamily.medium,
                                    ),
                                    TextCustom(
                                      title: controller
                                          .bookingModel.value.paymentType!,
                                      color: themeChange.isDarkTheme()
                                          ? AppThemeData.grey100
                                          : AppThemeData.grey900,
                                      fontSize: 16,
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
                            )),
                            spaceH(height: 10),
                            TextCustom(
                              title: "Delivery Address".tr,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey100
                                  : AppThemeData.grey900,
                              fontFamily: FontFamily.medium,
                              fontSize: 16,
                            ),
                            spaceH(height: 8),
                            PickDropPointView(
                                pickUpAddress:
                                    Constant.vendorModel!.address!.address!,
                                dropOutAddress:
                                    "${controller.bookingModel.value.customerAddress!.address!} ${controller.bookingModel.value.customerAddress!.locality!}"),
                            spaceH(height: 10),
                            TextCustom(
                              title: "Customer Details".tr,
                              fontSize: 16,
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey1000,
                            ),
                            spaceH(height: 8),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.surface1000
                                      : AppThemeData.surface50),
                              child: Row(
                                children: [
                                  SizedBox(
                                      height: 46,
                                      width: 46,
                                      child: NetworkImageWidget(
                                        borderRadius: 2000,
                                        imageUrl: controller.customerUserModel
                                            .value.profilePic!,
                                        isProfile: true,
                                      )),
                                  spaceW(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TextCustom(
                                        title:
                                            "${controller.customerUserModel.value.firstName!} ${controller.customerUserModel.value.lastName} ",
                                        fontSize: 16,
                                        fontFamily: FontFamily.bold,
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey100
                                            : AppThemeData.grey900,
                                      ),
                                      TextCustom(
                                        title:
                                            "${controller.customerUserModel.value.countryCode!} ${controller.customerUserModel.value.phoneNumber!}",
                                        fontSize: 14,
                                        fontFamily: FontFamily.regular,
                                        color: themeChange.isDarkTheme()
                                            ? AppThemeData.grey400
                                            : AppThemeData.grey600,
                                      )
                                    ],
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () async {
                                      String phoneNumber = controller
                                          .customerUserModel.value.phoneNumber!;
                                      String countryCode = controller
                                          .customerUserModel.value.countryCode!;

                                      if (phoneNumber.startsWith(countryCode)) {
                                        phoneNumber = phoneNumber
                                            .substring(countryCode.length);
                                      }

                                      final Uri launchUri = Uri(
                                        scheme: 'tel',
                                        path: phoneNumber,
                                      );
                                      if (await canLaunchUrl(launchUri)) {
                                        await launchUrl(launchUri);
                                      } else {
                                        if (kDebugMode) {}
                                      }
                                    },
                                    child: Container(
                                      height: 40,
                                      width: 40,
                                      padding: paddingEdgeInsets(
                                          vertical: 8, horizontal: 8),
                                      decoration: BoxDecoration(
                                          color: AppThemeData.primary300,
                                          shape: BoxShape.circle),
                                      child: SvgPicture.asset(
                                          "assets/icons/ic_call.svg",
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.primaryWhite
                                              : AppThemeData.primaryWhite),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            if (controller.bookingModel.value.driverId !=
                                    null &&
                                controller
                                    .bookingModel.value.driverId!.isNotEmpty &&
                                (controller.bookingModel.value.orderStatus ==
                                        OrderStatus.orderOnReady ||
                                    controller.bookingModel.value.orderStatus ==
                                        OrderStatus.driverAccepted ||
                                    controller.bookingModel.value.orderStatus ==
                                        OrderStatus.driverPickup ||
                                    controller.bookingModel.value.orderStatus ==
                                        OrderStatus.orderComplete))
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  spaceH(height: 10),
                                  TextCustom(
                                    title: "Driver Details".tr,
                                    fontSize: 16,
                                    fontFamily: FontFamily.medium,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.grey50
                                        : AppThemeData.grey1000,
                                  ),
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
                                            return Row(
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
                                                            imageUrl:
                                                                driverUserModel
                                                                    .profileImage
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
                                                              title: driverUserModel
                                                                  .fullNameString()
                                                                  .toString(),
                                                              fontSize: 16,
                                                              fontFamily:
                                                                  FontFamily
                                                                      .bold,
                                                              textAlign:
                                                                  TextAlign
                                                                      .start,
                                                              color: themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey100
                                                                  : AppThemeData
                                                                      .grey900,
                                                            ),
                                                            TextCustom(
                                                              title:
                                                                  "${driverUserModel.countryCode!.toString()} ${driverUserModel.phoneNumber}",
                                                              fontSize: 14,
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
                                                    final fullPhoneNumber =
                                                        '${driverUserModel.countryCode}${driverUserModel.phoneNumber}';
                                                    final url =
                                                        'tel:$fullPhoneNumber';
                                                    if (await canLaunch(url)) {
                                                      await launch(url);
                                                    } else {}
                                                  },
                                                  child: Container(
                                                    height: 40,
                                                    width: 40,
                                                    padding: paddingEdgeInsets(
                                                        vertical: 8,
                                                        horizontal: 8),
                                                    decoration: BoxDecoration(
                                                        color: AppThemeData
                                                            .primary300,
                                                        shape: BoxShape.circle),
                                                    child: SvgPicture.asset(
                                                        "assets/icons/ic_call.svg",
                                                        color: themeChange
                                                                .isDarkTheme()
                                                            ? AppThemeData
                                                                .primaryWhite
                                                            : AppThemeData
                                                                .primaryWhite),
                                                  ),
                                                )
                                              ],
                                            );
                                          },
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 50),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              SvgPicture.asset(
                                                  "assets/icons/ic_star.svg"),
                                              spaceW(width: 4),
                                              TextCustom(
                                                title: Constant.calculateReview(
                                                    reviewCount: controller
                                                        .driverModel
                                                        .value
                                                        .reviewCount,
                                                    reviewSum: controller
                                                        .driverModel
                                                        .value
                                                        .reviewSum),
                                                fontSize: 14,
                                                fontFamily: FontFamily.regular,
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey50
                                                    : AppThemeData.grey1000,
                                              ),
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            spaceH(height: 10),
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
                              spaceH(height: 10),
                            ],
                            TextCustom(
                              title: "Bill Details".tr,
                              fontSize: 16,
                              fontFamily: FontFamily.medium,
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey50
                                  : AppThemeData.grey1000,
                            ),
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
                                          priceColor: themeChange.isDarkTheme()
                                              ? AppThemeData.grey100
                                              : AppThemeData.grey900,
                                          titleColor: const Color(0xff656565)),
                                      spaceH(height: 12),
                                      PriceRowView(
                                          title: "Discount".tr,
                                          price:
                                              "-${Constant.amountShow(amount: controller.bookingModel.value.discount ?? '0.0')}",
                                          priceColor: themeChange.isDarkTheme()
                                              ? AppThemeData.success200
                                              : AppThemeData.success400,
                                          titleColor: const Color(0xff656565)),
                                      spaceH(height: 12),
                                      PriceRowView(
                                          title: "Delivery Fee".tr,
                                          price:
                                              controller.bookingModel.value
                                                              .deliveryCharge ==
                                                          null ||
                                                      controller
                                                              .bookingModel
                                                              .value
                                                              .deliveryCharge ==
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
                                          priceColor: AppThemeData.secondary300,
                                          titleColor: const Color(0xff656565)),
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
                                          priceColor: AppThemeData.secondary300,
                                          titleColor: const Color(0xff656565),
                                        ),
                                        spaceH(height: 12),
                                      ],
                                      GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => GSTDetailsPopup(
                                              controller: controller,
                                              coupon: controller.bookingModel
                                                              .value.discount ==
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
                                              double.parse(controller
                                                  .bookingModel
                                                  .value
                                                  .packagingFee!) +
                                              double.parse(controller
                                                  .bookingModel
                                                  .value
                                                  .platFormFee
                                                  .toString());

                                          return PriceRowView(
                                            title: "".tr,
                                            price: Constant.amountShow(
                                              amount: totalTax.toString(),
                                            ),
                                            priceColor:
                                                themeChange.isDarkTheme()
                                                    ? AppThemeData.grey100
                                                    : AppThemeData.grey900,
                                            titleColor: const Color(0xff656565),
                                            titleWidget: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                TextCustom(
                                                  title: "Tax & Other".tr,
                                                  fontSize: 14,
                                                  color: Color(0xff656565),
                                                  isUnderLine: true,
                                                ),
                                                SizedBox(width: 4),
                                                Icon(
                                                  Icons.error_outline,
                                                  size: 16,
                                                  color: Color(0xff656565),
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
                                              color: AppThemeData.orange300),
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
                                              color: AppThemeData.orange300,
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
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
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
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (controller.bookingModel.value.deliveryCharge != "0.0" &&
                      controller.bookingModel.value.deliveryCharge != "0" &&
                      (controller.bookingModel.value.deliveryTaxList ?? [])
                          .isNotEmpty)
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
                  if (controller.bookingModel.value.deliveryCharge != "0.0" &&
                      controller.bookingModel.value.deliveryCharge != "0" &&
                      (controller.bookingModel.value.deliveryTaxList ?? [])
                          .isNotEmpty &&
                      (controller.bookingModel.value.taxList ?? []).isNotEmpty)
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
                  Builder(builder: (_) {
                    final taxList = controller.bookingModel.value.taxList;
                    if (taxList != null && taxList.isNotEmpty) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: taxList.length,
                        itemBuilder: (context, index) {
                          TaxModel tax = taxList[index];
                          double discountValue =
                              double.tryParse(coupon.toString()) ?? 0.0;
                          double taxableAmount = controller
                                  .bookingModel.value.subTotal
                                  .toDouble() -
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

                    // Case B — recover product tax from per-item taxes.
                    final items = controller.bookingModel.value.items ?? [];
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
                  if (controller.bookingModel.value.platFormFee != null &&
                      controller.bookingModel.value.platFormFee != '0.0' &&
                      controller.bookingModel.value.platFormFee != '0')
                    PriceRowView(
                      title: "Platform Fee".tr,
                      price: Constant.amountShow(
                          amount: controller.bookingModel.value.platFormFee
                              .toString()),
                      priceColor: AppThemeData.secondary300,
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

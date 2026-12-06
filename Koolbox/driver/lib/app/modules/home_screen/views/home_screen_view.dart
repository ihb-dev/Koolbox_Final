// ignore_for_file: deprecated_member_use, depend_on_referenced_packages, void_checks, use_build_context_synchronously

import 'package:driver/app/models/cart_model.dart';
import 'package:driver/app/models/customer_user_model.dart';
import 'package:driver/app/models/owner_model.dart';
import 'package:driver/app/models/tax_model.dart';
import 'package:driver/app/modules/help_support/views/help_support_view.dart';
import 'package:driver/app/modules/home_screen/controllers/home_screen_controller.dart';
import 'package:driver/app/modules/home_screen/views/home_google_map.dart';
import 'package:driver/app/modules/home_screen/views/home_osm_map.dart';
import 'package:driver/app/modules/signup_screen/views/widgets/select_zone_widget.dart';
import 'package:driver/app/modules/home_screen/views/widget/drawer_view.dart';
import 'package:driver/app/modules/home_screen/views/widget/new_order_show.dart';
import 'package:driver/app/modules/home_screen/views/widget/order_verify_otp_view.dart';
import 'package:driver/app/modules/home_screen/views/widget/price_row_view.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/network_image_widget.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/order_status.dart';
import 'package:driver/constant/send_notification.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/constant_widget/container_custom.dart';
import 'package:driver/constant_widget/dashed_line.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/themes/screen_size.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../extension/string_extensions.dart';

class HomeScreenView extends StatelessWidget {
  const HomeScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<HomeScreenController>(
        autoRemove: false,
        init: HomeScreenController(),
        builder: (controller) {
          return Scaffold(
              resizeToAvoidBottomInset: true,
              drawer: const DrawerView(),
              body: Stack(
                children: [
                  SizedBox(
                    height: Responsive.height(100, context),
                    child: Obx(() {
                      if (controller.isLoading.value ||
                          controller.driverUserModel.value.location == null) {
                        return Constant.loader();
                      }
                      return Constant.selectedMap == "Google Map"
                          ? HomeGoogleMap()
                          : const HomeOsmMap();
                    }),
                  ),
                  // SizedBox(
                  //   height: Responsive.height(100, context),
                  //   child: Obx(() => controller.isLoading.value
                  //       ? Constant.loader()
                  //       : Constant.selectedMap == "Google Map"
                  //           ? HomeGoogleMap()
                  //           : HomeOsmMap()),
                  // ),
                  Column(
                    children: [
                      spaceH(height: MediaQuery.of(context).padding.top),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Obx(() {
                          if (Constant.driverUserModel == null) {
                            return Constant.loader();
                          }
                          return controller.orderModel.value.orderStatus != null
                              ? controller.orderModel.value.orderStatus ==
                                          OrderStatus.driverAssigned ||
                                      controller.orderModel.value.orderStatus ==
                                          OrderStatus.orderPending
                                  ? ContainerCustom(
                                      child: Column(
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Stack(
                                                children: [
                                                  Builder(builder: (context) {
                                                    return GestureDetector(
                                                      onTap: () {
                                                        Scaffold.of(context)
                                                            .openDrawer();
                                                      },
                                                      child: NetworkImageWidget(
                                                        imageUrl:
                                                            "${Constant.driverUserModel!.profileImage}",
                                                        height: 42,
                                                        width: 42,
                                                        borderRadius: 200,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    );
                                                  }),
                                                  Positioned(
                                                      bottom: 0,
                                                      right: 5,
                                                      child: Container(
                                                        height: 10,
                                                        width: 10,
                                                        alignment:
                                                            Alignment.center,
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: controller
                                                                  .driverStatus
                                                                  .value
                                                              ? AppThemeData
                                                                  .success300
                                                              : AppThemeData
                                                                  .grey500,
                                                          border: Border.all(
                                                            color: AppThemeData
                                                                .grey100,
                                                            width: 1.0,
                                                          ),
                                                        ),
                                                      ))
                                                ],
                                              ),
                                              spaceW(width: 12),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  TextCustom(
                                                    title: Constant
                                                        .driverUserModel!
                                                        .firstName
                                                        .toString(),
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                  TextCustom(
                                                    title:
                                                        '${Constant.driverUserModel!.countryCode.toString()} ${Constant.driverUserModel!.phoneNumber.toString()}',
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                    color: AppThemeData.grey600,
                                                  ),
                                                ],
                                              ),
                                              const Spacer(),
                                              TextCustom(
                                                title: "Status".tr,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: FontFamily.medium,
                                              ),
                                              spaceW(width: 8),
                                              Switch(
                                                value: controller
                                                    .driverStatus.value,
                                                onChanged: (value) async {
                                                  if (Constant.driverUserModel!
                                                          .isVerified !=
                                                      true) {
                                                    ShowToastDialog.showToast(
                                                        "Your Account is not verify"
                                                            .tr);
                                                    return;
                                                  }

                                                  double
                                                      minimumAmountToDeposit =
                                                      double.tryParse(Constant
                                                              .minimumAmountToDeposit) ??
                                                          0;

                                                  double walletAmount =
                                                      double.tryParse(Constant
                                                              .driverUserModel!
                                                              .walletAmount!) ??
                                                          0;

                                                  if (value == true &&
                                                      walletAmount <
                                                          minimumAmountToDeposit) {
                                                    ShowToastDialog.showToast(
                                                        "${"Not enough balance in your wallet.".tr} ${Constant.amountShow(amount: minimumAmountToDeposit.toStringAsFixed(2))}");
                                                    return;
                                                  }

                                                  controller.driverStatus
                                                      .value = value;
                                                  await controller
                                                      .updateDriverIsOnline();
                                                },
                                                activeTrackColor:
                                                    AppThemeData.primary300,
                                                activeColor:
                                                    themeChange.isDarkTheme()
                                                        ? AppThemeData.grey1000
                                                        : AppThemeData.grey100,
                                                inactiveTrackColor:
                                                    themeChange.isDarkTheme()
                                                        ? AppThemeData.grey400
                                                        : AppThemeData.grey400,
                                                inactiveThumbColor:
                                                    themeChange.isDarkTheme()
                                                        ? AppThemeData
                                                            .darkBackGroundColor
                                                        : AppThemeData.grey50,
                                                trackOutlineColor:
                                                    WidgetStateProperty
                                                        .resolveWith<Color>(
                                                            (states) {
                                                  if (!states.contains(
                                                      WidgetState.selected)) {
                                                    return themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey400
                                                        : AppThemeData
                                                            .primaryWhite;
                                                  }
                                                  return AppThemeData
                                                      .primary300;
                                                }),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextCustom(
                                              title: Constant.showId(controller
                                                  .orderModel.value.id
                                                  .toString()),
                                              fontSize: 18,
                                              fontFamily: FontFamily.medium,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            // Batching (Phase 1): if driver has more than one active
                                            // order, show a small "+N" chip next to the current order ID.
                                            if ((Constant
                                                        .driverUserModel
                                                        ?.activeOrderIds
                                                        ?.length ??
                                                    0) >
                                                1)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 8),
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        AppThemeData.primary300,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: TextCustom(
                                                    title:
                                                        "+${(Constant.driverUserModel!.activeOrderIds!.length - 1)} more",
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppThemeData.grey50,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            controller.openGoogleMaps();
                                          },
                                          child: Container(
                                            height: 32,
                                            width: 91,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(100),
                                                color: AppThemeData.primary300),
                                            child: TextCustom(
                                              title: "Go to Map".tr,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                              color: themeChange.isDarkTheme()
                                                  ? AppThemeData.grey100
                                                  : AppThemeData.grey100,
                                              maxLine: 1,
                                            ),
                                          ),
                                        )
                                      ],
                                    )
                              : ContainerCustom(
                                  child: Column(
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Stack(
                                            children: [
                                              Builder(builder: (context) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    Scaffold.of(context)
                                                        .openDrawer();
                                                  },
                                                  child: NetworkImageWidget(
                                                    imageUrl:
                                                        "${Constant.driverUserModel!.profileImage}",
                                                    height: 42,
                                                    width: 42,
                                                    borderRadius: 200,
                                                    fit: BoxFit.cover,
                                                  ),
                                                );
                                              }),
                                              Positioned(
                                                  bottom: 0,
                                                  right: 5,
                                                  child: Container(
                                                    height: 10,
                                                    width: 10,
                                                    alignment: Alignment.center,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: controller
                                                              .driverStatus
                                                              .value
                                                          ? AppThemeData
                                                              .success300
                                                          : AppThemeData
                                                              .grey500,
                                                      border: Border.all(
                                                        color: AppThemeData
                                                            .grey100,
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                  ))
                                            ],
                                          ),
                                          spaceW(width: 12),
                                          SizedBox(
                                            width: 120,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                TextCustom(
                                                  title: Constant
                                                      .driverUserModel!
                                                      .firstName
                                                      .toString(),
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  maxLine: 1,
                                                ),
                                                TextCustom(
                                                  title:
                                                      '${Constant.driverUserModel!.countryCode.toString()} ${Constant.driverUserModel!.phoneNumber.toString()}',
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w400,
                                                  color: AppThemeData.grey600,
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Spacer(),
                                          TextCustom(
                                            title: "Status".tr,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: FontFamily.medium,
                                          ),
                                          // spaceW(width: 4),
                                          Transform.scale(
                                            scale: 0.8,
                                            child: Switch(
                                              value:
                                                  controller.driverStatus.value,
                                              onChanged: (value) async {
                                                if (Constant.driverUserModel!
                                                        .isVerified !=
                                                    true) {
                                                  ShowToastDialog.showToast(
                                                      "Your Account is not verify"
                                                          .tr);
                                                  return;
                                                }

                                                double minimumAmountToDeposit =
                                                    double.tryParse(Constant
                                                            .minimumAmountToDeposit) ??
                                                        0;

                                                double walletAmount =
                                                    double.tryParse(Constant
                                                            .driverUserModel!
                                                            .walletAmount!) ??
                                                        0;

                                                if (value == true &&
                                                    walletAmount <
                                                        minimumAmountToDeposit) {
                                                  ShowToastDialog.showToast(
                                                      "${"Not enough balance in your wallet.".tr} ${Constant.amountShow(amount: minimumAmountToDeposit.toStringAsFixed(2))}");
                                                  return;
                                                }

                                                controller.driverStatus.value =
                                                    value;
                                                await controller
                                                    .updateDriverIsOnline();
                                              },
                                              activeTrackColor:
                                                  AppThemeData.primary300,
                                              activeColor:
                                                  themeChange.isDarkTheme()
                                                      ? AppThemeData.grey1000
                                                      : AppThemeData.grey100,
                                              inactiveTrackColor:
                                                  themeChange.isDarkTheme()
                                                      ? AppThemeData.grey400
                                                      : AppThemeData.grey400,
                                              inactiveThumbColor:
                                                  themeChange.isDarkTheme()
                                                      ? AppThemeData
                                                          .darkBackGroundColor
                                                      : AppThemeData.grey50,
                                              trackOutlineColor:
                                                  WidgetStateProperty
                                                      .resolveWith<Color>(
                                                          (states) {
                                                if (!states.contains(
                                                    WidgetState.selected)) {
                                                  return themeChange
                                                          .isDarkTheme()
                                                      ? AppThemeData.grey400
                                                      : AppThemeData
                                                          .primaryWhite;
                                                }
                                                return AppThemeData.primary300;
                                              }),
                                            ),
                                          ),
                                          if (Constant.driverUserModel!
                                                      .walletAmount ==
                                                  '0' ||
                                              Constant.driverUserModel!
                                                      .walletAmount ==
                                                  '0.0')
                                            GestureDetector(
                                                onTap: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) {
                                                      return Dialog(
                                                        shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        16)),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(16.0),
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              const Icon(
                                                                  Icons
                                                                      .account_balance_wallet_outlined,
                                                                  size: 60,
                                                                  color: Colors
                                                                      .redAccent),
                                                              const SizedBox(
                                                                  height: 16),
                                                              TextCustom(
                                                                title:
                                                                    "Insufficient Wallet Balance"
                                                                        .tr,
                                                                fontSize: 16,
                                                                fontFamily:
                                                                    FontFamily
                                                                        .bold,
                                                              ),
                                                              spaceH(
                                                                  height: 12),
                                                              TextCustom(
                                                                title: 'wallet_balance_message'
                                                                    .trParams({
                                                                  'amount': Constant
                                                                      .amountShow(
                                                                          amount:
                                                                              '0.0')
                                                                }),
                                                                fontFamily:
                                                                    FontFamily
                                                                        .medium,
                                                                fontSize: 14,
                                                                maxLine: 4,
                                                                color:
                                                                    AppThemeData
                                                                        .grey500,
                                                              ),
                                                              RichText(
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                text: TextSpan(
                                                                  children: [
                                                                    TextSpan(
                                                                      text:
                                                                          "💡 ",
                                                                      style:
                                                                          TextStyle(
                                                                        fontFamily:
                                                                            FontFamily.medium,
                                                                        fontSize:
                                                                            14,
                                                                        color: AppThemeData
                                                                            .thunderBird600,
                                                                      ),
                                                                    ),
                                                                    TextSpan(
                                                                      text: "Note: "
                                                                          .tr,
                                                                      style:
                                                                          TextStyle(
                                                                        fontFamily:
                                                                            FontFamily.medium,
                                                                        fontSize:
                                                                            14,
                                                                        color: AppThemeData
                                                                            .thunderBird600,
                                                                      ),
                                                                    ),
                                                                    TextSpan(
                                                                      text: "For Cash on Delivery (COD) orders, your wallet balance must be equal to or greater than the total order amount, otherwise you cannot accept the order."
                                                                          .tr,
                                                                      style:
                                                                          TextStyle(
                                                                        fontFamily:
                                                                            FontFamily.medium,
                                                                        fontSize:
                                                                            14,
                                                                        color: themeChange.isDarkTheme()
                                                                            ? AppThemeData.primaryWhite
                                                                            : AppThemeData.primaryBlack,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              )
                                                            ],
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  );
                                                },
                                                child: SvgPicture.asset(
                                                    "assets/icons/ic_Info.svg",
                                                    color: AppThemeData.red)),
                                        ],
                                      ),
                                      Obx(() {
                                        final driver =
                                            controller.driverUserModel.value;
                                        final bool zoneRemoved =
                                            (driver.zoneIds == null ||
                                                    driver.zoneIds!.isEmpty) &&
                                                driver.vendorId == null;
                                        if (zoneRemoved) {
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 10),
                                            child: GestureDetector(
                                              onTap: () {
                                                Get.to(SelectZoneWidget(
                                                    editMode: true));
                                              },
                                              child: Container(
                                                width: double.infinity,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: AppThemeData.danger300
                                                      .withOpacity(0.12),
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                    bottomLeft:
                                                        Radius.circular(20),
                                                    bottomRight:
                                                        Radius.circular(20),
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .warning_amber_rounded,
                                                      color: AppThemeData
                                                          .danger300,
                                                      size: 18,
                                                    ),
                                                    spaceW(width: 4),
                                                    Expanded(
                                                      child: TextCustom(
                                                        title:
                                                            "Zone removed. Please select another zone to continue receiving orders."
                                                                .tr,
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: AppThemeData
                                                            .danger300,
                                                        textAlign:
                                                            TextAlign.start,
                                                        maxLine: 2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }

                                        return const SizedBox();
                                      })
                                    ],
                                  ),
                                );
                        }),
                      ),
                      const Spacer(),
                      controller.driverStatus.value
                          ? controller.isOrderDataLoading.value == true
                              ? Constant.loader()
                              : controller.activeOrders.isNotEmpty
                                  ? Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Horizontal order switcher — only when 2+ orders
                                        if (controller.activeOrders.length > 1)
                                          SizedBox(
                                            height: 52,
                                            child: ListView.builder(
                                              scrollDirection: Axis.horizontal,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12),
                                              itemCount: controller
                                                  .activeOrders.length,
                                              itemBuilder: (context, i) {
                                                final o =
                                                    controller.activeOrders[i];
                                                final isSelected = o.id ==
                                                    controller
                                                        .orderModel.value.id;
                                                final isPending = o
                                                            .orderStatus ==
                                                        OrderStatus
                                                            .driverAssigned ||
                                                    o.orderStatus ==
                                                        OrderStatus
                                                            .orderPending;
                                                final isPickup = o
                                                            .orderStatus ==
                                                        OrderStatus
                                                            .driverAccepted ||
                                                    o.orderStatus ==
                                                        OrderStatus
                                                            .orderOnReady;
                                                final status = isPending
                                                    ? "New"
                                                    : isPickup
                                                        ? "Pickup"
                                                        : "Drop";
                                                final statusColor = isPending
                                                    ? AppThemeData.warning06
                                                    : isPickup
                                                        ? AppThemeData.info300
                                                        : AppThemeData
                                                            .success300;
                                                return GestureDetector(
                                                  onTap: () =>
                                                      controller.switchToOrder(
                                                          o.id.toString()),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                        milliseconds: 200),
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 5,
                                                        vertical: 4),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 14,
                                                        vertical: 8),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? (themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey800
                                                              : AppThemeData
                                                                  .grey1000)
                                                          : (themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey900
                                                              : AppThemeData
                                                                  .grey100),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? statusColor
                                                            : AppThemeData
                                                                .grey400,
                                                        width: isSelected
                                                            ? 2.0
                                                            : 1.0,
                                                      ),
                                                      boxShadow: isSelected
                                                          ? [
                                                              BoxShadow(
                                                                  color: statusColor
                                                                      .withOpacity(
                                                                          0.3),
                                                                  blurRadius: 8,
                                                                  offset:
                                                                      const Offset(
                                                                          0, 2))
                                                            ]
                                                          : null,
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          height: 8,
                                                          width: 8,
                                                          decoration:
                                                              BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            color: statusColor,
                                                          ),
                                                        ),
                                                        spaceW(width: 6),
                                                        TextCustom(
                                                          title:
                                                              "#${o.id.toString().substring(0, 4)}",
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: isSelected
                                                              ? (themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .primaryWhite
                                                                  : AppThemeData
                                                                      .primaryWhite)
                                                              : (themeChange
                                                                      .isDarkTheme()
                                                                  ? AppThemeData
                                                                      .grey200
                                                                  : AppThemeData
                                                                      .grey800),
                                                        ),
                                                        spaceW(width: 6),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal: 6,
                                                                  vertical: 2),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: statusColor
                                                                .withOpacity(
                                                                    isSelected
                                                                        ? 0.3
                                                                        : 0.15),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: TextCustom(
                                                            title: status,
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: isSelected
                                                                ? (themeChange
                                                                        .isDarkTheme()
                                                                    ? AppThemeData
                                                                        .primaryWhite
                                                                    : AppThemeData
                                                                        .primaryWhite)
                                                                : statusColor,
                                                          ),
                                                        ),
                                                        if (isSelected) ...[
                                                          spaceW(width: 4),
                                                          Icon(
                                                              Icons
                                                                  .chevron_right_rounded,
                                                              size: 16,
                                                              color: AppThemeData
                                                                  .primaryWhite),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        // Existing order UI — driven by controller.orderModel
                                        controller.orderModel.value.id !=
                                                    null &&
                                                controller.orderModel.value.id!
                                                    .isNotEmpty
                                            ? controller.orderModel.value
                                                            .orderStatus ==
                                                        OrderStatus
                                                            .driverAssigned ||
                                                    controller.orderModel.value
                                                            .orderStatus ==
                                                        OrderStatus.orderPending
                                                ? NewOrderWidget()
                                                : controller.orderModel.value
                                                                .orderStatus ==
                                                            OrderStatus
                                                                .driverAccepted ||
                                                        controller
                                                                .orderModel
                                                                .value
                                                                .orderStatus ==
                                                            OrderStatus
                                                                .orderOnReady
                                                    ? ContainerCustom(
                                                        margin: const EdgeInsets
                                                            .all(16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                TextCustom(
                                                                  title:
                                                                      "Your Location To Pickup Point: "
                                                                          .tr,
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                                TextCustom(
                                                                  title:
                                                                      "${Constant.calculateDistance(Constant.driverUserModel!.location!.latitude!, Constant.driverUserModel!.location!.longitude!, controller.orderModel.value.vendorAddress!.location!.latitude!, controller.orderModel.value.vendorAddress!.location!.longitude!)} ${Constant.distanceType.toLowerCase() == 'miles' ? 'Miles' : 'Km'}",
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: AppThemeData
                                                                      .info300,
                                                                ),
                                                                Spacer(),
                                                                GestureDetector(
                                                                  onTap: () {
                                                                    Get.to(
                                                                        const HelpSupportView(),
                                                                        arguments: {
                                                                          "orderId": controller
                                                                              .orderModel
                                                                              .value
                                                                              .id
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
                                                            spaceH(height: 20),
                                                            ContainerCustomSub(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(16),
                                                              child: Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  NetworkImageWidget(
                                                                    imageUrl: controller
                                                                        .restaurantModel
                                                                        .value
                                                                        .logoImage
                                                                        .toString(),
                                                                    height: 40,
                                                                    width: 40,
                                                                    borderRadius:
                                                                        200,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                  spaceW(
                                                                      width: 8),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        TextCustom(
                                                                          title: controller
                                                                              .restaurantModel
                                                                              .value
                                                                              .vendorName
                                                                              .toString(),
                                                                          fontSize:
                                                                              16,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                        ),
                                                                        TextCustom(
                                                                          textAlign:
                                                                              TextAlign.start,
                                                                          title: controller
                                                                              .orderModel
                                                                              .value
                                                                              .vendorAddress!
                                                                              .address
                                                                              .toString(),
                                                                          fontSize:
                                                                              14,
                                                                          fontWeight:
                                                                              FontWeight.w500,
                                                                          maxLine:
                                                                              4,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  GestureDetector(
                                                                    onTap:
                                                                        () async {
                                                                      final fullPhoneNumber =
                                                                          '${controller.ownerModel.value.countryCode}${controller.ownerModel.value.phoneNumber}';
                                                                      final url =
                                                                          'tel:$fullPhoneNumber';
                                                                      if (await canLaunch(
                                                                          url)) {
                                                                        await launch(
                                                                            url);
                                                                      } else {}
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      height:
                                                                          34,
                                                                      width: 34,
                                                                      alignment:
                                                                          Alignment
                                                                              .center,
                                                                      decoration: const BoxDecoration(
                                                                          shape: BoxShape
                                                                              .circle,
                                                                          color:
                                                                              AppThemeData.secondary300),
                                                                      child: SvgPicture
                                                                          .asset(
                                                                        'assets/icons/ic_call.svg',
                                                                        height:
                                                                            16,
                                                                        width:
                                                                            16,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            spaceH(height: 20),
                                                            RoundShapeButton(
                                                                size: Size(
                                                                    326,
                                                                    ScreenSize
                                                                        .height(
                                                                            6,
                                                                            context)),
                                                                title:
                                                                    "Arrive to Pickup location"
                                                                        .tr,
                                                                buttonColor:
                                                                    AppThemeData
                                                                        .primary300,
                                                                buttonTextColor:
                                                                    AppThemeData
                                                                        .primaryWhite,
                                                                onTap: () {
                                                                  orderIsReadyBottomSheet(
                                                                      context,
                                                                      controller,
                                                                      themeChange);
                                                                }),
                                                          ],
                                                        ),
                                                      )
                                                    : ContainerCustom(
                                                        margin: const EdgeInsets
                                                            .all(16),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(16),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                TextCustom(
                                                                  title:
                                                                      "Your Location To Drop Point: "
                                                                          .tr,
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                                TextCustom(
                                                                  title: controller
                                                                              .orderModel
                                                                              .value
                                                                              .customerAddress
                                                                              ?.location !=
                                                                          null
                                                                      ? "${Constant.calculateDistance(
                                                                          Constant.driverUserModel?.location?.latitude ??
                                                                              0,
                                                                          Constant.driverUserModel?.location?.longitude ??
                                                                              0,
                                                                          controller
                                                                              .orderModel
                                                                              .value
                                                                              .customerAddress!
                                                                              .location!
                                                                              .latitude!,
                                                                          controller
                                                                              .orderModel
                                                                              .value
                                                                              .customerAddress!
                                                                              .location!
                                                                              .longitude!,
                                                                        )} ${Constant.distanceType.toLowerCase() == 'miles' ? 'Miles' : 'Km'}"
                                                                      : "-",
                                                                  fontSize: 14,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: AppThemeData
                                                                      .info300,
                                                                ),
                                                                Spacer(),
                                                                GestureDetector(
                                                                  onTap: () {
                                                                    Get.to(
                                                                        const HelpSupportView(),
                                                                        arguments: {
                                                                          "orderId": controller
                                                                              .orderModel
                                                                              .value
                                                                              .id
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
                                                            spaceH(height: 20),
                                                            ContainerCustomSub(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(16),
                                                              child: Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  NetworkImageWidget(
                                                                    imageUrl: controller
                                                                        .customerModel
                                                                        .value
                                                                        .profilePic
                                                                        .toString(),
                                                                    height: 40,
                                                                    width: 40,
                                                                    borderRadius:
                                                                        200,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                  spaceW(
                                                                      width: 8),
                                                                  Expanded(
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        TextCustom(
                                                                          title: controller
                                                                              .customerModel
                                                                              .value
                                                                              .fullNameString(),
                                                                          fontSize:
                                                                              16,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                        ),
                                                                        TextCustom(
                                                                          textAlign:
                                                                              TextAlign.start,
                                                                          title: (controller.orderModel.value.customerAddress?.address?.isNotEmpty ?? false)
                                                                              ? controller.orderModel.value.customerAddress!.address!
                                                                              : "-",
                                                                          fontSize:
                                                                              14,
                                                                          fontWeight:
                                                                              FontWeight.w500,
                                                                          maxLine:
                                                                              4,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                  GestureDetector(
                                                                    onTap:
                                                                        () async {
                                                                      final fullPhoneNumber =
                                                                          '${controller.customerModel.value.countryCode}${controller.customerModel.value.phoneNumber}';
                                                                      final url =
                                                                          'tel:$fullPhoneNumber';
                                                                      if (await canLaunch(
                                                                          url)) {
                                                                        await launch(
                                                                            url);
                                                                      } else {}
                                                                    },
                                                                    child:
                                                                        Container(
                                                                      height:
                                                                          34,
                                                                      width: 34,
                                                                      alignment:
                                                                          Alignment
                                                                              .center,
                                                                      decoration: const BoxDecoration(
                                                                          shape: BoxShape
                                                                              .circle,
                                                                          color:
                                                                              AppThemeData.secondary300),
                                                                      child: SvgPicture
                                                                          .asset(
                                                                        'assets/icons/ic_call.svg',
                                                                        height:
                                                                            16,
                                                                        width:
                                                                            16,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            spaceH(height: 20),
                                                            RoundShapeButton(
                                                                size: Size(
                                                                    326,
                                                                    ScreenSize
                                                                        .height(
                                                                            6,
                                                                            context)),
                                                                title:
                                                                    "Arrive to Drop location"
                                                                        .tr,
                                                                buttonColor:
                                                                    AppThemeData
                                                                        .primary300,
                                                                buttonTextColor:
                                                                    AppThemeData
                                                                        .primaryWhite,
                                                                onTap: () {
                                                                  orderDetailsBottomSheet(
                                                                      context,
                                                                      controller,
                                                                      themeChange);
                                                                }),
                                                          ],
                                                        ),
                                                      )
                                            : const SizedBox.shrink(),
                                      ],
                                    )
                                  : ContainerCustom(
                                      padding: const EdgeInsets.all(16),
                                      margin: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/ic_search.svg',
                                            height: 22,
                                            width: 22,
                                            color: themeChange.isDarkTheme()
                                                ? AppThemeData.primary300
                                                : AppThemeData.primary300,
                                          ),
                                          spaceW(width: 12),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              TextCustom(
                                                title:
                                                    "Searching for Orders".tr,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              FittedBox(
                                                child: TextCustom(
                                                  title:
                                                      "We are finding new orders for you..."
                                                          .tr,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w400,
                                                  color: AppThemeData.grey600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                          : ContainerCustom(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/ic_offline.svg',
                                    height: 22,
                                    width: 22,
                                    color: themeChange.isDarkTheme()
                                        ? AppThemeData.primary300
                                        : AppThemeData.grey600,
                                  ),
                                  spaceW(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TextCustom(
                                          title: "You're Offline".tr,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        TextCustom(
                                          title:
                                              "Go online to begin accepting new orders."
                                                  .tr,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400,
                                          color: AppThemeData.grey600,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                    ],
                  ),
                ],
              ));
        });
  }
}

void orderIsReadyBottomSheet(BuildContext context,
    HomeScreenController controller, DarkThemeProvider themeChange) {
  if (!controller.isBottomSheetOpen.value) {
    controller.isBottomSheetOpen.value = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        isDismissible: true,
        backgroundColor: themeChange.isDarkTheme()
            ? AppThemeData.darkBackGroundColor
            : AppThemeData.primaryWhite,
        builder: (context) {
          return SizedBox(
            height: ScreenSize.height(70, context),
            width: ScreenSize.height(100, context),
            child: Obx(
              () => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: SingleChildScrollView(
                            child: Column(
                      children: [
                        Center(
                          child: Container(
                            margin: EdgeInsets.only(top: 20),
                            width: 72,
                            height: 8,
                            decoration: BoxDecoration(
                                color: AppThemeData.grey400,
                                borderRadius: BorderRadius.circular(100)),
                          ),
                        ),
                        spaceH(height: 13),
                        controller.orderModel.value.foodIsReadyToPickup == false
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Center(
                                    child: Image.asset(
                                      'assets/animation/food_not_ready.gif',
                                      height: 110,
                                      width: 110,
                                    ),
                                  ),
                                  spaceH(height: 12),
                                  TextCustom(
                                    title: "Food is not ready yet.".tr,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  TextCustom(
                                    title:
                                        "Please wait at the restaurant or nearby. You will be notified when the order is ready for pickup."
                                            .tr,
                                    fontSize: 14,
                                    textAlign: TextAlign.start,
                                    fontWeight: FontWeight.w400,
                                    maxLine: 3,
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextCustom(
                                    title: "Order is ready for pickup".tr,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  Row(
                                    children: [
                                      TextCustom(
                                        title:
                                            "${"ID".tr} ${controller.orderModel.value.id!.substring(0, 4)}",
                                        fontSize: 14,
                                        textAlign: TextAlign.start,
                                        fontWeight: FontWeight.w400,
                                        maxLine: 3,
                                      ),
                                      Spacer(),
                                      GestureDetector(
                                        onTap: () {
                                          Get.to(const HelpSupportView(),
                                              arguments: {
                                                "orderId": controller
                                                    .orderModel.value.id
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
                                ],
                              ),
                        spaceH(height: 12),
                        controller.isRestaurantDataLoading.value == true
                            ? Constant.loader()
                            : Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryBlack
                                      : AppThemeData.backGroundColor,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    NetworkImageWidget(
                                      imageUrl: controller
                                          .restaurantModel.value.logoImage
                                          .toString(),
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
                                            title: controller.restaurantModel
                                                .value.vendorName
                                                .toString(),
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          TextCustom(
                                            textAlign: TextAlign.start,
                                            title: controller.restaurantModel
                                                .value.address!.address!
                                                .toString(),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            maxLine: 3,
                                          ),
                                        ],
                                      ),
                                    ),
                                    spaceW(width: 8),
                                    GestureDetector(
                                      onTap: () async {
                                        final fullPhoneNumber =
                                            '${controller.ownerModel.value.countryCode}${controller.ownerModel.value.phoneNumber}';
                                        final url = 'tel:$fullPhoneNumber';
                                        if (await canLaunch(url)) {
                                          await launch(url);
                                        } else {}
                                      },
                                      child: Container(
                                        height: 34,
                                        width: 34,
                                        alignment: Alignment.center,
                                        decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppThemeData.secondary300),
                                        child: SvgPicture.asset(
                                          'assets/icons/ic_call.svg',
                                          height: 16,
                                          width: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        if (controller.orderModel.value.deliveryInstruction !=
                                null &&
                            controller.orderModel.value.deliveryInstruction!
                                .isNotEmpty) ...[
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              spaceH(height: 16),
                              TextCustom(
                                title: "Delivery Instruction".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                // color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                              ),
                              spaceH(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryBlack
                                      : AppThemeData.backGroundColor,
                                ),
                                child: TextCustom(
                                  title: controller
                                      .orderModel.value.deliveryInstruction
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
                        spaceH(height: 20),
                        Visibility(
                          visible:
                              controller.orderModel.value.foodIsReadyToPickup ==
                                      false
                                  ? false
                                  : true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextCustom(
                                title: "Item Details".tr,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              spaceH(height: 8),
                              Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryBlack
                                      : AppThemeData.backGroundColor,
                                ),
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: controller
                                            .orderModel.value.items!.length,
                                        itemBuilder: (context, index) {
                                          CartModel cartModel = controller
                                              .orderModel.value.items![index];
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Row(
                                                children: [
                                                  SvgPicture.asset(
                                                    "assets/icons/ic_veg.svg",
                                                    color:
                                                        AppThemeData.success300,
                                                  ),
                                                  spaceW(width: 5),
                                                  TextCustom(
                                                    title:
                                                        '${cartModel.quantity}x ',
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
                                                      title: cartModel
                                                              .productName ??
                                                          '',
                                                      fontSize: 16,
                                                      fontFamily:
                                                          FontFamily.bold,
                                                      textAlign:
                                                          TextAlign.start,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey50
                                                          : AppThemeData
                                                              .grey1000,
                                                      maxLine: 3,
                                                    ),
                                                  ),
                                                  // spaceW(width: 12),
                                                  // TextCustom(
                                                  //   title: Constant.amountShow(amount: cartModel.totalAmount.toString()),
                                                  //   fontSize: 16,
                                                  //   fontFamily: FontFamily.medium,
                                                  //   color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                                  // ),
                                                ],
                                              ),
                                              if (cartModel.variation != null &&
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
                                                              FontFamily.light,
                                                          textAlign:
                                                              TextAlign.start,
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
                                                          fontFamily: FontFamily
                                                              .regular,
                                                          textAlign:
                                                              TextAlign.start,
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
                                              if (cartModel.addOns != null &&
                                                  cartModel.addOns!.isNotEmpty)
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
                                                          title: "Addons : ",
                                                          fontSize: 14,
                                                          fontFamily:
                                                              FontFamily.light,
                                                          textAlign:
                                                              TextAlign.start,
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
                                                                  addon['name'])
                                                              .join(", "),
                                                          fontSize: 14,
                                                          maxLine: 4,
                                                          fontFamily: FontFamily
                                                              .regular,
                                                          textAlign:
                                                              TextAlign.start,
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
                                                  controller.orderModel.value
                                                          .items!.length -
                                                      1)
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 6),
                                                  child: Divider(
                                                    color: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey700
                                                        : AppThemeData.grey300,
                                                  ),
                                                ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ))),
                    spaceH(height: 10),
                    RoundShapeButton(
                      title: "Pickup Complete".tr,
                      buttonColor:
                          controller.orderModel.value.foodIsReadyToPickup ==
                                  true
                              ? AppThemeData.primary300
                              : themeChange.isDarkTheme()
                                  ? AppThemeData.grey800
                                  : AppThemeData.grey200,
                      buttonTextColor:
                          controller.orderModel.value.foodIsReadyToPickup ==
                                  true
                              ? themeChange.isDarkTheme()
                                  ? AppThemeData.grey1000
                                  : AppThemeData.grey50
                              : AppThemeData.grey500,
                      onTap: () async {
                        if (controller.orderModel.value.foodIsReadyToPickup ==
                            true) {
                          CustomerUserModel? userModel =
                              await FireStoreUtils.getCustomerUserData(
                                  controller.orderModel.value.customerId
                                      .toString());

                          SendNotification.sendOneNotification(
                              isPayment:
                                  controller.orderModel.value.paymentStatus ??
                                      false,
                              isSaveNotification: true,
                              token: controller.customerModel.value.fcmToken
                                  .toString(),
                              title: 'Order pickup completed 🍽️'.tr,
                              body:
                                  'Order pickup completed 🍽️ order#${controller.orderModel.value.id.toString().substring(0, 4)}',
                              payload: {
                                "orderId": controller.orderModel.value.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "customerId": userModel!.id.toString(),
                                'type': 'order',
                              },
                              isNewOrder: false);

                          OwnerModel? ownerModel =
                              await FireStoreUtils.getOwnerProfile(
                                  controller.ownerModel.value.id.toString());
                          SendNotification.sendOneNotification(
                              isPayment:
                                  controller.orderModel.value.paymentStatus ??
                                      false,
                              isSaveNotification: true,
                              token: controller.ownerModel.value.fcmToken
                                  .toString(),
                              title: 'Order pickup completed 🍽️'.tr,
                              body:
                                  'Order pickup completed 🍽️ order#${controller.orderModel.value.id.toString().substring(0, 4)}',
                              payload: {
                                "orderId": controller.orderModel.value.id,
                                "senderId": FireStoreUtils.getCurrentUid(),
                                "ownerId": ownerModel!.id.toString(),
                                'type': 'order',
                              },
                              isNewOrder: false);

                          Navigator.pop(context);
                          controller.orderModel.value.orderStatus =
                              OrderStatus.driverPickup;
                          FireStoreUtils.updateOrder(
                              controller.orderModel.value);

                          // if (controller.driverUserModel.value.location != null) {
                          //   await Constant.updateEtaFromDriverLocation(
                          //     driverId: FireStoreUtils.getCurrentUid(),
                          //     driverLat: controller.driverUserModel.value.location!.latitude ?? 0.0,
                          //     driverLng: controller.driverUserModel.value.location!.longitude ?? 0.0,
                          //   );
                          // } else {
                          //   if (kDebugMode) {
                          //     print('PickupComplete: driver location is null, cannot update ETA yet');
                          //   }
                          // }

                          final String? currentDriverId =
                              FireStoreUtils.getCurrentUid();
                          if (currentDriverId == null ||
                              currentDriverId.isEmpty) {
                            if (kDebugMode) {
                              print(
                                  'PickupComplete: currentDriverId is null — user not logged in');
                            }
                            return;
                          }

                          if (controller.driverUserModel.value.location !=
                              null) {
                            await Constant.updateEtaFromDriverLocation(
                              driverId: currentDriverId,
                              driverLat: controller.driverUserModel.value
                                      .location!.latitude ??
                                  0.0,
                              driverLng: controller.driverUserModel.value
                                      .location!.longitude ??
                                  0.0,
                            );
                          } else {
                            if (kDebugMode) {
                              print(
                                  'PickupComplete: driver location is null, cannot update ETA yet');
                            }
                          }
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      size: Size(358, ScreenSize.height(6, context)),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      ).whenComplete(() {
        controller.isBottomSheetOpen.value = false;
      });
    });
  }
}

void orderDetailsBottomSheet(BuildContext context,
    HomeScreenController controller, DarkThemeProvider themeChange) {
  if (!controller.isBottomSheetOpenDetail.value) {
    controller.isBottomSheetOpenDetail.value = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet(
        context: context,
        isDismissible: true,
        backgroundColor: themeChange.isDarkTheme()
            ? AppThemeData.darkBackGroundColor
            : AppThemeData.primaryWhite,
        isScrollControlled: true,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                height: ScreenSize.height(80, context),
                width: ScreenSize.height(100, context),
                child: Obx(
                  () => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Container(
                                    margin: EdgeInsets.only(top: 20),
                                    width: 72,
                                    height: 8,
                                    decoration: BoxDecoration(
                                        color: AppThemeData.grey400,
                                        borderRadius:
                                            BorderRadius.circular(100)),
                                  ),
                                ),
                                spaceH(height: 13),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    TextCustom(
                                      title: "Order Details".tr,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    Spacer(),
                                    if (controller.orderModel.value.id !=
                                            null &&
                                        controller
                                            .orderModel.value.id!.isNotEmpty)
                                      TextCustom(
                                        title: Constant.showId(controller
                                            .orderModel.value.id
                                            .toString()),
                                        fontSize: 14,
                                        isUnderLine: true,
                                        fontWeight: FontWeight.w400,
                                        color: AppThemeData.grey500,
                                      ),
                                    spaceW(),
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(const HelpSupportView(),
                                            arguments: {
                                              "orderId":
                                                  controller.orderModel.value.id
                                            });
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
                                spaceH(height: 20),
                                if (controller.isRestaurantDataLoading.value ==
                                    true)
                                  Constant.loader()
                                else
                                  ContainerCustomSub(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        NetworkImageWidget(
                                          imageUrl:
                                              "${controller.customerModel.value.profilePic}",
                                          height: 40,
                                          width: 40,
                                          borderRadius: 200,
                                          fit: BoxFit.cover,
                                        ),
                                        spaceW(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              TextCustom(
                                                title: controller.customerModel
                                                    .value.firstName
                                                    .toString(),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                maxLine: 1,
                                              ),
                                              TextCustom(
                                                textAlign: TextAlign.start,
                                                title:
                                                    "${controller.customerModel.value.countryCode} ${controller.customerModel.value.phoneNumber}",
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                maxLine: 2,
                                              ),
                                            ],
                                          ),
                                        ),
                                        spaceW(width: 8),
                                        GestureDetector(
                                          onTap: () async {
                                            final fullPhoneNumber =
                                                '${controller.customerModel.value.countryCode}${controller.customerModel.value.phoneNumber}';
                                            final url = 'tel:$fullPhoneNumber';
                                            if (await canLaunch(url)) {
                                              await launch(url);
                                            } else {}
                                          },
                                          child: Container(
                                            height: 34,
                                            width: 34,
                                            alignment: Alignment.center,
                                            decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color:
                                                    AppThemeData.secondary300),
                                            child: SvgPicture.asset(
                                              'assets/icons/ic_call.svg',
                                              height: 16,
                                              width: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                spaceH(height: 16),
                                TextCustom(
                                  title: "Delivery Location".tr,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                spaceH(height: 8),
                                ContainerCustomSub(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SvgPicture.asset(
                                        'assets/icons/ic_drop_out.svg',
                                        height: 20,
                                        width: 20,
                                      ),
                                      spaceW(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            TextCustom(
                                              title: "Dropout Point".tr,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                            ),
                                            TextCustom(
                                              title: controller
                                                      .orderModel
                                                      .value
                                                      .customerAddress
                                                      ?.address ??
                                                  "No address available",
                                              fontSize: 16,
                                              textAlign: TextAlign.start,
                                              maxLine: 3,
                                              fontWeight: FontWeight.w500,
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                spaceH(height: 16),
                                TextCustom(
                                  title: "Item Details".tr,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                spaceH(height: 8),
                                ContainerCustomSub(
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: controller
                                        .orderModel.value.items!.length,
                                    itemBuilder: (context, index) {
                                      CartModel cartModel = controller
                                          .orderModel.value.items![index];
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
                                              // spaceW(width: 12),
                                              // TextCustom(
                                              //   title: Constant.amountShow(amount: cartModel.totalAmount.toString()),
                                              //   fontSize: 16,
                                              //   fontFamily: FontFamily.medium,
                                              //   color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                              // ),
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
                                              controller.orderModel.value.items!
                                                      .length -
                                                  1)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 6),
                                              child: Divider(
                                                color: themeChange.isDarkTheme()
                                                    ? AppThemeData.grey700
                                                    : AppThemeData.grey300,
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
                                    controller.orderModel.value
                                        .deliveryInstruction!.isNotEmpty) ...[
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      spaceH(height: 16),
                                      TextCustom(
                                        title: "Delivery Instruction".tr,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        // color: themeChange.isDarkTheme() ? AppThemeData.grey50 : AppThemeData.grey1000,
                                      ),
                                      spaceH(height: 8),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          color: themeChange.isDarkTheme()
                                              ? AppThemeData.primaryBlack
                                              : AppThemeData.backGroundColor,
                                        ),
                                        child: TextCustom(
                                          title: controller.orderModel.value
                                              .deliveryInstruction
                                              .toString(),
                                          fontSize: 14,
                                          maxLine: 3,
                                          textAlign: TextAlign.start,
                                          fontWeight: FontWeight.w400,
                                          // color: themeChange.isDarkTheme() ? AppThemeData.grey100 : AppThemeData.grey900,
                                        ),
                                      ),
                                      spaceH(height: 16),
                                    ],
                                  )
                                ],
                                SizedBox(
                                  height: 16,
                                ),
                                controller.orderModel.value.paymentType ==
                                        "Cash on Delivery"
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextCustom(
                                            title: "Bill Details".tr,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: FontFamily.medium,
                                          ),
                                          spaceH(height: 8),
                                          ContainerCustomSub(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                PriceRowView(
                                                    title: "Item Total".tr,
                                                    price: Constant.amountShow(
                                                        amount: controller
                                                            .orderModel
                                                            .value
                                                            .subTotal
                                                            .toString()),
                                                    priceColor: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData.grey100
                                                        : AppThemeData.grey900,
                                                    titleColor: const Color(
                                                        0xff656565)),
                                                spaceH(height: 12),
                                                PriceRowView(
                                                    title: "Discount".tr,
                                                    price:
                                                        "-${Constant.amountShow(amount: controller.orderModel.value.discount ?? '0.0')}",
                                                    priceColor: themeChange
                                                            .isDarkTheme()
                                                        ? AppThemeData
                                                            .success200
                                                        : AppThemeData
                                                            .success400,
                                                    titleColor: const Color(
                                                        0xff656565)),
                                                spaceH(height: 12),
                                                PriceRowView(
                                                    title: "Delivery Fee".tr,
                                                    price: controller
                                                                    .orderModel
                                                                    .value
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
                                                    priceColor: AppThemeData
                                                        .secondary300,
                                                    titleColor: const Color(
                                                        0xff656565)),
                                                Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(vertical: 8),
                                                    child: DashedLine(
                                                      width: 320,
                                                      dashWidth: 6,
                                                      dashSpacing: 4,
                                                      thickness: 1.5,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey700
                                                          : AppThemeData
                                                              .grey300,
                                                    )),
                                                PriceRowView(
                                                    title: "Delivery Tip".tr,
                                                    price: Constant.amountShow(
                                                        amount: controller
                                                            .orderModel
                                                            .value
                                                            .deliveryTip
                                                            .toString()),
                                                    priceColor: AppThemeData
                                                        .secondary300,
                                                    titleColor: const Color(
                                                        0xff656565)),
                                                spaceH(height: 12),
                                                GestureDetector(
                                                  onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (_) =>
                                                          GSTDetailsPopup(
                                                        controller: controller,
                                                        coupon: controller
                                                                        .orderModel
                                                                        .value
                                                                        .discount ==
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
                                                      price:
                                                          Constant.amountShow(
                                                        amount:
                                                            totalTax.toString(),
                                                      ),
                                                      priceColor: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey100
                                                          : AppThemeData
                                                              .grey900,
                                                      titleColor: const Color(
                                                          0xff656565),
                                                      titleWidget: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          TextCustom(
                                                            title: "Tax & Other"
                                                                .tr,
                                                            fontSize: 14,
                                                            color: Color(
                                                                0xff656565),
                                                            isUnderLine: true,
                                                          ),
                                                          SizedBox(width: 4),
                                                          Icon(
                                                            Icons.error_outline,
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
                                                    padding: const EdgeInsets
                                                        .symmetric(vertical: 8),
                                                    child: DashedLine(
                                                      width: 320,
                                                      dashWidth: 6,
                                                      dashSpacing: 4,
                                                      thickness: 1.5,
                                                      color: themeChange
                                                              .isDarkTheme()
                                                          ? AppThemeData.grey700
                                                          : AppThemeData
                                                              .grey300,
                                                    )),
                                                Row(
                                                  children: [
                                                    TextCustom(
                                                        title: "Total".tr,
                                                        fontSize: 16,
                                                        textAlign:
                                                            TextAlign.start,
                                                        fontFamily:
                                                            FontFamily.regular,
                                                        color: AppThemeData
                                                            .primary300),
                                                    const Spacer(),
                                                    Obx(
                                                      () => TextCustom(
                                                        title: Constant.amountShow(
                                                            amount: Constant.calculateFinalAmount(
                                                                    controller
                                                                        .orderModel
                                                                        .value)
                                                                .toString()),
                                                        fontSize: 16,
                                                        fontFamily:
                                                            FontFamily.bold,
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
                                    : (controller.orderModel.value.deliveryCharge != null &&
                                                double.tryParse(controller
                                                        .orderModel
                                                        .value
                                                        .deliveryCharge!) !=
                                                    null &&
                                                double.parse(controller
                                                        .orderModel
                                                        .value
                                                        .deliveryCharge!) >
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
                                                CrossAxisAlignment.start,
                                            children: [
                                              TextCustom(
                                                title: "Bill Details".tr,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: FontFamily.medium,
                                              ),
                                              spaceH(height: 8),
                                              ContainerCustomSub(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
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
                                                        double.parse(controller
                                                                .orderModel
                                                                .value
                                                                .deliveryCharge!) >
                                                            0)
                                                      PriceRowView(
                                                          title:
                                                              "Delivery Charge"
                                                                  .tr,
                                                          price: Constant
                                                              .amountShow(
                                                            amount: controller
                                                                .orderModel
                                                                .value
                                                                .deliveryCharge,
                                                          ),
                                                          priceColor: themeChange
                                                                  .isDarkTheme()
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
                                                              vertical: 8),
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
                                                              "Delivery Tip".tr,
                                                          price: Constant.amountShow(
                                                              amount: controller
                                                                  .orderModel
                                                                  .value
                                                                  .deliveryTip),
                                                          priceColor: themeChange
                                                                  .isDarkTheme()
                                                              ? AppThemeData
                                                                  .grey100
                                                              : AppThemeData
                                                                  .grey900,
                                                          titleColor: const Color(0xff656565)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          )
                                        : SizedBox(),
                                spaceH(height: 12),
                                controller.orderModel.value.paymentStatus ==
                                        true
                                    ? Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/ic_right.svg',
                                            height: 18,
                                            width: 18,
                                          ),
                                          spaceW(width: 4),
                                          TextCustom(
                                            title: "Payment is completed".tr,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          )
                                        ],
                                      )
                                    : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/ic_right.svg',
                                            height: 18,
                                            width: 18,
                                            color: AppThemeData.danger300,
                                          ),
                                          spaceW(width: 4),
                                          TextCustom(
                                            title:
                                                "Payment is Not completed".tr,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          )
                                        ],
                                      ),
                                spaceH(height: 4),
                              ],
                            ),
                          ),
                        ),
                        RoundShapeButton(
                          title: "Delivery Complete".tr,
                          buttonColor: AppThemeData.primary300,
                          buttonTextColor: AppThemeData.primaryWhite,
                          onTap: () {
                            Get.to(
                              () => OrderVerifyOtpView(),
                              arguments: {
                                "orderModel": controller.orderModel.value,
                                "driverUserModel":
                                    controller.driverUserModel.value,
                                "ownerModel": controller.ownerModel.value,
                                "restaurantModel":
                                    controller.restaurantModel.value,
                                "customerModel": controller.customerModel.value,
                              },
                            );
                          },
                          size: Size(358, ScreenSize.height(6, context)),
                        )
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ).whenComplete(() {
        controller.isBottomSheetOpenDetail.value = false;
      });
    });
  }
}

class GSTDetailsPopup extends StatelessWidget {
  final HomeScreenController controller;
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
                          width: 270,
                          dashWidth: 6,
                          dashSpacing: 4,
                          thickness: 1.5,
                          color: themeChange.isDarkTheme()
                              ? AppThemeData.grey700
                              : AppThemeData.grey300,
                        )),
                  // Product tax rendering — same three-case handling as the
                  // restaurant side so the driver sees the product tax line
                  // on both new and legacy product_wise orders.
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
